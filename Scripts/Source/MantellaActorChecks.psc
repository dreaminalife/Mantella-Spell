Scriptname MantellaActorChecks Hidden
{Checks on NPCs shared by NPC Initiative, NPC Events and the Conversation Wheel}

; The living actors in center's cell within radius game units (0 for the whole cell), as MiscUtil.ScanCellNPCs gives them.
; ScanCellNPCs in PapyrusUtil VR (an old 3.6b build) crashes the game at once, as VR players report. So on VR the cell's actors are
; gone through one by one with SKSE VR's own functions.
; PapyrusUtil's published source measures distance as dx + dy + dz, a little stricter than the straight line used here, so VR may
; find a few more people near the edge of the radius
Actor[] Function ScanCellActors(ObjectReference center, float radius) global
    if Debug.GetVersionNumber() != "1.4.15.0" ; Not VR, the same test as MantellaRepository.IsVR
        return MiscUtil.ScanCellNPCs(center, radius)
    endIf
    Cell here = center.GetParentCell()
    if !here
        return PapyrusUtil.ActorArray(0)
    endIf
    int total = here.GetNumRefs(62) ; 62 is FormType.kCharacter, an actor placed in the world
    Actor[] found = PapyrusUtil.ActorArray(total)
    int count = 0
    int i = 0
    while i < total
        Actor npc = here.GetNthRef(i, 62) as Actor
        ; Distance first: most actors of a big outdoor cell are far away, and each check takes the game a moment.
        ; Disabled ones are left to the callers' checks, as ScanCellNPCs leaves them in
        if npc && (npc as ObjectReference) != center && (radius <= 0.0 || center.GetDistance(npc) <= radius) && !npc.IsDead()
            found[count] = npc
            count += 1
        endIf
        i += 1
    endWhile
    ; Copied by hand, as everywhere else: PapyrusUtil VR is an old build, so only the functions Mantella already uses on VR are relied on
    Actor[] result = PapyrusUtil.ActorArray(count)
    i = 0
    while i < count
        result[i] = found[i]
        i += 1
    endWhile
    return result
EndFunction

; Alive, awake, not hostile, not in combat, not busy in a scene and free to talk
bool Function IsAvailableNpc(Actor npc) global
    return UnavailableReason(npc) == ""
EndFunction

; Why the NPC can't talk right now, or "" if they are free to. The same checks as IsAvailableNpc, stopping at the first that fails.
; With allowInCombat, someone fighting is free to talk: they may join a conversation that is already running (Shout, the Game Master
; bringing someone in, an event or an action calling someone over). Starting a conversation with them still waits until the fight is over
string Function UnavailableReason(Actor npc, bool allowInCombat = false) global
    Actor player = Game.GetPlayer()
    if !npc
        return "gone"
    elseIf npc == player
        return "is the player"
    elseIf npc.IsDisabled()
        return "disabled"
    elseIf npc.IsDead()
        return "dead"
    elseIf npc.IsUnconscious()
        return "unconscious"
    elseIf npc.IsBleedingOut()
        return "bleeding out"
    elseIf npc.IsHostileToActor(player)
        return "hostile to the player"
    elseIf !allowInCombat && npc.IsInCombat()
        return "in combat"
    elseIf npc.GetSleepState() == 3 ; 3 is asleep. Before the busy checks: someone asleep in a scene can't hear
        return "asleep"
    endIf
    ; Busy (IsBusyReason): there and can hear, but can't talk in a Mantella conversation right now
    if npc.GetCurrentScene() ; E.g. a bard performing a song: their Mantella lines wait behind the scene's, so the conversation stalls
        return "in a scene"
    elseIf npc.IsInDialogueWithPlayer()
        return "in game dialogue with the player"
    endIf
    return ""
EndFunction

; A reason from UnavailableReason that leaves the NPC there and able to hear: in a scene or in game dialogue with the player.
; Shout lists them as busy, so the people talking know they are there. Not people in combat: Shout counts them as free to join
bool Function IsBusyReason(string reason) global
    return reason == "in a scene" || reason == "in game dialogue with the player"
EndFunction

; UnavailableReason, with which scene for "in a scene", for the log: "in a scene (scene 0001ABCD of quest MQ101, from Skyrim.esm)".
; Slower than UnavailableReason, so only for someone who couldn't join, not for everyone a scan finds
string Function DescribeUnavailable(Actor npc, bool allowInCombat = false) global
    string reason = UnavailableReason(npc, allowInCombat)
    if reason == "in a scene"
        string details = SceneDetails(npc)
        if details != ""
            reason += " (" + details + ")"
        endIf
    endIf
    return reason
EndFunction

; The scene the NPC is in: its form ID, the editor ID of the quest it belongs to, and the plugin it comes from. "" when not in one
string Function SceneDetails(Actor npc) global
    Scene current = npc.GetCurrentScene()
    if !current
        return ""
    endIf
    int sceneId = current.GetFormID()
    string details = "scene " + FormIdHex(sceneId)
    Quest owner = current.GetOwningQuest()
    if owner
        details += " of quest " + owner.GetID()
    endIf
    string plugin = PluginName(sceneId)
    if plugin != ""
        details += ", from " + plugin
    endIf
    return details
EndFunction

; The form ID as 8 hex digits, as xEdit and the console show it
string Function FormIdHex(int formId) global
    string digits = "0123456789ABCDEF"
    string hex = ""
    int shift = 28
    while shift >= 0
        hex += StringUtil.GetNthChar(digits, Math.LogicalAnd(Math.RightShift(formId, shift), 15))
        shift -= 4
    endWhile
    return hex
EndFunction

; The plugin a form comes from, by the load order in its form ID. "" for forms made while playing (FF)
string Function PluginName(int formId) global
    int index = Math.RightShift(formId, 24)
    if index < 254
        return Game.GetModName(index)
    elseIf index == 254 && Debug.GetVersionNumber() != "1.4.15.0" ; A light plugin. Not on VR, whose SKSE has no GetLightModName
        return Game.GetLightModName(Math.LogicalAnd(Math.RightShift(formId, 12), 4095))
    endIf
    return ""
EndFunction

; Following the player right now: a vanilla-style follower who is not told to wait, or one recruited with Mantella's follow action.
; Waiting, dismissed and potential followers are not active followers
bool Function IsActiveFollower(Actor npc, MantellaRepository repository) global
    if npc.IsPlayerTeammate() && npc.GetActorValue("WaitingForPlayer") == 0
        return true
    endIf
    return npc.GetFactionRank(repository.giafac_Following) >= 1 ; Mantella's follow action sets rank 1, ending it sets -2
EndFunction

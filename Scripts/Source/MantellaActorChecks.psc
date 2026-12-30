Scriptname MantellaActorChecks Hidden
{Checks on NPCs shared by NPC Initiative, NPC Events and the Conversation Wheel}

; The living actors near center within radius game units. Callers pass the player as center, and the player may or may not be in
; the result, so they check for it. The settings never give a radius of 0 (0 would mean any distance, or the whole cell below).
; They come from SKSE_HTTP.GetNearbyActors: the game's own list of actors around the player, which outdoors also has the people in
; the neighbouring cells, measured in a straight line. With an older SKSE_HTTP.dll that doesn't have it:
; - not VR: MiscUtil.ScanCellNPCs. Its published source only looks in center's own cell, so outdoors people just across a cell
;   border are missed, and it measures distance as dx + dy + dz, so people standing diagonally are found at about 0.7 of the radius
; - VR: ScanCellNPCs in PapyrusUtil VR (an old 3.6b build) crashes the game at once, as VR players report. So the cell's actors
;   are gone through one by one with SKSE VR's own functions, which also only sees center's own cell
Actor[] Function FindNearbyActors(ObjectReference center, float radius) global
    if SKSE_HTTP.HasNearbyActors()
        Actor[] nearby = SKSE_HTTP.GetNearbyActors(center, radius)
        if !nearby ; Nobody: the game may hand back no array at all
            return PapyrusUtil.ActorArray(0)
        endIf
        return nearby
    endIf
    if Debug.GetVersionNumber() != "1.4.15.0" ; Not VR, the same test as MantellaRepository.IsVR
        return MiscUtil.ScanCellNPCs(center, radius)
    endIf
    Cell here = center.GetParentCell()
    if !here
        return PapyrusUtil.ActorArray(0)
    endIf
    ; 43 is FormType.kNPC. SKSE's filter compares the type of each reference's base form, not of the reference itself: an actor in the
    ; world is a kCharacter (62) reference whose base form is a kNPC. With 62 nobody was ever found, so NPC Initiative always said
    ; "no NPCs nearby" on VR
    int total = here.GetNumRefs(43)
    Actor[] found = PapyrusUtil.ActorArray(total)
    int count = 0
    int i = 0
    while i < total
        Actor npc = here.GetNthRef(i, 43) as Actor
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

; UnavailableReason for each of people, in the same order, "" for each who is free to talk. One call with an SKSE_HTTP.dll that has
; GetUnavailableReasons: in Papyrus each check waits for a frame, about 10 a person. With an older DLL, each is asked here
string[] Function UnavailableReasons(Actor[] people, bool allowInCombat = false) global
    int count = 0
    if people
        count = people.Length
    endIf
    string[] reasons = Utility.CreateStringArray(count)
    if count == 0
        return reasons
    endIf
    int[] codes = SKSE_HTTP.GetUnavailableReasons(people, allowInCombat)
    bool isInPlugin = codes && codes.Length == count
    int i = 0
    while i < count
        if isInPlugin && codes[i] >= 1 && codes[i] <= 12
            reasons[i] = ReasonFromCode(codes[i])
        else ; An older SKSE_HTTP.dll
            reasons[i] = UnavailableReason(people[i], allowInCombat)
        endIf
        i += 1
    endWhile
    return reasons
EndFunction

; UnavailableReason for one person, in one call with an SKSE_HTTP.dll that has GetUnavailableReasons instead of about 10
string Function UnavailableReasonInOneCall(Actor npc, bool allowInCombat = false) global
    Actor[] one = new Actor[1]
    one[0] = npc
    int[] codes = SKSE_HTTP.GetUnavailableReasons(one, allowInCombat)
    if codes && codes.Length == 1 && codes[0] >= 1 && codes[0] <= 12
        return ReasonFromCode(codes[0])
    endIf
    return UnavailableReason(npc, allowInCombat) ; An older SKSE_HTTP.dll
EndFunction

; UnavailableReason's words for SKSE_HTTP.GetUnavailableReasons's numbers (1 to 12)
string Function ReasonFromCode(int code) global
    if code == 1
        return ""
    elseIf code == 2
        return "gone"
    elseIf code == 3
        return "is the player"
    elseIf code == 4
        return "disabled"
    elseIf code == 5
        return "dead"
    elseIf code == 6
        return "unconscious"
    elseIf code == 7
        return "bleeding out"
    elseIf code == 8
        return "hostile to the player"
    elseIf code == 9
        return "in combat"
    elseIf code == 10
        return "asleep"
    elseIf code == 11
        return "in a scene"
    endIf
    return "in game dialogue with the player"
EndFunction

; A reason from UnavailableReason that leaves the NPC there and able to hear: in a scene or in game dialogue with the player.
; Shout lists them as busy, so the people talking know they are there. Not people in combat: Shout counts them as free to join
bool Function IsBusyReason(string reason) global
    return reason == "in a scene" || reason == "in game dialogue with the player"
EndFunction

; A bard who sings or plays an instrument, such as Mikael in the Bannered Mare. For the game, each song is a scene
bool Function IsPerforming(Actor npc) global
    Scene current = npc.GetCurrentScene()
    if !current
        return false
    endIf
    Quest owner = current.GetOwningQuest()
    return owner && (owner == Game.GetFormFromFile(0x00074A55, "Skyrim.esm") || owner == Game.GetFormFromFile(0x0006E53F, "Skyrim.esm")) ; BardSongs and BardSongsInstrumental
EndFunction

; A bard stops performing, as if the player had asked for it in the game's own dialogue. They begin again by themselves once the player comes
; into the inn the next time. Only Stop() on the scene doesn't help: the game's script then begins the next song. Other scenes go on, as they
; can belong to a quest. Returns whether npc was performing
; waitsUntilOver: at most 2 seconds, and only while no menu is open
bool Function StopPerforming(Actor npc, bool waitsUntilOver = false) global
    if !IsPerforming(npc)
        return false
    endIf
    BardSongsScript songs = Game.GetFormFromFile(0x00074A55, "Skyrim.esm") as BardSongsScript
    if !songs
        return false
    endIf
    songs.StopAllSongs()
    float waited = 0.0
    while waitsUntilOver && waited < 2.0 && npc.GetCurrentScene()
        Utility.Wait(0.1)
        waited += 0.1
    endWhile
    return true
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

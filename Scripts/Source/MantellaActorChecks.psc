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

; Alive, awake, not hostile, not busy in a scene and free to talk
bool Function IsAvailableNpc(Actor npc) global
    return UnavailableReason(npc) == ""
EndFunction

; Why the NPC can't talk right now, or "" if they are free to. The same checks as IsAvailableNpc, stopping at the first that fails
string Function UnavailableReason(Actor npc) global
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
    elseIf npc.IsInCombat()
        return "in combat"
    endIf
    ; In a scene, e.g. a bard performing a song: their Mantella lines wait behind the scene's, so the conversation stalls
    if npc.GetCurrentScene()
        return "in a scene"
    elseIf npc.GetSleepState() == 3 ; 3 is asleep
        return "asleep"
    elseIf npc.IsInDialogueWithPlayer()
        return "in game dialogue with the player"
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

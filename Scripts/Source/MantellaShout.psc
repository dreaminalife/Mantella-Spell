Scriptname MantellaShout Hidden
{Shout: anyone near the player can answer them or join in. Switched on and off from the Conversation Wheel, set up on the Shout Mode page.
MantellaConversation keeps the state and sends who is nearby. See docs/conversation_wheel.md in the Mantella repository}

float Function METER_UNITS() global ; Game units in a meter
    return 71.0210
EndFunction

; Who can join by shouting: the nearest people who are free to talk and not in the conversation, at most Most People Listed, nearest first.
; People in a fight count: joining a running conversation is fine for them. While the player watches an NPC Event (it runs in Shout from
; the start), the NPC Event's rules decide (FindNearbyForNpcEvent). Otherwise the Shout Mode page's: Hearing Distance, Include Followers
; and Must Be in Sight
Actor[] Function FindNearby(MantellaRepository repository, MantellaConversation conversation) global
    if IsWatchingNpcEvent(conversation)
        return FindNearbyForNpcEvent(repository, conversation, true)
    endIf
    return FindNearbyWith(repository, conversation, repository.shoutHearingDistance, !repository.shoutExcludeFollowers, repository.shoutRequireLineOfSight, repository.shoutMaxListed, true)
EndFunction

; As FindNearby, by the same rules, and fills busy with the people who would be found but are busy (FindNearbyAndBusyWith)
Actor[] Function FindNearbyAndBusy(MantellaRepository repository, MantellaConversation conversation, Actor[] busy) global
    if IsWatchingNpcEvent(conversation)
        return FindNearbyAndBusyWith(repository, conversation, repository.npcEventHearingDistance, repository.npcEventIncludeFollowers, false, repository.shoutMaxListed, busy, true)
    endIf
    return FindNearbyAndBusyWith(repository, conversation, repository.shoutHearingDistance, !repository.shoutExcludeFollowers, repository.shoutRequireLineOfSight, repository.shoutMaxListed, busy, true)
EndFunction

; Who an NPC Event can be about, and who can join it while the player watches: within the NPC Event's Hearing Distance, followers only with
; its Include Active Followers, at most the Shout Mode page's Most People Listed. Line of sight is not needed. People in a fight only with
; allowInCombat: they can join an NPC Event that is running, but one doesn't start with them
Actor[] Function FindNearbyForNpcEvent(MantellaRepository repository, MantellaConversation conversation, bool allowInCombat = false) global
    return FindNearbyWith(repository, conversation, repository.npcEventHearingDistance, repository.npcEventIncludeFollowers, false, repository.shoutMaxListed, allowInCombat)
EndFunction

; The player is watching an NPC Event, not in it
bool Function IsWatchingNpcEvent(MantellaConversation conversation) global
    return conversation.IsRunning() && conversation.IsNpcEvent() && !conversation.IsPlayerInConversation()
EndFunction

; The nearest people within distanceMeters of the player who are free to talk and not in the conversation, at most maxCount (1 to 30), nearest first.
; With requireLineOfSight, either the player sees them or they see the player. With allowInCombat, people in a fight count as free to talk
Actor[] Function FindNearbyWith(MantellaRepository repository, MantellaConversation conversation, float distanceMeters, bool includeFollowers, bool requireLineOfSight, int maxCount, bool allowInCombat = false) global
    return FindNearbyAndBusyWith(repository, conversation, distanceMeters, includeFollowers, requireLineOfSight, maxCount, PapyrusUtil.ActorArray(0), allowInCombat)
EndFunction

; As FindNearbyWith, and fills busy from the start, nearest first, with the people who would be found but are busy: in a scene
; or in game dialogue with the player (MantellaActorChecks.IsBusyReason). They are there and can hear, but can't join now. Found in the same
; pass, so it costs no second scan. At most as many as busy holds or maxCount, the rest of busy is left as it is
; With an SKSE_HTTP.dll that has FindPeopleNearby, it does all the checks in one call. Otherwise they are done here, in one pass, and each
; check waits for the next frame: about 0.3 s a person, so 24 people in a tavern took over 7 seconds
Actor[] Function FindNearbyAndBusyWith(MantellaRepository repository, MantellaConversation conversation, float distanceMeters, bool includeFollowers, bool requireLineOfSight, int maxCount, Actor[] busy, bool allowInCombat = false) global
    bool isTimingOn = conversation.IsTimingOn() ; Timings log at Full. Otherwise nothing is measured
    float startedAt = 0.0
    if isTimingOn
        startedAt = Utility.GetCurrentRealTime()
    endIf
    Actor player = Game.GetPlayer()
    if maxCount < 1
        maxCount = 1
    elseIf maxCount > 30
        maxCount = 30
    endIf
    if SKSE_HTTP.HasFindPeopleNearby()
        return FindInPlugin(repository, conversation, player, distanceMeters, includeFollowers, requireLineOfSight, maxCount, busy, allowInCombat, isTimingOn, startedAt)
    endIf
    Actor[] found = new Actor[30]
    float[] distances = new float[30]
    int count = 0
    int busyMax = busy.Length
    if busyMax > maxCount
        busyMax = maxCount
    endIf
    float[] busyDistances = new float[30]
    int busyCount = 0
    ; The search finds creatures too. Only people count: ActorTypeNPC, which comes from the race
    Keyword actorTypeNPC = Keyword.GetKeyword("ActorTypeNPC")
    Actor[] scanned = MantellaActorChecks.FindNearbyActors(player, distanceMeters * METER_UNITS())
    float listedAt = 0.0
    if isTimingOn
        listedAt = Utility.GetCurrentRealTime()
    endIf
    int i = 0
    while i < scanned.Length
        Actor npc = scanned[i]
        if npc.HasKeyword(actorTypeNPC)
            string reason = MantellaActorChecks.UnavailableReason(npc, allowInCombat)
            if reason == ""
                if WhyCantJoinHere(npc, repository, conversation, distanceMeters, includeFollowers, requireLineOfSight) == ""
                    count = MantellaWheel.InsertByDistance(found, distances, count, maxCount, npc, player.GetDistance(npc))
                endIf
            elseIf busyMax > 0 && MantellaActorChecks.IsBusyReason(reason) && WhyCantJoinHere(npc, repository, conversation, distanceMeters, includeFollowers, requireLineOfSight) == ""
                busyCount = MantellaWheel.InsertByDistance(busy, busyDistances, busyCount, busyMax, npc, player.GetDistance(npc))
            endIf
        endIf
        i += 1
    endWhile
    if isTimingOn
        int checksMs = conversation.MsSince(listedAt)
        int eachMs = 0
        if scanned.Length > 0
            eachMs = checksMs / scanned.Length
        endIf
        conversation.AddTiming("Searching for people nearby: looked at " + scanned.Length + ", " + count + " can join, " + busyCount + " busy", conversation.MsSince(startedAt))
        conversation.AddTiming("- the game's list of everyone within " + (distanceMeters as int) + " m", ((listedAt - startedAt) * 1000.0) as int)
        conversation.AddTiming("- checking each of them (" + eachMs + " ms each)", checksMs)
    endIf
    Actor[] result = PapyrusUtil.ActorArray(count)
    i = 0
    while i < count
        result[i] = found[i]
        i += 1
    endWhile
    return result
EndFunction

; FindNearbyAndBusyWith with SKSE_HTTP.FindPeopleNearby: one call for who can join, and one for who is busy if busy has room
Actor[] Function FindInPlugin(MantellaRepository repository, MantellaConversation conversation, Actor player, float distanceMeters, bool includeFollowers, bool requireLineOfSight, int maxCount, Actor[] busy, bool allowInCombat, bool isTimingOn, float startedAt) global
    float radius = distanceMeters * METER_UNITS()
    Actor[] found = SKSE_HTTP.FindPeopleNearby(player, radius, allowInCombat, includeFollowers, repository.giafac_Following, requireLineOfSight, conversation.Participants, maxCount, false)
    if !found ; Nobody: the game may hand back no array at all
        found = PapyrusUtil.ActorArray(0)
    endIf
    int busyMax = busy.Length
    if busyMax > maxCount
        busyMax = maxCount
    endIf
    int busyCount = 0
    if busyMax > 0
        Actor[] busyFound = SKSE_HTTP.FindPeopleNearby(player, radius, allowInCombat, includeFollowers, repository.giafac_Following, requireLineOfSight, conversation.Participants, busyMax, true)
        if busyFound
            busyCount = busyFound.Length
            if busyCount > busyMax
                busyCount = busyMax
            endIf
            int i = 0
            while i < busyCount
                busy[i] = busyFound[i]
                i += 1
            endWhile
        endIf
    endIf
    if isTimingOn
        conversation.AddTiming("Searching for people nearby, in SKSE_HTTP: " + found.Length + " can join, " + busyCount + " busy", conversation.MsSince(startedAt))
    endIf
    return found
EndFunction

; Why the NPC can't join, or "" if they can, by the same rules as FindNearby. Sent to MantellaSoftware, which logs it, when the person
; the Game Master picked can't be added. "in a scene" says which (MantellaActorChecks.DescribeUnavailable)
string Function WhyCantJoin(Actor npc, MantellaRepository repository, MantellaConversation conversation) global
    string reason
    if IsWatchingNpcEvent(conversation)
        reason = WhyCantJoinWith(npc, repository, conversation, repository.npcEventHearingDistance, repository.npcEventIncludeFollowers, false, true)
    else
        reason = WhyCantJoinWith(npc, repository, conversation, repository.shoutHearingDistance, !repository.shoutExcludeFollowers, repository.shoutRequireLineOfSight, true)
    endIf
    if reason == "in a scene"
        reason = MantellaActorChecks.DescribeUnavailable(npc, true)
    endIf
    return reason
EndFunction

; WhyCantJoin for the people the Game Master picked, by the same rules, in one call with an SKSE_HTTP.dll that has it: 1 for each who can
; join, 2 for each who can't. In Papyrus each check waited for a frame, about a quarter of a second a person. Empty with an older DLL
int[] Function CheckCanJoin(Actor[] people, MantellaRepository repository, MantellaConversation conversation) global
    if IsWatchingNpcEvent(conversation)
        return SKSE_HTTP.CheckCanJoin(people, repository.npcEventHearingDistance * METER_UNITS(), true, repository.npcEventIncludeFollowers, repository.giafac_Following, false, conversation.Participants)
    endIf
    return SKSE_HTTP.CheckCanJoin(people, repository.shoutHearingDistance * METER_UNITS(), true, !repository.shoutExcludeFollowers, repository.giafac_Following, repository.shoutRequireLineOfSight, conversation.Participants)
EndFunction

; Free to talk, not in the conversation, within distanceMeters, a follower only with includeFollowers and, with requireLineOfSight, in sight.
; With allowInCombat, people in a fight count as free to talk. Stops at the first check that fails
string Function WhyCantJoinWith(Actor npc, MantellaRepository repository, MantellaConversation conversation, float distanceMeters, bool includeFollowers, bool requireLineOfSight, bool allowInCombat = false) global
    string reason = MantellaActorChecks.UnavailableReason(npc, allowInCombat)
    if reason != ""
        return reason
    endIf
    return WhyCantJoinHere(npc, repository, conversation, distanceMeters, includeFollowers, requireLineOfSight)
EndFunction

; WhyCantJoinWith without the checks of MantellaActorChecks.UnavailableReason: not in the conversation, a follower only with includeFollowers,
; within distanceMeters and, with requireLineOfSight, in sight
string Function WhyCantJoinHere(Actor npc, MantellaRepository repository, MantellaConversation conversation, float distanceMeters, bool includeFollowers, bool requireLineOfSight) global
    if conversation.Participants.HasForm(npc)
        return "already in the conversation"
    elseIf !includeFollowers && MantellaActorChecks.IsActiveFollower(npc, repository)
        return "a follower (Include Followers is off)"
    endIf
    Actor player = Game.GetPlayer()
    float distance = player.GetDistance(npc)
    if distance > distanceMeters * METER_UNITS()
        return "too far away (" + ((distance / METER_UNITS()) as int) + " m)"
    elseIf requireLineOfSight && !npc.HasLOS(player) && !player.HasLOS(npc)
        return "out of sight"
    endIf
    return ""
EndFunction

; Just saying something: with no conversation running, the player says something to whoever is around. It starts a conversation with only
; the player, already shouting. MantellaSoftware's Game Master lets someone nearby answer and join, or nobody does and it ends.
; Started from the Conversation Wheel (Say) or the talk hotkey. Typed text is asked for first, so cancelling the text box starts nothing.
; Finding who is nearby, and building the details of the nearest, takes a few seconds in a crowded place. With the text box it runs
; on another thread while the player types (MantellaConversation.StartRoomScan), so the box opens right away and little is left after Enter.
; Cancelling the box throws the scan away. Pressing again while one is getting ready does nothing: otherwise a second text box would open
; after Enter, and its scan would replace the first one, so the first line was lost.
; With the microphone the conversation starts without scanning, so it listens sooner. The scan runs while the player speaks and goes with
; their line (MantellaConversation.WaitForShoutScan). With nobody around, the player hears "Nobody answers" after speaking
Function SayToRoom(MantellaRepository repository, MantellaConversation conversation) global
    if conversation.IsRunning() || !conversation.BeginSayToRoom()
        return
    endIf
    SayToRoomOnce(repository, conversation)
    conversation.EndSayToRoom()
EndFunction

Function SayToRoomOnce(MantellaRepository repository, MantellaConversation conversation) global
    string line = ""
    Actor[] nearby
    Form[] builtActors
    int[] builtHandles
    int playerHandle = 0
    bool isTimingOn = conversation.IsTimingOn() ; Timings log at Full. Otherwise nothing is measured
    if isTimingOn
        conversation.ClearTimings() ; Steps from before, such as NPC Event searches, aren't about this
    endIf
    if !repository.microphoneEnabled
        int scanId = conversation.StartRoomScan(true) ; With the player, whom the conversation starts with
        UIExtensions.InitMenu("UITextEntryMenu")
        UIExtensions.OpenMenu("UITextEntryMenu")
        line = UIExtensions.GetMenuResultString("UITextEntryMenu")
        if isTimingOn
            conversation.SetLineFinished()
        endIf
        if line == "" || conversation.IsRunning() ; Cancelled, or something else started a conversation while the text box was open
            conversation.CancelRoomScan(scanId)
            return
        endIf
        float waitStartedAt = 0.0
        if isTimingOn
            waitStartedAt = Utility.GetCurrentRealTime()
        endIf
        if !conversation.FinishRoomScan(scanId)
            return ; Replaced by a newer Say
        endIf
        if isTimingOn
            conversation.AddTiming("Waiting for the room search after you pressed Enter", conversation.MsSince(waitStartedAt))
        endIf
        nearby = conversation.GetRoomScanResult()
        builtActors = conversation.Listener.RoomScanBuiltActors() ; Handed over after the start: starting the conversation quest resets its script's values
        builtHandles = conversation.Listener.RoomScanBuiltHandles()
        playerHandle = conversation.Listener.RoomScanPlayerHandle()
        if !nearby || nearby.Length == 0
            Debug.Notification("Nobody is around to hear you")
            return
        endIf
    else
        Debug.Notification("Getting ready...")
    endIf
    if conversation.IsRunning()
        return ; Something else started a conversation during the scan
    endIf
    Actor[] actors = new Actor[1]
    actors[0] = Game.GetPlayer()
    conversation.Start()
    conversation.SetRoomStart(line, nearby, builtActors, builtHandles, playerHandle)
    conversation.StartConversation(actors)
EndFunction

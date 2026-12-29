Scriptname MantellaStoryTest Hidden
{In-game test of the player in World Stories: people from a story who want to talk to the player. Started from the console by the batch file
that tests/ingame/story_player/story_player_ingame.py in the Mantella repository writes (bat mps). That script answers as a stand-in AI
service, so the story goes as the test needs it, and passes the game's messages on to MantellaSoftware. This script plays the player: it
goes places, lets days pass, talks and leaves, and checks what happens. Each check is sent to the Python script as "PASS <id> ..." or
"FAIL <id> ...", and is shown on the screen.
The story, about Hulda, with Mikael and Farengar in it: on the first day nobody wants anything. After the second step Hulda wants to talk,
after the third all three of them, and after the fourth nobody. A step comes every second day.
Run 1 ends by loading the save it made after the third step, and run 2 goes on from there. The test doesn't put anything back: loading the
save you began with does}

; The Skyrim.esm forms the test uses. story_player_ingame.py has the same ones
int Function HULDA() global
    return 0x0001A66E
EndFunction
int Function MIKAEL() global
    return 0x0001A671
EndFunction
int Function FARENGAR() global ; In Dragonsreach, so at the other end of the same town
    return 0x0001A67E
EndFunction
int Function ORGNAR() global ; Lives in Riverwood
    return 0x00013486
EndFunction
int Function NEAR_SPOT() global ; The open floor of the Bannered Mare, where the player stands
    return 0x000DDDCB
EndFunction
int Function FAR_SPOT() global ; A chair in the kitchen, about 21 m away
    return 0x00061700
EndFunction

; Not the usual port and World ID, so nothing of this reaches the player's own stories and memories
int Function TEST_PORT() global
    return 5124
EndFunction
int Function TEST_WORLD() global
    return 987654
EndFunction

float Function TIMEOUT() global ; Seconds to wait for a step to be written, or for a conversation to be saved
    return 90.0
EndFunction
float Function NOBODY() global ; Seconds after which nobody comes any more: the wait on arrival, and more than one tick of 5 seconds
    return 14.0
EndFunction

Function Run(int testRun, MantellaRepository repository, MantellaConversation conversation, MantellaListenerScript listener) global
    if testRun == 1
        repository.storyTestOnLoad = 0
    endIf
    if conversation.IsRunning()
        Stop(conversation, repository, "end the conversation first")
        return
    elseIf !repository.CanStoryPeopleCome()
        Stop(conversation, repository, "MantellaQuestChecks.dll is missing or older than 1.2.0")
        return
    endIf
    Actor hulda = GetPerson(HULDA())
    Actor mikael = GetPerson(MIKAEL())
    Actor farengar = GetPerson(FARENGAR())
    Actor orgnar = GetPerson(ORGNAR())
    ObjectReference nearSpot = Game.GetFormFromFile(NEAR_SPOT(), "Skyrim.esm") as ObjectReference
    ObjectReference farSpot = Game.GetFormFromFile(FAR_SPOT(), "Skyrim.esm") as ObjectReference
    if !IsThere(hulda) || !IsThere(mikael) || !IsThere(farengar) || !IsThere(orgnar) || !nearSpot || !farSpot
        Stop(conversation, repository, "Hulda, Mikael, Farengar and Orgnar have to be alive in this save. If they are, visit the inn in Riverwood once and start again, as the game may not know Orgnar yet")
        return
    endIf
    if testRun == 1
        RunStory(repository, conversation, listener, hulda, mikael, farengar, orgnar, nearSpot, farSpot)
    else
        RunAfterLoad(repository, conversation, listener, hulda, mikael, orgnar, nearSpot, farSpot)
    endIf
EndFunction

; Run 1: the whole story up to the save after the third step, and what happens after it
Function RunStory(MantellaRepository repository, MantellaConversation conversation, MantellaListenerScript listener, Actor hulda, Actor mikael, Actor farengar, Actor orgnar, ObjectReference nearSpot, ObjectReference farSpot) global
    Actor player = Game.GetPlayer()
    repository.HttpPort = TEST_PORT()
    repository.worldID = TEST_WORLD()
    ; Nothing else sends requests or starts conversations. Both settings about walking are off: whoever comes because of a story walks anyway
    repository.radiantEnabled = false
    repository.npcInitiativeEnabled = false
    repository.npcEventEnabled = false
    repository.microphoneEnabled = false
    repository.hideStoryMessages = false
    repository.NPCWalkOverOff = true
    repository.NPCPackage = false
    Note(conversation, repository, "starting")
    Utility.Wait(3.0) ; The place has just loaded
    CheckWhoCanCome(repository, conversation, hulda, mikael, farengar, orgnar, nearSpot, farSpot)

    ; Day 1: nobody wants to talk to the player
    GoToInn(player, hulda, mikael, nearSpot, farSpot)
    Note(conversation, repository, "quiet: begins")
    listener.ForgetStoryNews()
    listener.SendWorldStoriesDay(true)
    Utility.Wait(NOBODY())
    GoTo(player, orgnar)
    Utility.Wait(NOBODY())
    GoToInn(player, hulda, mikael, nearSpot, farSpot)
    Utility.Wait(NOBODY())
    Check(conversation, repository, listener.HowManyWantToCome() == 0 && listener.FirstStoryMessage() == "" && !conversation.IsRunning(), "nobody-yet", "nobody wants to talk to you, so there is no message and nobody comes")
    Note(conversation, repository, "quiet: ends")

    ; Day 2, step 2: Hulda wants to talk to the player, who is in the inn already, but sneaks
    bool canSneak = SetSneaking(player, true)
    if !canSneak
        Note(conversation, repository, "FAIL sneaking the test couldn't make you sneak")
    endIf
    PassADay()
    bool wants = WaitForWanting(listener, 1)
    Check(conversation, repository, wants && listener.FirstStoryMessage() == "Hulda wants to talk to you.", "message", "the message says that Hulda wants to talk to you: " + listener.FirstStoryMessage())
    int shown = listener.StoryMessagesShown()
    Utility.Wait(32.0)
    shown = listener.StoryMessagesShown() - shown
    Check(conversation, repository, shown >= 2 && shown <= 4, "message-repeats", "the message was shown " + shown + " times in 32 seconds")
    if canSneak
        Check(conversation, repository, !conversation.IsRunning(), "sneaking", "nobody comes while you sneak")
    endIf
    GoToInn(player, hulda, mikael, nearSpot, farSpot, false)
    float distance = hulda.GetDistance(player)
    EndScene(hulda) ; They look for her as soon as you stand up
    SetSneaking(player, false)
    bool comes = WaitForVisit(conversation, listener, hulda)
    Check(conversation, repository, comes, "comes", "Hulda comes once you stand up. The last look: " + listener.LastStoryVisit())
    if comes
        shown = listener.StoryMessagesShown()
        Check(conversation, repository, WalksUp(hulda, player), "walks-up", "Hulda walks up to you from " + Meters(distance) + ", and is " + Meters(hulda.GetDistance(player)) + " away now")
        repository.NPCPackage = true ; From here on, they stand still during a conversation
        MantellaTalkTest.WaitForTurn(conversation)
        Utility.Wait(12.0)
        Check(conversation, repository, listener.StoryMessagesShown() == shown, "message-pauses", "no message during the conversation")
        MantellaEventTest.EndConversation(conversation)
        Utility.Wait(8.0)
        Check(conversation, repository, listener.HowManyWantToCome() == 1, "too-short", "after a few words only, Hulda still wants to talk to you")
        GoTo(player, orgnar)
        Utility.Wait(NOBODY())
        GoToInn(player, hulda, mikael, nearSpot, farSpot)
        Utility.Wait(NOBODY())
        Check(conversation, repository, !conversation.IsRunning() && listener.LastStoryVisit() == "came today already", "once-a-day", "Hulda doesn't come a second time on the same day. The last look: " + listener.LastStoryVisit())
    endIf

    ; Day 3, no new step: Hulda comes again, and they talk for long enough
    MantellaEventTest.EndConversation(conversation)
    PassADay()
    repository.hideStoryMessages = true
    shown = listener.StoryMessagesShown()
    Utility.Wait(16.0)
    Check(conversation, repository, listener.StoryMessagesShown() == shown && listener.FirstStoryMessage() != "", "messages-off", "no messages with Show Story Messages off")
    repository.hideStoryMessages = false
    GoTo(player, orgnar)
    Utility.Wait(NOBODY())
    Check(conversation, repository, !conversation.IsRunning(), "other-town", "nobody comes in Riverwood")
    GoToInn(player, hulda, mikael, nearSpot, farSpot)
    comes = WaitForVisit(conversation, listener, hulda)
    Check(conversation, repository, comes, "next-day", "Hulda comes again on the next day. The last look: " + listener.LastStoryVisit())
    if comes
        TalkForLong(conversation)
        Check(conversation, repository, WaitForWanting(listener, 0) && listener.FirstStoryMessage() == "", "talked", "after a real talk, Hulda no longer wants to talk to you, and the message is gone")
    endIf

    ; Day 4, step 3: three people want to talk to the player. The save that run 2 goes on with
    SetSneaking(player, true)
    PassADay()
    wants = WaitForWanting(listener, 3)
    Check(conversation, repository, wants && listener.FirstStoryMessage() == "Hulda, Mikael and Farengar Secret-Fire want to talk to you.", "three-people", "one message for all three: " + listener.FirstStoryMessage())
    repository.storyTestOnLoad = 2
    Utility.Wait(1.0)
    Game.SaveGame(MIDDLE_SAVE())
    Utility.Wait(12.0) ; In the loaded game this goes on too, and OnPlayerLoadGame has to come first
    if repository.storyTestOnLoad == 0 ; Loaded: OnPlayerLoadGame has started run 2, and this is the rest of run 1 from the save
        return
    endIf
    repository.storyTestOnLoad = 0

    ; Day 5, no new step. What happens from here on is gone again once the save from Day 4 is loaded
    PassADay()

    ; With NPC Initiative on, it looks where nobody from a story comes, and the person from the story comes first where somebody does
    StandUpInRiverwood(player, orgnar)
    Debug.CenterOnCell("BleakfallsBarrowPath")
    Utility.Wait(5.0)
    repository.npcInitiativeEnabled = true
    repository.npcInitiativeOnLocationChange = true
    repository.npcInitiativeMinInterval = 1
    Note(conversation, repository, "initiative: Riverwood")
    GoTo(player, orgnar)
    Utility.Wait(NOBODY())
    Note(conversation, repository, "initiative: the inn")
    GoToInn(player, hulda, mikael, nearSpot, farSpot)
    comes = WaitForVisit(conversation, listener, hulda)
    Note(conversation, repository, "initiative: ends")
    repository.npcInitiativeEnabled = false
    Check(conversation, repository, comes && conversation.CountActorsInConversation() == 2, "one-at-a-time", "only one of them comes, and before NPC Initiative. The last look: " + listener.LastStoryVisit())
    if comes
        TalkForLong(conversation)
        Check(conversation, repository, WaitForWanting(listener, 2) && listener.FirstStoryMessage() != "", "one-is-done", "the message goes on with the other two: " + listener.FirstStoryMessage())
        Utility.Wait(NOBODY())
        Check(conversation, repository, !conversation.IsRunning(), "one-per-arrival", "the next one doesn't come right afterwards")
    endIf
    MantellaEventTest.EndConversation(conversation)

    ; Somebody who can't talk doesn't come
    hulda.SetUnconscious(true)
    mikael.SetUnconscious(true)
    farengar.SetUnconscious(true)
    GoTo(player, orgnar)
    Utility.Wait(2.0)
    player.MoveTo(nearSpot)
    Utility.Wait(NOBODY())
    Check(conversation, repository, !conversation.IsRunning(), "not-free", "nobody comes who can't talk. The last look: " + listener.LastStoryVisit())
    farengar.SetUnconscious(false)

    ; Farengar is at the other end of the town, and comes to the inn
    GoTo(player, orgnar)
    Utility.Wait(2.0)
    player.MoveTo(nearSpot)
    Check(conversation, repository, WaitForVisit(conversation, listener, farengar), "from-afar", "Farengar comes from Dragonsreach. The last look: " + listener.LastStoryVisit())
    hulda.SetUnconscious(false)
    mikael.SetUnconscious(false)
    MantellaEventTest.EndConversation(conversation)

    ; No messages in a fight
    GoToInn(player, hulda, mikael, nearSpot, farSpot)
    player.StartDeferredKill() ; Nobody can kill the player
    mikael.StartCombat(player)
    float waited = 0.0
    while !player.IsInCombat() && waited < 15.0
        Utility.Wait(0.5)
        waited += 0.5
    endWhile
    if player.IsInCombat()
        shown = listener.StoryMessagesShown()
        Utility.Wait(12.0)
        if player.IsInCombat()
            Check(conversation, repository, listener.StoryMessagesShown() == shown && !conversation.IsRunning(), "fight", "no messages and no visitors in a fight")
        else
            Note(conversation, repository, "SKIP fight the fight was over too soon")
        endIf
    else
        Note(conversation, repository, "SKIP fight no fight began")
    endIf
    mikael.StopCombat()
    Note(conversation, repository, "loading the older save")
    Utility.Wait(3.0)
    Game.LoadGame(MIDDLE_SAVE())
EndFunction

; Run 2: the save from right after the third step, on Day 4. Everything since then hasn't happened
Function RunAfterLoad(MantellaRepository repository, MantellaConversation conversation, MantellaListenerScript listener, Actor hulda, Actor mikael, Actor orgnar, ObjectReference nearSpot, ObjectReference farSpot) global
    Actor player = Game.GetPlayer()
    Note(conversation, repository, "run 2")
    bool wants = WaitForWanting(listener, 3)
    Check(conversation, repository, wants && listener.FirstStoryMessage() == "Hulda, Mikael and Farengar Secret-Fire want to talk to you.", "older-save", "after loading an older save, all three want to talk to you again: " + listener.FirstStoryMessage())
    StandUpInRiverwood(player, orgnar)
    PassADay()
    GoToInn(player, hulda, mikael, nearSpot, farSpot)
    bool comes = WaitForVisit(conversation, listener, hulda)
    Check(conversation, repository, comes, "older-save-comes", "Hulda comes again. The last look: " + listener.LastStoryVisit())
    if comes
        TalkForLong(conversation)
        Check(conversation, repository, WaitForWanting(listener, 2), "older-save-talked", "after a real talk, the other two still want to talk to you: " + listener.FirstStoryMessage())
    endIf

    ; Step 4: nobody wants anything any more, and Mantella tells the story that Mikael and Farengar could not find the player
    SetSneaking(player, true)
    PassADay()
    Check(conversation, repository, WaitForWanting(listener, 0) && listener.FirstStoryMessage() == "", "next-step", "the next step takes the place of the one before, so nobody wants to talk to you, and the message is gone")
    SetSneaking(player, false)
    Stop(conversation, repository, "done. Press Enter in the window of story_player_ingame.py. Then load the save you began with")
EndFunction

string Function MIDDLE_SAVE() global
    return "mps_middle"
EndFunction

; What the plugin says about who can come, asked directly
Function CheckWhoCanCome(MantellaRepository repository, MantellaConversation conversation, Actor hulda, Actor mikael, Actor farengar, Actor orgnar, ObjectReference nearSpot, ObjectReference farSpot) global
    Actor player = Game.GetPlayer()
    GoToInn(player, hulda, mikael, nearSpot, farSpot)
    orgnar.MoveTo(nearSpot, -60.0, -60.0, 0.0) ; Somebody from another town, standing next to the player
    Utility.Wait(3.0)
    Check(conversation, repository, WhoCanCome(repository, 30.0) == "Mikael, Hulda, ", "plugin-town", "those who live in this town and are around, in the order asked: " + WhoCanCome(repository, 30.0))
    Check(conversation, repository, WhoCanCome(repository, 10.0) == "Mikael, ", "plugin-distance", "within 10 meters: " + WhoCanCome(repository, 10.0))
    Check(conversation, repository, StringUtil.Find(WhoCanCome(repository, 0.0), "Orgnar") < 0, "plugin-other-town", "anywhere, but not the one from Riverwood: " + WhoCanCome(repository, 0.0))
    bool wasTeammate = mikael.IsPlayerTeammate()
    mikael.SetPlayerTeammate(true, false)
    Check(conversation, repository, WhoCanCome(repository, 30.0) == "Hulda, ", "plugin-follower", "not somebody who follows you: " + WhoCanCome(repository, 30.0))
    mikael.SetPlayerTeammate(wasTeammate, false)
    mikael.Disable()
    Utility.Wait(1.0)
    Check(conversation, repository, WhoCanCome(repository, 30.0) == "Hulda, ", "plugin-disabled", "not somebody who isn't there: " + WhoCanCome(repository, 30.0))
    mikael.Enable()
    orgnar.MoveToMyEditorLocation()
    Utility.Wait(2.0)
    GoTo(player, orgnar)
    Check(conversation, repository, WhoCanCome(repository, 30.0) == "Orgnar, ", "plugin-village", "in Riverwood, only the one who lives there: " + WhoCanCome(repository, 30.0))
    Debug.CenterOnCell("BleakFallsBarrow01")
    Utility.Wait(5.0)
    Check(conversation, repository, player.GetParentCell() != orgnar.GetParentCell() && WhoCanCome(repository, 0.0) == "", "plugin-dungeon", "nobody in a dungeon (" + PlaceName(player) + "): " + WhoCanCome(repository, 0.0))
    Debug.CenterOnCell("BleakfallsBarrowPath")
    Utility.Wait(5.0)
    Check(conversation, repository, !player.IsInInterior() && WhoCanCome(repository, 0.0) == "", "plugin-open-country", "nobody in open country (" + PlaceName(player) + "): " + WhoCanCome(repository, 0.0))
EndFunction

string Function WhoCanCome(MantellaRepository repository, float meters) global
    string[] names = new string[4]
    string[] baseIds = new string[4]
    string[] refIds = new string[4]
    names[0] = "Mikael"
    baseIds[0] = "01A670"
    refIds[0] = "01A671"
    names[1] = "Hulda"
    baseIds[1] = "013BA3"
    refIds[1] = "01A66E"
    names[2] = "Farengar Secret-Fire"
    baseIds[2] = "013BBB"
    refIds[2] = "01A67E"
    names[3] = "Orgnar"
    baseIds[3] = "013479"
    refIds[3] = "" ; Not always known
    Actor[] found = MantellaQuestChecks.FindWhoCanCome(names, baseIds, refIds, repository.giafac_Following, meters * MantellaShout.METER_UNITS())
    string text = ""
    int i = 0
    while found && i < found.Length
        text += found[i].GetDisplayName() + ", "
        i += 1
    endWhile
    return text
EndFunction

string Function PlaceName(Actor person) global
    Location place = person.GetCurrentLocation()
    if place
        return place.GetName()
    endIf
    return "no place"
EndFunction

; The player on the open floor of the inn, Mikael next to them, and Hulda in the kitchen
Function GoToInn(Actor player, Actor hulda, Actor mikael, ObjectReference nearSpot, ObjectReference farSpot, bool movePlayer = true) global
    hulda.MoveTo(farSpot)
    mikael.MoveTo(nearSpot, 60.0, 60.0, 0.0)
    if movePlayer
        player.MoveTo(nearSpot)
    endIf
EndFunction

Function GoTo(Actor player, ObjectReference place) global
    if place
        player.MoveTo(place, 100.0, 0.0, 0.0)
        Utility.Wait(1.0)
    endIf
EndFunction

; Until this many people want to talk to the player. False if that doesn't happen in time
bool Function WaitForWanting(MantellaListenerScript listener, int count) global
    float waited = 0.0
    while listener.HowManyWantToCome() != count && waited < TIMEOUT()
        Utility.Wait(0.5)
        waited += 0.5
    endWhile
    return listener.HowManyWantToCome() == count
EndFunction

; Until this person has come and the conversation with them runs. The game has them talk to others in the inn now and then, and nobody comes
; in the middle of that, so it is ended for the test
bool Function WaitForVisit(MantellaConversation conversation, MantellaListenerScript listener, Actor person) global
    float waited = 0.0
    while !conversation.IsRunning() && waited < 30.0
        EndScene(person)
        Utility.Wait(0.5)
        waited += 0.5
    endWhile
    return conversation.IsRunning() && listener.LastStoryVisit() == person.GetDisplayName()
EndFunction

Function EndScene(Actor person) global
    Scene current = person.GetCurrentScene()
    if current
        current.Stop()
    endIf
EndFunction

bool Function WalksUp(Actor npc, Actor player) global
    float waited = 0.0
    while npc.GetDistance(player) > MantellaAdvancedAction_MoveTo.WALK_OVER_DISTANCE() && waited < 40.0
        Utility.Wait(0.5)
        waited += 0.5
    endWhile
    return npc.GetDistance(player) <= MantellaAdvancedAction_MoveTo.WALK_OVER_DISTANCE()
EndFunction

; Long enough to be remembered
Function TalkForLong(MantellaConversation conversation) global
    int i = 0
    while i < 3
        MantellaTalkTest.WaitForTurn(conversation)
        MantellaTalkTest.Say(conversation, "Tell me more about it.")
        i += 1
    endWhile
    MantellaTalkTest.WaitForTurn(conversation)
    MantellaEventTest.EndConversation(conversation)
EndFunction

; Where nobody from the story lives, so nobody comes at once when the player stands up
Function StandUpInRiverwood(Actor player, Actor orgnar) global
    GoTo(player, orgnar)
    SetSneaking(player, false)
    Utility.Wait(NOBODY())
EndFunction

; A script can't make the player sneak, so it presses their key for it. False if that didn't work
bool Function SetSneaking(Actor player, bool isSneaking) global
    int tries = 0
    while player.IsSneaking() != isSneaking && tries < 3
        Input.TapKey(Input.GetMappedKey("Sneak"))
        Utility.Wait(1.5)
        tries += 1
    endWhile
    return player.IsSneaking() == isSneaking
EndFunction

; The time jumps to 2 PM of the next day in a few seconds, the way the game's own clock runs, so the game sends its daily message by itself.
; Always 2 PM, as is the start of the test: it is half an hour until midnight then, and no day begins by itself in between
Function PassADay() global
    GlobalVariable timeScale = Game.GetFormFromFile(0x0000003A, "Skyrim.esm") as GlobalVariable ; TimeScale: game seconds per real second
    float normal = timeScale.GetValue()
    float nextDay = Math.Floor(Utility.GetCurrentGameTime()) + 1.0 + 14.0 / 24.0
    timeScale.SetValue(14400.0)
    float waited = 0.0
    while Utility.GetCurrentGameTime() < nextDay && waited < 60.0
        Utility.Wait(0.1)
        waited += 0.1
    endWhile
    timeScale.SetValue(normal)
    Utility.Wait(2.0)
EndFunction

Actor Function GetPerson(int formId) global
    return Game.GetFormFromFile(formId, "Skyrim.esm") as Actor
EndFunction

bool Function IsThere(Actor person) global
    return person && !person.IsDead() && !person.IsDisabled()
EndFunction

string Function Meters(float units) global
    return ((units / MantellaShout.METER_UNITS()) as int) + " m"
EndFunction

Function Check(MantellaConversation conversation, MantellaRepository repository, bool isRight, string id, string text) global
    if isRight
        Note(conversation, repository, "PASS " + id + " " + text)
    else
        Note(conversation, repository, "FAIL " + id + " " + text)
    endIf
EndFunction

; A last note that stays on screen until closed
Function Stop(MantellaConversation conversation, MantellaRepository repository, string text) global
    Note(conversation, repository, text)
    Debug.MessageBox("Story test: " + text)
EndFunction

; On the screen, in the Papyrus log, and to story_player_ingame.py, which listens on the test's port. It keeps the notes in the order of "at",
; as each request goes out on its own thread
Function Note(MantellaConversation conversation, MantellaRepository repository, string text) global
    Debug.Notification("Story test: " + text)
    Debug.Trace("Story test: " + text)
    int handle = SKSE_HTTP.createDictionary()
    SKSE_HTTP.setString(handle, conversation.mConsts.KEY_REQUESTTYPE, "mantella_story_test_note")
    SKSE_HTTP.setFloat(handle, "at", Utility.GetCurrentRealTime())
    SKSE_HTTP.setString(handle, "note", text)
    SKSE_HTTP.sendLocalhostHttpRequest(handle, TEST_PORT(), conversation.mConsts.HTTP_ROUTE_MAIN)
EndFunction

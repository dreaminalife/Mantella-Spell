Scriptname MantellaStoryWaitTest Hidden
{In-game test of stories that wait for the player, with MantellaSoftware running. Started from the console by the batch file that
tests/ingame/story_player/story_player_ingame.py in the Mantella repository writes for its command "waiting" (bat mpw). That script answers as
a stand-in AI service. This script plays the player, and checks what happens. It takes about 4 minutes.
The story is the one of MantellaStoryTest. Mantella asks before its second step who waits for the player, and the stand-in answers:
the first time Farengar and Mikael at the Bannered Mare, the second time only Farengar, and the third time both again.
The first time, the player comes and talks to Farengar. The second time, he agrees on another meeting with them, and they meet there. The
third time, Farengar travels with the player, who doesn't come, until the story goes on without them.
The test doesn't put anything back: loading the save you began with does.
tests/test_story_player_ingame_driver.py in the Mantella repository plays this test without the game first}

string Function JORRVASKR() global
    return "Skyrim.esm:0165B5"
EndFunction
string Function BOTH_WAIT() global
    return "Farengar Secret-Fire and Mikael are waiting for you at The Bannered Mare."
EndFunction

Function Run(MantellaRepository repository, MantellaConversation conversation, MantellaListenerScript listener) global
    MantellaMeetings meetings = MantellaMeetings.Get()
    Actor farengar = MantellaStoryTest.GetPerson(MantellaStoryTest.FARENGAR())
    Actor mikael = MantellaStoryTest.GetPerson(MantellaStoryTest.MIKAEL())
    if conversation.IsRunning()
        MantellaStoryTest.Stop(conversation, repository, "end the conversation first")
        return
    elseIf !MantellaMeetings.CanMeet() || !repository.CanStoryPeopleCome()
        MantellaStoryTest.Stop(conversation, repository, "MantellaQuestChecks.dll is missing or older than 1.3.0")
        return
    elseIf !MantellaStoryTest.IsThere(farengar) || !MantellaStoryTest.IsThere(mikael) || MantellaActorChecks.IsActiveFollower(farengar, repository) || MantellaActorChecks.IsActiveFollower(mikael, repository)
        MantellaStoryTest.Stop(conversation, repository, "Farengar and Mikael have to be alive in this save, and must not follow you")
        return
    endIf
    ; Nothing of this reaches the player's own stories and memories, and nothing else sends requests or starts conversations
    repository.HttpPort = MantellaStoryTest.TEST_PORT()
    repository.worldID = MantellaStoryTest.TEST_WORLD()
    repository.radiantEnabled = false
    repository.npcInitiativeEnabled = false
    repository.npcEventEnabled = false
    repository.microphoneEnabled = false
    meetings.CloseAll()
    MantellaStoryTest.Note(conversation, repository, "starting")
    Utility.Wait(3.0) ; The place has just loaded
    ; Where the player goes to
    ObjectReference marker = Game.GetPlayer().PlaceAtMe(Game.GetFormFromFile(0x00000034, "Skyrim.esm"), 1, true) ; XMarkerHeading
    MantellaMeetTest.GoTo(marker, MantellaMeetTest.ORGNARS_INN())

    ; Day 1: nobody waits for the player
    listener.ForgetStoryNews()
    listener.SendWorldStoriesDay(true)
    Utility.Wait(8.0)
    MantellaStoryTest.Check(conversation, repository, listener.AllStoryMessages() == "" && MantellaMeetTest.LinesShown(meetings) == 0, "nobody-yet", "nobody waits for you: " + WhatIsShown(listener, meetings))

    PlayerComes(repository, conversation, listener, meetings, farengar, mikael, marker)
    AnotherMeeting(repository, conversation, listener, meetings, farengar, marker)
    PlayerDoesNotCome(repository, conversation, listener, meetings, farengar)
    MantellaStoryTest.Stop(conversation, repository, "done. Press Enter in the window of story_player_ingame.py. Then load the save you began with")
EndFunction

; Day 2: two people wait at the inn, and the player comes and talks to one of them
Function PlayerComes(MantellaRepository repository, MantellaConversation conversation, MantellaListenerScript listener, MantellaMeetings meetings, Actor farengar, Actor mikael, ObjectReference marker) global
    MantellaStoryTest.PassADay()
    bool isShown = WaitUntilShown(listener, meetings, BOTH_WAIT(), 2)
    MantellaStoryTest.Check(conversation, repository, isShown, "both-wait", "a message, and a line in the journal for each of them: " + WhatIsShown(listener, meetings))
    MantellaMeetTest.GoTo(marker, MantellaMeetTest.INN())
    Cell bannered = Game.GetPlayer().GetParentCell()
    bool areStanding = MantellaMeetTest.WaitForStanding(meetings, farengar) && MantellaMeetTest.WaitForStanding(meetings, mikael)
    MantellaStoryTest.Check(conversation, repository, areStanding, "both-stand", "they stand there: " + MantellaMeetTest.Describe(meetings, farengar) + ". " + MantellaMeetTest.Describe(meetings, mikael))
    bool hasTalked = Talk(conversation, farengar)
    isShown = WaitUntilShown(listener, meetings, "", 0)
    MantellaStoryTest.Check(conversation, repository, hasTalked && isShown, "talked", "after the talk, the message and the lines are gone: " + WhatIsShown(listener, meetings))
    areStanding = MantellaMeetTest.WaitForStanding(meetings, farengar) && MantellaMeetTest.WaitForStanding(meetings, mikael)
    MantellaStoryTest.Check(conversation, repository, areStanding, "both-stay", "they stay until you leave: " + MantellaMeetTest.Describe(meetings, farengar) + ". " + MantellaMeetTest.Describe(meetings, mikael))
    MantellaMeetTest.GoTo(marker, MantellaMeetTest.ORGNARS_INN())
    MantellaStoryTest.Check(conversation, repository, !meetings.SpotOf(farengar) && !meetings.SpotOf(mikael) && farengar.GetParentCell() != bannered, "put-back", "once you have left, Farengar is back where he was: " + MantellaMeetTest.Describe(meetings, farengar))
EndFunction

; Day 3: he waits again, but then agrees on another place and time, as with the action MeetAt
Function AnotherMeeting(MantellaRepository repository, MantellaConversation conversation, MantellaListenerScript listener, MantellaMeetings meetings, Actor farengar, ObjectReference marker) global
    MantellaStoryTest.PassADay()
    bool isShown = WaitUntilShown(listener, meetings, "Farengar Secret-Fire is waiting for you at The Bannered Mare.", 1)
    MantellaStoryTest.Check(conversation, repository, isShown, "waits-again", "after a talk, Mantella asks again who waits: " + WhatIsShown(listener, meetings))
    float begins = Utility.GetCurrentGameTime() + 1.0 / 24.0
    meetings.Open(farengar, JORRVASKR(), "Jorrvaskr", begins, begins + MantellaMeetings.HOURS_THEY_WAIT() / 24.0, "He wants to show you a barrel.")
    meetings.TellAboutChange()
    isShown = WaitUntilShown(listener, meetings, "", 1)
    MantellaStoryTest.Check(conversation, repository, isShown, "other-meeting", "only the line of the new meeting is left: " + WhatIsShown(listener, meetings))
    MantellaMeetTest.GoTo(marker, MantellaMeetTest.INN())
    MantellaStoryTest.Check(conversation, repository, !meetings.SpotOf(farengar) && !MantellaMeetTest.IsWithPlayer(farengar), "not-there", "he no longer waits at the inn: " + MantellaMeetTest.Describe(meetings, farengar))
    MantellaMeetTest.PassHours(1.2)
    MantellaMeetTest.GoTo(marker, JORRVASKR())
    bool isStanding = MantellaMeetTest.WaitForStanding(meetings, farengar)
    MantellaStoryTest.Check(conversation, repository, isStanding, "at-jorrvaskr", "he stands in Jorrvaskr: " + MantellaMeetTest.Describe(meetings, farengar))
    bool hasTalked = Talk(conversation, farengar)
    isShown = WaitUntilShown(listener, meetings, "", 0)
    MantellaStoryTest.Check(conversation, repository, hasTalked && isShown, "met", "after the meeting, its line is gone: " + WhatIsShown(listener, meetings))
    MantellaMeetTest.GoTo(marker, MantellaMeetTest.ORGNARS_INN())
EndFunction

; Day 4 to 6: both wait again. One of them travels with the player, who doesn't go to the inn
Function PlayerDoesNotCome(MantellaRepository repository, MantellaConversation conversation, MantellaListenerScript listener, MantellaMeetings meetings, Actor farengar) global
    MantellaStoryTest.PassADay()
    bool isShown = WaitUntilShown(listener, meetings, BOTH_WAIT(), 2)
    MantellaStoryTest.Check(conversation, repository, isShown, "both-again", "after a meeting, Mantella asks again who waits: " + WhatIsShown(listener, meetings))
    farengar.SetPlayerTeammate(true, false)
    MantellaStoryTest.PassADay() ; Mantella hears once a day who travels with the player
    isShown = WaitUntilShown(listener, meetings, "Farengar Secret-Fire wants to talk to you. Mikael is waiting for you at The Bannered Mare.", 1)
    MantellaStoryTest.Check(conversation, repository, isShown && listener.HowManyWantToCome() == 0, "follower", "Farengar travels with you, so only Mikael waits at the inn: " + WhatIsShown(listener, meetings))
    MantellaStoryTest.PassADay()
    isShown = WaitUntilShown(listener, meetings, "", 0)
    MantellaStoryTest.Check(conversation, repository, isShown, "days-over", "after two days, the story goes on without you: " + WhatIsShown(listener, meetings))
    farengar.SetPlayerTeammate(false, false)
    Utility.Wait(10.0) ; The step is written now. story_player_ingame.py checks what Mantella asks for
EndFunction

; Long enough to be remembered
bool Function Talk(MantellaConversation conversation, Actor person) global
    Actor[] actors = new Actor[2]
    actors[0] = Game.GetPlayer()
    actors[1] = person
    if !MantellaEventTest.StartConversation(conversation, actors, false)
        return false
    endIf
    MantellaStoryTest.TalkForLong(conversation)
    return true
EndFunction

; Until exactly these messages are shown, and so many lines in the journal. False if that doesn't happen in time
bool Function WaitUntilShown(MantellaListenerScript listener, MantellaMeetings meetings, string messages, int lines) global
    float waited = 0.0
    while (listener.AllStoryMessages() != messages || MantellaMeetTest.LinesShown(meetings) != lines) && waited < 60.0
        Utility.Wait(0.5)
        waited += 0.5
    endWhile
    return listener.AllStoryMessages() == messages && MantellaMeetTest.LinesShown(meetings) == lines
EndFunction

string Function WhatIsShown(MantellaListenerScript listener, MantellaMeetings meetings) global
    string messages = listener.AllStoryMessages()
    if messages == ""
        messages = "no message"
    endIf
    return messages + " Lines in the journal: " + MantellaMeetTest.LinesShown(meetings)
EndFunction

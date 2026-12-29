Scriptname MantellaMeetTest Hidden
{In-game test of meetings (MantellaMeetings), started from the console with: setpqv MantellaQuest storyTestRun 3
It takes about 4 minutes and needs neither MantellaSoftware nor any help. It agrees on meetings with Orgnar, who works in the inn of
Riverwood, and with Hulda, moves the player around, lets hours pass, and checks where people are. In the middle it makes the save mpm_middle
and loads it. The results are in SKSE\Plugins\StorageUtilData\MantellaMeetTest_results.txt. The test doesn't put anything back: loading the
save you began with does.
tests/world_stories/test_story_meetings.py in the Mantella repository plays this test in a made-up game}

string Function INN() global
    return "Skyrim.esm:01605E" ; The Bannered Mare
EndFunction
string Function ORGNARS_INN() global
    return "Skyrim.esm:0133C6" ; The Sleeping Giant Inn
EndFunction
string Function MIDDLE_SAVE() global
    return "mpm_middle"
EndFunction
string Function FAILURES() global
    return "MantellaMeetTestFailures"
EndFunction

; testRun: 3 from the console, and 4 after the test has loaded its save
Function Run(int testRun, MantellaRepository repository, MantellaConversation conversation) global
    MantellaMeetings meetings = MantellaMeetings.Get()
    if !MantellaMeetings.CanMeet() || conversation.IsRunning() || !MantellaQuestChecks.FindPlaceDoor(INN()) || !MantellaQuestChecks.FindPlaceDoor(ORGNARS_INN())
        Debug.MessageBox("The test of meetings can't run. It needs MantellaQuestChecks 1.3.0 or newer, and no running conversation.")
        return
    endIf
    ; Where the player goes to. Not a thing that is in the place anyway: the game doesn't know most of them while they are far away
    ObjectReference marker = Game.GetPlayer().PlaceAtMe(Game.GetFormFromFile(0x00000034, "Skyrim.esm"), 1, true) ; XMarkerHeading
    if testRun == 3
        repository.radiantEnabled = false
        repository.npcInitiativeEnabled = false
        repository.npcEventEnabled = false
        StorageUtil.SetIntValue(None, FAILURES(), 0)
        WriteLine("=== The test begins")
        meetings.CloseAll()
        (Game.GetFormFromFile(0x00000038, "Skyrim.esm") as GlobalVariable).SetValue(12.0) ; GameHour
        Utility.Wait(1.0)
        GoTo(marker, ORGNARS_INN()) ; Before he is looked for, as the game may only know him while the player is near
    else
        WriteLine("--- Loaded")
        Utility.Wait(8.0)
    endIf
    Actor orgnar = MantellaStoryTest.GetPerson(MantellaStoryTest.ORGNAR())
    Actor hulda = MantellaStoryTest.GetPerson(MantellaStoryTest.HULDA())
    if !MantellaStoryTest.IsThere(orgnar) || !MantellaStoryTest.IsThere(hulda)
        WriteLine("STOP Orgnar and Hulda have to be alive in this save")
        Debug.MessageBox("The test of meetings can't run. Orgnar and Hulda have to be alive in this save.\n\nNow load the save you began with.")
        return
    endIf
    if testRun == 3
        RunMeeting(repository, meetings, orgnar, hulda, marker)
    else
        RunAfterLoad(meetings, orgnar, hulda, marker)
    endIf
EndFunction

; The player is in Orgnar's inn
Function RunMeeting(MantellaRepository repository, MantellaMeetings meetings, Actor orgnar, Actor hulda, ObjectReference marker) global
    ; Agreed on for an hour from now. The player is there too early
    Agree(meetings, orgnar, 1.0)
    Check(meetings.AgreementWith(orgnar) == MantellaMeetings.AGREED() && LinesShown(meetings) == 1, "agreed", "a line in the journal shows the meeting")
    GoTo(marker, INN())
    Check(!meetings.SpotOf(orgnar) && !IsWithPlayer(orgnar), "too-early", "nobody waits before the time: " + Describe(meetings, orgnar))

    ; The time begins while the player is there, so he comes in
    PassHours(1.2)
    Check(WaitForStanding(meetings, orgnar), "comes-in", "he comes in and stands: " + Describe(meetings, orgnar))

    ; Hulda lives here and walks to her spot, or is put there if she doesn't get there by herself
    Agree(meetings, hulda, 0.0)
    meetings.Look()
    Utility.Wait(8.0)
    WriteLine("NOTE after 8 seconds: " + Describe(meetings, hulda))
    Check(WaitForStanding(meetings, hulda), "lives-there", "somebody who lives there waits too: " + Describe(meetings, hulda))
    ObjectReference hisSpot = meetings.SpotOf(orgnar)
    ObjectReference herSpot = meetings.SpotOf(hulda)
    Check(hisSpot && herSpot && hisSpot.GetDistance(herSpot) >= 60.0, "next-to-each-other", "they don't stand in the same spot")

    ; The player leaves and comes back in time
    GoTo(marker, ORGNARS_INN())
    Location riverwood = Game.GetFormFromFile(0x00013163, "Skyrim.esm") as Location
    Check(!meetings.SpotOf(orgnar) && orgnar.IsInLocation(riverwood), "put-back", "once the player has left, he is back in Riverwood: " + Describe(meetings, orgnar))
    Check(meetings.AgreementWith(orgnar) == MantellaMeetings.AGREED() && LinesShown(meetings) == 2, "still-agreed", "the meeting goes on")
    GoTo(marker, INN())
    Check(WaitForStanding(meetings, orgnar), "again", "he stands there again when the player comes back: " + Describe(meetings, orgnar))
    Check(WaitForStanding(meetings, hulda), "lives-there-again", "and so does she: " + Describe(meetings, hulda))

    ; A save in the middle of it
    WriteLine("--- Saved")
    repository.storyTestOnLoad = 4
    Utility.Wait(1.0)
    Game.SaveGame(MIDDLE_SAVE())
    Utility.Wait(12.0) ; In the loaded game this goes on too, and OnPlayerLoadGame has to come first
    if repository.storyTestOnLoad != 0
        repository.storyTestOnLoad = 0
        Game.LoadGame(MIDDLE_SAVE())
    endIf
EndFunction

; The player is in the Bannered Mare, with both of them
Function RunAfterLoad(MantellaMeetings meetings, Actor orgnar, Actor hulda, ObjectReference marker) global
    Check(WaitForStanding(meetings, orgnar) && LinesShown(meetings) == 2, "after-load", "he still stands there after loading: " + Describe(meetings, orgnar))

    ; The player leaves without a word, and the time runs out
    GoTo(marker, ORGNARS_INN())
    PassHours(3.5)
    Check(meetings.AgreementWith(orgnar) == MantellaMeetings.MISSED() && LinesShown(meetings) == 0, "missed", "the meetings were missed, and their lines are gone from the journal")
    GoTo(marker, INN())
    Check(!meetings.SpotOf(orgnar) && !IsWithPlayer(orgnar), "over", "nobody waits after the time: " + Describe(meetings, orgnar))

    ; Called off by the one who uses the action, and only theirs
    Agree(meetings, orgnar, 5.0)
    Agree(meetings, hulda, 5.0)
    int cancel = ModEvent.Create(meetings.EventInterface.EVENT_ACTIONS_PREFIX + meetings.mConsts.ACTION_NPC_CANCELTRAVEL)
    ModEvent.PushForm(cancel, orgnar)
    ModEvent.Send(cancel)
    Utility.Wait(3.0)
    Check(meetings.AgreementWith(orgnar) == MantellaMeetings.NOTHING() && meetings.AgreementWith(hulda) == MantellaMeetings.AGREED() && LinesShown(meetings) == 1, "called-off", "only his meeting is called off")
    meetings.CloseAll()
    Check(meetings.AgreementWith(hulda) == MantellaMeetings.NOTHING() && LinesShown(meetings) == 0, "all-closed", "nothing is left")

    string[] places = MantellaQuestChecks.ListPlaces()
    Check(places.Length > 100, "places", places.Length + " places are known")

    int failures = StorageUtil.GetIntValue(None, FAILURES())
    WriteLine("=== The test is done. Failures: " + failures)
    if failures == 0
        Debug.MessageBox("The test of meetings is done, and everything passed.\n\nNow load the save you began with.")
    else
        Debug.MessageBox("The test of meetings is done. " + failures + " checks failed. They are in MantellaMeetTest_results.txt in SKSE\\Plugins\\StorageUtilData.\n\nNow load the save you began with.")
    endIf
EndFunction

Function Agree(MantellaMeetings meetings, Actor person, float hoursFromNow) global
    float begins = Utility.GetCurrentGameTime() + hoursFromNow / 24.0
    meetings.Open(person, INN(), "The Bannered Mare", begins, begins + MantellaMeetings.HOURS_THEY_WAIT() / 24.0, "This is a test.")
EndFunction

; The marker is moved twice, because it may stay at the door itself while the place isn't loaded yet
Function GoTo(ObjectReference marker, string place) global
    ObjectReference innerDoor = MantellaQuestChecks.FindPlaceDoor(place)
    float[] spot = MantellaQuestChecks.FindArrivalSpot(place)
    MantellaMeetings.MoveMarker(marker, innerDoor, spot, 0)
    Game.GetPlayer().MoveTo(marker)
    Utility.Wait(6.0)
    if place == INN() ; On to the open floor. Whoever comes in through the door would run into the player there
        spot = new float[4]
        spot[0] = -55.0
        spot[1] = 115.0
        spot[2] = 68.0
        spot[3] = 180.0
    endIf
    MantellaMeetings.MoveMarker(marker, innerDoor, spot, 0)
    Game.GetPlayer().MoveTo(marker)
    Utility.Wait(1.0)
EndFunction

; Somebody who has to walk past the tables, or was in a scene and is tried again after 10 seconds, needs a while
bool Function WaitForStanding(MantellaMeetings meetings, Actor person) global
    float waited = 0.0
    while !IsStanding(meetings, person) && waited < 40.0
        MantellaStoryTest.EndScene(person) ; Nobody is brought in the middle of one
        Utility.Wait(0.5)
        waited += 0.5
    endWhile
    return IsStanding(meetings, person)
EndFunction

; They can be pushed aside a little by others: 86 units is the most that was measured
bool Function IsStanding(MantellaMeetings meetings, Actor person) global
    ObjectReference spot = meetings.SpotOf(person)
    return spot && person.Is3DLoaded() && person.GetDistance(spot) < 150.0
EndFunction

bool Function IsWithPlayer(Actor person) global
    return person.GetParentCell() == Game.GetPlayer().GetParentCell()
EndFunction

; How many lines of meetings are in the journal
int Function LinesShown(MantellaMeetings meetings) global
    int count = 0
    int i = 0
    while i < MantellaMeetings.MOST_PEOPLE()
        if meetings.IsObjectiveDisplayed(MantellaMeetings.FIRST_LINE() + i)
            count += 1
        endIf
        i += 1
    endWhile
    return count
EndFunction

string Function Describe(MantellaMeetings meetings, Actor person) global
    string text = person.GetDisplayName() + " has no spot"
    ObjectReference spot = meetings.SpotOf(person)
    if spot
        text = person.GetDisplayName() + " is " + person.GetDistance(spot) + " from their spot"
    endIf
    return text + ", in " + person.GetParentCell()
EndFunction

; Lets hours go by within seconds, the way the game's own clock runs, so the game notices each beginning and end by itself
Function PassHours(float hours) global
    GlobalVariable timeScale = Game.GetFormFromFile(0x0000003A, "Skyrim.esm") as GlobalVariable
    float normal = timeScale.GetValue()
    float until = Utility.GetCurrentGameTime() + hours / 24.0
    timeScale.SetValue(1200.0)
    float waited = 0.0
    while Utility.GetCurrentGameTime() < until && waited < 60.0
        Utility.Wait(0.2)
        waited += 0.2
    endWhile
    timeScale.SetValue(normal)
    Utility.Wait(3.0)
EndFunction

Function Check(bool isRight, string id, string text) global
    if isRight
        WriteLine("PASS " + id + " " + text)
    else
        WriteLine("FAIL " + id + " " + text)
        StorageUtil.AdjustIntValue(None, FAILURES(), 1)
    endIf
EndFunction

Function WriteLine(string text) global
    Debug.Notification("Test of meetings: " + text)
    MiscUtil.WriteToFile("Data/SKSE/Plugins/StorageUtilData/MantellaMeetTest_results.txt", text + "\n", true, false)
EndFunction

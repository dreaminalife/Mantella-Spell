Scriptname MantellaMeetingTest extends Quest
{In-game test for meeting people at a place, started from the console with: startquest MantellaMeetingTest
It answers the questions under "What the test add-on has to answer" in world-stories-player-doc.md. It moves the player from place to place,
brings people there, and measures what happens. What only the player can see, it asks in a message box. Everything is written to
SKSE\Plugins\StorageUtilData\MantellaMeetingTest_results.txt.
Part 1 runs from the start to the save mmt_middle, which it loads itself. Part 2 goes on from there. The test puts nothing back}

string Function PLUGIN() global
    return "MantellaMeetingTest.esp"
EndFunction
string Function RESULTS() global
    return "Data/SKSE/Plugins/StorageUtilData/MantellaMeetingTest_results.txt"
EndFunction
string Function MIDDLE_SAVE() global
    return "mmt_middle"
EndFunction

; The aliases of the quest, as in build_meeting_test.py
int Function FIRST_PERSON() global
    return 1
EndFunction
int Function FIRST_MARKER() global
    return 4
EndFunction
int Function DOOR_ALIAS() global
    return 7
EndFunction
int Function PLACE_ALIAS() global
    return 8
EndFunction
int Function PEOPLE() global ; How many are brought to a place
    return 3
EndFunction

string Function INN() global
    return "Skyrim.esm:01605E" ; The Bannered Mare
EndFunction
string Function RIVERWOOD_INN() global
    return "Skyrim.esm:0133C6" ; The Sleeping Giant Inn
EndFunction

int _part = 0
bool _isLoaded = false ; A save has been loaded since the last one was made
Actor[] _people
ObjectReference[] _markers
ObjectReference _arrival ; Where somebody stands who has just come into the place
string _place = "" ; The place the people are at

; Also runs once when the game first sees this add-on, without the quest being started. OnUpdate tells the two apart, as the quest may not
; be running yet here
Event OnInit()
    _part = 0
    RegisterForSingleUpdate(0.5)
EndEvent

; Called by the player's alias
Function OnLoaded()
    _isLoaded = true
    if _part > 1
        Debug.Notification("Mantella meeting test: goes on in a moment")
        RegisterForSingleUpdate(6.0)
    endIf
EndFunction

Event OnUpdate()
    if IsStarting()
        RegisterForSingleUpdate(0.5)
    elseIf !IsRunning()
        return
    elseIf _part == 0
        _part = 1
        RunPart1()
    elseIf _part == 2
        RunPart2()
    endIf
EndEvent


; ----------------------------------------------------------------- the two parts

Function RunPart1()
    if !CanRun()
        Ask(7)
        Stop()
        return
    endIf
    int choice = Ask(0) ; Everything, only from the journal on, or nothing
    if choice > 1
        Stop()
        return
    endIf
    WriteLine("")
    WriteLine("=== The test begins. MantellaQuestChecks " + SKSE.GetPluginVersion("MantellaQuestChecks"))
    if !FindTestPeople()
        WriteLine("STOP fewer than three of the people the test needs are alive and in memory")
        Ask(6)
        Stop()
        return
    endIf
    MakeMarkers()
    ; Noon: the shops are open, and nobody minds that the player is in there
    (Game.GetFormFromFile(0x00000038, "Skyrim.esm") as GlobalVariable).SetValue(12.0) ; GameHour
    if choice == 0
        RunPlacesAndWalking()
    endIf

    ; The journal, away from the place it is about
    Meet(INN(), "standing-inn")
    PrepareJournal()
    GoToRiverwood()
    AskJournal("journal")

    ; Saving while people stand there, after the player has been away
    Enter(INN())
    Utility.Wait(5.0)
    CheckStanding("standing-after-coming-back", false)
    if Save(MIDDLE_SAVE())
        Game.LoadGame(MIDDLE_SAVE())
    endIf
EndFunction

Function RunPlacesAndWalking()
    CountPeople("at-the-start")
    WritePlaces()

    ; Standing in different places
    Meet("Skyrim.esm:0165B3", "standing-shop") ; Belethor's General Goods
    string fromMod = ChooseModPlace()
    if fromMod != ""
        Meet(fromMod, "standing-mod")
    else
        WriteLine("NOTE no mod has a place in a town")
    endIf

    ; Walking up to the player, inside and outside
    Enter(RIVERWOOD_INN())
    LetGo()
    GoFurtherIn(RIVERWOOD_INN()) ; The door is where somebody can appear, so the player can't stand in it
    WalkUp(_people[1], "walks-up-inside")
    GoOutside()
    WalkUp(_people[2], "walks-up-outside")
EndFunction

Function RunPart2()
    WriteLine("--- The save " + MIDDLE_SAVE() + " has been loaded")
    CheckStanding("standing-after-load", false)
    CountPeople("after-loading")

    ; The player travels far away while people stand there. Do they go back to their normal day?
    Enter("Skyrim.esm:016789") ; Candlehearth Hall in Windhelm
    LetGo()
    WriteWhere("let-go") ; Only written down: what far-away people do changes with the hours, not at once
    PassHours(3.0)
    CheckGone("3-hours-later")
    WriteWhere("3-hours-later")
    CountPeople("after-traveling")
    SetObjectiveDisplayed(10, false)
    SetObjectiveDisplayed(20, false)
    WriteLine("=== The test is done")
    Ask(6)
    Stop()
EndFunction

; Saves the game. True in the game that goes on, false in the one that has been loaded from this save: part 2 begins in OnLoaded
bool Function Save(string name)
    _part = 2
    _isLoaded = false
    WriteLine("--- Saved as " + name)
    Game.SaveGame(name)
    Utility.Wait(12.0) ; In the loaded game this goes on too, and OnLoaded has to come first
    return !_isLoaded
EndFunction

; Away from the Bannered Mare and out in the open, where the arrow and the map have to show the way
Function GoToRiverwood()
    Enter(RIVERWOOD_INN())
    GoOutside()
EndFunction


; ----------------------------------------------------------------- people

; Three of these, who are from different towns and stay in one place all day in the original game
bool Function FindTestPeople()
    int[] ids = new int[7]
    ids[0] = 0x00013486 ; Orgnar, Riverwood
    ids[1] = 0x00019DF7 ; Mjoll the Lioness, Riften
    ids[2] = 0x0001A67E ; Farengar Secret-Fire, Dragonsreach in Whiterun
    ids[3] = 0x0001B116 ; Quintus Navale, Windhelm
    ids[4] = 0x000198F1 ; Endon, Markarth
    ids[5] = 0x000198A0 ; Corpulus Vinius, Solitude
    ids[6] = 0x00019DC8 ; Keerava, Riften
    _people = new Actor[3]
    int found = 0
    int i = 0
    while i < ids.Length && found < PEOPLE()
        Actor person = Game.GetFormFromFile(ids[i], "Skyrim.esm") as Actor
        if person && !person.IsDead() && !person.IsDisabled() && !person.IsPlayerTeammate()
            _people[found] = person
            found += 1
            WriteLine("Person " + found + ": " + person.GetDisplayName())
        endIf
        i += 1
    endWhile
    return found == PEOPLE()
EndFunction

; How many of the people Mantella knows can be found, and who can't
Function CountPeople(string label) global
    string file = "MantellaMeetingTest"
    string[] names = JsonUtil.StringListToArray(file, "names")
    string[] baseIds = JsonUtil.StringListToArray(file, "baseids")
    string[] refIds = JsonUtil.StringListToArray(file, "refids")
    if names.Length == 0
        WriteLine("FAIL count " + label + ": the list of people in " + file + ".json is empty or missing")
        return
    endIf
    Actor[] found = MantellaQuestChecks.FindPeople(names, baseIds, refIds)
    if found.Length != names.Length
        WriteLine("FAIL count " + label + ": the plugin answered for " + found.Length + " of " + names.Length + " people")
        return
    endIf
    string[] missing = Utility.CreateStringArray(names.Length)
    int count = 0
    int missed = 0
    int i = 0
    while i < found.Length
        if found[i]
            count += 1
        else
            missing[missed] = names[i]
            missed += 1
        endIf
        i += 1
    endWhile
    WriteLine("COUNT " + label + ": " + count + " of " + names.Length + " people can be brought")
    WriteLine("MISSING " + label + ": " + PapyrusUtil.StringJoin(PapyrusUtil.ClearEmpty(missing), "; "))
EndFunction

Function MakeMarkers()
    Form marker = Game.GetFormFromFile(0x00000034, "Skyrim.esm") ; XMarkerHeading
    Actor player = Game.GetPlayer()
    _arrival = player.PlaceAtMe(marker, 1, true)
    _markers = new ObjectReference[3]
    int i = 0
    while i < PEOPLE()
        _markers[i] = player.PlaceAtMe(marker, 1, true)
        i += 1
    endWhile
EndFunction


; ----------------------------------------------------------------- meeting

; The player goes to the place, and the people are brought there, as for a real meeting
Function Meet(string place, string label)
    if !Enter(place)
        WriteLine("FAIL " + label + " there is no way into " + place)
        return
    endIf
    LetGo() ; From the place before, now that the player has left it
    float[] spots = MantellaQuestChecks.FindStandingSpots(place, PEOPLE())
    int count = spots.Length / 4
    WriteLine("Spots in " + place + " for " + label + ": " + count)
    Actor player = Game.GetPlayer()
    float began = Utility.GetCurrentRealTime()
    int i = 0
    while i < PEOPLE()
        if i < count
            MoveMarker(_markers[i], _arrival, spots, i * 4)
        else
            _markers[i].MoveTo(_arrival) ; No more room: they stand in the door
        endIf
        (GetAlias(FIRST_MARKER() + i) as ReferenceAlias).ForceRefTo(_markers[i])
        (GetAlias(FIRST_PERSON() + i) as ReferenceAlias).ForceRefTo(_people[i])
        _people[i].MoveTo(_markers[i])
        _people[i].EvaluatePackage()
        i += 1
    endWhile
    _place = place
    WriteLine("Bringing them took " + (Utility.GetCurrentRealTime() - began) + " seconds")
    Tell("Three people have just been brought here:\n\n" + _people[0].GetDisplayName() + "\n" + _people[1].GetDisplayName() + "\n" + _people[2].GetDisplayName() + "\n\nClose this and look at them. Do they stand still, and not in a wall, a table or the door? The question comes in about 25 seconds.")
    Utility.Wait(8.0)
    CheckStanding(label, true)
    Utility.Wait(15.0)
    CheckStanding(label + "-later", false)
    WriteLine("PLAYER " + label + ": answer " + AskAfterLooking(1, 5))
EndFunction

; Puts the player where they would stand after coming through the door
bool Function Enter(string place)
    ObjectReference innerDoor = MantellaQuestChecks.FindPlaceDoor(place)
    float[] spot = MantellaQuestChecks.FindArrivalSpot(place)
    if !innerDoor || spot.Length < 4
        return false
    endIf
    MoveMarker(_arrival, innerDoor, spot, 0)
    Actor player = Game.GetPlayer()
    player.MoveTo(_arrival)
    float waited = 0.0
    while (!player.GetParentCell() || !player.GetParentCell().IsAttached() || player.GetDistance(_arrival) > 500.0) && waited < 30.0
        Utility.Wait(0.5)
        waited += 0.5
    endWhile
    Utility.Wait(2.0)
    MoveMarker(_arrival, innerDoor, spot, 0) ; Again, in case it stayed at the door itself while the place wasn't loaded
    if player.GetDistance(_arrival) > 100.0
        player.MoveTo(_arrival)
        Utility.Wait(1.0)
    endIf
    WriteLine("The player is in " + CellName(player) + ", " + player.GetDistance(_arrival) + " from where they should arrive")
    return true
EndFunction

; From the door of the place the player is in to the farthest spot near it, looking away from the door
Function GoFurtherIn(string place)
    float[] spots = MantellaQuestChecks.FindStandingSpots(place, 5)
    Actor player = Game.GetPlayer()
    float farthest = 0.0
    int best = -1
    int i = 0
    while i + 3 < spots.Length
        MoveMarker(_markers[0], _arrival, spots, i)
        float distance = _markers[0].GetDistance(_arrival)
        if distance > farthest
            farthest = distance
            best = i
        endIf
        i += 4
    endWhile
    if best < 0
        WriteLine("NOTE there is no spot further in, so the player stays at the door")
        return
    endIf
    MoveMarker(_markers[0], _arrival, spots, best)
    _markers[0].SetAngle(0.0, 0.0, spots[best + 3] + 180.0)
    player.MoveTo(_markers[0])
    Utility.Wait(2.0)
    WriteLine("The player is " + player.GetDistance(_arrival) + " from the door")
EndFunction

; Through the door of the place the player is in, out into the open
Function GoOutside()
    Actor player = Game.GetPlayer()
    ObjectReference innerDoor = MantellaQuestChecks.FindPlaceDoor(PlaceOf(player))
    if innerDoor
        innerDoor.Activate(player)
    endIf
    float waited = 0.0
    while player.IsInInterior() && waited < 30.0
        Utility.Wait(0.5)
        waited += 0.5
    endWhile
    Utility.Wait(5.0)
    if player.IsInInterior()
        WriteLine("NOTE the test couldn't go outside")
    endIf
EndFunction

; The ID of the place somebody is in. Only for the two inns the test goes outside from
string Function PlaceOf(Actor player)
    if player.GetParentCell() == Game.GetFormFromFile(0x0001605E, "Skyrim.esm")
        return INN()
    endIf
    return RIVERWOOD_INN()
EndFunction

; Moves a marker to the spot that begins at this number of the list. The reference is in the same place already
Function MoveMarker(ObjectReference marker, ObjectReference inPlace, float[] spots, int first)
    marker.MoveTo(inPlace)
    marker.SetPosition(spots[first], spots[first + 1], spots[first + 2])
    marker.SetAngle(0.0, 0.0, spots[first + 3])
EndFunction

; Everybody goes back to what they do at this time of the day
Function LetGo()
    int i = 0
    while i < PEOPLE()
        ReferenceAlias person = GetAlias(FIRST_PERSON() + i) as ReferenceAlias
        if person.GetReference()
            person.Clear()
            _people[i].EvaluatePackage()
        endIf
        (GetAlias(FIRST_MARKER() + i) as ReferenceAlias).Clear()
        i += 1
    endWhile
EndFunction

; Whether everybody is where they should stand, next to each other, not in the door, and in sight of the player
Function CheckStanding(string label, bool checkSight)
    Actor player = Game.GetPlayer()
    int i = 0
    while i < PEOPLE()
        Actor person = _people[i]
        string text = label + " " + person.GetDisplayName() + ": "
        bool isThere = person.Is3DLoaded() && person.GetParentCell() == _markers[i].GetParentCell()
        float away = person.GetDistance(_markers[i])
        float fromDoor = person.GetDistance(_arrival)
        float nearest = 100000.0
        int j = 0
        while j < PEOPLE()
            if j != i && person.GetDistance(_people[j]) < nearest
                nearest = person.GetDistance(_people[j])
            endIf
            j += 1
        endWhile
        bool isKept = person.GetCurrentPackage() == StandingPackage(i)
        text += "there " + isThere + ", from their spot " + away + ", higher " + (person.GetPositionZ() - _markers[i].GetPositionZ()) + ", from the door " + fromDoor
        text += ", from the next person " + nearest + ", our package " + isKept + ", sits " + person.GetSitState()
        text += ", at " + _markers[i].GetPositionX() + " " + _markers[i].GetPositionY() + " " + _markers[i].GetPositionZ()
        bool isGood = isThere && isKept && away <= 90.0 && fromDoor >= 110.0 && nearest >= 50.0
        if checkSight
            bool isSeen = player.HasLOS(person)
            text += ", seen " + isSeen
            isGood = isGood && isSeen
        endIf
        Check(isGood, text)
        i += 1
    endWhile
EndFunction

; Whether nobody is kept by the test any more
Function CheckGone(string label)
    int i = 0
    while i < PEOPLE()
        Check(_people[i].GetCurrentPackage() != StandingPackage(i), label + " " + _people[i].GetDisplayName() + " is no longer kept standing")
        i += 1
    endWhile
EndFunction

Package Function StandingPackage(int i)
    return Game.GetFormFromFile(0x804 + i, PLUGIN()) as Package
EndFunction

Function WriteWhere(string label)
    int i = 0
    while i < PEOPLE()
        Actor person = _people[i]
        Package doing = person.GetCurrentPackage()
        string text = "WHERE " + label + " " + person.GetDisplayName() + ": in " + CellName(person)
        if doing
            text += ", package " + doing.GetFormID()
        endIf
        WriteLine(text + ", from their spot " + person.GetDistance(_markers[i]) + ", time " + Utility.GetCurrentGameTime())
        i += 1
    endWhile
EndFunction

string Function CellName(ObjectReference who)
    Location where = who.GetCurrentLocation()
    string text = "no cell"
    if who.GetParentCell()
        text = who.GetParentCell().GetName()
        if text == ""
            text = "a cell without a name"
        endIf
    endIf
    if where
        text += " (" + where.GetName() + ")"
    endIf
    return text
EndFunction


; ----------------------------------------------------------------- walking up

; Somebody from another building or town is put near the player, and walks up to them the way Mantella lets people walk over to talk
Function WalkUp(Actor person, string label)
    MantellaAdvancedAction_MoveTo walking = Game.GetFormFromFile(0x0022344E, "Mantella.esp") as MantellaAdvancedAction_MoveTo
    Actor player = Game.GetPlayer()
    Tell("When you close this, " + person.GetDisplayName() + " is put near you and walks up to you.\n\nWatch whether you see " + person.GetDisplayName() + " appear out of nowhere.")
    float[] spot = MantellaQuestChecks.FindHiddenSpot()
    WriteLine("The player is in " + CellName(player) + ", and " + person.GetDisplayName() + " in " + CellName(person))
    if spot.Length < 4
        WriteLine("FAIL " + label + " there is no spot where " + person.GetDisplayName() + " could appear")
        return
    endIf
    MoveMarker(_markers[0], player, spot, 0)
    person.MoveTo(_markers[0])
    float loading = 0.0
    while !person.Is3DLoaded() && loading < 5.0
        Utility.Wait(0.1)
        loading += 0.1
    endWhile
    bool isSeen = player.HasLOS(person)
    float distance = person.GetDistance(player)
    bool isNear = distance <= MantellaAdvancedAction_MoveTo.WALK_OVER_DISTANCE()
    bool isSent = walking.WalkOver(person)
    float waited = 0.0
    while person.GetDistance(player) > MantellaAdvancedAction_MoveTo.WALK_OVER_DISTANCE() && waited < 60.0
        Utility.Wait(0.5)
        waited += 0.5
    endWhile
    float left = person.GetDistance(player)
    walking.StopWalkOver(person)
    string text = label + " " + person.GetDisplayName() + " was put " + distance + " away after " + loading + " seconds, seen " + isSeen + ", sent " + isSent
    text += ", and is " + left + " away after " + waited + " seconds"
    if isNear
        WriteLine("NOTE " + text + ": so near that there was no way to walk")
    else
        Check(isSent && left <= MantellaAdvancedAction_MoveTo.WALK_OVER_DISTANCE(), text)
    endIf
    Utility.Wait(2.0)
    WriteLine("PLAYER " + label + ": answer " + AskAfterLooking(2, 4))
EndFunction


; ----------------------------------------------------------------- journal

string Function JournalText()
    return "B: " + _people[0].GetDisplayName() + " is waiting for you at The Bannered Mare"
EndFunction

; Line A gets its names from the aliases, line B from the plugin
Function PrepareJournal()
    ObjectReference innerDoor = MantellaQuestChecks.FindPlaceDoor(INN())
    (GetAlias(DOOR_ALIAS()) as ReferenceAlias).ForceRefTo(innerDoor)
    Location place = innerDoor.GetEditorLocation()
    if place
        (GetAlias(PLACE_ALIAS()) as LocationAlias).ForceLocationTo(place)
    else
        WriteLine("NOTE the door of the Bannered Mare has no location")
    endIf
    WriteLine("Line B is written: " + MantellaQuestChecks.SetObjectiveText(self, 20, JournalText()))
    SetObjectiveDisplayed(10, true)
    SetObjectiveDisplayed(20, true)
    SetActive(true)
EndFunction

; Asks what the journal says, once the player has looked
Function AskJournal(string label)
    string who = _people[0].GetDisplayName()
    Tell("Close this, open your journal, and find the lines under Miscellaneous that begin with A and B.\n\nBoth should say: " + who + " is waiting for you at The Bannered Mare.\n\nThen look at the arrow, on the compass or the map. It should lead to the Bannered Mare in Whiterun.\n\nThe questions come 12 seconds after you close the journal.")
    float waited = 0.0
    while !UI.IsMenuOpen("Journal Menu") && waited < 120.0
        Utility.WaitMenuMode(0.2)
        waited += 0.2
    endWhile
    while UI.IsMenuOpen("Journal Menu") || UI.IsMenuOpen("MapMenu")
        Utility.WaitMenuMode(0.2)
    endWhile
    Debug.Notification("Now look for the arrow on the compass. The questions come soon")
    Utility.Wait(12.0)
    WriteLine("PLAYER " + label + " (" + who + "): line A " + AskAfterLooking(3, 5) + ", line B " + AskAfterLooking(4, 5) + ", arrow " + AskAfterLooking(5, 3))
EndFunction


; ----------------------------------------------------------------- helpers

bool Function CanRun() global
    bool hasMantella = (Game.GetFormFromFile(0x0022344E, "Mantella.esp") as MantellaAdvancedAction_MoveTo) != None
    return hasMantella && PapyrusUtil.GetVersion() > 0 && SKSE.GetPluginVersion("MantellaQuestChecks") >= 16973824 ; 1.3.0
EndFunction

; All places, some at a time: one long text could damage a save that is made while a script still holds it
Function WritePlaces()
    string[] places = MantellaQuestChecks.ListPlaces()
    WriteLine("PLACES " + places.Length)
    string text = ""
    int i = 0
    while i < places.Length
        text += places[i] + "\n"
        i += 1
        if i % 50 == 0
            WriteLine(text)
            text = ""
        endIf
    endWhile
    WriteLine(text + "END OF PLACES")
EndFunction

; A place from a mod that is in a town. Empty if there is none
string Function ChooseModPlace()
    string[] places = MantellaQuestChecks.ListPlaces()
    int i = places.Length - 1
    while i >= 0
        string[] parts = PapyrusUtil.StringSplit(places[i], "|")
        if parts.Length >= 4 && parts[3] != "" && !IsFromGame(parts[0])
            WriteLine("A place from a mod: " + places[i])
            return parts[0]
        endIf
        i -= 1
    endWhile
    return ""
EndFunction

bool Function IsFromGame(string place)
    return IsFrom(place, "Skyrim.esm") || IsFrom(place, "Update.esm") || IsFrom(place, "Dawnguard.esm") || IsFrom(place, "HearthFires.esm") || IsFrom(place, "Dragonborn.esm") || IsFrom(place, "cc")
EndFunction

bool Function IsFrom(string place, string file)
    return StringUtil.Find(place, file) == 0
EndFunction

; Lets hours of game time go by within seconds
Function PassHours(float hours)
    GlobalVariable timeScale = Game.GetFormFromFile(0x0000003A, "Skyrim.esm") as GlobalVariable
    float normal = timeScale.GetValue()
    float until = Utility.GetCurrentGameTime() + hours / 24.0
    timeScale.SetValue(1200.0) ; A day takes 72 seconds: slow enough that the game still moves people who are far away
    float waited = 0.0
    while Utility.GetCurrentGameTime() < until && waited < 90.0
        Utility.Wait(0.2)
        waited += 0.2
    endWhile
    timeScale.SetValue(normal)
    Utility.Wait(5.0)
EndFunction

; Shows one of the questions of build_meeting_test.py. The number of the answer, from 0
int Function Ask(int question) global
    return (Game.GetFormFromFile(0x810 + question, PLUGIN()) as Message).Show()
EndFunction

; Tells the player what to look at, by name, and goes on once they have closed the box: Utility.Wait stands still while it is open
Function Tell(string text)
    Debug.MessageBox(text)
    Utility.Wait(1.0)
EndFunction

; Asks again a little later as long as the player wants to look first, which is the answer with this number. The time spent in the journal
; or on the map doesn't count
int Function AskAfterLooking(int question, int lookFirst)
    int answer = Ask(question)
    while answer == lookFirst
        Debug.Notification("The question comes back in 15 seconds")
        Utility.Wait(15.0)
        answer = Ask(question)
    endWhile
    return answer
EndFunction

Function Check(bool isGood, string text)
    if isGood
        WriteLine("PASS " + text)
    else
        WriteLine("FAIL " + text)
    endIf
EndFunction

Function WriteLine(string text) global
    if !MiscUtil.WriteToFile(RESULTS(), text + "\n", true, false)
        Debug.Notification("Mantella meeting test: couldn't write its results")
    endIf
EndFunction

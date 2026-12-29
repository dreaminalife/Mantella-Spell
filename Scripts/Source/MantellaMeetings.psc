Scriptname MantellaMeetings extends Quest
{People who meet the player in a building at a time they agreed on with the action MeetAt. The only script that knows how a meeting works.
They are only brought when the player comes in during that time. Then they stand near the door until the player leaves, and are put back to
where they were. Nothing is looked at on a timer: only after a loading screen, and when a meeting begins or is over}

MantellaConversation Property conversation Auto
MantellaConstants Property mConsts Auto
MantellaInterface Property EventInterface Auto
Actor Property PlayerRef Auto

; There is room for twelve people. Each has the same number in all lists here, and with it these aliases and this line in the journal.
; The alias of a person has the package that keeps them standing at the marker, and the arrow of the line leads to the door
int Function MOST_PEOPLE() global
    return 12
EndFunction
int Function FIRST_PERSON() global
    return 1
EndFunction
int Function FIRST_MARKER() global
    return 13
EndFunction
int Function FIRST_DOOR() global
    return 25
EndFunction
int Function FIRST_LINE() global
    return 10
EndFunction

float Function HOURS_THEY_WAIT() global
    return 3.0
EndFunction

; What has been agreed on with somebody
int Function NOTHING() global
    return 0
EndFunction
int Function AGREED() global
    return 1
EndFunction
int Function MISSED() global ; Until they next talk to the player
    return 2
EndFunction

Actor[] _people ; None: free
int[] _agreements
string[] _places ; Their IDs, such as "Skyrim.esm:01605E"
string[] _placeNames
string[] _reasons
float[] _begins ; In days, like Utility.GetCurrentGameTime
float[] _ends
bool[] _areHeldUp ; The player was there, but they couldn't come, such as during a fight
bool[] _areStanding ; They wait at the place. Goes on after they have talked, until the player leaves
bool[] _wereBrought ; From somewhere else, so they have to be put back
ObjectReference[] _spots ; Where they stand
ObjectReference[] _waysBack ; Where they were before
float _arrivedAt = 0.0 ; When the last loading screen ended, in real time
float _walkIsOverAt = 0.0 ; Whoever still isn't on their spot by then is put there. In real time too
bool _isLooking = false
bool _looksAgain = false
bool _isAskingForPlace = false ; One question about a place at a time
int _placeNumber = 0 ; Of that question. The answer to another one, such as from before a save was loaded, is ignored
bool _isPlaceAnswered = false
string _answeredPlace = "" ; Its ID, "" if there is no such place
string _answeredPlaceName = ""

; None with an older Mantella.esp
MantellaMeetings Function Get() global
    return Game.GetFormFromFile(0x0034DF93, "Mantella.esp") as MantellaMeetings
EndFunction

; Needs MantellaQuestChecks 1.3.0 or newer. SKSE gives a version as one number, 1.3.0 as 0x01030000
bool Function CanMeet() global
    return SKSE.GetPluginVersion("MantellaQuestChecks") >= 16973824 && Get()
EndFunction

Event OnInit()
    Listen()
EndEvent

; Called by MantellaListenerScript. The texts of the lines in the journal and the menus to listen to aren't kept in saves
Function OnGameLoaded()
    if !IsRunning() ; A save from before Mantella had this quest
        Start()
    endIf
    _isLooking = false ; In case the save was made meanwhile
    _isAskingForPlace = false
    _arrivedAt = Utility.GetCurrentRealTime()
    _walkIsOverAt = 0.0 ; The real time begins anew with the game
    Listen()
    if !IsSomebodyExpected()
        return
    endIf
    int i = 0
    while i < MOST_PEOPLE()
        if _people[i] && _agreements[i] == AGREED()
            WriteLine(i)
        endIf
        i += 1
    endWhile
    Look()
EndFunction

Function Listen()
    RegisterForModEvent(EventInterface.EVENT_ADVANCED_ACTIONS_PREFIX + mConsts.ACTION_NPC_MEETAT, "OnMeetAt")
    RegisterForModEvent(EventInterface.EVENT_ACTIONS_PREFIX + mConsts.ACTION_NPC_CANCELTRAVEL, "OnCancelTravel")
    RegisterForModEvent(EventInterface.EVENT_CONVERSATION_NPC_ADDED, "OnSomebodyJoined")
EndFunction


;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;    Agreeing on a meeting    ;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

Event OnMeetAt(Form speaker, Form conversationQuest, int argumentsHandle)
    MantellaConversation talk = conversationQuest as MantellaConversation
    string[] names = SKSE_HTTP.getStringArray(argumentsHandle, mConsts.ACTION_ARG_SOURCE)
    string placeName = SKSE_HTTP.getString(argumentsHandle, "place", "")
    string place = SKSE_HTTP.getString(argumentsHandle, "place_id", "")
    bool isPlaceKnown = SKSE_HTTP.getBool(argumentsHandle, "place_succeeded", false)
    bool isListMissing = SKSE_HTTP.getBool(argumentsHandle, "places_missing", false)
    int days = SKSE_HTTP.getInt(argumentsHandle, "days_from_now", -1)
    int hour = SKSE_HTTP.getInt(argumentsHandle, "hour", -1)
    string reason = SKSE_HTTP.getString(argumentsHandle, "reason", "")
    Actor[] people = PeopleOf(talk, names, speaker) ; Now, as the conversation may be over before the place is looked up

    if !CanMeet()
        RefuseMeeting(NamesOf(people), placeName, ": update the Mantella add-on in your game first", "They can't arrange it right now")
        return
    endIf
    if isListMissing ; Mantella has not asked for the list yet, such as right after the action was turned on
        bool isAnswered = AskForPlace(placeName)
        place = _answeredPlace
        placeName = _answeredPlaceName
        isPlaceKnown = place != ""
        _isAskingForPlace = false
        if !isAnswered
            RefuseMeeting(NamesOf(people), placeName, " yet: Mantella didn't answer. Ask once more", "They can agree on it again now")
            return
        endIf
    endIf
    if !isPlaceKnown || !MantellaQuestChecks.FindPlaceDoor(place)
        RefuseMeeting(NamesOf(people), placeName, ": there is no building with that name", "There is no building called " + placeName)
        return
    elseIf days < 0 || hour < 0 || hour > 24
        RefuseMeeting(NamesOf(people), placeName, ": the day or the hour is missing", "The time was not clear")
        return
    endIf
    float now = Utility.GetCurrentGameTime()
    float begins = Math.Floor(now) + days + hour / 24.0
    if begins < now - 1.0 / 24.0
        RefuseMeeting(NamesOf(people), placeName, " " + DayText(begins, now) + " at " + HourText(begins) + ": that time is already over", "That time is already over")
        return
    elseIf begins < now ; They mean right away
        begins = now
    endIf
    int i = 0
    while i < people.Length && people[i]
        string who = people[i].GetDisplayName()
        if Open(people[i], place, placeName, begins, begins + HOURS_THEY_WAIT() / 24.0, reason)
            string whenAndWhere = " at " + placeName + " " + DayText(begins, now) + " at " + HourText(begins) + "."
            Debug.Notification(who + " will meet you" + whenAndWhere)
            EventInterface.AddMantellaEvent(who + " will meet " + PlayerRef.GetDisplayName() + whenAndWhere)
        else
            RefuseMeeting(who, placeName, ": you already have " + MOST_PEOPLE() + " meetings", PlayerRef.GetDisplayName() + " has too many meetings already")
        endIf
        i += 1
    endWhile
    Look() ; They may be there already
EndEvent

; The note says who can't come where, and why. The AI model learns the reason too, so the person can propose something else
Function RefuseMeeting(string who, string placeName, string whyForPlayer, string whyForModel)
    if placeName == ""
        placeName = "that place"
    endIf
    Debug.Notification(who + " can't meet you at " + placeName + whyForPlayer + ".")
    EventInterface.AddMantellaEvent("No meeting was agreed on. " + whyForModel + ".")
EndFunction

; The people the AI model named, without the player, and None after the last one. If it named nobody who is there, the one who speaks
Actor[] Function PeopleOf(MantellaConversation talk, string[] names, Form speaker)
    Actor[] people = new Actor[12]
    int count = 0
    int i = 0
    while names && i < names.Length && count < people.Length
        Actor person = talk.GetActorByName(names[i])
        if person && person != PlayerRef && people.Find(person) < 0
            people[count] = person
            count += 1
        endIf
        i += 1
    endWhile
    if count == 0
        people[0] = speaker as Actor
    endIf
    return people
EndFunction

; "Hulda, Mikael and Saadia"
string Function NamesOf(Actor[] people)
    string text = people[0].GetDisplayName()
    int i = 1
    while i < people.Length && people[i]
        if i + 1 < people.Length && people[i + 1]
            text += ", " + people[i].GetDisplayName()
        else
            text += " and " + people[i].GetDisplayName()
        endIf
        i += 1
    endWhile
    return text
EndFunction

; Sends the list of places, and waits until Mantella has looked this one up in it: once after Mantella has started, and only if somebody
; agrees on a meeting before it has the list. False if no answer comes. Whoever calls it reads _answeredPlace and _answeredPlaceName, and then
; sets _isAskingForPlace to false, so the next one can ask
bool Function AskForPlace(string placeName)
    float waited = 0.0
    while _isAskingForPlace && waited < 12.0 ; Several people can agree on something at the same time
        Utility.Wait(0.1)
        waited += 0.1
    endWhile
    _isAskingForPlace = true
    _isPlaceAnswered = false
    _answeredPlace = ""
    _answeredPlaceName = placeName
    _placeNumber = Utility.RandomInt(1, 1000000000)
    SendPlaces(placeName, _placeNumber)
    waited = 0.0
    while !_isPlaceAnswered && waited < 10.0
        Utility.Wait(0.1)
        waited += 0.1
    endWhile
    return _isPlaceAnswered
EndFunction

; Mantella's answer, from MantellaListenerScript
Function TakePlace(int answer)
    if SKSE_HTTP.getInt(answer, mConsts.KEY_WORLDSTORIES_PLACENUMBER, 0) != _placeNumber
        return
    endIf
    _answeredPlace = SKSE_HTTP.getString(answer, mConsts.KEY_WORLDSTORIES_PLACEID, "")
    _answeredPlaceName = SKSE_HTTP.getString(answer, mConsts.KEY_WORLDSTORIES_PLACENAME, "")
    _isPlaceAnswered = true
EndFunction

; Calls off the meeting of the person who uses it, and only that one
Event OnCancelTravel(Form speaker)
    if !_people || !speaker
        return
    endIf
    int i = _people.Find(speaker as Actor)
    if i >= 0 && _agreements[i] == AGREED()
        string text = "The meeting at " + _placeNames[i] + " was called off."
        Close(i)
        Debug.Notification(text)
        EventInterface.AddMantellaEvent(text)
    endIf
EndEvent

; The person waits for the player at this place from begins to ends, in days like Utility.GetCurrentGameTime. Replaces what was agreed on
; with them before. False if there is no room for one more
bool Function Open(Actor person, string place, string placeName, float begins, float ends, string reason)
    MakeLists()
    int i = _people.Find(person)
    if i < 0
        i = FindRoom()
        if i < 0
            return false
        endIf
        _areStanding[i] = false
        _wereBrought[i] = false
    endIf
    _people[i] = person
    _agreements[i] = AGREED()
    _places[i] = place
    _placeNames[i] = placeName
    _reasons[i] = reason
    _begins[i] = begins
    _ends[i] = ends
    _areHeldUp[i] = false
    AliasOf(FIRST_DOOR(), i).ForceRefTo(MantellaQuestChecks.FindPlaceDoor(place))
    WriteLine(i)
    SetObjectiveDisplayed(FIRST_LINE() + i, true, true)
    SetActive(true) ; Otherwise the arrow doesn't show
    PlanNextLook()
    return true
EndFunction

; Nothing is agreed on with this person any more. If they stand there already, they stay until the player leaves
Function Close(int i)
    _agreements[i] = NOTHING()
    SetObjectiveDisplayed(FIRST_LINE() + i, false)
    AliasOf(FIRST_DOOR(), i).Clear()
    ForgetIfDone(i)
    PlanNextLook()
EndFunction

Function CloseAll()
    int i = 0
    while _people && i < MOST_PEOPLE()
        if _people[i]
            LetGo(i)
            Close(i)
        endIf
        i += 1
    endWhile
EndFunction

Function MakeLists()
    if _people && _people.Length == MOST_PEOPLE()
        return
    endIf
    _agreements = new int[12]
    _places = new string[12]
    _placeNames = new string[12]
    _reasons = new string[12]
    _begins = new float[12]
    _ends = new float[12]
    _areHeldUp = new bool[12]
    _areStanding = new bool[12]
    _wereBrought = new bool[12]
    _spots = new ObjectReference[12]
    _waysBack = new ObjectReference[12]
    _people = new Actor[12] ; Last, as it shows that all of them are there
EndFunction

; The number of somebody new. If there is no room, the one whose missed meeting is longest ago is forgotten. -1 if nobody missed one
int Function FindRoom()
    int i = _people.Find(None)
    if i >= 0
        return i
    endIf
    int oldest = -1
    i = 0
    while i < MOST_PEOPLE()
        if _agreements[i] == MISSED() && !_areStanding[i] && (oldest < 0 || _ends[i] < _ends[oldest])
            oldest = i
        endIf
        i += 1
    endWhile
    return oldest
EndFunction

Function ForgetIfDone(int i)
    if _agreements[i] == NOTHING() && !_areStanding[i]
        _people[i] = None
    endIf
EndFunction

bool Function IsSomebodyExpected()
    int i = 0
    while _people && i < MOST_PEOPLE()
        if _people[i]
            return true
        endIf
        i += 1
    endWhile
    return false
EndFunction


;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;         The meeting         ;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

; The player has come into another place, or a save has loaded. Only listened to while somebody is expected
Event OnMenuClose(string menuName)
    if menuName == "Loading Menu"
        _arrivedAt = Utility.GetCurrentRealTime()
        Look()
    endIf
EndEvent

; A meeting begins or is over
Event OnUpdateGameTime()
    Look()
EndEvent

; Somebody couldn't come a moment ago, or was still walking to their spot
Event OnUpdate()
    Look()
EndEvent

; Brings whoever should be here now, and puts back whoever waited where the player has just left. Only one look at a time
Function Look()
    if _isLooking
        _looksAgain = true
        return
    endIf
    _isLooking = true
    _looksAgain = true
    while _looksAgain
        _looksAgain = false
        LookOnce()
    endWhile
    _isLooking = false
    PlanNextLook()
EndFunction

Function LookOnce()
    bool triesAgain = false
    int i = 0
    while _people && i < MOST_PEOPLE()
        if _people[i]
            if _areStanding[i] && !IsPlayerWith(_spots[i])
                LetGo(i)
                ForgetIfDone(i)
            endIf
            if _agreements[i] == AGREED() && !_areStanding[i]
                float now = Utility.GetCurrentGameTime()
                if now >= _ends[i]
                    Miss(i)
                elseIf now >= _begins[i] && IsPlayerWith(AliasOf(FIRST_DOOR(), i).GetReference())
                    triesAgain = !TryToBring(i) || triesAgain
                endIf
            endIf
            if _agreements[i] == AGREED() && _areStanding[i]
                triesAgain = !MakeSureTheyArrive(i) || triesAgain
            endIf
        endIf
        i += 1
    endWhile
    if triesAgain
        RegisterForSingleUpdate(10.0)
    endIf
EndFunction

; False if it is worth trying again in a moment
bool Function TryToBring(int i)
    Actor person = _people[i]
    string reason = MantellaActorChecks.UnavailableReasonInOneCall(person)
    if reason == "gone" || reason == "disabled" || reason == "dead"
        Close(i)
        return true
    elseIf MantellaActorChecks.IsActiveFollower(person, conversation.repository) ; They come with the player anyway
        _areHeldUp[i] = true
        return true
    elseIf reason != "" && reason != "asleep"
        _areHeldUp[i] = true
        return false
    endIf
    _areHeldUp[i] = false
    Bring(i)
    if IsTalkingToPlayer(person) ; Since before the meeting began
        TellConversation(i)
    endIf
    return true
EndFunction

Function Bring(int i)
    Actor person = _people[i]
    if !_spots[i]
        Form marker = Game.GetFormFromFile(0x00000034, "Skyrim.esm") ; XMarkerHeading
        _spots[i] = PlayerRef.PlaceAtMe(marker, 1, true)
        _waysBack[i] = PlayerRef.PlaceAtMe(marker, 1, true)
    endIf
    ObjectReference innerDoor = AliasOf(FIRST_DOOR(), i).GetReference()
    float[] arrival = MantellaQuestChecks.FindArrivalSpot(_places[i])
    int others = CountStandingHere()
    float[] spots = MantellaQuestChecks.FindStandingSpots(_places[i], others + 1)
    int tries = 0
    while spots.Length == 0 && tries < 6 ; The place may still be loading
        Utility.Wait(0.5)
        spots = MantellaQuestChecks.FindStandingSpots(_places[i], others + 1)
        tries += 1
    endWhile
    int first = others * 4
    if spots.Length < first + 4 ; No more room, so they stand in the door
        spots = arrival
        first = 0
    endIf
    _wereBrought[i] = person.GetParentCell() != innerDoor.GetParentCell() ; Not compared with the player, who may just have left again
    if _wereBrought[i]
        _waysBack[i].MoveTo(person)
    endIf
    if Utility.GetCurrentRealTime() - _arrivedAt > 5.0 ; The player is here already, so they walk to their spot, from the door if they come from elsewhere
        if _wereBrought[i]
            MoveMarker(_spots[i], innerDoor, arrival, 0)
            person.MoveTo(_spots[i])
        endIf
        MoveMarker(_spots[i], innerDoor, spots, first)
        _walkIsOverAt = Utility.GetCurrentRealTime() + 15.0
    else
        MoveMarker(_spots[i], innerDoor, spots, first)
        person.MoveTo(_spots[i])
    endIf
    _areStanding[i] = true
    AliasOf(FIRST_MARKER(), i).ForceRefTo(_spots[i])
    AliasOf(FIRST_PERSON(), i).ForceRefTo(person)
    person.EvaluatePackage()
EndFunction

; Some never get to their spot by themselves: in the test, Hulda had the way there, but stayed in the middle of her inn. After a while, they are
; put there. False if it is worth looking again in a moment
bool Function MakeSureTheyArrive(int i)
    Actor person = _people[i]
    if person.GetDistance(_spots[i]) < 150.0
        return true
    elseIf Utility.GetCurrentRealTime() < _walkIsOverAt
        return false
    endIf
    string reason = MantellaActorChecks.UnavailableReasonInOneCall(person)
    if reason == "gone" || reason == "disabled" || reason == "dead" || MantellaActorChecks.IsActiveFollower(person, conversation.repository)
        return true
    elseIf reason != "" && reason != "asleep"
        return false
    endIf
    person.MoveTo(_spots[i])
    person.EvaluatePackage()
    return true
EndFunction

; They go on with their day where they were before. Not if they have come along with the player
Function LetGo(int i)
    if !_areStanding[i]
        return
    endIf
    Actor person = _people[i]
    AliasOf(FIRST_PERSON(), i).Clear()
    AliasOf(FIRST_MARKER(), i).Clear()
    _areStanding[i] = false
    if _wereBrought[i] && !person.IsDead() && !IsPlayerWith(person) && !MantellaActorChecks.IsActiveFollower(person, conversation.repository)
        person.MoveTo(_waysBack[i]) ; The way home can take them many hours
    endIf
    _wereBrought[i] = false
    person.EvaluatePackage()
EndFunction

; The time is over, and the player hasn't talked to them
Function Miss(int i)
    if _areHeldUp[i] || !_people[i] || _people[i].IsDead()
        Close(i)
        return
    endIf
    _agreements[i] = MISSED()
    SetObjectiveDisplayed(FIRST_LINE() + i, false)
    AliasOf(FIRST_DOOR(), i).Clear()
    Debug.Notification(_people[i].GetDisplayName() + " waited for you at " + _placeNames[i] + ".")
EndFunction


;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;      In a conversation      ;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

; Also sent for the player, who can join after the others
Event OnSomebodyJoined(Form person)
    if !IsSomebodyExpected()
        return
    endIf
    int i = 0
    while i < MOST_PEOPLE()
        if _people[i] && _agreements[i] != NOTHING() && IsTalkingToPlayer(_people[i])
            TellConversation(i)
        endIf
        i += 1
    endWhile
EndEvent

bool Function IsTalkingToPlayer(Actor person)
    return conversation.IsRunning() && conversation.Participants.HasForm(person) && conversation.IsPlayerInConversation()
EndFunction

; Once per meeting: the person knows that they waited for the player, and why
Function TellConversation(int i)
    string person = _people[i].GetDisplayName()
    string player = PlayerRef.GetDisplayName()
    string reason = ""
    if _reasons[i] != ""
        reason = " Reason: " + _reasons[i]
    endIf
    if _agreements[i] == MISSED()
        EventInterface.AddMantellaEvent(person + " waited for " + player + " at " + _placeNames[i] + ", as they had agreed, but " + player + " did not come to talk to " + person + "." + reason)
    elseIf _areStanding[i] || (Utility.GetCurrentGameTime() >= _begins[i] && IsPlayerWith(AliasOf(FIRST_DOOR(), i).GetReference()))
        EventInterface.AddMantellaEvent(person + " and " + player + " meet here now, as they had agreed. " + person + " was waiting for " + player + "." + reason)
    else
        return ; It is still to come
    endIf
    Close(i)
EndFunction


;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;           Helpers           ;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

; After the next loading screen, and at the next beginning or end. Without a meeting, nothing is looked at any more
Function PlanNextLook()
    float now = Utility.GetCurrentGameTime()
    float next = 0.0
    bool isNeeded = false
    int i = 0
    while _people && i < MOST_PEOPLE()
        if _areStanding[i]
            isNeeded = true
        endIf
        if _people[i] && _agreements[i] == AGREED()
            isNeeded = true
            float then = _begins[i]
            if then <= now
                then = _ends[i]
            endIf
            if then > now && (next == 0.0 || then < next)
                next = then
            endIf
        endIf
        i += 1
    endWhile
    if next > 0.0
        RegisterForSingleUpdateGameTime((next - now) * 24.0 + 0.02)
    else
        UnregisterForUpdateGameTime()
    endIf
    if isNeeded
        RegisterForMenu("Loading Menu")
    else
        UnregisterForMenu("Loading Menu")
    endIf
EndFunction

ReferenceAlias Function AliasOf(int first, int i)
    return GetAlias(first + i) as ReferenceAlias
EndFunction

; In the same building or the same part of the open country
bool Function IsPlayerWith(ObjectReference who)
    return who && who.GetParentCell() && who.GetParentCell() == PlayerRef.GetParentCell()
EndFunction

int Function CountStandingHere()
    int count = 0
    int i = 0
    while i < MOST_PEOPLE()
        if _areStanding[i] && IsPlayerWith(_spots[i])
            count += 1
        endIf
        i += 1
    endWhile
    return count
EndFunction

; A spot of MantellaQuestChecks is four numbers, beginning at first: x, y, z and the way to face
Function MoveMarker(ObjectReference marker, ObjectReference inPlace, float[] spots, int first) global
    marker.MoveTo(inPlace)
    if spots.Length >= first + 4
        marker.SetPosition(spots[first], spots[first + 1], spots[first + 2])
        marker.SetAngle(0.0, 0.0, spots[first + 3])
    endIf
EndFunction

; For the in-game test (MantellaMeetTest)
int Function AgreementWith(Actor person)
    if !_people || _people.Find(person) < 0
        return NOTHING()
    endIf
    return _agreements[_people.Find(person)]
EndFunction

; Where they stand while they wait. None while they don't
ObjectReference Function SpotOf(Actor person)
    if !_people || _people.Find(person) < 0 || !_areStanding[_people.Find(person)]
        return None
    endIf
    return _spots[_people.Find(person)]
EndFunction

; Every indoor place of the game, for MantellaSoftware, which finds one by the name the AI model writes. With a number, it also looks up
; this place right away, and answers with the same number
Function SendPlaces(string placeName = "", int number = 0)
    string[] places = MantellaQuestChecks.ListPlaces()
    if !places || places.Length == 0
        return
    endIf
    int handle = SKSE_HTTP.createDictionary()
    SKSE_HTTP.setString(handle, mConsts.KEY_REQUESTTYPE, mConsts.KEY_REQUESTTYPE_WORLDSTORIES_PLACES)
    SKSE_HTTP.setStringArray(handle, mConsts.KEY_WORLDSTORIES_PLACES, places)
    if number > 0
        SKSE_HTTP.setString(handle, mConsts.KEY_WORLDSTORIES_PLACENAME, placeName)
        SKSE_HTTP.setInt(handle, mConsts.KEY_WORLDSTORIES_PLACENUMBER, number)
    endIf
    SKSE_HTTP.sendLocalhostHttpRequest(handle, conversation.repository.HttpPort, mConsts.HTTP_ROUTE_MAIN)
EndFunction

; Written by the plugin, because many places from mods can't be named in any other way
Function WriteLine(int i)
    string text = "Meet " + _people[i].GetDisplayName() + " at " + _placeNames[i] + " on the " + DateText(_begins[i]) + " at " + HourText(_begins[i])
    MantellaQuestChecks.SetObjectiveText(self, FIRST_LINE() + i, text)
EndFunction

string Function DayText(float time, float now) global
    int days = Math.Floor(time) - Math.Floor(now)
    if days <= 0
        return "today"
    elseIf days == 1
        return "tomorrow"
    endIf
    return "in " + days + " days"
EndFunction

string Function HourText(float time) global
    int hour = Math.Floor((time - Math.Floor(time)) * 24.0 + 0.5) % 24
    if hour == 0
        return "midnight"
    elseIf hour == 12
        return "noon"
    elseIf hour < 12
        return hour + " AM"
    endIf
    return (hour - 12) + " PM"
EndFunction

; "19th of Last Seed", counted from the date the game shows today
string Function DateText(float time) global
    string[] months = new string[12]
    months[0] = "Morning Star"
    months[1] = "Sun's Dawn"
    months[2] = "First Seed"
    months[3] = "Rain's Hand"
    months[4] = "Second Seed"
    months[5] = "Midyear"
    months[6] = "Sun's Height"
    months[7] = "Last Seed"
    months[8] = "Hearthfire"
    months[9] = "Frostfall"
    months[10] = "Sun's Dusk"
    months[11] = "Evening Star"
    int month = (Game.GetFormFromFile(0x00000036, "Skyrim.esm") as GlobalVariable).GetValueInt() ; GameMonth, from 0
    int day = (Game.GetFormFromFile(0x00000037, "Skyrim.esm") as GlobalVariable).GetValueInt() ; GameDay, from 1
    day += Math.Floor(time) - Math.Floor(Utility.GetCurrentGameTime())
    while day > DaysIn(month)
        day -= DaysIn(month)
        month = (month + 1) % 12
    endWhile
    string ending = "th"
    if day % 10 == 1 && day != 11
        ending = "st"
    elseIf day % 10 == 2 && day != 12
        ending = "nd"
    elseIf day % 10 == 3 && day != 13
        ending = "rd"
    endIf
    return day + ending + " of " + months[month]
EndFunction

int Function DaysIn(int month) global
    if month == 1
        return 28
    elseIf month == 3 || month == 5 || month == 8 || month == 10
        return 30
    endIf
    return 31
EndFunction

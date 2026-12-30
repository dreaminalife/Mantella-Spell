Scriptname MantellaMeetings extends Quest
{People who meet the player in a building: at a time they agreed on, with the action MeetAt or because of a story, or for as long as a story of
World Stories waits for the player. The only script that knows how a meeting works, and how long somebody waits. They are only brought when the
player comes in during that time. Then they stand near the door until the player leaves, and are put back to where they were. Nothing is looked at
on a timer: only after a loading screen, and when a meeting begins or somebody's time is over}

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
string[] _storyLines ; Only of somebody who waits because of a story: the text for the journal, from MantellaSoftware. "" for a meeting
string[] _storyWaits ; What MantellaSoftware calls this waiting, also for a meeting that came of it. "" for one from MeetAt
bool[] _areAllDay ; A meeting without an hour
float[] _begins ; In days, like Utility.GetCurrentGameTime. 0 for a story without an agreed time
float[] _ends ; 0 for a story without a limit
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
string[] _waitNames ; Who waits because of a story, as MantellaSoftware sent it last. All lists with _wait have the same order
string[] _waitBaseIds
string[] _waitRefIds
string[] _waitPlaces ; "" for somebody who isn't brought anywhere
string[] _waitLines
string[] _waitIds ; Another one once the same person waits again, so their time begins anew. An older MantellaSoftware sends none, nor the following lists
string[] _waitPlaceNames
string[] _waitReasons
string[] _waitDays ; The day they have agreed on, or "-1"
string[] _waitHours ; The hour, or "-1"
string[] _storyMeetings ; Which meetings that came of an agreed day still count, as in _storyWaits. The others are called off
int _daysToWait = 0 ; How long those without an agreed day wait, each day 24 hours. 0 for no limit
string[] _meetingDays ; On which day each meeting of DescribeAgreements begins, in the same order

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
        conversation.repository.storyPlaceHere = ""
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
    elseIf days < 0 || hour < -1 || hour > 24 ; -1: they have not agreed on an hour
        RefuseMeeting(NamesOf(people), placeName, ": the day or the hour is not clear", "The time was not clear")
        return
    endIf
    float now = Utility.GetCurrentGameTime()
    bool isAllDay = hour < 0
    float begins = Math.Floor(now) + days
    float ends = begins + 1.0
    if !isAllDay
        begins += hour / 24.0
        if begins < now - 1.0 / 24.0
            RefuseMeeting(NamesOf(people), placeName, " " + DayText(begins, now) + " at " + HourText(begins) + ": that time is already over", "That time is already over")
            return
        endIf
    endIf
    if begins < now ; They mean right away, or the rest of the day
        begins = now
    endIf
    if !isAllDay
        ends = begins + HOURS_THEY_WAIT() / 24.0
    endIf
    int i = 0
    while i < people.Length && people[i]
        string who = people[i].GetDisplayName()
        if Open(people[i], place, placeName, begins, ends, reason, isAllDay)
            string whenAndWhere = " at " + placeName + " " + TimeText(begins, now, isAllDay) + "."
            Debug.Notification(who + " will meet you" + whenAndWhere)
            EventInterface.AddMantellaEvent(who + " will meet " + PlayerRef.GetDisplayName() + whenAndWhere)
        else
            RefuseMeeting(who, placeName, ": you already have " + MOST_PEOPLE() + " meetings", PlayerRef.GetDisplayName() + " has too many meetings already")
        endIf
        i += 1
    endWhile
    TellAboutChange()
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
    if i >= 0 && _agreements[i] == AGREED() && !IsFromStory(i)
        string text = "The meeting at " + _placeNames[i] + " was called off."
        Close(i)
        Debug.Notification(text)
        EventInterface.AddMantellaEvent(text)
        TellAboutChange()
    endIf
EndEvent

; The person waits for the player at this place from begins to ends, in days like Utility.GetCurrentGameTime. Replaces what was agreed on
; with them before. False if there is no room for one more
; isAllDay: they have not agreed on an hour, so the journal doesn't name one
bool Function Open(Actor person, string place, string placeName, float begins, float ends, string reason, bool isAllDay = false)
    MakeLists()
    int i = TakeRoomFor(person)
    if i < 0
        return false
    endIf
    _places[i] = place
    _placeNames[i] = placeName
    _reasons[i] = reason
    _storyLines[i] = ""
    _storyWaits[i] = ""
    _areAllDay[i] = isAllDay
    _begins[i] = begins
    _ends[i] = ends
    ShowLine(i, MantellaQuestChecks.FindPlaceDoor(place))
    return true
EndFunction

; The number of this person from now on, the same as before if they have one. -1 if there is no room for one more
int Function TakeRoomFor(Actor person)
    int i = _people.Find(person)
    if i < 0
        i = FindRoom()
        if i < 0
            return -1
        endIf
        _areStanding[i] = false
        _wereBrought[i] = false
    endIf
    _people[i] = person
    _agreements[i] = AGREED()
    _areHeldUp[i] = false
    return i
EndFunction

; The line in the journal, with an arrow to whatever goal is
Function ShowLine(int i, ObjectReference goal)
    AliasOf(FIRST_DOOR(), i).ForceRefTo(goal)
    WriteLine(i)
    SetObjectiveDisplayed(FIRST_LINE() + i, true, true)
    SetActive(true) ; Otherwise the arrow doesn't show
    PlanNextLook()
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
    if !_storyLines || _storyLines.Length != MOST_PEOPLE() ; Also in a save from before stories waited for the player
        _storyLines = new string[12]
    endIf
    if !_storyWaits || _storyWaits.Length != MOST_PEOPLE() ; Also in a save from before they agreed on a day
        _areAllDay = new bool[12]
        _storyWaits = new string[12]
    endIf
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

bool Function IsFromStory(int i)
    return _storyLines && _storyLines[i] != ""
EndFunction


;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;  Waiting because of a story ;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

; MantellaSoftware decides who waits, where, and on which day and at which hour if they have agreed on it, and tells the conversation about it.
; It only knows the day, so the hours are counted here. MantellaListenerScript asks it for news

; Who waits now, from the news. Nobody if the news name nobody. WaitForStoryPeople then does it
Function TakeStoryPeople(int news)
    string[] names
    string[] baseIds
    string[] refIds
    string[] places
    string[] lines
    string[] ids
    string[] placeNames
    string[] reasons
    string[] days
    string[] hours
    string[] storyMeetings
    if SKSE_HTTP.hasKey(news, mConsts.KEY_WORLDSTORIES_STORYMEETINGS)
        storyMeetings = SKSE_HTTP.getStringArray(news, mConsts.KEY_WORLDSTORIES_STORYMEETINGS)
    endIf
    if SKSE_HTTP.hasKey(news, mConsts.KEY_WORLDSTORIES_WAITNAMES)
        names = SKSE_HTTP.getStringArray(news, mConsts.KEY_WORLDSTORIES_WAITNAMES)
        baseIds = SKSE_HTTP.getStringArray(news, mConsts.KEY_WORLDSTORIES_WAITBASEIDS)
        refIds = SKSE_HTTP.getStringArray(news, mConsts.KEY_WORLDSTORIES_WAITREFIDS)
        places = SKSE_HTTP.getStringArray(news, mConsts.KEY_WORLDSTORIES_WAITPLACES)
        lines = SKSE_HTTP.getStringArray(news, mConsts.KEY_WORLDSTORIES_WAITLINES)
    endIf
    if SKSE_HTTP.hasKey(news, mConsts.KEY_WORLDSTORIES_WAITIDS)
        ids = SKSE_HTTP.getStringArray(news, mConsts.KEY_WORLDSTORIES_WAITIDS)
        placeNames = SKSE_HTTP.getStringArray(news, mConsts.KEY_WORLDSTORIES_WAITPLACENAMES)
        reasons = SKSE_HTTP.getStringArray(news, mConsts.KEY_WORLDSTORIES_WAITREASONS)
        days = SKSE_HTTP.getStringArray(news, mConsts.KEY_WORLDSTORIES_WAITDAYS)
        hours = SKSE_HTTP.getStringArray(news, mConsts.KEY_WORLDSTORIES_WAITHOURS)
    endIf
    _waitNames = names
    _waitBaseIds = baseIds
    _waitRefIds = refIds
    _waitPlaces = places
    _waitLines = lines
    _waitIds = ids
    _waitPlaceNames = placeNames
    _waitReasons = reasons
    _waitDays = days
    _waitHours = hours
    _storyMeetings = storyMeetings
    _daysToWait = SKSE_HTTP.getInt(news, mConsts.KEY_WORLDSTORIES_DAYSWAITS, 0)
EndFunction

; Of a list that an older MantellaSoftware doesn't send
string Function TextAt(string[] texts, int i) global
    if !texts || i >= texts.Length
        return ""
    endIf
    return texts[i]
EndFunction

int Function NumberAt(string[] texts, int i) global
    string text = TextAt(texts, i)
    if text == ""
        return -1
    endIf
    return text as int
EndFunction

bool Function DoesStoryWait()
    return _waitNames && _waitNames.Length > 0
EndFunction

; Whether MantellaSoftware has to say if somebody in this save no longer waits, or no longer has a meeting because of a story
bool Function IsStoryExpectingPlayer()
    return DoesStoryWait() || (_storyMeetings && _storyMeetings.Length > 0)
EndFunction

; It came of an agreed day, and the story it belongs to was deleted, rewound or written again, or has gone on, or World Stories was turned off
bool Function IsCalledOffByStory(int i)
    if _agreements[i] == NOTHING() || IsFromStory(i) || _storyWaits[i] == ""
        return false
    endIf
    return !_storyMeetings || _storyMeetings.Find(_storyWaits[i]) < 0
EndFunction

; What the game says with each request for news: what it could do about the people who wait, and what was agreed on with MeetAt
Function AddToNewsRequest(int request)
    string[] answers = WaitForStoryPeople()
    if answers && answers.Length > 0 && answers.Length == _waitNames.Length
        SKSE_HTTP.setStringArray(request, mConsts.KEY_WORLDSTORIES_NAMES, _waitNames)
        SKSE_HTTP.setStringArray(request, mConsts.KEY_WORLDSTORIES_BASEIDS, _waitBaseIds)
        SKSE_HTTP.setStringArray(request, mConsts.KEY_WORLDSTORIES_REFIDS, _waitRefIds)
        SKSE_HTTP.setStringArray(request, mConsts.KEY_WORLDSTORIES_ANSWERS, answers)
    endIf
    string[] agreed = DescribeAgreements()
    if agreed && agreed.Length > 0
        SKSE_HTTP.setStringArray(request, mConsts.KEY_WORLDSTORIES_MEETINGS, agreed)
        SKSE_HTTP.setStringArray(request, mConsts.KEY_WORLDSTORIES_MEETINGDAYS, _meetingDays)
    endIf
EndFunction

; Lets everybody wait who should, and nobody else. Also tries again with those it couldn't find before. Returns for each of them, in the
; order of the lists, what the game could do (see WaitForStory)
string[] Function WaitForStoryPeople()
    string[] answers
    if !DoesStoryWait() && !_people ; Nobody has ever waited in this save
        return answers
    endIf
    MakeLists()
    string[] names = _waitNames ; Newer news can come in the meantime
    string[] places = _waitPlaces
    string[] lines = _waitLines
    string[] ids = _waitIds
    string[] placeNames = _waitPlaceNames
    string[] reasons = _waitReasons
    string[] days = _waitDays
    string[] hours = _waitHours
    Actor[] people
    if names && names.Length > 0
        people = MantellaQuestChecks.FindPeople(names, _waitBaseIds, _waitRefIds)
    endIf
    int i = 0
    while i < MOST_PEOPLE()
        if _people[i] && _agreements[i] == AGREED() && IsFromStory(i) && (!people || people.Find(_people[i]) < 0)
            Close(i)
        elseIf _people[i] && IsCalledOffByStory(i)
            Close(i)
        endIf
        i += 1
    endWhile
    if !people || people.Length != names.Length
        return answers
    endIf
    answers = Utility.CreateStringArray(names.Length)
    i = 0
    while i < names.Length
        answers[i] = WaitForStory(people[i], places[i], lines[i], TextAt(ids, i), TextAt(placeNames, i), TextAt(reasons, i), NumberAt(days, i), NumberAt(hours, i))
        i += 1
    endWhile
    return answers
EndFunction

; With an agreed day and a building, this is a meeting like one from MeetAt. Otherwise, they wait as long as the setting says, or at the agreed
; time where they are.
; Returns "brought" if the person will be there when the player comes in, "missing" if they can't be found or there is no room for one more,
; "over" once they have waited long enough, or "at|" and the name of the place where they are now, if they aren't brought anywhere: the place
; isn't known, or has no door
string Function WaitForStory(Actor person, string place, string line, string waitId, string placeName, string reason, int day, int hour)
    int i = -1
    if person
        i = _people.Find(person)
    endIf
    if !person || IsNotThere(MantellaActorChecks.UnavailableReasonInOneCall(person))
        if i >= 0 && _agreements[i] == AGREED() && IsFromStory(i)
            Close(i)
        endIf
        return "missing"
    endIf
    string answer = "brought"
    ObjectReference goal = None
    if place != ""
        goal = MantellaQuestChecks.FindPlaceDoor(place)
    endIf
    if !goal
        place = ""
        goal = person
        answer = "at|" + PlaceNameOf(person)
    endIf
    float now = Utility.GetCurrentGameTime()
    float begins = 0.0
    float ends = 0.0
    if i >= 0 && _agreements[i] == AGREED() && !IsFromStory(i)
        return answer ; They have agreed on something with the player themselves, and that comes first until it is over. Or their agreed day has begun
    elseIf i >= 0 && _agreements[i] == MISSED() && waitId != "" && _storyWaits[i] == waitId
        return answer ; It was their agreed day, and MantellaSoftware hears of it with the same request
    elseIf i >= 0 && _agreements[i] == AGREED() && _storyWaits[i] == waitId ; They wait already, so their time goes on
        if _places[i] == place && _storyLines[i] == line
            if IsTimeOver(i) && !_areStanding[i]
                return "over"
            endIf
            return answer
        endIf
        begins = _begins[i]
        ends = _ends[i]
    else
        if day >= 0
            begins = BeginningOf(day, hour, now)
        endIf
        ends = EndOf(begins, day, hour, now)
    endIf
    if place != "" && begins > 0.0 && ends > now
        if !Open(person, place, placeName, begins, ends, reason, hour < 0)
            return "missing"
        endIf
        i = _people.Find(person)
        _storyWaits[i] = waitId
        if !conversation.repository.hideStoryMessages
            Debug.Notification(person.GetDisplayName() + " will meet you at " + placeName + " " + TimeText(begins, now, hour < 0) + ".")
        endIf
    else
        i = TakeRoomFor(person)
        if i < 0
            return "missing"
        endIf
        _places[i] = place
        _placeNames[i] = ""
        _reasons[i] = ""
        _storyLines[i] = line
        _storyWaits[i] = waitId
        _begins[i] = begins
        _ends[i] = ends
        ShowLine(i, goal)
    endIf
    if place != ""
        RegisterForSingleUpdate(0.1) ; The player may be there already
    endIf
    return answer
EndFunction

; When somebody begins to wait on their agreed day: now if that time has already begun. 0 if it is over, as nobody was sent to the place then.
; They wait as if they had not agreed on a day
; hour: -1 for the whole day
float Function BeginningOf(int day, int hour, float now) global
    float begins = day
    float ends = day + 1.0
    if hour >= 0
        begins += hour / 24.0
        ends = begins + HOURS_THEY_WAIT() / 24.0
    endIf
    if ends <= now
        return 0.0
    elseIf begins < now
        return now
    endIf
    return begins
EndFunction

; When they have waited long enough. 0 for no limit
; begins: 0 without an agreed time
float Function EndOf(float begins, int day, int hour, float now)
    if begins > 0.0 && hour >= 0
        return begins + HOURS_THEY_WAIT() / 24.0
    elseIf begins > 0.0
        return day + 1.0
    elseIf _daysToWait > 0
        return now + _daysToWait
    endIf
    return 0.0
EndFunction

bool Function IsTimeOver(int i)
    return _ends[i] > 0.0 && Utility.GetCurrentGameTime() >= _ends[i]
EndFunction

; The building somebody is in, or else their part of the country
string Function PlaceNameOf(Actor person)
    Cell room = person.GetParentCell()
    if room && room.IsInterior() && room.GetName() != ""
        return room.GetName()
    endIf
    Location area = person.GetCurrentLocation()
    if !area
        area = person.GetEditorLocation()
    endIf
    if !area
        return ""
    endIf
    return area.GetName()
EndFunction

; Every meeting: "1|base ID|reference ID|name|place|reason", with 2 instead of 1 once the player has missed it. The days are then in _meetingDays
string[] Function DescribeAgreements()
    string[] texts
    int count = 0
    int i = 0
    while _people && i < MOST_PEOPLE()
        if _people[i] && _agreements[i] != NOTHING() && !IsFromStory(i)
            count += 1
        endIf
        i += 1
    endWhile
    if count == 0
        return texts
    endIf
    texts = Utility.CreateStringArray(count)
    string[] days = Utility.CreateStringArray(count)
    int next = 0
    i = 0
    while i < MOST_PEOPLE() && next < count
        Actor person = _people[i]
        if person && _agreements[i] != NOTHING() && !IsFromStory(i)
            texts[next] = _agreements[i] + "|" + person.GetActorBase().GetFormID() + "|" + person.GetFormID() + "|" + person.GetDisplayName() + "|" + _placeNames[i] + "|" + _reasons[i]
            days[next] = "" + Math.Floor(_begins[i])
            next += 1
        endIf
        i += 1
    endWhile
    _meetingDays = days
    return texts
EndFunction

; Something was agreed on or is over, or somebody who should wait because of a story can't or has waited long enough. MantellaListenerScript
; tells MantellaSoftware, if it has asked for news
Function TellAboutChange()
    SendModEvent(CHANGED_EVENT())
EndFunction

string Function CHANGED_EVENT() global
    return "Mantella_MeetingsChanged"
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

; A meeting begins or is over, or somebody has waited long enough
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
    bool hasWaitedLongEnough = false
    string placeHere = ""
    int i = 0
    while _people && i < MOST_PEOPLE()
        if _people[i]
            if _areStanding[i] && !IsPlayerWith(_spots[i])
                LetGo(i)
                ForgetIfDone(i)
            endIf
            if _agreements[i] == AGREED() && !_areStanding[i]
                if IsFromStory(i) && IsTimeOver(i)
                    hasWaitedLongEnough = true ; MantellaSoftware ends it, as the player may be talking to somebody from the story
                elseIf !IsFromStory(i) && IsTimeOver(i)
                    Miss(i)
                elseIf _places[i] != "" && Utility.GetCurrentGameTime() >= _begins[i] && IsPlayerWith(AliasOf(FIRST_DOOR(), i).GetReference()) ; Without a place, they aren't brought anywhere
                    placeHere = _places[i]
                    conversation.repository.storyPlaceHere = placeHere ; Now, as bringing somebody can take a moment
                    triesAgain = !TryToBring(i) || triesAgain
                endIf
            endIf
            if _areStanding[i]
                placeHere = _places[i]
                if _agreements[i] == AGREED()
                    triesAgain = !MakeSureTheyArrive(i) || triesAgain
                endIf
            endIf
        endIf
        i += 1
    endWhile
    conversation.repository.storyPlaceHere = placeHere
    if triesAgain
        RegisterForSingleUpdate(10.0)
    endIf
    if hasWaitedLongEnough
        TellAboutChange()
    endIf
EndFunction

; False if it is worth trying again in a moment
bool Function TryToBring(int i)
    Actor person = _people[i]
    string reason = MantellaActorChecks.UnavailableReasonInOneCall(person)
    if reason == "in a scene" && MantellaActorChecks.StopPerforming(person, waitsUntilOver = true) ; A bard's song
        reason = MantellaActorChecks.UnavailableReasonInOneCall(person)
    endIf
    if IsNotThere(reason)
        Close(i)
        TellAboutChange()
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
    if !IsFromStory(i) && IsTalkingToPlayer(person) ; Since before the meeting began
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
; put there. The game lets a bard begin to perform a moment after the player has come in, so they are looked at once more.
; False if it is worth looking again in a moment
bool Function MakeSureTheyArrive(int i)
    Actor person = _people[i]
    MantellaActorChecks.StopPerforming(person)
    if Utility.GetCurrentRealTime() < _arrivedAt + 8.0 && IsBard(person)
        return false
    elseIf person.GetDistance(_spots[i]) < 150.0
        return true
    elseIf Utility.GetCurrentRealTime() < _walkIsOverAt
        return false
    endIf
    string reason = MantellaActorChecks.UnavailableReasonInOneCall(person)
    if IsNotThere(reason) || MantellaActorChecks.IsActiveFollower(person, conversation.repository)
        return true
    elseIf reason != "" && reason != "asleep"
        return false
    endIf
    person.MoveTo(_spots[i])
    person.EvaluatePackage()
    return true
EndFunction

bool Function IsBard(Actor person) global
    return person.IsInFaction(Game.GetFormFromFile(0x000CF8F9, "Skyrim.esm") as Faction) ; BardSingerFaction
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
        TellAboutChange()
        return
    endIf
    _agreements[i] = MISSED()
    SetObjectiveDisplayed(FIRST_LINE() + i, false)
    AliasOf(FIRST_DOOR(), i).Clear()
    Debug.Notification(_people[i].GetDisplayName() + " waited for you at " + _placeNames[i] + ".")
    TellAboutChange()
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
        if _people[i] && _agreements[i] != NOTHING() && !IsFromStory(i) && IsTalkingToPlayer(_people[i])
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
    TellAboutChange()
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
            float then = _begins[i]
            if _places[i] != ""
                isNeeded = true
            endIf
            if then <= now || _places[i] == "" ; Without a place, nobody has to be brought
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

; Of what MantellaActorChecks.UnavailableReason says: they won't be there a moment later either
bool Function IsNotThere(string reason) global
    return reason == "gone" || reason == "disabled" || reason == "dead"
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
    SKSE_HTTP.setStringArray(handle, mConsts.KEY_WORLDSTORIES_HOLDNAMES, HoldNames())
    if number > 0
        SKSE_HTTP.setString(handle, mConsts.KEY_WORLDSTORIES_PLACENAME, placeName)
        SKSE_HTTP.setInt(handle, mConsts.KEY_WORLDSTORIES_PLACENUMBER, number)
    endIf
    SKSE_HTTP.sendLocalhostHttpRequest(handle, conversation.repository.HttpPort, mConsts.HTTP_ROUTE_MAIN)
EndFunction

; "FormID|name" for each hold, with the ID as it is in its own file. The places name their hold in the language of the game, and
; MantellaSoftware only knows the English names
string[] Function HoldNames()
    Location[] holds = MantellaListenerScript.FindHolds()
    string[] names = Utility.CreateStringArray(holds.Length)
    int i = 0
    while i < holds.Length
        if holds[i]
            names[i] = Math.LogicalAnd(holds[i].GetFormID(), 0x00FFFFFF) + "|" + holds[i].GetName()
        endIf
        i += 1
    endWhile
    return names
EndFunction

; Written by the plugin, because many places from mods can't be named in any other way
Function WriteLine(int i)
    string text = ""
    if IsFromStory(i)
        text = _storyLines[i]
    else
        text = "Meet " + _people[i].GetDisplayName() + " at " + _placeNames[i] + " on the " + DateText(_begins[i])
        if !_areAllDay || !_areAllDay[i] ; There is no such list yet in a save from before meetings without an hour
            text += " at " + HourText(_begins[i])
        endIf
    endIf
    MantellaQuestChecks.SetObjectiveText(self, FIRST_LINE() + i, text)
EndFunction

; "tomorrow at 8 PM", or "tomorrow" for a meeting without an hour
string Function TimeText(float time, float now, bool isAllDay) global
    if isAllDay
        return DayText(time, now)
    endIf
    return DayText(time, now) + " at " + HourText(time)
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

Scriptname MantellaStoryJournal extends Quest
{The stories of World Stories in the player's journal. MantellaSoftware sends all of them with its news, and this script shows them: each story is
a quest of its own, with its title, a text, and a line for each of its people, whom the player can follow by selecting the story. The quests of the
stories have no script. This one is on a quest that always runs and is never seen. Nothing is looked at on a timer: only when there are news, when
a save is loaded, when somebody joins a conversation, and when the switch in the menu changes}

MantellaConversation Property conversation Auto
MantellaConstants Property mConsts Auto
MantellaInterface Property EventInterface Auto
Actor Property PlayerRef Auto

; There is room for fifty stories with eight people each. As in Mantella.esp and in MantellaSoftware (story_journal.py)
int Function MOST_STORIES() global
    return 50
EndFunction
int Function MOST_PEOPLE() global
    return 8
EndFunction
int Function FIRST_QUEST() global ; The other quests of stories have the next numbers
    return 0x0034E000
EndFunction
int Function FIRST_TEXT() global ; A thing for each of them that is never seen. The game shows its name as the text of the story
    return 0x0034E040
EndFunction
int Function FIRST_PERSON() global ; The alias of the main person
    return 1
EndFunction
int Function TEXT_ALIAS() global
    return 9
EndFunction
int Function FIRST_LINE() global ; Of the main person
    return 10
EndFunction
int Function TEXT_STAGE() global ; Its text is only the name of the thing in TEXT_ALIAS
    return 10
EndFunction

; What a quest is used for
int Function FREE() global
    return 0
EndFunction
int Function STORY_RUNS() global
    return 1
EndFunction
int Function STORY_IS_OVER() global ; Among the completed quests, until another story needs this one
    return 2
EndFunction

; Each quest has the same number in all these lists
int[] _stories ; The numbers MantellaSoftware gives them. 0 for a free quest
int[] _states
int[] _endings ; Which story ended first
string[] _steps ; What MantellaSoftware calls the newest step. With the same one, only the texts or the names have changed
string[] _titles
string[] _texts
bool[] _areInJournal ; Not while the switch in the menu is off
bool[] _wereSelected ; Before the lines were hidden, so the story is selected again afterwards
Form[] _quests
Form[] _things ; Whose names are the texts
int _lastEnding = 0

; Each person has the same number in all these lists: eight for the first quest, then eight for the second one, and so on
Form[] _people
bool[] _areThere ; Alive, and in the game
bool[] _haveTalked ; Ticked off, until the next step
bool[] _haveLines

; The news of MantellaSoftware, until they have been used. The people of all stories are in one list, one story after the other
bool _hasNews = false
string[] _newsNumbers
string[] _newsSteps
string[] _newsTitles
string[] _newsTexts
string[] _newsEnded
string[] _newsCounts
string[] _newsNames
string[] _newsBaseIds
string[] _newsRefIds

bool _isWorking = false
bool _worksAgain = false
bool _writesAgain = false ; A save was loaded: the names and the texts aren't kept in it

; None with an older Mantella.esp
MantellaStoryJournal Function Get() global
    return Game.GetFormFromFile(0x0034DFA0, "Mantella.esp") as MantellaStoryJournal
EndFunction

Event OnInit()
    Listen()
EndEvent

; Called by MantellaListenerScript, before it asks for news. The work is done afterwards
Function OnGameLoaded()
    if !IsRunning() ; A save from before Mantella had this quest
        Start()
    endIf
    _isWorking = false ; In case the save was made meanwhile
    Listen()
    if _people
        _writesAgain = true
        RegisterForSingleUpdate(0.1)
    endIf
EndFunction

Function Listen()
    RegisterForModEvent(EventInterface.EVENT_CONVERSATION_NPC_ADDED, "OnSomebodyJoined")
EndFunction

; Whether this save has running stories in the journal, or would have them if the switch was on
bool Function HasStories()
    return _states && _states.Find(STORY_RUNS()) >= 0
EndFunction

; The news of MantellaSoftware. All stories if there are none in it, such as from an older one, have ended there. Work then does it
Function TakeNews(int news)
    string[] numbers
    string[] steps
    string[] titles
    string[] texts
    string[] ended
    string[] counts
    string[] names
    string[] baseIds
    string[] refIds
    if SKSE_HTTP.hasKey(news, mConsts.KEY_WORLDSTORIES_JOURNALNUMBERS)
        numbers = SKSE_HTTP.getStringArray(news, mConsts.KEY_WORLDSTORIES_JOURNALNUMBERS)
        steps = SKSE_HTTP.getStringArray(news, mConsts.KEY_WORLDSTORIES_JOURNALSTEPS)
        titles = SKSE_HTTP.getStringArray(news, mConsts.KEY_WORLDSTORIES_JOURNALTITLES)
        texts = SKSE_HTTP.getStringArray(news, mConsts.KEY_WORLDSTORIES_JOURNALTEXTS)
        ended = SKSE_HTTP.getStringArray(news, mConsts.KEY_WORLDSTORIES_JOURNALENDED)
        counts = SKSE_HTTP.getStringArray(news, mConsts.KEY_WORLDSTORIES_JOURNALCOUNTS)
    endIf
    if SKSE_HTTP.hasKey(news, mConsts.KEY_WORLDSTORIES_JOURNALNAMES)
        names = SKSE_HTTP.getStringArray(news, mConsts.KEY_WORLDSTORIES_JOURNALNAMES)
        baseIds = SKSE_HTTP.getStringArray(news, mConsts.KEY_WORLDSTORIES_JOURNALBASEIDS)
        refIds = SKSE_HTTP.getStringArray(news, mConsts.KEY_WORLDSTORIES_JOURNALREFIDS)
    endIf
    _newsNumbers = numbers
    _newsSteps = steps
    _newsTitles = titles
    _newsTexts = texts
    _newsEnded = ended
    _newsCounts = counts
    _newsNames = names
    _newsBaseIds = baseIds
    _newsRefIds = refIds
    _hasNews = true
EndFunction

; The switch in the menu was used. This waits until the menu is closed
Function OnSwitched()
    RegisterForSingleUpdate(0.1)
EndFunction

Event OnUpdate()
    Work()
EndEvent

; Brings the journal up to date. Only one at a time
Function Work()
    if _isWorking
        _worksAgain = true
        return
    elseIf !_people && !HasNewStories() ; There has never been a story in this save
        _hasNews = false
        return
    endIf
    _isWorking = true
    _worksAgain = true
    while _worksAgain
        _worksAgain = false
        WorkOnce()
    endWhile
    _isWorking = false
EndFunction

bool Function HasNewStories()
    return _hasNews && _newsNumbers && _newsNumbers.Length > 0
EndFunction

Function WorkOnce()
    MakeLists()
    bool isShown = !conversation.repository.hideStoryQuests
    if _writesAgain
        _writesAgain = false
        WriteAgain()
    endIf
    if _hasNews
        _hasNews = false
        UseNews(isShown)
    endIf
    int i = 0
    while i < MOST_STORIES()
        if _states[i] == STORY_RUNS()
            if isShown
                Show(i)
            elseIf _areInJournal[i]
                RememberSelection(i)
                TakeOut(i)
            endIf
        endIf
        i += 1
    endWhile
EndFunction

Function MakeLists()
    if _people
        return
    endIf
    _stories = new int[50]
    _states = new int[50]
    _endings = new int[50]
    _steps = new string[50]
    _titles = new string[50]
    _texts = new string[50]
    _areInJournal = new bool[50]
    _wereSelected = new bool[50]
    _quests = Utility.CreateFormArray(50)
    _things = Utility.CreateFormArray(50)
    _areThere = Utility.CreateBoolArray(400) ; Longer than an array that is made with new can be
    _haveTalked = Utility.CreateBoolArray(400)
    _haveLines = Utility.CreateBoolArray(400)
    _people = Utility.CreateFormArray(400) ; Last, as it shows that all of them are there
EndFunction


;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;           The news          ;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

Function UseNews(bool isShown)
    string[] numbers = _newsNumbers ; Newer news can come in the meantime
    string[] steps = _newsSteps
    string[] titles = _newsTitles
    string[] texts = _newsTexts
    string[] ended = _newsEnded
    string[] counts = _newsCounts
    int count = 0
    if numbers && steps && titles && texts && ended && counts && steps.Length == numbers.Length && titles.Length == numbers.Length && texts.Length == numbers.Length && ended.Length == numbers.Length && counts.Length == numbers.Length
        count = numbers.Length
    endIf
    int i = 0
    while i < MOST_STORIES() ; Deleted, not begun yet in this save, or World Stories was turned off
        if _states[i] == STORY_RUNS() && (count == 0 || numbers.Find(_stories[i] as string) < 0)
            Forget(i)
        endIf
        i += 1
    endWhile
    i = 0
    while i < count ; First, as a story that begins may need one of these quests
        if ended[i] == "1"
            Complete(_stories.Find(numbers[i] as int), titles[i], texts[i], isShown)
        endIf
        i += 1
    endWhile
    Actor[] people
    string[] reasons
    if count > 0 && _newsNames && _newsNames.Length > 0
        people = MantellaQuestChecks.FindPeople(_newsNames, _newsBaseIds, _newsRefIds)
        reasons = MantellaActorChecks.UnavailableReasons(people)
    endIf
    int first = 0
    i = 0
    while i < count
        int size = counts[i] as int
        if ended[i] != "1"
            TakeStory(numbers[i] as int, steps[i], titles[i], texts[i], people, reasons, first, size)
        endIf
        first += size
        i += 1
    endWhile
EndFunction

; people and reasons: those of all stories. The ones of this story begin at first
Function TakeStory(int number, string step, string title, string text, Actor[] people, string[] reasons, int first, int size)
    int i = _stories.Find(number)
    if i < 0
        i = FindRoom()
        if i < 0
            Debug.Trace("Mantella: there is no room in the journal for " + title)
            return
        endIf
    endIf
    if _states[i] != STORY_RUNS() ; Also one that was over, before a save was loaded or steps were deleted
        Forget(i)
        _stories[i] = number
        _states[i] = STORY_RUNS()
    endIf
    if _steps[i] != step
        if _areInJournal[i]
            RememberSelection(i)
            HideLines(i)
        endIf
        ForgetPeople(i)
        _steps[i] = step
    endIf
    WriteTitleAndText(i, title, text)
    TakePeople(i, people, reasons, first, size)
EndFunction

; Whoever has talked to the player stays ticked off until the next step, also if somebody else is added or taken away
Function TakePeople(int story, Actor[] people, string[] reasons, int first, int size)
    Form[] before = new Form[8]
    bool[] hadTalked = new bool[8]
    int start = story * MOST_PEOPLE()
    int i = 0
    while i < MOST_PEOPLE()
        before[i] = _people[start + i]
        hadTalked[i] = _haveTalked[start + i]
        i += 1
    endWhile
    i = 0
    while i < MOST_PEOPLE()
        Actor person = None
        bool isThere = false
        if i < size && people && first + i < people.Length
            person = people[first + i]
            isThere = person && !MantellaMeetings.IsNotThere(reasons[first + i])
        endIf
        if person != before[i] || !isThere
            HideLine(story, i)
        endIf
        int j = start + i
        _people[j] = person
        _areThere[j] = isThere
        _haveTalked[j] = person && before.Find(person) >= 0 && hadTalked[before.Find(person)]
        i += 1
    endWhile
EndFunction

; A quest for a new story. If all of them are used, the one of the story that ended first. -1 if fifty stories are running
int Function FindRoom()
    int oldest = -1
    int i = 0
    while i < MOST_STORIES()
        if _states[i] == FREE()
            return i
        elseIf _states[i] == STORY_IS_OVER() && (oldest < 0 || _endings[i] < _endings[oldest])
            oldest = i
        endIf
        i += 1
    endWhile
    return oldest
EndFunction

; The story disappears, and its quest is free
Function Forget(int i)
    if _areInJournal[i]
        TakeOut(i)
    endIf
    ForgetPeople(i)
    _stories[i] = 0
    _states[i] = FREE()
    _steps[i] = ""
    _titles[i] = ""
    _texts[i] = ""
    _wereSelected[i] = false
EndFunction

Function ForgetPeople(int story)
    int i = story * MOST_PEOPLE()
    int last = i + MOST_PEOPLE()
    while i < last
        _people[i] = None
        _areThere[i] = false
        _haveTalked[i] = false
        i += 1
    endWhile
EndFunction

; The story is over. Nothing is said about one that the journal didn't show
; i: -1 for one that was over before this save knew of it
Function Complete(int i, string title, string text, bool isShown)
    if i < 0 || _states[i] != STORY_RUNS()
        return
    elseIf !isShown || !_areInJournal[i]
        Forget(i)
        return
    endIf
    HideLines(i)
    ForgetPeople(i)
    WriteTitleAndText(i, title, text)
    _states[i] = STORY_IS_OVER()
    _wereSelected[i] = false
    _lastEnding += 1
    _endings[i] = _lastEnding
    QuestOf(i).CompleteQuest()
EndFunction


;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;         The journal         ;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

; Puts the story into the journal if it isn't there, and shows the lines that are missing. Whoever the player is about to meet keeps their line
; here, and has another one for the meeting (MantellaMeetings). The journal puts the line that was shown last at the top, so the main person comes
; last, and whatever belongs above a new line is shown once more
Function Show(int story)
    if !_areInJournal[story] && !PutIn(story)
        return
    endIf
    Quest shown = QuestOf(story)
    int start = story * MOST_PEOPLE()
    bool isBelowNew = false
    int i = MOST_PEOPLE() - 1
    while i >= 0
        int j = start + i
        Actor person = _people[j] as Actor
        if !person || !_areThere[j]
            HideLine(story, i)
        elseIf isBelowNew || !_haveLines[j]
            HideLine(story, i)
            (shown.GetAlias(FIRST_PERSON() + i) as ReferenceAlias).ForceRefTo(person)
            WriteLine(story, i)
            shown.SetObjectiveDisplayed(FIRST_LINE() + i, true, true)
            _haveLines[j] = true
            if _haveTalked[j] ; Showing a line takes away its tick
                shown.SetObjectiveCompleted(FIRST_LINE() + i, true)
            endIf
            isBelowNew = true
        endIf
        i -= 1
    endWhile
    if _wereSelected[story] ; Never a new story, so there are no new arrows until the player wants them
        _wereSelected[story] = false
        shown.SetActive(true)
    endIf
EndFunction

; The title and the text come first, because the game shows a note about a new quest
bool Function PutIn(int story)
    Quest shown = QuestOf(story)
    if !shown
        return false
    endIf
    shown.Start()
    float waited = 0.0
    while !shown.IsRunning() && waited < 5.0
        Utility.Wait(0.1)
        waited += 0.1
    endWhile
    if !shown.IsRunning()
        Debug.Trace("Mantella: the quest for " + _titles[story] + " doesn't start")
        return false
    endIf
    WriteTitle(story)
    WriteText(story)
    if !_things[story]
        _things[story] = PlayerRef.PlaceAtMe(TextOf(story), 1, true, true)
    endIf
    (shown.GetAlias(TEXT_ALIAS()) as ReferenceAlias).ForceRefTo(_things[story] as ObjectReference)
    shown.SetStage(TEXT_STAGE())
    _areInJournal[story] = true
    return true
EndFunction

; Also one that is among the completed quests
Function TakeOut(int story)
    HideLines(story)
    Quest shown = QuestOf(story)
    shown.Stop()
    float waited = 0.0
    while !shown.IsStopped() && waited < 5.0
        Utility.Wait(0.1)
        waited += 0.1
    endWhile
    shown.Reset() ; Otherwise the journal keeps its text
    if shown.IsRunning()
        shown.Stop()
    endIf
    _areInJournal[story] = false
EndFunction

Function RememberSelection(int story)
    if QuestOf(story).IsActive()
        _wereSelected[story] = true
    endIf
EndFunction

Function HideLines(int story)
    int i = 0
    while i < MOST_PEOPLE()
        HideLine(story, i)
        i += 1
    endWhile
EndFunction

Function HideLine(int story, int i)
    int j = story * MOST_PEOPLE() + i
    if _haveLines[j]
        _haveLines[j] = false
        QuestOf(story).SetObjectiveDisplayed(FIRST_LINE() + i, false)
    endIf
EndFunction

; Also in a story that is in the journal already: the player can change both on the World tab
Function WriteTitleAndText(int story, string title, string text)
    if _titles[story] != title
        _titles[story] = title
        if _areInJournal[story]
            WriteTitle(story)
        endIf
    endIf
    if _texts[story] != text
        _texts[story] = text
        if _areInJournal[story]
            WriteText(story)
        endIf
    endIf
EndFunction

Function WriteTitle(int story)
    QuestOf(story).SetName(_titles[story])
EndFunction

Function WriteText(int story)
    string text = _texts[story]
    if text == ""
        text = " " ; Otherwise the game would show the name of the thing in Mantella.esp
    endIf
    TextOf(story).SetName(text)
EndFunction

; "in Mantella", so the player can tell the stories from the game's own quests
Function WriteLine(int story, int i)
    MantellaQuestChecks.SetObjectiveText(QuestOf(story), FIRST_LINE() + i, "Talk to " + (_people[story * MOST_PEOPLE() + i] as Actor).GetDisplayName() + " in Mantella")
EndFunction

; After a save was loaded
Function WriteAgain()
    int story = 0
    while story < MOST_STORIES()
        if _areInJournal[story]
            WriteTitle(story)
            WriteText(story)
            int i = 0
            while i < MOST_PEOPLE()
                if _haveLines[story * MOST_PEOPLE() + i]
                    WriteLine(story, i)
                endIf
                i += 1
            endWhile
        endIf
        story += 1
    endWhile
EndFunction

Quest Function QuestOf(int story)
    if !_quests[story]
        _quests[story] = Game.GetFormFromFile(FIRST_QUEST() + story, "Mantella.esp")
    endIf
    return _quests[story] as Quest
EndFunction

Form Function TextOf(int story)
    return Game.GetFormFromFile(FIRST_TEXT() + story, "Mantella.esp")
EndFunction


;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;      In a conversation      ;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

; Whoever talks to the player is ticked off. Also sent for the player, who can join after the others
Event OnSomebodyJoined(Form person)
    if !HasStories() || !conversation.IsRunning() || !conversation.IsPlayerInConversation()
        return
    elseIf person != PlayerRef
        TickOff(person)
        return
    endIf
    int i = 0
    while i < conversation.Participants.GetSize()
        TickOff(conversation.Participants.GetAt(i))
        i += 1
    endWhile
EndEvent

Function TickOff(Form person)
    int i = -1
    if person
        i = _people.Find(person)
    endIf
    while i >= 0
        _haveTalked[i] = true
        if _haveLines[i]
            QuestOf(i / MOST_PEOPLE()).SetObjectiveCompleted(FIRST_LINE() + i % MOST_PEOPLE(), true)
        endIf
        if i + 1 < _people.Length
            i = _people.Find(person, i + 1)
        else
            i = -1
        endIf
    endWhile
EndFunction

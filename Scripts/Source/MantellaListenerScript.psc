Scriptname MantellaListenerScript extends ReferenceAlias

Spell property MantellaSpell auto
Spell property MantellaPower auto;gia
Spell Property MantellaEndSpell auto
Spell Property MantellaEndPower auto
Spell Property MantellaRemoveNpcSpell auto
Spell Property MantellaRemoveNpcPower auto
MantellaRepository property repository auto
Quest Property MantellaActorPicker auto  
ReferenceAlias Property PotentialActor1 auto  
ReferenceAlias Property PotentialActor2 auto  

Quest Property MantellaNearbyActors Auto
ReferenceAlias Property NearbyActor1 Auto
ReferenceAlias Property NearbyActor2 Auto
ReferenceAlias Property NearbyActor3 Auto
ReferenceAlias Property NearbyActor4 Auto
ReferenceAlias Property NearbyActor5 Auto
MantellaConversation Property conversation auto
MantellaMCM Property MantellaMCMQuest auto
Actor Property PlayerRef Auto

event OnInit()
    PlayerRef.AddSpell(MantellaSpell)
    PlayerRef.AddSpell(MantellaPower);gia
    PlayerRef.AddSpell(MantellaEndSpell)
    PlayerRef.AddSpell(MantellaEndPower)
    PlayerRef.AddSpell(MantellaRemoveNpcSpell)
    PlayerRef.AddSpell(MantellaRemoveNpcPower)
    PlayerRef.AddToFaction(repository.giafac_AllowDialogue);gia
    MantellaKillEvents.Register(self)
    repository.SendHeardLinesSettings() ; A new game never runs OnPlayerLoadGame, and the plugin catches nothing until it has its settings
    Debug.Notification("Please save and reload to activate Mantella.")
endEvent

Function AddIngameEventToConversation(string eventText, bool withCooldown = false)
    If (conversation.IsRunning())
        If (withCooldown) ; For events that can repeat many times a second, like hits and spell casts
            conversation.AddIngameEventWithCooldown(eventText)
        Else
            conversation.AddIngameEvent(eventText)
        EndIf
    EndIf
EndFunction

Float meterUnits = 71.0210
Float Function ConvertMeterToGameUnits(Float meter)
    Return Meter * meterUnits
EndFunction

Float Function ConvertGameUnitsToMeter(Float gameUnits)
    Return gameUnits / meterUnits
EndFunction

string Function getPlayerName(bool isStartOfSentence = True)
    if (repository.playerTrackingUsePCName)
        return PlayerRef.GetDisplayName()
    Elseif (isStartOfSentence)
        return "The player"
    Else
        return "the player"
    endif
EndFunction

Event OnPlayerLoadGame()
    conversation.RegisterForConversationEvents() ; Its own quest script never gets OnPlayerLoadGame
    bool isWithoutConversation = !conversation.IsRunning()
    If(!isWithoutConversation)
        conversation.EndAfterSaveLoad()
    endif
    ; If (MantellaMCMQuest.IsRunning() || MantellaMCMQuest.IsNotProperlyInitialised())
    ;     Debug.MessageBox("Detecting old version of Mantella in this save. MCM settings will be reset once.")
    ;     MantellaMCMQuest.Stop()
    ;     MantellaMCMQuest.Start()
    ;     MantellaMCMQuest.OnConfigInit()
    ;     repository.assignDefaultSettings(0,true)
    ; EndIf
    repository.RegisterHotkeys()
    RegisterForModEvent("SKSE_HTTP_OnHttpReplyReceived", "OnHttpReplyReceived")
    RegisterForModEvent("Mantella_VoiceClipsDone", "OnVoiceClipsDone")
    RequestQuestCheckList()
    SendVoiceClipsSaveLoaded()
    repository.SendHeardLinesSettings()
    WarnOldVanillaDialogue()
    WarnPapyrusUtilNotLoaded()
    RegisterForModEvent("Mantella_NpcInitiativeHotkey", "OnNpcInitiativeHotkey")
    RegisterForModEvent("Mantella_NpcEventHotkey", "OnNpcEventHotkey")
    RegisterForModEvent("Mantella_EventTest", "OnEventTest")
    RegisterForModEvent("Mantella_TalkTest", "OnTalkTest")
    RegisterForModEvent("Mantella_ActionTest", "OnActionTest")
    RegisterForModEvent("Mantella_HeardLinesTest", "OnHeardLinesTest")
    RegisterForModEvent("Mantella_StoryTest", "OnStoryTest")
    RegisterForModEvent(MantellaMeetings.CHANGED_EVENT(), "OnMeetingsChanged")
    if repository.heardLinesTestOnLoad != 0 ; A save the in-game test of Vanilla Dialogues made: it goes on with its next run
        float heardLinesRun = repository.heardLinesTestOnLoad as float
        repository.heardLinesTestOnLoad = 0
        SendModEvent("Mantella_HeardLinesTest", "", heardLinesRun)
    endIf
    if repository.storyTestOnLoad != 0 ; A save the in-game test of the player in World Stories made: it goes on with its next run
        float storyRun = repository.storyTestOnLoad as float
        repository.storyTestOnLoad = 0
        SendModEvent("Mantella_StoryTest", "", storyRun)
    endIf
    RegisterForModEvent(NPC_EVENT_BUILD_EVENT(), "OnNpcEventBuild")
    RegisterForModEvent(MantellaConversation.ROOM_SCAN_EVENT(), "OnRoomScan")
    RegisterForMenu("Loading Menu")
    MantellaKillEvents.Register(self) ; Again here, in case this save never ran OnInit with it, or the extender was only just installed
    _lastCell = PlayerRef.GetParentCell()
    _actorExtrasChecks = 0 ; Checked again with this load's SKSE_HTTP.dll
    _actorBatchChecks = 0
    ; Real time starts from 0 on every game launch, so times kept in the save would be in the future
    _initiativePending = false
    _eventPending = false
    _isSendingCheck = false ; In case the save was made during a check
    _lastInitiativeCheckTime = Utility.GetCurrentRealTime()
    _lastPlayerConversationTime = _lastInitiativeCheckTime
    _initiativeSentTime = _lastInitiativeCheckTime
    _eventSentTime = _lastInitiativeCheckTime
    _lastEventCheckTime = _lastInitiativeCheckTime
    _lastRadiantAttemptTime = _lastInitiativeCheckTime
    RegisterForSingleUpdate(tickSeconds)
    RememberHold(PlayerRef.GetCurrentLocation())
    ForgetStoryNews()
    MantellaStoryJournal journal = MantellaStoryJournal.Get()
    if journal
        journal.OnGameLoaded()
    endIf
    SendWorldStoriesDay(isWithoutConversation)
    MantellaMeetings meetings = MantellaMeetings.Get()
    if meetings
        meetings.OnGameLoaded()
    endIf
EndEvent

; Once per load, while the old Mantella Vanilla Dialogue plugin is still installed: Mantella now does its job
Function WarnOldVanillaDialogue()
    if repository.IsOldVanillaDialogueInstalled()
        Debug.MessageBox("The old Mantella Vanilla Dialogue mod is still installed. Mantella now does its job itself, so NPCs would hear every line twice. Please uninstall that mod.")
    endIf
EndFunction

; Once per load, while PapyrusUtil's DLL isn't loaded: then every search for people nearby finds nobody (Shout, NPC Events, NPC Initiative,
; the wheel's Companions), and nothing else says why. Mostly an old copy from another mod overwriting the right one (PapyrusUtil's
; Nexus page names Campfire and Simply Knock), which SKSE skips on a newer game. A function of an SKSE plugin that isn't loaded gives 0
Function WarnPapyrusUtilNotLoaded()
    if PapyrusUtil.GetVersion() <= 0
        Debug.MessageBox("Mantella: PapyrusUtil isn't working, so Mantella can't find the people around you. Install the PapyrusUtil file for your Skyrim version, and make sure no other mod (such as Campfire or Simply Knock) overwrites its PapyrusUtil.dll.")
    endIf
EndFunction

; Asks MantellaSoftware once for the quest tag checks. If it isn't running yet, the list comes with the first conversation's start reply instead
Function RequestQuestCheckList()
    if !repository.IsQuestChecksInstalled()
        return
    endIf
    MantellaConstants consts = conversation.mConsts
    int handle = SKSE_HTTP.createDictionary()
    SKSE_HTTP.setString(handle, consts.KEY_REQUESTTYPE, consts.KEY_REQUESTTYPE_QUESTCHECKLIST)
    SKSE_HTTP.sendLocalhostHttpRequest(handle, repository.HttpPort, consts.HTTP_ROUTE_MAIN)
EndFunction

; MantellaSoftware can't call the game: voice clip work waiting there (Prepare all voices on its Text-to-Speech page) comes with its
; next reply. Sent once when a save loads, so that work doesn't wait for the first conversation. Never on a timer
Function SendVoiceClipsSaveLoaded()
    if !repository.IsVoiceClipsInstalled()
        return
    endIf
    MantellaConstants consts = conversation.mConsts
    int handle = SKSE_HTTP.createDictionary()
    SKSE_HTTP.setString(handle, consts.KEY_REQUESTTYPE, consts.KEY_REQUESTTYPE_VOICECLIP_SAVELOADED)
    SKSE_HTTP.sendLocalhostHttpRequest(handle, repository.HttpPort, consts.HTTP_ROUTE_MAIN)
EndFunction

; Any reply can carry requests for voice clips, which the MantellaVoiceClips plugin copies from the game files in the background,
; and short notices about the voice service
Function HandleVoiceReplyParts(int handle, MantellaConstants consts)
    if SKSE_HTTP.hasKey(handle, consts.KEY_VOICECLIP_REQUESTS) && repository.IsVoiceClipsInstalled()
        string[] requests = SKSE_HTTP.getStringArray(handle, consts.KEY_VOICECLIP_REQUESTS)
        int i = 0
        while i < requests.Length
            MantellaVoiceClips.FetchClips(requests[i])
            i += 1
        endWhile
    endIf
    if SKSE_HTTP.hasKey(handle, consts.KEY_VOICE_NOTICES)
        string[] notices = SKSE_HTTP.getStringArray(handle, consts.KEY_VOICE_NOTICES)
        int i = 0
        while i < notices.Length
            Debug.Notification(notices[i])
            i += 1
        endWhile
    endIf
EndFunction

; The plugin copied a request's lines: MantellaSoftware takes them in
Event OnVoiceClipsDone(string eventName, string requestId, float clipCount, Form sender)
    MantellaConstants consts = conversation.mConsts
    int handle = SKSE_HTTP.createDictionary()
    SKSE_HTTP.setString(handle, consts.KEY_REQUESTTYPE, consts.KEY_REQUESTTYPE_VOICECLIP_DELIVERED)
    SKSE_HTTP.setString(handle, consts.KEY_VOICECLIP_REQUESTID, requestId)
    SKSE_HTTP.sendLocalhostHttpRequest(handle, repository.HttpPort, consts.HTTP_ROUTE_MAIN)
EndEvent

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;         World Stories       ;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

; MantellaSoftware writes the stories. The game only tells it once a day in the game, and when a save is loaded, which day it is and in
; which hold the player is, and answers its questions about people

Location[] _holds ; The nine holds and Solstheim (None without Dragonborn)
Location _lastHold ; Most of the open country belongs to no location, so the hold of the last place that has one counts

; The game calls this once a day, shortly after midnight, or right after waiting, sleeping or fast traveling past midnight
Event OnUpdateGameTime()
    SendWorldStoriesDay()
EndEvent

; Also sent while a conversation is running, as the stories go on meanwhile. MantellaSoftware never answers it with an error. It only fails
; if MantellaSoftware can't be reached, and then the conversation can't go on either (MantellaConversation.OnHttpErrorReceived ends it)
; isWithoutConversation: a save was loaded in which no conversation is running. MantellaSoftware may still know one from after that save, and
; nothing else tells it that it is over. For a save with a conversation, EndAfterSaveLoad does
Function SendWorldStoriesDay(bool isWithoutConversation = false)
    float gameTime = Utility.GetCurrentGameTime()
    int day = Math.Floor(gameTime)
    RegisterForSingleUpdateGameTime((day + 1 - gameTime) * 24.0 + 0.05) ; Replaces the one before
    MantellaConstants consts = conversation.mConsts
    int handle = SKSE_HTTP.createDictionary()
    SKSE_HTTP.setString(handle, consts.KEY_REQUESTTYPE, consts.KEY_REQUESTTYPE_WORLDSTORIES_DAY)
    string playerName = PlayerRef.GetDisplayName()
    SKSE_HTTP.setString(handle, consts.KEY_STARTCONVERSATION_WORLDID, playerName + repository.worldID)
    SKSE_HTTP.setString(handle, consts.KEY_WORLDSTORIES_PLAYERNAME, playerName)
    SKSE_HTTP.setInt(handle, consts.KEY_WORLDSTORIES_DAY, day)
    int holdId = 0
    if _lastHold
        holdId = _lastHold.GetFormID()
    endIf
    SKSE_HTTP.setInt(handle, consts.KEY_WORLDSTORIES_HOLD, holdId)
    SKSE_HTTP.setBool(handle, consts.KEY_WORLDSTORIES_NOCONVERSATION, isWithoutConversation)
    bool canMeet = MantellaMeetings.CanMeet()
    SKSE_HTTP.setBool(handle, consts.KEY_WORLDSTORIES_CANMEET, canMeet)
    SKSE_HTTP.setBool(handle, consts.KEY_WORLDSTORIES_CANCOMEANDWAIT, canMeet && repository.CanStoryPeopleCome())
    MantellaMeetings meetings = MantellaMeetings.Get()
    MantellaStoryJournal journal = MantellaStoryJournal.Get()
    SKSE_HTTP.setBool(handle, consts.KEY_WORLDSTORIES_HASWAITING, (meetings && meetings.IsStoryExpectingPlayer()) || (journal && journal.HasStories()))
    SKSE_HTTP.sendLocalhostHttpRequest(handle, repository.HttpPort, consts.HTTP_ROUTE_MAIN)
EndFunction

; The reply to the daily message, or to the answers before: MantellaSoftware asks about people, for the quest checks, or for nothing. It
; can also ask for the request for news, which has a reply of its own, and for the list of places. The reply to a question about one place comes here too
Function AnswerWorldStories(int questions, MantellaConstants consts)
    if SKSE_HTTP.hasKey(questions, consts.KEY_WORLDSTORIES_NEWSNUMBER)
        TakeStoryNews(questions, consts)
        return
    elseIf SKSE_HTTP.hasKey(questions, consts.KEY_WORLDSTORIES_PLACENUMBER)
        MantellaMeetings.Get().TakePlace(questions)
        return
    endIf
    if SKSE_HTTP.getBool(questions, consts.KEY_WORLDSTORIES_ASKNEWS, false)
        AskForStoryNews(consts)
    endIf
    if SKSE_HTTP.getBool(questions, consts.KEY_WORLDSTORIES_ASKPLACES, false)
        MantellaMeetings.Get().SendPlaces()
    endIf
    bool wantsQuests = SKSE_HTTP.getBool(questions, consts.KEY_WORLDSTORIES_ASKQUESTS, false)
    bool wantsPeople = SKSE_HTTP.hasKey(questions, consts.KEY_WORLDSTORIES_NAMES)
    if !wantsQuests && !wantsPeople
        return
    endIf
    int handle = SKSE_HTTP.createDictionary()
    SKSE_HTTP.setString(handle, consts.KEY_REQUESTTYPE, consts.KEY_REQUESTTYPE_WORLDSTORIES_ANSWERS)
    SKSE_HTTP.setString(handle, consts.KEY_STARTCONVERSATION_WORLDID, PlayerRef.GetDisplayName() + repository.worldID)
    SKSE_HTTP.setInt(handle, consts.KEY_WORLDSTORIES_DAY, Math.Floor(Utility.GetCurrentGameTime()))
    if repository.IsQuestChecksInstalled() ; Without the plugin, the message goes out without answers, so MantellaSoftware doesn't wait for them
        if wantsPeople
            string[] names = SKSE_HTTP.getStringArray(questions, consts.KEY_WORLDSTORIES_NAMES)
            string[] baseIds = SKSE_HTTP.getStringArray(questions, consts.KEY_WORLDSTORIES_BASEIDS)
            string[] refIds = SKSE_HTTP.getStringArray(questions, consts.KEY_WORLDSTORIES_REFIDS)
            string[] answers = MantellaQuestChecks.AskAboutPeople(names, baseIds, refIds, repository.giafac_Following)
            if answers && answers.Length == names.Length ; An older MantellaQuestChecks.dll gives none
                SKSE_HTTP.setStringArray(handle, consts.KEY_WORLDSTORIES_NAMES, names)
                SKSE_HTTP.setStringArray(handle, consts.KEY_WORLDSTORIES_BASEIDS, baseIds)
                SKSE_HTTP.setStringArray(handle, consts.KEY_WORLDSTORIES_REFIDS, refIds)
                SKSE_HTTP.setStringArray(handle, consts.KEY_WORLDSTORIES_ANSWERS, answers)
            endIf
        endIf
        if wantsQuests
            SKSE_HTTP.setString(handle, consts.KEY_QUESTCHECKS_VERSION, MantellaQuestChecks.GetListVersion())
            SKSE_HTTP.setFloatArray(handle, consts.KEY_QUESTCHECKS_RESULTS, MantellaQuestChecks.Evaluate())
        endIf
    endIf
    SKSE_HTTP.sendLocalhostHttpRequest(handle, repository.HttpPort, consts.HTTP_ROUTE_MAIN)
EndFunction

; People in the stories who want to talk to the player or wait for them. MantellaSoftware knows who they are. The game only shows its messages,
; lets the people walk up to the player in the town they live in, and lets them wait at a place (MantellaMeetings)

string[] _storyMessages ; Finished texts, shown in turns
int _nextStoryMessage = 0
bool _isStoryMessageDue = true ; Every second tick, so every ten seconds
string[] _storyNames ; Who wants to talk to the player, who has waited longest first. The three arrays are parallel
string[] _storyBaseIds
string[] _storyRefIds
int _storyNewsNumber = 0 ; Of the last request for news. Replies to earlier ones, also from before a save was loaded, are ignored
string _storyNewsId = "" ; The news the game has, so MantellaSoftware only answers once there is something else
bool _isWaitingForNews = false ; MantellaSoftware wants to be asked, so it also hears about new meetings
float _storyVisitDueAt = 0.0 ; When to look whether one of them can come, in real time. 0 for never. Looked for only once per arrival
float _storyVisitAt = -100.0 ; When somebody came last, in real time
Form[] _storyVisitors ; Who came to the player or talked to them on _storyVisitDay: each comes at most once a day
int _storyVisitDay = -1
ObjectReference _storyMarker ; Where somebody from further away is put, before they walk up
; For the in-game test (MantellaStoryTest)
string _lastStoryVisit = "" ; Who came last, or why nobody did
int _storyMessagesShown = 0

; Up to this distance people walk up to the player from where they are, in meters. Whoever is further away, or in a building, is put near the
; player first
float Function STORY_VISIT_DISTANCE() global
    return 30.0
EndFunction

; A save was loaded: MantellaSoftware sends again what belongs to this save
Function ForgetStoryNews()
    _storyMessages = _noCheckStrings
    _storyNames = _noCheckStrings
    _storyBaseIds = _noCheckStrings
    _storyRefIds = _noCheckStrings
    _storyNewsId = ""
    _storyNewsNumber = Utility.RandomInt(1, 1000000000)
    _isWaitingForNews = false
    _storyVisitDueAt = 0.0
    _storyVisitAt = -100.0 ; Real time starts from 0 on every game launch
EndFunction

; MantellaSoftware keeps this request until there is something new for the game, however long that takes. So nothing is asked at intervals.
; A newer request takes the place of the one before. It also says who can wait for the player where, and what was agreed on with MeetAt
Function AskForStoryNews(MantellaConstants consts)
    _storyNewsNumber += 1
    int number = _storyNewsNumber
    _isWaitingForNews = true
    int handle = SKSE_HTTP.createDictionary()
    SKSE_HTTP.setString(handle, consts.KEY_REQUESTTYPE, consts.KEY_REQUESTTYPE_WORLDSTORIES_NEWS)
    SKSE_HTTP.setString(handle, consts.KEY_STARTCONVERSATION_WORLDID, PlayerRef.GetDisplayName() + repository.worldID)
    SKSE_HTTP.setInt(handle, consts.KEY_WORLDSTORIES_NEWSNUMBER, number)
    SKSE_HTTP.setString(handle, consts.KEY_WORLDSTORIES_NEWSID, _storyNewsId)
    MantellaMeetings meetings = MantellaMeetings.Get()
    if meetings
        meetings.AddToNewsRequest(handle)
    endIf
    if number == _storyNewsNumber ; Else another one was begun meanwhile. This one would take its place, and nobody waits for its answer
        SKSE_HTTP.sendLocalhostHttpRequest(handle, repository.HttpPort, consts.HTTP_ROUTE_MAIN)
    endIf
EndFunction

; From MantellaMeetings: something was agreed on with MeetAt or is over, or somebody who should wait because of a story can't
Event OnMeetingsChanged(string eventName, string strArg, float numArg, Form sender)
    if _isWaitingForNews
        AskForStoryNews(conversation.mConsts)
    endIf
EndEvent

Function TakeStoryNews(int news, MantellaConstants consts)
    if SKSE_HTTP.getInt(news, consts.KEY_WORLDSTORIES_NEWSNUMBER, 0) != _storyNewsNumber
        return
    endIf
    string[] namesBefore = _storyNames
    string[] messages
    string[] names
    string[] baseIds
    string[] refIds
    if SKSE_HTTP.hasKey(news, consts.KEY_WORLDSTORIES_MESSAGES)
        messages = SKSE_HTTP.getStringArray(news, consts.KEY_WORLDSTORIES_MESSAGES)
    endIf
    if SKSE_HTTP.hasKey(news, consts.KEY_WORLDSTORIES_NAMES)
        names = SKSE_HTTP.getStringArray(news, consts.KEY_WORLDSTORIES_NAMES)
        baseIds = SKSE_HTTP.getStringArray(news, consts.KEY_WORLDSTORIES_BASEIDS)
        refIds = SKSE_HTTP.getStringArray(news, consts.KEY_WORLDSTORIES_REFIDS)
    endIf
    MantellaMeetings meetings = MantellaMeetings.Get()
    if meetings
        meetings.TakeStoryPeople(news) ; Before the ID, which says that the game has all of these news
    endIf
    MantellaStoryJournal journal = MantellaStoryJournal.Get()
    if journal
        journal.TakeNews(news)
    endIf
    _storyNewsId = SKSE_HTTP.getString(news, consts.KEY_WORLDSTORIES_NEWSID, "")
    _storyMessages = messages
    _isStoryMessageDue = true
    _storyNames = names
    _storyBaseIds = baseIds
    _storyRefIds = refIds
    if IsSomebodyNew(names, namesBefore) ; The player may be in their town already. Not after somebody was only taken off the list
        _storyVisitDueAt = Utility.GetCurrentRealTime()
    endIf
    if SKSE_HTTP.getBool(news, consts.KEY_WORLDSTORIES_ASKNEWS, false)
        AskForStoryNews(consts) ; This also lets those wait who should now
    else
        _isWaitingForNews = false
        if meetings
            meetings.WaitForStoryPeople() ; Mostly nobody any more, such as after World Stories was turned off
        endIf
    endIf
    if journal
        journal.Work() ; Last, as it can take a while
    endIf
EndFunction

bool Function IsSomebodyNew(string[] names, string[] namesBefore)
    int i = 0
    while names && i < names.Length
        if !namesBefore || namesBefore.Find(names[i]) < 0
            return true
        endIf
        i += 1
    endWhile
    return false
EndFunction

bool Function DoesSomebodyWantToCome()
    return HowManyWantToCome() > 0
EndFunction

int Function HowManyWantToCome()
    if !_storyNames
        return 0
    endIf
    return _storyNames.Length
EndFunction

string Function FirstStoryMessage()
    if !_storyMessages || _storyMessages.Length == 0
        return ""
    endIf
    return _storyMessages[0]
EndFunction

; For the in-game test (MantellaStoryWaitTest)
string Function AllStoryMessages()
    string text = FirstStoryMessage()
    int i = 1
    while text != "" && i < _storyMessages.Length
        text += " " + _storyMessages[i]
        i += 1
    endWhile
    return text
EndFunction

int Function StoryMessagesShown()
    return _storyMessagesShown
EndFunction

string Function LastStoryVisit()
    return _lastStoryVisit
EndFunction

; Run on every tick. Shows the next message on every second one. Not during a conversation, whose own messages are in the same corner, or
; in a fight
Function ShowStoryMessage()
    if !_storyMessages || _storyMessages.Length == 0
        return
    elseIf !_isStoryMessageDue
        _isStoryMessageDue = true
        return
    elseIf repository.hideStoryMessages || conversation.IsRunning() || PlayerRef.IsInCombat()
        return
    endIf
    _isStoryMessageDue = false
    if _nextStoryMessage >= _storyMessages.Length
        _nextStoryMessage = 0
    endIf
    Debug.Notification(_storyMessages[_nextStoryMessage])
    _nextStoryMessage += 1
    _storyMessagesShown += 1
EndFunction

Function StartStoryVisitDay()
    int day = Math.Floor(Utility.GetCurrentGameTime())
    if day != _storyVisitDay || !_storyVisitors
        _storyVisitDay = day
        _storyVisitors = Utility.CreateFormArray(0)
    endIf
EndFunction

Function RememberStoryVisitor(Form person)
    if _storyVisitors.Find(person) < 0
        _storyVisitors = Utility.ResizeFormArray(_storyVisitors, _storyVisitors.Length + 1)
        int last = _storyVisitors.Length - 1
        _storyVisitors[last] = person
    endIf
EndFunction

; Run on every tick of a conversation with the player. Whoever is in it talks to them now, so they don't come once it is over, while
; MantellaSoftware still saves it. One call to the game, and none while nobody wants to talk to the player
Function RememberWhoTalksToPlayer()
    if !DoesSomebodyWantToCome()
        return
    endIf
    StartStoryVisitDay()
    Form[] people = conversation.Participants.ToArray()
    int i = 0
    while people && i < people.Length
        if people[i]
            RememberStoryVisitor(people[i])
        endIf
        i += 1
    endWhile
EndFunction

; Somebody from a story walks up to the player and starts a conversation, if one of them is around in the town they live in and free to
; talk. Returns true if somebody comes. Waits while the player can't be approached, such as while sneaking: then the next tick tries again
bool Function TryStoryVisit()
    if _isSendingCheck ; Not at the same time as a check of NPC Initiative or NPC Events. The next tick tries again
        return false
    endIf
    _isSendingCheck = true
    bool isComing = StartStoryVisit()
    _isSendingCheck = false
    return isComing
EndFunction

bool Function StartStoryVisit()
    if !DoesSomebodyWantToCome()
        _storyVisitDueAt = 0.0
        return false
    elseIf !CanPlayerBeApproached()
        return false
    endIf
    _storyVisitDueAt = 0.0
    if _isTimingOn
        ClearTimings() ; Steps from before aren't about this start
    endIf
    float startedAt = TimingNow()
    _lastStoryVisit = "nobody is around"
    float distance = ConvertMeterToGameUnits(STORY_VISIT_DISTANCE())
    if repository.CanStoryPeopleComeFromAfar()
        distance = 0.0 ; Everybody from the town the player is in
    endIf
    Actor[] people = MantellaQuestChecks.FindWhoCanCome(_storyNames, _storyBaseIds, _storyRefIds, repository.giafac_Following, distance)
    if !people || people.Length == 0
        return false
    endIf
    StartStoryVisitDay()
    string[] reasons = MantellaActorChecks.UnavailableReasons(people)
    MantellaMeetings meetings = MantellaMeetings.Get()
    Actor visitor = None
    int i = 0
    while i < people.Length && !visitor
        if _storyVisitors.Find(people[i]) >= 0
            _lastStoryVisit = "came today already"
        elseIf meetings && meetings.SpotOf(people[i]) ; The player has come to them
            _lastStoryVisit = "waits here"
        elseIf reasons[i] != ""
            _lastStoryVisit = reasons[i]
        else
            visitor = people[i]
        endIf
        i += 1
    endWhile
    if !visitor || !CanPlayerBeApproached()
        return false
    endIf
    if distance == 0.0 && (!visitor.Is3DLoaded() || PlayerRef.GetDistance(visitor) > ConvertMeterToGameUnits(STORY_VISIT_DISTANCE())) && !PutNearPlayer(visitor)
        _lastStoryVisit = "no spot to come from"
        return false
    endIf
    RememberStoryVisitor(visitor)
    _storyVisitAt = Utility.GetCurrentRealTime()
    _lastStoryVisit = visitor.GetDisplayName()
    StartApproach(visitor, _noRoomForms, _noRoomInts, true, startedAt, MsSince(startedAt))
    return true
EndFunction

; Puts somebody from the other end of the town where the player doesn't see them appear. False if there is no such spot
bool Function PutNearPlayer(Actor person)
    float[] spot = MantellaQuestChecks.FindHiddenSpot()
    if !spot || spot.Length < 4
        return false
    endIf
    if !_storyMarker
        _storyMarker = PlayerRef.PlaceAtMe(Game.GetFormFromFile(0x00000034, "Skyrim.esm"), 1, true) ; XMarkerHeading
    endIf
    MantellaMeetings.MoveMarker(_storyMarker, PlayerRef, spot, 0)
    person.MoveTo(_storyMarker)
    int tries = 0
    while !person.Is3DLoaded() && tries < 30
        Utility.Wait(0.1)
        tries += 1
    endWhile
    return person.Is3DLoaded()
EndFunction

; The NPC walks up to the player and starts a conversation: picked by NPC Initiative, or because of their story (isFromStory).
; builtActors, builtHandles: the actor settings that are built already, so the start doesn't build them again
; startedAt, checkMs: for the Timings log
Function StartApproach(Actor npc, Form[] builtActors, int[] builtHandles, bool isFromStory, float startedAt, int checkMs)
    Actor[] actors = new Actor[2]
    actors[0] = PlayerRef
    actors[1] = npc
    float questStartedAt = TimingNow()
    conversation.Start()
    conversation.SetNpcInitiative()
    if isFromStory
        conversation.SetStoryVisit()
    endIf
    conversation.SetNpcInitiativeBuilt(builtActors, builtHandles)
    if _isTimingOn ; Kept for the start request: StartConversation keeps the steps of NPC Initiative's answer
        if isFromStory
            AddTiming("Somebody from a story comes: getting ready to start", MsSince(startedAt))
        else
            AddTiming("NPC Initiative's answer: getting ready to start", MsSince(startedAt))
        endIf
        AddTiming("- checking whether they can still approach", checkMs)
        AddTiming("- starting the conversation quest", MsSince(questStartedAt))
    endIf
    conversation.StartConversation(actors)
EndFunction

; The player has arrived somewhere. Somebody who wants to talk to them because of a story comes first, and then NPC Initiative looks.
; Asks and sends nothing if neither is wanted. One arrival can run this twice, for the location and for the loading screen
Function LookWhoComesOnArrival()
    float settleDelay = repository.npcInitiativeSettleDelay
    bool canStoryPersonCome = DoesSomebodyWantToCome() && Utility.GetCurrentRealTime() - _storyVisitAt >= 20.0 ; Else somebody has just come
    if canStoryPersonCome ; Also during a conversation: then they come once it is over
        _storyVisitDueAt = Utility.GetCurrentRealTime() + settleDelay
    endIf
    bool canInitiative = repository.npcInitiativeEnabled && repository.npcInitiativeOnLocationChange
    if (!canStoryPersonCome && !canInitiative) || conversation.IsRunning()
        return
    endIf
    Utility.Wait(settleDelay) ; Lets the NPCs of the new place load
    if canStoryPersonCome && _storyVisitDueAt > 0.0 && TryStoryVisit()
        return
    endIf
    if canInitiative
        TryNpcInitiative()
    endIf
EndFunction

; The nine holds and Solstheim, which is None without Dragonborn
Location[] Function FindHolds() global
    Location[] holds = new Location[10]
    holds[0] = Game.GetFormFromFile(0x016772, "Skyrim.esm") as Location ; Whiterun
    holds[1] = Game.GetFormFromFile(0x016770, "Skyrim.esm") as Location ; Haafingar
    holds[2] = Game.GetFormFromFile(0x01676F, "Skyrim.esm") as Location ; Falkreath
    holds[3] = Game.GetFormFromFile(0x01676E, "Skyrim.esm") as Location ; Hjaalmarch
    holds[4] = Game.GetFormFromFile(0x01676D, "Skyrim.esm") as Location ; The Pale
    holds[5] = Game.GetFormFromFile(0x01676C, "Skyrim.esm") as Location ; The Rift
    holds[6] = Game.GetFormFromFile(0x01676B, "Skyrim.esm") as Location ; Winterhold
    holds[7] = Game.GetFormFromFile(0x01676A, "Skyrim.esm") as Location ; Eastmarch
    holds[8] = Game.GetFormFromFile(0x016769, "Skyrim.esm") as Location ; The Reach
    holds[9] = Game.GetFormFromFile(0x016E2A, "Dragonborn.esm") as Location ; Solstheim
    return holds
EndFunction

; Remembers the hold a place belongs to. Keeps the one before for a place that belongs to none, and in open country (None)
Function RememberHold(Location place)
    if !place || (_lastHold && (place == _lastHold || _lastHold.IsChild(place)))
        return ; Mostly the same hold as before, so this is one call to the game
    endIf
    if !_holds || _holds.Length != 10
        _holds = FindHolds()
    endIf
    int i = 0
    while i < _holds.Length
        Location hold = _holds[i]
        if hold && (place == hold || hold.IsChild(place)) ; Not place.GetParent(): SKSE lists it, but the game doesn't have it
            _lastHold = hold
            return
        endIf
        i += 1
    endWhile
EndFunction

; NPC Initiative, NPC Events and radiant conversations share the one conversation slot. Each has its own frequency, checked on a short tick.
; Only one of them starts per tick, and nothing starts while a check waits for the server
float tickSeconds = 5.0
float _lastRadiantAttemptTime = 0.0

Actor[] Function ScanNearbyActors()
    MantellaNearbyActors.start()

    Actor[] nearbyActors = new Actor[5]
    
    if (NearbyActor1.GetReference() as Actor)
        nearbyActors[0] = NearbyActor1.GetReference() as Actor
        if (NearbyActor2.GetReference() as Actor)
            nearbyActors[1] = NearbyActor2.GetReference() as Actor
            if (NearbyActor3.GetReference() as Actor)
                nearbyActors[2] = NearbyActor3.GetReference() as Actor
                if (NearbyActor4.GetReference() as Actor)
                    nearbyActors[3] = NearbyActor4.GetReference() as Actor
                    if (NearbyActor5.GetReference() as Actor)
                        nearbyActors[4] = NearbyActor5.GetReference() as Actor
                    endIf
                endIf
            endIf
        endIf
    endIf
    
    MantellaNearbyActors.stop()
    
    return nearbyActors
EndFunction

event OnUpdate()
    if repository.eventTestRun != 0 ; Set from the console by the in-game test's batch file
        repository.eventTestRun = 0
        SendModEvent("Mantella_EventTest") ; Runs on its own thread, so the ticks go on during the test
    endIf
    if repository.talkTestRun != 0 ; Set from the console by the in-game test of the talk settings
        repository.talkTestRun = 0
        SendModEvent("Mantella_TalkTest")
    endIf
    if repository.actionTestRun != 0 ; Set from the console by the in-game test of the NPC actions: 1, or 2 with Advanced Actions on, 3 or 4 for other mods' actions
        float testRun = repository.actionTestRun as float
        repository.actionTestRun = 0
        SendModEvent("Mantella_ActionTest", "", testRun)
    endIf
    if repository.heardLinesTestRun != 0 ; Set from the console by the in-game test of Vanilla Dialogues
        float heardLinesRun = repository.heardLinesTestRun as float
        repository.heardLinesTestRun = 0
        SendModEvent("Mantella_HeardLinesTest", "", heardLinesRun)
    endIf
    if repository.storyTestRun != 0 ; Set from the console by the in-game test of the player in World Stories
        float storyRun = repository.storyTestRun as float
        repository.storyTestRun = 0
        SendModEvent("Mantella_StoryTest", "", storyRun)
    endIf
    ShowStoryMessage()
    float now = Utility.GetCurrentRealTime()
    if conversation.IsRunning()
        if conversation.IsPlayerInConversation()
            _lastPlayerConversationTime = now
            RememberWhoTalksToPlayer()
        endIf
        if conversation.IsNpcEvent() && !conversation.IsEnding() ; Saving the memories can take longer than a tick
            MonitorNpcEvent()
        endIf
        if conversation.IsShouting() && !conversation.IsEnding()
            conversation.RefreshShoutNearby(true) ; Who can join now. NPC Events run in Shout too
        endIf
        if !conversation.IsEnding()
            conversation.RefreshStaleActors() ; Who was kept, not built again, by the last join or leave
        endIf
    elseIf _storyVisitDueAt > 0.0 && now >= _storyVisitDueAt && TryStoryVisit()
        ; Somebody who wants to talk to the player because of a story
    elseIf IsCheckPending(now)
        ; The check's result may start a conversation
    elseIf repository.npcInitiativeEnabled && repository.npcInitiativeIdleMinutes > 0 && now - _lastPlayerConversationTime >= repository.npcInitiativeIdleMinutes * 60 && TryNpcInitiative()
        ; Checked first, as it is aimed at the player
    elseIf repository.npcEventEnabled && TryNpcEvent()
        ; Sent only once its frequency allows
    elseIf repository.radiantEnabled && now - _lastRadiantAttemptTime >= repository.radiantFrequency
        _lastRadiantAttemptTime = now
        TryRadiantConversation()
    endIf
    RegisterForSingleUpdate(tickSeconds)
endEvent

Function TryRadiantConversation()
    ;MantellaActorList taken from this tutorial:
    ;http://skyrimmw.weebly.com/skyrim-modding/detecting-nearby-actors-skyrim-modding-tutorial
    MantellaActorPicker.start()

    ; if both actors found
    if (PotentialActor1.GetReference() as Actor) && (PotentialActor2.GetReference() as Actor)
        Actor Actor1 = PotentialActor1.GetReference() as Actor
        Actor Actor2 = PotentialActor2.GetReference() as Actor

        float distanceToClosestActor = PlayerRef.GetDistance(Actor1)
        float maxDistance = ConvertMeterToGameUnits(repository.radiantDistance)
        if distanceToClosestActor <= maxDistance
            String Actor1Name = Actor1.getdisplayname()
            String Actor2Name = Actor2.getdisplayname()
            float distanceBetweenActors = Actor1.GetDistance(Actor2)

            ;TODO: make distanceBetweenActors customisable
            if (distanceBetweenActors <= 1000)
                ;have spell casted on Actor 1 by Actor 2
                MantellaSpell.Cast(Actor2 as ObjectReference, Actor1 as ObjectReference)
            elseif(repository.showRadiantDialogueMessages)
                Debug.Notification("Radiant dialogue attempted. No NPCs available")
            endIf
        elseif(repository.showRadiantDialogueMessages)
            Debug.Notification("Radiant dialogue attempted. NPCs too far away at " + ConvertGameUnitsToMeter(distanceToClosestActor) + " meters")
            Debug.Notification("Max distance set to " + repository.radiantDistance + "m in Mantella MCM")
        endIf
    elseif(repository.showRadiantDialogueMessages)
        Debug.Notification("Radiant dialogue attempted. No NPCs available")
    endIf

    MantellaActorPicker.stop()
EndFunction


;All the event listeners  below have 'if' clauses added after Mantella 0.9.2 (except ondying)
Event OnItemAdded(Form akBaseItem, int aiItemCount, ObjectReference akItemReference, ObjectReference akSourceContainer)
    if repository.playerTrackingOnItemAdded
        string itemName = akBaseItem.GetName()
        string itemCount = ""
        if itemName == "gold" ; only count the number of items if it is gold
            itemCount = aiItemCount+" "
        endIf
        string sourceName = ""
        if akSourceContainer != None ; if the source container is a container, not an actor
            sourceName = " from " + akSourceContainer.getdisplayname()
        endif
        string itemPickedUpMessage = getPlayerName() + " picked up / took " + itemCount + itemName + sourceName
        if itemName != "Iron Arrow" ; Papyrus hallucinates iron arrows
            ;Debug.MessageBox(itemPickedUpMessage)
            AddIngameEventToConversation(itemPickedUpMessage)
        endIf
    endif
EndEvent


Event OnItemRemoved(Form akBaseItem, int aiItemCount, ObjectReference akItemReference, ObjectReference akDestContainer)
    if Repository.playerTrackingOnItemRemoved
        string itemName = akBaseItem.GetName()
        string itemCount = ""
        if itemName == "gold" ; only count the number of items if it is gold
            itemCount = aiItemCount + " "
        endIf
        string destName = ""
        if akDestContainer != None
            destName = " in/on/to " + akDestContainer.getdisplayname()
        endif
        string itemDroppedMessage = getPlayerName() + " dropped/gave " + itemCount + itemName + destName
        if itemName != "Iron Arrow" ; Papyrus hallucinates iron arrows
            ;Debug.MessageBox(itemDroppedMessage)
            AddIngameEventToConversation(itemDroppedMessage)
        endIf
    endif
endEvent


Event OnSpellCast(Form akSpell)
    if (repository.playerTrackingOnSpellCast) 
        string spellCast = (akSpell as form).getname()
        if spellCast 
            if (spellCast != "Mantella") && (spellCast != "Mantella Remove NPC") && (spellCast != "Mantella End Conversation")
                ;Debug.Notification("The player cast the spell "+ spellCast)
                AddIngameEventToConversation(getPlayerName() + " cast the spell / consumed " + spellCast , true)
            endIf
        endIf
    endif
endEvent


; Heals and buffs also count as a hit in the game. They are worded as "used ... on", so they don't read like an attack.
; Mantella merges the events by these wordings (ingame_event_tidy.py), so keep them in sync
bool Function IsFriendlySpell(Form akSource)
    Spell sourceSpell = akSource as Spell
    return sourceSpell && !sourceSpell.IsHostile()
EndFunction

Event OnHit(ObjectReference akAggressor, Form akSource, Projectile akProjectile, bool abPowerAttack, bool abSneakAttack, bool abBashAttack, bool abHitBlocked)
    if repository.playerTrackingOnHit
        string aggressor = akAggressor.getdisplayname()
        string hitSource = akSource.getname()

        ; Continuous spells hit very frequently, so repeats are limited by the event repeat cooldown
        if (hitSource != "Mantella") && (hitSource != "Mantella Remove NPC") && (hitSource != "Mantella End Conversation")
            if (aggressor == "None") || (aggressor == "")
                AddIngameEventToConversation(getPlayerName() + " took damage.", true)
            elseif (hitSource == "None") || (hitSource == "")
                ;Debug.MessageBox(aggressor + " punched the player.")
                AddIngameEventToConversation(aggressor + " punched " + getPlayerName(False) + " .", true)
            elseif IsFriendlySpell(akSource)
                AddIngameEventToConversation(aggressor + " used " + hitSource + " on " + getPlayerName(False), true)
            else
                ;Debug.MessageBox(aggressor + " hit the player with " + hitSource)
                AddIngameEventToConversation(aggressor + " hit " + getPlayerName(False) + " with " + hitSource, true)
            endIf
        endIf
    endif
EndEvent


Event OnLocationChange(Location akOldLoc, Location akNewLoc)
    ; check if radiant dialogue is playing, and end conversation if the player leaves the area
    If (conversation.IsRunning() && !conversation.IsPlayerInConversation())
        conversation.EndConversation()
    elseIf repository.playerTrackingOnLocationChange
        string _location = (akNewLoc as Form).GetName()
        if _location == ""
            _location = "Skyrim"
        endIf
        AddIngameEventToConversation("The location is now " + _location)
    endIf
    RememberHold(akNewLoc)
    LookWhoComesOnArrival()
endEvent


; Rooms behind a load door are often separate cells of the same location, so OnLocationChange doesn't fire when entering them.
; A loading screen that ends in a new cell counts as a location change for NPC Initiative and for people from World Stories.
; When OnLocationChange also fires, the first check to run makes the other wait for the min time between checks
Cell _lastCell
Event OnMenuClose(String menuName)
    if menuName != "Loading Menu"
        return
    endIf
    Cell newCell = PlayerRef.GetParentCell()
    if newCell == _lastCell
        return
    endIf
    _lastCell = newCell
    LookWhoComesOnArrival()
EndEvent


Event OnObjectEquipped(Form akBaseObject, ObjectReference akReference)
    if repository.playerTrackingOnObjectEquipped
        string itemEquipped = akBaseObject.getname()

        if (itemEquipped != "Mantella") && (itemEquipped != "Mantella Remove NPC") && (itemEquipped != "Mantella End Conversation")
            ;Debug.MessageBox("The player equipped " + itemEquipped)
            AddIngameEventToConversation(getPlayerName() + " equipped " + itemEquipped)
        endIf
    endif
endEvent


Event OnObjectUnequipped(Form akBaseObject, ObjectReference akReference)
    if repository.playerTrackingOnObjectUnequipped
        string itemUnequipped = akBaseObject.getname()

        if (itemUnequipped != "Mantella") && (itemUnequipped != "Mantella Remove NPC") && (itemUnequipped != "Mantella End Conversation")
            ;Debug.MessageBox("The player unequipped " + itemUnequipped)
            AddIngameEventToConversation(getPlayerName() + " unequipped " + itemUnequipped )
        endIf
    endif
endEvent


Event OnPlayerBowShot(Weapon akWeapon, Ammo akAmmo, float afPower, bool abSunGazing)
    if repository.playerTrackingOnPlayerBowShot
        ;Debug.MessageBox("The player fired an arrow.")
        AddIngameEventToConversation(getPlayerName() + " fired an arrow.", true)
    endif
endEvent


Event OnSit(ObjectReference akFurniture)
    if repository.playerTrackingOnSit
        ; Debug.MessageBox("playerTrackingOnSit is true")
        String furnitureName = akFurniture.getbaseobject().getname()
        AddIngameEventToConversation(getPlayerName() + " rested on / used a(n) "+furnitureName)
    endif
endEvent


Event OnGetUp(ObjectReference akFurniture)
    if repository.playerTrackingOnGetUp
        ;Debug.MessageBox("The player stood up.")
        String furnitureName = akFurniture.getbaseobject().getname()
        AddIngameEventToConversation(getPlayerName() + " stood up from a(n) "+furnitureName)
    endif
EndEvent


Event OnDying(Actor akKiller)
    If (conversation.IsRunning())
        conversation.EndConversation()
    EndIf
EndEvent


; Who landed the killing blow on an enemy. The OnDying handlers only cover the player and the conversation's own participants,
; so without this nobody learns that a follower finally brought down the dragon the whole party was fighting.
; Sent by powerofthree's Papyrus Extender, which is an OPTIONAL requirement: without it this event never arrives and nothing
; else changes. MantellaKillEvents holds every mention of the extender, so this script loads fine when it isn't installed.
; Mantella merges these lines by this wording (ingame_event_tidy.py), so keep them in sync
Event OnActorKilled(Actor akVictim, Actor akKiller)
    If (!akVictim || !akKiller || !conversation.IsRunning())
        return
    EndIf
    ; A downed follower is not a kill: essential and protected NPCs bleed out and get back up. Essential ones can never die,
    ; and the others are only passed over while they are bleeding out without being dead yet.
    ; IsDead() alone can't be trusted here (it isn't reliably set yet when the kill is reported), and IsBleedingOut() alone
    ; would throw away the real deaths that pass through bleedout first, which is how dragons and 'no bleedout recovery' NPCs die
    If (akVictim.IsEssential() || (akVictim.IsBleedingOut() && !akVictim.IsDead()))
        return
    EndIf
    ; Only a kill by someone in the conversation is worth a line, or a big fight nearby would fill the events with strangers.
    ; A participant's own death is already reported by the OnDying handlers, so it is left out here.
    ; Note that OnDying takes the dead one out of the conversation, so if it ran first this event no longer sees them as a
    ; participant and reports the death a second time. The sentence below is worded exactly as OnDying words it, which lets
    ; Mantella merge the two into one line (ingame_event_tidy.py). Keep the two wordings identical
    If (!conversation.Participants.HasForm(akKiller) || conversation.Participants.HasForm(akVictim))
        return
    EndIf
    String victimName = akVictim.GetDisplayName()
    If (victimName == "")
        return
    EndIf
    String killerName = akKiller.GetDisplayName()
    If (akKiller == PlayerRef)
        killerName = getPlayerName(False)
    EndIf
    ; With a cooldown: a death can be reported twice, and one fight often kills several enemies with the same name
    AddIngameEventToConversation(victimName + " was killed by " + killerName, true)
EndEvent


;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;        NPC Initiative       ;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; A nearby NPC who has a reason to talk to the player walks up and starts a conversation.
; Mantella's server decides who (if anyone) that is.

float _lastInitiativeCheckTime = 0.0
float _lastPlayerConversationTime = 0.0
float _initiativeSentTime = 0.0
bool _initiativePending = false
bool _isInitiativeManual = false ; The pending check was started with the hotkey or the wheel, so the player hears back when nobody comes
Actor[] _initiativeCandidates
int _initiativeCandidateCount = 0
int[] _initiativeHandles ; The actor settings the check built and sent: the player's first, then each candidate's. The start uses the chosen one's
int[] _initiativeCandidateIds ; Their reference ids, as the check sent them (in their actor settings), so the answer finds the chosen one without asking each for theirs
string[] _noCheckStrings ; Never assigned, so always None: the lists of a check are cleared with these
int[] _noCheckInts
float initiativePendingTimeout = 30.0 ; Seconds. An error reply can't be told apart from other requests' errors, so a lost reply times out
bool _isSendingCheck = false ; Shared by NPC Initiative and NPC Events, so only one check is sent at a time

; The hotkey (and Approach on the wheel) checks right away, even when a check ran recently or NPC Initiative is off,
; like the NPC Event hotkey. Enabled only controls the automatic checks
Event OnNpcInitiativeHotkey(string eventName, string strArg, float numArg, Form sender)
    if TryNpcInitiative(true)
        if !repository.showNpcInitiativeMessages ; Otherwise the check already named the NPCs it considers
            Debug.Notification("NPC Initiative: checking nearby NPCs")
        endIf
    else
        Debug.Notification("NPC Initiative: can't check right now")
    endIf
EndEvent

; Returns true if a check was sent to the server
bool Function TryNpcInitiative(bool isManual = false)
    ; Calls into other scripts let other events run, so a location change and the idle timer could otherwise check at the same time.
    ; Nothing may call another script between this test and the set
    if _isSendingCheck
        return false
    endIf
    _isSendingCheck = true
    bool hasSent = RunNpcInitiativeCheck(isManual)
    _isSendingCheck = false
    return hasSent
EndFunction

bool Function RunNpcInitiativeCheck(bool isManual)
    if (!repository.npcInitiativeEnabled && !isManual) || conversation.IsRunning()
        return false
    endIf
    float now = Utility.GetCurrentRealTime()
    if IsCheckPending(now)
        return false
    endIf
    if (!isManual && now - _lastInitiativeCheckTime < repository.npcInitiativeMinInterval) || !CanPlayerBeApproached()
        return false
    endIf
    _lastInitiativeCheckTime = now
    if _isTimingOn
        ClearTimings() ; Steps from before, such as a check that found nobody, aren't about this check
    endIf
    float startedAt = TimingNow()

    FindInitiativeCandidates()
    int searchMs = MsSince(startedAt)
    if _initiativeCandidateCount == 0
        if repository.showNpcInitiativeMessages
            Debug.Notification("NPC Initiative: no NPCs nearby")
        endIf
        return false
    endIf

    MantellaConstants consts = conversation.mConsts
    int handle = SKSE_HTTP.createDictionary()
    SKSE_HTTP.setString(handle, consts.KEY_REQUESTTYPE, consts.KEY_REQUESTTYPE_NPCINITIATIVE)
    SKSE_HTTP.setString(handle, consts.KEY_STARTCONVERSATION_WORLDID, PlayerRef.GetDisplayName() + repository.worldID)
    if isManual && repository.npcInitiativeHotkeySkipsThreshold
        SKSE_HTTP.setBool(handle, consts.KEY_NPCINITIATIVE_SKIPTHRESHOLD, true)
    endIf

    float buildStartedAt = TimingNow()
    int[] ids = Utility.CreateIntArray(_initiativeCandidateCount)
    ; Everyone in one call to the game with a new SKSE_HTTP.dll (BuildActorSettings): the player first, then the candidates
    Actor[] people = PapyrusUtil.ActorArray(_initiativeCandidateCount + 1)
    people[0] = PlayerRef
    int i = 0
    while i < _initiativeCandidateCount
        people[i + 1] = _initiativeCandidates[i]
        i += 1
    endWhile
    int[] actorHandles = conversation.BuildActorSettings(people)
    i = 0
    while i < _initiativeCandidateCount
        int built = actorHandles[i + 1]
        ; The id MantellaSoftware sends back for the one it picks is the one in their actor settings. Read from there, it costs no call to the game
        ids[i] = SKSE_HTTP.getInt(built, consts.KEY_ACTOR_REFID, 0)
        if ids[i] == 0
            ids[i] = (_initiativeCandidates[i] as Form).GetFormID()
        endIf
        i += 1
    endWhile
    _initiativeCandidateIds = ids
    _initiativeHandles = actorHandles
    SKSE_HTTP.setNestedDictionariesArray(handle, consts.KEY_ACTORS, actorHandles)
    int buildMs = MsSince(buildStartedAt)
    string candidateNames = ""
    if repository.showNpcInitiativeMessages ; Their names are only for the note
        candidateNames = NamesForNote(FirstActors(_initiativeCandidates, _initiativeCandidateCount))
    endIf

    float contextStartedAt = TimingNow()
    int contextHandle = SKSE_HTTP.createDictionary()
    SKSE_HTTP.setString(contextHandle, consts.KEY_CONTEXT_LOCATION, CurrentLocationName())
    AddCheckWeatherAndHour(contextHandle, false)
    SKSE_HTTP.setNestedDictionary(handle, consts.KEY_CONTEXT, contextHandle)
    int contextMs = MsSince(contextStartedAt)

    if _isTimingOn
        AddTiming("NPC Initiative: getting the check ready", MsSince(startedAt))
        AddTiming("- finding who could approach: " + _initiativeCandidateCount, searchMs)
        AddTiming("- your details and theirs", buildMs)
        AddTiming("- the game's details (location, hour)", contextMs)
        SKSE_HTTP.setInt(handle, consts.KEY_GAME_REQUEST_READY_MS, MsSince(startedAt))
        AddTimings(handle)
    endIf
    conversation.AddHeardLines(handle) ; Only sent while no conversation is running
    SKSE_HTTP.sendLocalhostHttpRequest(handle, repository.HttpPort, consts.HTTP_ROUTE_MAIN)
    _initiativePending = true
    _isInitiativeManual = isManual
    _initiativeSentTime = now
    _lastPlayerConversationTime = now ; A sent check counts as the idle check, so the next one comes after the idle minutes again
    if repository.showNpcInitiativeMessages
        Debug.Notification("NPC Initiative check: " + candidateNames)
    endIf
    return true
EndFunction

bool Function CanPlayerBeApproached()
    return !conversation.IsRunning() && !PlayerRef.IsInCombat() && !PlayerRef.IsSneaking() && !Utility.IsInMenuMode() && !UI.IsMenuOpen("Dialogue Menu")
EndFunction

; True while a check sent to the server has not been answered yet. Its result may start a conversation
bool Function IsCheckPending(float now)
    return (_initiativePending && now - _initiativeSentTime < initiativePendingTimeout) || (_eventPending && now - _eventSentTime < eventPendingTimeout)
EndFunction

; Alive, awake, not hostile, not busy in a scene and free to talk. Used by NPC Initiative and NPC Events
bool Function IsAvailableNpc(Actor npc)
    return MantellaActorChecks.IsAvailableNpc(npc)
EndFunction

; Free to talk is one call with an SKSE_HTTP.dll that has GetUnavailableReasons: in Papyrus its checks took about 10 frames
bool Function IsInitiativeCandidate(Actor npc)
    if MantellaActorChecks.UnavailableReasonInOneCall(npc) != ""
        return false
    endIf
    if !repository.npcInitiativeIncludeFollowers && IsActiveFollower(npc)
        return false
    endIf
    ; Either one seeing the other counts: the NPC's side lets NPCs behind the player count, the player's side lets
    ; NPCs who can't turn toward the player count, like those sitting facing away
    return repository.npcInitiativeIgnoreLineOfSight || npc.HasLOS(PlayerRef) || PlayerRef.HasLOS(npc)
EndFunction

; Following the player right now: a vanilla-style follower who is not told to wait, or one recruited with Mantella's follow action.
; Waiting, dismissed and potential followers are not active followers
bool Function IsActiveFollower(Actor npc)
    return MantellaActorChecks.IsActiveFollower(npc, repository)
EndFunction

; Keeps the nearest candidates in _initiativeCandidates: the nearest active followers, up to their own cap so a big
; group of followers can't crowd out everyone else, then the nearest other NPCs for the places left
Function FindInitiativeCandidates()
    int maxCount = ClampInt(repository.npcInitiativeMaxCandidates, 1, 10)
    int maxFollowers = 0
    if repository.npcInitiativeIncludeFollowers
        maxFollowers = ClampInt(repository.npcInitiativeMaxFollowers, 0, maxCount)
    endIf
    _initiativeCandidateIds = _noCheckInts ; Set when the check is sent
    _initiativeHandles = _noCheckInts
    if FindInitiativeCandidatesInPlugin(maxCount, maxFollowers)
        return
    endIf
    Actor[] followers = new Actor[10]
    float[] followerDistances = new float[10]
    int followerCount = 0
    Actor[] others = new Actor[10]
    float[] otherDistances = new float[10]
    int otherCount = 0

    ; The search finds creatures too. Only people count: ActorTypeNPC, which comes from the race
    Keyword actorTypeNPC = Keyword.GetKeyword("ActorTypeNPC")
    Actor[] found = MantellaActorChecks.FindNearbyActors(PlayerRef, ConvertMeterToGameUnits(repository.npcInitiativeMaxDistance))
    Actor npc
    int i = 0
    while i < found.Length
        npc = found[i]
        ; Whether the body is loaded last, only for those who pass the rest: each check waits for a frame. The cell can hold someone whose
        ; body isn't loaded, who isn't there to be seen and whose lines end at once without a sound
        if npc.HasKeyword(actorTypeNPC) && IsInitiativeCandidate(npc) && npc.Is3DLoaded()
            if IsActiveFollower(npc)
                followerCount = InsertByDistance(followers, followerDistances, followerCount, maxFollowers, npc, PlayerRef.GetDistance(npc))
            else
                otherCount = InsertByDistance(others, otherDistances, otherCount, maxCount, npc, PlayerRef.GetDistance(npc))
            endIf
        endIf
        i += 1
    endWhile

    _initiativeCandidates = new Actor[10]
    _initiativeCandidateCount = 0
    i = 0
    while i < followerCount
        _initiativeCandidates[_initiativeCandidateCount] = followers[i]
        _initiativeCandidateCount += 1
        i += 1
    endWhile
    i = 0
    while i < otherCount && _initiativeCandidateCount < maxCount
        _initiativeCandidates[_initiativeCandidateCount] = others[i]
        _initiativeCandidateCount += 1
        i += 1
    endWhile
EndFunction

; FindInitiativeCandidates in SKSE_HTTP, with FindPeopleNearby: the same checks as IsInitiativeCandidate, in one call for the people who
; aren't followers and, if followers may approach, one with the followers. The followers are those the second finds and the first doesn't.
; In Papyrus each check on each person waited for a frame, about 0.3 s a person. False with an older SKSE_HTTP.dll, and when 30 or more
; were found with the followers: the call gives at most 30, so a follower could be left out. Then FindInitiativeCandidates looks itself
bool Function FindInitiativeCandidatesInPlugin(int maxCount, int maxFollowers)
    if !SKSE_HTTP.HasFindPeopleNearby()
        return false
    endIf
    float radius = ConvertMeterToGameUnits(repository.npcInitiativeMaxDistance)
    bool requireLineOfSight = !repository.npcInitiativeIgnoreLineOfSight
    int othersWanted = maxCount
    if maxFollowers > 0
        othersWanted = 30 ; All of them, to tell the followers apart
    endIf
    Actor[] others = SKSE_HTTP.FindPeopleNearby(PlayerRef, radius, false, false, repository.giafac_Following, requireLineOfSight, None, othersWanted, false)
    if !others ; Nobody: the game may hand back no array at all
        others = PapyrusUtil.ActorArray(0)
    endIf
    Actor[] followers = PapyrusUtil.ActorArray(maxFollowers)
    int followerCount = 0
    if maxFollowers > 0
        Actor[] everyone = SKSE_HTTP.FindPeopleNearby(PlayerRef, radius, false, true, repository.giafac_Following, requireLineOfSight, None, 30, false)
        if everyone && everyone.Length >= 30
            return false
        endIf
        int e = 0
        while everyone && e < everyone.Length && followerCount < maxFollowers
            if everyone[e] && others.Find(everyone[e]) < 0 ; Nearest first, as the search gives them
                followers[followerCount] = everyone[e]
                followerCount += 1
            endIf
            e += 1
        endWhile
    endIf
    _initiativeCandidates = new Actor[10]
    _initiativeCandidateCount = 0
    int i = 0
    while i < followerCount
        _initiativeCandidates[_initiativeCandidateCount] = followers[i]
        _initiativeCandidateCount += 1
        i += 1
    endWhile
    i = 0
    while i < others.Length && _initiativeCandidateCount < maxCount
        _initiativeCandidates[_initiativeCandidateCount] = others[i]
        _initiativeCandidateCount += 1
        i += 1
    endWhile
    return true
EndFunction

; The first count actors, as a new array
Actor[] Function FirstActors(Actor[] actors, int count)
    Actor[] result = PapyrusUtil.ActorArray(count)
    int i = 0
    while i < count
        result[i] = actors[i]
        i += 1
    endWhile
    return result
EndFunction

; Their names, each followed by a space, for the notes of Show Messages. One call for everyone with a new SKSE_HTTP.dll
string Function NamesForNote(Actor[] actors)
    string[] found = SKSE_HTTP.GetDisplayNames(actors)
    bool isInPlugin = found && found.Length == actors.Length
    string names = ""
    int i = 0
    while i < actors.Length
        if isInPlugin
            names += found[i] + " "
        else ; An older SKSE_HTTP.dll
            names += actors[i].GetDisplayName() + " "
        endIf
        i += 1
    endWhile
    return names
EndFunction

; The name of the player's location, "Skyrim" for none, as the checks send it
string Function CurrentLocationName()
    Location currentLocation = PlayerRef.GetCurrentLocation()
    if currentLocation
        string name = currentLocation.GetName()
        if name != ""
            return name
        endIf
    endIf
    return "Skyrim"
EndFunction

; The hour and the day, and with addWeather outdoors the weather, for a check: one call with an SKSE_HTTP.dll that has FillWeatherAndHour.
; Not MantellaConversation.AddWeatherAndHour, which keeps the hour for the conversation's later requests
Function AddCheckWeatherAndHour(int context, bool addWeather)
    MantellaConstants consts = conversation.mConsts
    string[] keys = new string[5] ; An empty key is left out
    if addWeather
        keys[0] = consts.KEY_CONTEXT_WEATHER
        keys[1] = consts.KEY_CONTEXT_WEATHER_ID
        keys[2] = consts.KEY_CONTEXT_WEATHER_CLASSIFICATION
    endIf
    keys[3] = consts.KEY_CONTEXT_TIME
    keys[4] = consts.KEY_CONTEXT_DAY
    if SKSE_HTTP.FillWeatherAndHour(context, keys, PlayerRef) != 1 ; An older SKSE_HTTP.dll
        float gameTime = Utility.GetCurrentGameTime()
        int day = Math.Floor(gameTime)
        SKSE_HTTP.setInt(context, consts.KEY_CONTEXT_TIME, Math.Floor((gameTime - day) * 24))
        SKSE_HTTP.setInt(context, consts.KEY_CONTEXT_DAY, day)
        if addWeather
            conversation.AddCurrentWeather(context)
        endIf
    endIf
EndFunction

; Inserts npc into a list sorted by distance that holds at most maxCount NPCs, dropping the farthest when it is full.
; Returns the new number of NPCs in the list
int Function InsertByDistance(Actor[] npcs, float[] distances, int count, int maxCount, Actor npc, float distance)
    if maxCount < 1 || (count >= maxCount && distance >= distances[count - 1])
        return count
    endIf
    int slot = count
    if count < maxCount
        count += 1
    else
        slot = count - 1
    endIf
    while slot > 0 && distances[slot - 1] > distance
        npcs[slot] = npcs[slot - 1]
        distances[slot] = distances[slot - 1]
        slot -= 1
    endWhile
    npcs[slot] = npc
    distances[slot] = distance
    return count
EndFunction

int Function ClampInt(int value, int min, int max)
    if value < min
        return min
    elseIf value > max
        return max
    endIf
    return value
EndFunction

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;          NPC Events         ;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Mantella's server invents a scene between some of the NPCs near the player, who then act it out while the player is a bystander.
; The player can watch, walk away or step in, and the NPCs can draw in others nearby, the player included.
; The scene runs in Shout from the start: the people nearby join by Shout, found with the NPC Event's rules while the player watches

float _lastEventCheckTime = 0.0
float _eventSentTime = 0.0
bool _eventPending = false
string _lastNpcEventOutcome = "" ; What came of the last check: "" while it waits for MantellaSoftware's answer. For the in-game tests
float eventPendingTimeout = 90.0 ; Seconds. The event generator writes a whole scene, so it can take longer than an NPC Initiative check
Actor[] _eventCandidates ; Everyone nearby named in the last check, nearest first. The scene's participants are among them
int _eventCandidateCount = 0
int[] _eventCandidateIds ; Their reference ids and names, in the same order, as the check sends them. The answer finds the participants by them
string[] _eventCandidateNames
int _npcEventBuildMs = 0 ; Timings log at Full: how long the last build took (BuildNpcEventActors)
Form[] _eventBuiltActors ; The nearest candidates, sent in full with the last check
int[] _eventBuiltHandles ; Their actor settings, which the scene's start uses again
int _eventPlayerHandle = 0 ; The player's actor settings, sent with the check
int _npcEventBuildId = 0 ; Counts the builds asked for (BuildNpcEventActors). A newer one changes it, so an older build stops and its result is unused
int _npcEventBuildStartedId = 0 ; The last build that began running
int _npcEventBuildDoneId = 0 ; The last build that finished

string Function NPC_EVENT_BUILD_EVENT() global
    return "Mantella_NpcEventBuild"
EndFunction

; The hotkey checks right away, even when NPC Events are off or a check ran recently. Also NPC Event on the Conversation Wheel.
; If no check can be sent, the player is told why
Event OnNpcEventHotkey(string eventName, string strArg, float numArg, Form sender)
    string reason = TryNpcEventCheck(true)
    if reason != ""
        Debug.Notification("NPC Event: " + reason)
    elseIf !repository.showNpcEventMessages ; Otherwise the check already named the NPCs it considers
        Debug.Notification("NPC Event: checking nearby NPCs")
    endIf
EndEvent

Event OnEventTest(string eventName, string strArg, float numArg, Form sender)
    MantellaEventTest.Run(repository, conversation, self)
EndEvent

Event OnTalkTest(string eventName, string strArg, float numArg, Form sender)
    MantellaTalkTest.Run(repository, conversation, self)
EndEvent

Event OnActionTest(string eventName, string strArg, float numArg, Form sender)
    if numArg == 2.0
        MantellaActionTest.RunAdvanced(repository, conversation, self)
    elseIf numArg == 3.0 || numArg == 4.0 ; Other mods' actions, 4 with Advanced Actions on
        MantellaActionTest.RunOtherMods(repository, conversation, self, numArg == 4.0)
    else
        MantellaActionTest.Run(repository, conversation, self)
    endIf
EndEvent

; The in-game test of other mods' actions counts OStim's scenes while it runs (MantellaActionTest.RunOtherMods)
int property OStimScenesStarted auto hidden
int property OStimScenesEnded auto hidden

Function WatchOStimScenes(bool watch)
    if watch
        RegisterForModEvent("ostim_thread_start", "OnOStimSceneStart")
        RegisterForModEvent("ostim_thread_end", "OnOStimSceneEnd")
    else
        UnregisterForModEvent("ostim_thread_start")
        UnregisterForModEvent("ostim_thread_end")
    endIf
EndFunction

Event OnOStimSceneStart(string eventName, string strArg, float numArg, Form sender)
    OStimScenesStarted += 1
EndEvent

Event OnOStimSceneEnd(string eventName, string strArg, float numArg, Form sender)
    OStimScenesEnded += 1
EndEvent

Event OnHeardLinesTest(string eventName, string strArg, float numArg, Form sender)
    MantellaHeardLinesTest.Run(numArg as int, repository, conversation)
EndEvent

Event OnStoryTest(string eventName, string strArg, float numArg, Form sender)
    if numArg == 6.0 ; Stories that wait for the player, with MantellaSoftware running
        MantellaStoryWaitTest.Run(repository, conversation, self)
    elseIf numArg >= 3.0 ; 3 and 4 are the two runs of the test of meetings, and 5 is that of people who wait because of a story
        MantellaMeetTest.Run(numArg as int, repository, conversation)
    else
        MantellaStoryTest.Run(numArg as int, repository, conversation, self)
    endIf
EndEvent

; Returns true if a check was sent to the server
bool Function TryNpcEvent(bool isManual = false)
    return TryNpcEventCheck(isManual) == ""
EndFunction

; Returns "" if a check was sent to the server, otherwise why not, as the player is told it
string Function TryNpcEventCheck(bool isManual)
    if _isSendingCheck
        return "busy with another check, try again in a moment"
    endIf
    _isSendingCheck = true
    string reason = RunNpcEventCheck(isManual)
    _isSendingCheck = false
    return reason
EndFunction

; Started by the player (isManual), with Ask for a Hint, a text box asks what they would like to happen, once there are enough people nearby.
; Cancelled or empty: a surprise
string Function RunNpcEventCheck(bool isManual)
    if !repository.npcEventEnabled && !isManual
        return "NPC Events are off"
    endIf
    string reason = WhyNpcEventCantStart()
    if reason != ""
        return reason
    endIf
    float now = Utility.GetCurrentRealTime()
    if IsCheckPending(now)
        return "busy with another check, try again in a moment"
    elseIf !isManual && now - _lastEventCheckTime < repository.npcEventFrequency * 60
        return "too soon after the last check"
    endIf
    _lastEventCheckTime = now
    _lastNpcEventOutcome = ""
    if _isTimingOn
        ClearTimings() ; Steps from before, such as a check that found too few people, aren't about this check
    endIf
    float startedAt = TimingNow()

    FindNpcEventCandidates()
    int searchMs = MsSince(startedAt)
    if _eventCandidateCount < 2
        if !isManual && repository.showNpcEventMessages ; The hotkey tells the player itself
            Debug.Notification("NPC Event: not enough NPCs nearby")
        endIf
        return "not enough people nearby, it needs at least 2"
    endIf

    string hint = ""
    _npcEventBuildId += 1
    int buildId = _npcEventBuildId
    int typingMs = 0
    int buildWaitMs = 0
    bool isBuiltWhileTyping = isManual && repository.npcEventAskForHint
    if isBuiltWhileTyping
        StartNpcEventBuild(buildId) ; While the player types
        float typingStartedAt = TimingNow()
        UIExtensions.InitMenu("UITextEntryMenu")
        UIExtensions.OpenMenu("UITextEntryMenu")
        hint = UIExtensions.GetMenuResultString("UITextEntryMenu")
        typingMs = MsSince(typingStartedAt)
        Utility.Wait(0.1) ; Only counts once the text box has closed, so the check below doesn't see the game still in a menu
        reason = WhyNpcEventCantStart() ; Something may have started while the player typed
        if reason != ""
            _npcEventBuildId += 1 ; The build stops
            return reason
        endIf
        now = Utility.GetCurrentRealTime() ; The check is sent now, not when the text box opened
        float buildWaitStartedAt = TimingNow()
        buildId = FinishNpcEventBuild(buildId)
        buildWaitMs = MsSince(buildWaitStartedAt)
    else
        BuildNpcEventActors(buildId)
    endIf
    if _npcEventBuildDoneId != buildId ; Replaced by another check: its people aren't these
        return "busy with another check, try again in a moment"
    endIf

    MantellaConstants consts = conversation.mConsts
    int handle = SKSE_HTTP.createDictionary()
    SKSE_HTTP.setString(handle, consts.KEY_REQUESTTYPE, consts.KEY_REQUESTTYPE_NPCEVENT)
    SKSE_HTTP.setString(handle, consts.KEY_STARTCONVERSATION_WORLDID, PlayerRef.GetDisplayName() + repository.worldID)
    if hint != ""
        SKSE_HTTP.setString(handle, consts.KEY_EVENT_HINT, hint)
    endIf

    ; Everyone nearby by name. Only the nearest (Most People Described) in full, so the event generator gets their bios and memories.
    ; Built by BuildNpcEventActors
    int described = 0
    if _eventBuiltHandles
        described = _eventBuiltHandles.Length
    endIf
    int[] actorHandles = Utility.CreateIntArray(described + 1)
    actorHandles[0] = _eventPlayerHandle
    ; Found with the people (FindNpcEventCandidates), one call each for everyone
    int[] refids = _eventCandidateIds
    string[] names = _eventCandidateNames
    string candidateNames = ""
    int i = 0
    while i < described && i < _eventCandidateCount
        actorHandles[i + 1] = _eventBuiltHandles[i]
        candidateNames += names[i] + " "
        i += 1
    endWhile
    if _eventCandidateCount > described
        candidateNames += "and " + (_eventCandidateCount - described) + " more by name"
    endIf
    SKSE_HTTP.setNestedDictionariesArray(handle, consts.KEY_ACTORS, actorHandles)
    SKSE_HTTP.setIntArray(handle, consts.KEY_NPCEVENT_NEARBY_REFIDS, refids)
    SKSE_HTTP.setStringArray(handle, consts.KEY_NPCEVENT_NEARBY_NAMES, names)

    float contextStartedAt = TimingNow()
    int contextHandle = SKSE_HTTP.createDictionary()
    SKSE_HTTP.setString(contextHandle, consts.KEY_CONTEXT_LOCATION, CurrentLocationName())
    AddCheckWeatherAndHour(contextHandle, true)
    SKSE_HTTP.setNestedDictionary(handle, consts.KEY_CONTEXT, contextHandle)
    int contextMs = MsSince(contextStartedAt)

    if _isTimingOn
        int readyMs = MsSince(startedAt) - typingMs ; What the player waits for: not the time the text box was open
        AddTiming("NPC Event: getting the check ready, not counting the text box", readyMs)
        AddTiming("- finding who is nearby: " + _eventCandidateCount + ", with their names and ids", searchMs)
        if isBuiltWhileTyping
            AddTiming("- your details and the nearest " + described + " people's, built while you typed (not waited for)", _npcEventBuildMs)
            AddTiming("- waiting for them after the text box closed", buildWaitMs)
        else
            AddTiming("- your details and the nearest " + described + " people's", _npcEventBuildMs)
        endIf
        AddTiming("- the game's details (location, hour, weather)", contextMs)
        SKSE_HTTP.setInt(handle, consts.KEY_GAME_REQUEST_READY_MS, readyMs)
        AddTimings(handle)
    endIf
    conversation.AddHeardLines(handle) ; Only sent while no conversation is running
    SKSE_HTTP.sendLocalhostHttpRequest(handle, repository.HttpPort, consts.HTTP_ROUTE_MAIN)
    _eventPending = true
    _eventSentTime = now
    if repository.showNpcEventMessages
        Debug.Notification("NPC Event check: " + candidateNames)
    endIf
    return ""
EndFunction

; Builds the player's actor settings and the nearest candidates' (Most People Described), for the check and then the scene's start.
; Building someone takes a moment, so with Ask for a Hint it runs on another thread while the player types (StartNpcEventBuild)
Function BuildNpcEventActors(int buildId)
    _npcEventBuildStartedId = buildId
    float startedAt = TimingNow()
    Actor[] candidates = _eventCandidates
    int described = ClampInt(repository.npcEventMaxCandidates, 2, 10)
    if described > _eventCandidateCount
        described = _eventCandidateCount
    endIf
    ; Everyone in one call to the game with a new SKSE_HTTP.dll (BuildActorSettings): the player first, then the candidates
    Actor[] people = PapyrusUtil.ActorArray(described + 1)
    people[0] = PlayerRef
    Form[] built = Utility.CreateFormArray(described)
    int i = 0
    while i < described
        people[i + 1] = candidates[i]
        built[i] = candidates[i]
        i += 1
    endWhile
    if buildId != _npcEventBuildId
        return ; Replaced, or the check was given up
    endIf
    int[] everyone = conversation.BuildActorSettings(people)
    int playerHandle = everyone[0]
    int[] handles = Utility.CreateIntArray(described)
    i = 0
    while i < described
        handles[i] = everyone[i + 1]
        i += 1
    endWhile
    if buildId != _npcEventBuildId || _npcEventBuildDoneId == buildId
        return
    endIf
    _eventBuiltActors = built
    _eventBuiltHandles = handles
    _eventPlayerHandle = playerHandle
    _npcEventBuildMs = MsSince(startedAt)
    _npcEventBuildDoneId = buildId
EndFunction

Function StartNpcEventBuild(int buildId)
    RegisterForModEvent(NPC_EVENT_BUILD_EVENT(), "OnNpcEventBuild") ; Again here, in case this save never registered it on load
    int eventHandle = ModEvent.Create(NPC_EVENT_BUILD_EVENT())
    if eventHandle
        ModEvent.PushInt(eventHandle, buildId)
        ModEvent.Send(eventHandle)
    endIf
EndFunction

Event OnNpcEventBuild(int buildId)
    if buildId != _npcEventBuildId || _npcEventBuildStartedId == buildId || _npcEventBuildDoneId == buildId
        return ; Replaced, or FinishNpcEventBuild built them itself
    endIf
    BuildNpcEventActors(buildId)
EndEvent

; Waits for the build to finish. If it never began (the mod event didn't arrive), or still runs after MAX_BUILD_WAIT (it should never take
; that long), it is given up and the people are built here. Returns the id of the build whose people are ready
int Function FinishNpcEventBuild(int buildId)
    float waited = 0.0
    while _npcEventBuildDoneId != buildId && buildId == _npcEventBuildId && (_npcEventBuildStartedId == buildId || waited < 2.0) && waited < MantellaConversation.MAX_BUILD_WAIT()
        Utility.WaitMenuMode(0.1)
        waited += 0.1
    endWhile
    if _npcEventBuildDoneId != buildId && buildId == _npcEventBuildId
        if _npcEventBuildStartedId == buildId
            _npcEventBuildId += 1 ; Given up: the build stops at its next step, and its result is unused
            buildId = _npcEventBuildId
        endIf
        BuildNpcEventActors(buildId)
    endIf
    return buildId
EndFunction

bool Function CanNpcEventStart()
    return WhyNpcEventCantStart() == ""
EndFunction

; Why an NPC Event can't start now, as the player is told it. "" if it can. The player can be sneaking: watching unseen is part of it
string Function WhyNpcEventCantStart()
    if conversation.IsRunning()
        return "a conversation is already running"
    elseIf PlayerRef.IsInCombat()
        return "not during combat"
    elseIf Utility.IsInMenuMode() || UI.IsMenuOpen("Dialogue Menu")
        return "not while a menu or dialogue is open"
    endIf
    return ""
EndFunction

; Keeps everyone nearby in _eventCandidates, nearest first: within the NPC Event's Hearing Distance, at most the Shout Mode page's
; Most People Listed. Line of sight is not needed
; With their reference ids and names, in one call each with a new SKSE_HTTP.dll: one by one, it took two calls a person
Function FindNpcEventCandidates()
    _eventCandidates = MantellaShout.FindNearbyForNpcEvent(repository, conversation)
    _eventCandidateCount = 0
    _eventCandidateIds = _noCheckInts
    _eventCandidateNames = _noCheckStrings
    if !_eventCandidates
        return
    endIf
    int count = _eventCandidates.Length
    int[] ids
    string[] names
    if count > 0
        ids = SKSE_HTTP.GetFormIDs(_eventCandidates)
        names = SKSE_HTTP.GetDisplayNames(_eventCandidates)
    endIf
    if !ids || !names || ids.Length != count || names.Length != count ; An older SKSE_HTTP.dll
        ids = Utility.CreateIntArray(count)
        names = Utility.CreateStringArray(count)
        int i = 0
        while i < count
            ids[i] = (_eventCandidates[i] as Form).GetFormID()
            names[i] = _eventCandidates[i].GetDisplayName()
            i += 1
        endWhile
    endIf
    _eventCandidateIds = ids
    _eventCandidateNames = names
    _eventCandidateCount = count
EndFunction

; Where the person with this reference id is among the last check's people, or -1
int Function FindNpcEventCandidate(int refid)
    if !_eventCandidateIds
        return -1
    endIf
    int at = _eventCandidateIds.Find(refid)
    if at >= _eventCandidateCount || !_eventCandidateNames || at >= _eventCandidateNames.Length
        return -1
    endIf
    return at
EndFunction

Function OnNpcEventResult(int handle)
    MantellaConstants consts = conversation.mConsts
    _eventPending = false
    int eventId = SKSE_HTTP.getInt(handle, consts.KEY_NPCEVENT_ID, 0)
    int[] refids = SKSE_HTTP.getIntArray(handle, consts.KEY_NPCEVENT_PARTICIPANT_REFIDS)
    if eventId == 0 || refids.Length < 2
        NoteNpcEventOutcome("nothing happens")
        if repository.showNpcEventMessages
            Debug.Notification("NPC Event: nothing happens")
        endIf
        return
    endIf
    if _isTimingOn
        ClearTimings() ; Steps from before aren't about this start
    endIf
    float startedAt = TimingNow()
    ; The situation may have changed while the server wrote the event. The people are found by the ids the check sent, and whether they
    ; are still free to talk is one call for all with a new SKSE_HTTP.dll: one by one, each took a frame per check
    Actor[] participants = PapyrusUtil.ActorArray(refids.Length)
    string[] participantNames = Utility.CreateStringArray(refids.Length)
    int i = 0
    while i < refids.Length
        int at = FindNpcEventCandidate(refids[i])
        if at >= 0
            participants[i] = _eventCandidates[at]
            participantNames[i] = _eventCandidateNames[at]
        endIf
        i += 1
    endWhile
    string[] reasons = MantellaActorChecks.UnavailableReasons(participants)
    string cantStart = WhyNpcEventCantStart()
    string names = ""
    i = 0
    while i < refids.Length
        Actor npc = participants[i]
        if !npc || reasons[i] != "" || cantStart != ""
            if !npc
                NoteNpcEventOutcome("can no longer start: someone in it isn't among the people nearby")
            elseIf reasons[i] != ""
                NoteNpcEventOutcome("can no longer start: " + participantNames[i] + " is " + MantellaActorChecks.DescribeUnavailable(npc))
            else
                NoteNpcEventOutcome("can no longer start: " + cantStart)
            endIf
            if repository.showNpcEventMessages
                Debug.Notification("NPC Event: can no longer start")
            endIf
            return
        endIf
        names += participantNames[i] + " "
        i += 1
    endWhile
    int checkMs = MsSince(startedAt)
    NoteNpcEventOutcome("starts: " + names)
    if repository.showNpcEventMessages
        Debug.Notification("NPC Event starts: " + names)
    endIf
    string text = SKSE_HTTP.getString(handle, consts.KEY_EVENT_TEXT, "")
    bool showText = text != "" && repository.ShowsEventText("npc")
    float questStartedAt = TimingNow()
    conversation.Start()
    conversation.SetNpcEvent(eventId)
    conversation.SetNpcEventScan(_eventCandidates, _eventBuiltActors, _eventBuiltHandles) ; So the start doesn't scan and build again
    if showText
        conversation.HoldForEventText()
    endIf
    if _isTimingOn ; Kept for the start request: StartConversation keeps the steps of NPC Event's answer
        AddTiming("NPC Event's answer: getting ready to start", MsSince(startedAt))
        AddTiming("- checking the people in it are still free", checkMs)
        AddTiming("- starting the conversation quest", MsSince(questStartedAt))
    endIf
    conversation.StartConversation(participants)
    if showText
        ; The conversation is started first, so MantellaSoftware writes and voices the first line while the text is read.
        ; Waits until the box is closed: nobody speaks before. The game is paused meanwhile
        conversation.ShowEventText("npc", text)
    endIf
EndFunction

; Kept for the in-game tests, and written to the Papyrus log, so a scene that doesn't start says why
Function NoteNpcEventOutcome(string outcome)
    _lastNpcEventOutcome = outcome
    Debug.Trace("Mantella NPC Event: " + outcome)
EndFunction

; Whether MantellaSoftware has answered the last check
bool Function IsNpcEventCheckAnswered()
    return _lastNpcEventOutcome != ""
EndFunction

string Function LastNpcEventOutcome()
    if _lastNpcEventOutcome == ""
        return "no answer from MantellaSoftware"
    endIf
    return _lastNpcEventOutcome
EndFunction

; The server picked the player watching the scene, who joins before anyone speaks again. People nearby join by Shout instead
Function AddNpcEventActor(int refid)
    if !conversation.IsRunning() || !conversation.IsNpcEvent()
        return
    endIf
    if refid == (PlayerRef as Form).GetFormID()
        conversation.AddNpcEventActor(PlayerRef)
    endIf
EndFunction

; Runs on every tick while an NPC Event is running. Ends the scene once a bystander player has walked away,
; and tells the server whether the player can be noticed. Who is nearby goes with the Shout values
Function MonitorNpcEvent()
    float hearingDistance = ConvertMeterToGameUnits(repository.npcEventHearingDistance)
    bool isPlayerInScene = conversation.IsPlayerInConversation()
    float nearestDistance = -1.0
    bool isInSight = false
    int i = 0
    while i < conversation.CountActorsInConversation()
        Actor participant = conversation.GetActorInConversationByIndex(i)
        if participant && participant != PlayerRef
            float distance = PlayerRef.GetDistance(participant)
            if nearestDistance < 0 || distance < nearestDistance
                nearestDistance = distance
            endIf
            ; Either one seeing the other counts, as for NPC Initiative
            if repository.npcEventRequireLineOfSight && !isInSight && distance <= hearingDistance
                isInSight = participant.HasLOS(PlayerRef) || PlayerRef.HasLOS(participant)
            endIf
        endIf
        i += 1
    endWhile
    if nearestDistance < 0
        return ; The scene is still starting and nobody has been added yet. A scene that loses its NPCs is ended by RemoveActors
    endIf
    if !isPlayerInScene && nearestDistance > hearingDistance
        if repository.showNpcEventMessages
            Debug.Notification("NPC Event: you walked away")
        endIf
        conversation.EndConversation()
        return
    endIf
    bool isNoticeable = !isPlayerInScene && nearestDistance <= hearingDistance && !PlayerRef.IsSneaking() && (isInSight || !repository.npcEventRequireLineOfSight)
    conversation.SetNpcEventMonitorValues(isNoticeable)
EndFunction

event OnHttpReplyReceived(int typedDictionaryHandle)
    MantellaConstants consts = conversation.mConsts
    HandleVoiceReplyParts(typedDictionaryHandle, consts)
    ; Whether the Timings log is at Full also comes with the replies sent when a save loads and with the checks' replies, so NPC Initiative
    ; and NPC Event checks are measured before any conversation started: a save keeps the switch as it was when it was made
    if SKSE_HTTP.hasKey(typedDictionaryHandle, consts.KEY_TIMINGS_FULL)
        SetTimingOn(SKSE_HTTP.getBool(typedDictionaryHandle, consts.KEY_TIMINGS_FULL, false))
    endIf
    if SKSE_HTTP.hasKey(typedDictionaryHandle, consts.KEY_VOICE_CHECKS_ON)
        SetVoiceCheckOn(SKSE_HTTP.getBool(typedDictionaryHandle, consts.KEY_VOICE_CHECKS_ON, false))
    endIf
    string replyType = SKSE_HTTP.getString(typedDictionaryHandle, consts.KEY_REPLYTYPE, "")
    if replyType == consts.KEY_REPLYTYPE_NPCEVENT
        OnNpcEventResult(typedDictionaryHandle)
        return
    elseIf replyType == consts.KEY_REPLYTYPE_NPCEVENT_ADDACTOR
        AddNpcEventActor(SKSE_HTTP.getInt(typedDictionaryHandle, consts.KEY_NPCEVENT_ADDACTOR_REFID, 0))
        return
    elseIf replyType == consts.KEY_REPLYTYPE_QUESTCHECKLIST
        repository.SetQuestCheckList(SKSE_HTTP.getNestedDictionary(typedDictionaryHandle, consts.KEY_QUESTCHECKS_LIST), consts)
        return
    elseIf replyType == consts.KEY_REPLYTYPE_WORLDSTORIES
        AnswerWorldStories(typedDictionaryHandle, consts)
        return
    elseIf replyType != consts.KEY_REPLYTYPE_NPCINITIATIVE
        return
    endIf
    _initiativePending = false
    if _isTimingOn
        ClearTimings() ; Steps from before aren't about this start
    endIf
    float startedAt = TimingNow()
    int chosenRefId = SKSE_HTTP.getInt(typedDictionaryHandle, consts.KEY_NPCINITIATIVE_CHOSEN_REFID, 0)
    Actor chosen = None
    int at = -1
    if chosenRefId != 0 && _initiativeCandidateIds
        at = _initiativeCandidateIds.Find(chosenRefId) ; The ids the check sent: asking each candidate for theirs took a frame each
    endIf
    if at >= 0 && at < _initiativeCandidateCount
        chosen = _initiativeCandidates[at]
    endIf
    if !chosen
        if repository.showNpcInitiativeMessages
            Debug.Notification("NPC Initiative: nobody")
        else
            NotifyNobodyComes()
        endIf
        return
    endIf
    ; The situation may have changed while the server decided
    if !CanPlayerBeApproached() || !IsInitiativeCandidate(chosen)
        if repository.showNpcInitiativeMessages
            Debug.Notification("NPC Initiative: " + chosen.GetDisplayName() + " can no longer approach")
        else
            NotifyNobodyComes()
        endIf
        return
    endIf
    int checkMs = MsSince(startedAt)
    if repository.showNpcInitiativeMessages
        Debug.Notification("NPC Initiative: " + chosen.GetDisplayName() + " approaches")
    endIf
    ; The actor settings the check built moments ago, so the start doesn't build them again
    Form[] builtActors = new Form[2]
    int[] builtHandles = new int[2]
    if _initiativeHandles && _initiativeHandles.Length > at + 1
        builtActors[0] = PlayerRef
        builtHandles[0] = _initiativeHandles[0]
        builtActors[1] = chosen
        builtHandles[1] = _initiativeHandles[at + 1]
    endIf
    StartApproach(chosen, builtActors, builtHandles, false, startedAt, checkMs)
endEvent

; Only for checks the player started. The automatic checks stay quiet when nobody comes.
; A conversation the player started while the check waited also gives "nobody", which needs no note
Function NotifyNobodyComes()
    if _isInitiativeManual && !conversation.IsRunning()
        Debug.Notification("Nobody comes over")
    endIf
EndFunction

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;  Room search and Timings    ;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Kept here for MantellaConversation, whose quest resets its script's values each time it starts. Saying something to the room searches
; while the player types, before that quest starts, so what the search built was thrown away and everyone was built again at the start,
; about a second each. The Timings log's switch and steps are kept here too, so measuring stays on and covers the search and the wait
; after Enter. MantellaConversation's functions of the same names call these

int _roomScanId = 0 ; Counts the room scans asked for. Cancelling the text box, or a newer scan, changes it, so the older scan stops and its result is unused
int _roomScanStartedId = 0 ; The last room scan that began running
int _roomScanDoneId = 0 ; The last room scan that finished
Actor[] _roomScanNearby ; What the last finished room scan found, nearest first
Form[] _roomBuiltActors ; The nearest of them (Most People Described), whose basics it built (MantellaConversation.buildNearbySetting)
int[] _roomBuiltHandles ; Their basics, in the same order
bool _roomScanWithPlayer = false ; The last scan asked for also builds the player's full actor settings: saying something typed to the room
int _roomPlayerHandle = 0 ; The player's full actor settings the last finished scan built, for the start. 0 if it didn't
Actor[] _noRoomActors ; Never assigned, so always None: the arrays above are cleared with these
Form[] _noRoomForms
int[] _noRoomInts

bool _isTimingOn = false ; MantellaSoftware's Timings log is at Full, as its last init reply said. Otherwise nothing is measured
string[] _timingSteps ; Timings log at Full: the game's steps since its last request, in the order they ended (AddTiming). 128 places
int[] _timingMs ; How long each took, in milliseconds, in the same order
int _timingCount = 0 ; How many of their places are used
bool _isVoiceCheckOn = false ; MantellaSoftware's Voices log is at Full, as its last init reply or save load reply said. Otherwise no line is checked
bool _hasLineCheckDll = false ; MantellaSubtitles.dll checks the lines too (an older one can't)
string[] _voiceChecks ; Voices log at Full: what the game found about its lines since its last request (AddVoiceCheck). 64 places
int _voiceCheckCount = 0 ; How many of their places are used
float _lineFinishedAt = 0.0 ; When the player pressed Enter on the line they say to the room, in real time
int _actorExtrasChecks = 0 ; How many people's race and the rest from SKSE_HTTP were the game's own this session (MantellaConversation.AddActorExtras). -1 once they differed
int _actorBatchChecks = 0 ; How many people SKSE_HTTP built in one call had the base the game gives this session (MantellaConversation.BuildActorSettings). -1 once one differed
bool _startTakesLine = false ; MantellaSoftware takes the line said to the room with the start, as its last init reply said. An older one waits for the player's turn
bool _answerAgainWaits = false ; MantellaSoftware takes the request that waits for Answer again in its conversation editor, as its last init reply said

; Finds who is nearby, and builds the basics of the nearest, on another thread: while the player types, or since Shout was switched on.
; With withPlayer, also the player's full actor settings, which a conversation said to the room starts with. Returns the scan's id, for
; FinishRoomScan or CancelRoomScan
int Function StartRoomScan(bool withPlayer = false)
    _roomScanId += 1
    _roomBuiltActors = _noRoomForms
    _roomBuiltHandles = _noRoomInts
    _roomScanWithPlayer = withPlayer
    _roomPlayerHandle = 0
    RegisterForModEvent(MantellaConversation.ROOM_SCAN_EVENT(), "OnRoomScan") ; Again here, in case this save never registered it on load
    int eventHandle = ModEvent.Create(MantellaConversation.ROOM_SCAN_EVENT())
    if eventHandle
        ModEvent.PushInt(eventHandle, _roomScanId)
        ModEvent.Send(eventHandle)
    endIf
    return _roomScanId
EndFunction

Function CancelRoomScan(int scanId)
    if scanId == _roomScanId
        _roomScanId += 1
    endIf
EndFunction

; Waits for the scan to finish. Returns false if a newer scan replaced it. If the scan never began (the event didn't arrive), it scans
; here instead, without building anyone
bool Function FinishRoomScan(int scanId)
    float waited = 0.0
    while _roomScanDoneId != scanId && scanId == _roomScanId && (_roomScanStartedId == scanId || waited < 2.0)
        Utility.WaitMenuMode(0.1) ; Also counts while a menu is still open
        waited += 0.1
    endWhile
    if scanId != _roomScanId
        return false
    endIf
    if _roomScanDoneId != scanId
        _roomScanDoneId = scanId ; So the scan doesn't run if it begins after all
        _roomBuiltActors = _noRoomForms
        _roomBuiltHandles = _noRoomInts
        _roomPlayerHandle = 0
        _roomScanNearby = MantellaShout.FindNearby(repository, conversation)
    endIf
    return true
EndFunction

bool Function IsRoomScanDone(int scanId)
    return scanId != 0 && _roomScanDoneId == scanId && _roomScanId == scanId
EndFunction

Actor[] Function TakeRoomScanNearby()
    Actor[] nearby = _roomScanNearby
    _roomScanNearby = _noRoomActors
    return nearby
EndFunction

; Kept until the next scan starts: saying something to the room takes them again after the conversation quest has started
Form[] Function RoomScanBuiltActors()
    return _roomBuiltActors
EndFunction

int[] Function RoomScanBuiltHandles()
    return _roomBuiltHandles
EndFunction

int Function RoomScanPlayerHandle()
    return _roomPlayerHandle
EndFunction

Event OnRoomScan(int scanId)
    if scanId != _roomScanId || _roomScanDoneId == scanId
        return
    endIf
    _roomScanStartedId = scanId
    bool withPlayer = _roomScanWithPlayer
    float startedAt = TimingNow()
    Actor[] nearby = MantellaShout.FindNearby(repository, conversation)
    int described = repository.shoutMaxCandidates
    if described > nearby.Length
        described = nearby.Length
    endIf
    if described < 0
        described = 0
    endIf
    Form[] built = Utility.CreateFormArray(described)
    int[] handles = Utility.CreateIntArray(described)
    int i = 0
    while i < described
        if scanId != _roomScanId
            return ; Cancelled while scanning
        endIf
        built[i] = nearby[i] as Form
        handles[i] = conversation.buildNearbySetting(nearby[i])
        i += 1
    endWhile
    int playerHandle = 0
    if withPlayer && scanId == _roomScanId
        playerHandle = conversation.buildActorSetting(PlayerRef)
    endIf
    if scanId != _roomScanId || _roomScanDoneId == scanId ; Cancelled, or FinishRoomScan gave up waiting and scanned itself
        return
    endIf
    if _isTimingOn ; Before it is marked done, so the start request that waits for it carries this too
        string what = "the search, and the basics of the nearest " + described
        if withPlayer
            what += " and your details"
        endIf
        AddTiming("Room search in total, while you typed or spoke: " + what, MsSince(startedAt))
    endIf
    _roomBuiltActors = built
    _roomBuiltHandles = handles
    _roomPlayerHandle = playerHandle
    _roomScanNearby = nearby
    _roomScanDoneId = scanId
EndEvent

; The real time now, for MsSince. 0 while the Timings log isn't at Full
float Function TimingNow()
    if !_isTimingOn
        return 0.0
    endIf
    return Utility.GetCurrentRealTime()
EndFunction

; Milliseconds since startedAt (TimingNow). 0 if startedAt is 0: the Timings log wasn't at Full then
int Function MsSince(float startedAt)
    if startedAt <= 0.0
        return 0
    endIf
    return ((Utility.GetCurrentRealTime() - startedAt) * 1000.0) as int
EndFunction

bool Function IsTimingOn()
    return _isTimingOn
EndFunction

; Kept here, as MantellaConversation's values reset at each conversation start: checked once a game session, not once a conversation
int Function ActorExtrasChecks()
    return _actorExtrasChecks
EndFunction

int Function ActorBatchChecks()
    return _actorBatchChecks
EndFunction

Function NoteActorBatchCheck(bool same, string details)
    if _actorBatchChecks < 0
        return
    endIf
    if same
        _actorBatchChecks += 1
    else
        _actorBatchChecks = -1
        Debug.Trace("Mantella: SKSE_HTTP built someone with another base than the game's own (" + details + "). People are built one by one until the next save load")
    endIf
EndFunction

Function NoteActorExtrasCheck(bool same, string details)
    if _actorExtrasChecks < 0
        return
    endIf
    if same
        _actorExtrasChecks += 1
    else
        _actorExtrasChecks = -1
        Debug.Trace("Mantella: SKSE_HTTP's race, relationship rank, voice type or enemy flag differ from the game's own (" + details + "). The game is asked for them until the next save load")
    endIf
EndFunction

; From each init reply, which comes before the start request is built
Function SetStartTakesLine(bool takesLine)
    _startTakesLine = takesLine
EndFunction

bool Function StartTakesLine()
    return _startTakesLine
EndFunction

; From each init reply. An older MantellaSoftware doesn't know the request (MantellaConversation.WaitForAnswerAgain), and its error reply
; would end the conversation
Function SetAnswerAgainWaits(bool waits)
    _answerAgainWaits = waits
EndFunction

bool Function AnswerAgainWaits()
    return _answerAgainWaits
EndFunction

; The steps are kept in arrays made once, and AddTiming and AddTimings change them without calling the game, so a step another thread
; adds meanwhile (the room search, Shout's search every 5 seconds) can't come between them
Function AddTiming(string step, int ms)
    if !_isTimingOn
        return
    endIf
    if !_timingSteps || !_timingMs
        _timingSteps = new string[128]
        _timingMs = new int[128]
        _timingCount = 0
    endIf
    if _timingCount >= 128
        ; Nothing was sent for a long time, e.g. NPC Event searches while no conversation runs. The older half goes: the newest are wanted
        int i = 0
        while i < 64
            int from = i + 64 ; Worked out first, as the compiler can reuse one temporary for an index and a value
            _timingSteps[i] = _timingSteps[from]
            _timingMs[i] = _timingMs[from]
            i += 1
        endWhile
        _timingCount = 64
    endIf
    int place = _timingCount
    _timingSteps[place] = step
    _timingMs[place] = ms
    _timingCount = place + 1
EndFunction

; Puts the steps kept so far on the request, and forgets them
Function AddTimings(int handle)
    if !_isTimingOn || _timingCount <= 0 || !_timingSteps || !_timingMs
        _timingCount = 0
        return
    endIf
    ; Taken and emptied before calling the game, so a step added meanwhile goes with the next request instead of getting lost
    string[] steps = _timingSteps
    int[] times = _timingMs
    int count = _timingCount
    _timingSteps = new string[128]
    _timingMs = new int[128]
    _timingCount = 0
    MantellaConstants consts = conversation.mConsts
    SKSE_HTTP.setStringArray(handle, consts.KEY_GAME_TIMINGS, Utility.ResizeStringArray(steps, count))
    SKSE_HTTP.setIntArray(handle, consts.KEY_GAME_TIMINGS_MS, Utility.ResizeIntArray(times, count))
EndFunction

Function ClearTimings()
    _timingCount = 0
EndFunction

Function SetLineFinished()
    _lineFinishedAt = TimingNow()
EndFunction

float Function LineFinishedAt()
    return _lineFinishedAt
EndFunction

; The init reply says whether the Timings log is at Full. Switched on, it also measures what one step costs: ten clock readings in a row
Function SetTimingOn(bool isOn)
    if isOn && !_isTimingOn
        _isTimingOn = true
        float clockStartedAt = Utility.GetCurrentRealTime()
        int i = 0
        while i < 10
            Utility.GetCurrentRealTime()
            i += 1
        endWhile
        AddTiming("Measuring's own cost: reading the clock 10 times", MsSince(clockStartedAt))
    endIf
    _isTimingOn = isOn
    if !isOn
        _timingCount = 0
    endIf
EndFunction

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;        Voice checks         ;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; For MantellaSoftware's Voices log at Full: what the game did with each NPC line, to find out why NPCs are silent while their subtitles
; race by (MantellaConversation.CheckLine and the lines before it). Kept here until a request carries them, as MantellaConversation's
; values reset at each conversation start. MantellaSubtitles.dll checks each line too, from inside the game: those reports are added
; when the checks are sent. Off, nothing is checked, and each line only pays a true/false check

; The init reply and the replies when a save loads say whether the Voices log is at Full. Told to MantellaSubtitles.dll each time, as a
; save load starts it off again while the save keeps this switch
Function SetVoiceCheckOn(bool isOn)
    if isOn || _isVoiceCheckOn
        _hasLineCheckDll = MantellaSubtitles.SetLineChecksOn(isOn)
    endIf
    _isVoiceCheckOn = isOn
    if !isOn
        _voiceCheckCount = 0
    endIf
EndFunction

bool Function IsVoiceCheckOn()
    return _isVoiceCheckOn
EndFunction

bool Function HasLineCheckDll()
    return _hasLineCheckDll
EndFunction

Function AddVoiceCheck(string check)
    if !_isVoiceCheckOn
        return
    endIf
    if !_voiceChecks
        _voiceChecks = new string[64]
        _voiceCheckCount = 0
    endIf
    if _voiceCheckCount >= 64
        ; Nothing was sent for a long time. The older half goes: the newest are wanted
        int i = 0
        while i < 32
            int from = i + 32 ; Worked out first, as the compiler can reuse one temporary for an index and a value
            _voiceChecks[i] = _voiceChecks[from]
            i += 1
        endWhile
        _voiceCheckCount = 32
    endIf
    int place = _voiceCheckCount
    _voiceChecks[place] = check
    _voiceCheckCount = place + 1
EndFunction

; Puts the checks kept so far on the request, with MantellaSubtitles.dll's reports of the lines that finished, and forgets them
Function AddVoiceChecks(int handle)
    if !_isVoiceCheckOn
        return
    endIf
    string[] dllReports
    if _hasLineCheckDll
        dllReports = MantellaSubtitles.TakeLineReports()
    endIf
    int dllCount = 0
    if dllReports
        dllCount = dllReports.Length
    endIf
    int count = _voiceCheckCount
    if count + dllCount <= 0 || count + dllCount > 128
        if count + dllCount > 128
            Debug.Trace("Mantella: too many voice checks for one request, dropped")
        endIf
        _voiceCheckCount = 0
        return
    endIf
    ; Taken and emptied first, so a check added meanwhile goes with the next request
    string[] checks = _voiceChecks
    _voiceChecks = new string[64]
    _voiceCheckCount = 0
    string[] all = Utility.CreateStringArray(count + dllCount)
    int i = 0
    while i < count
        all[i] = "Game script: " + checks[i]
        i += 1
    endWhile
    int j = 0
    while j < dllCount
        int place = count + j ; Worked out first, as the compiler can reuse one temporary for an index and a value
        all[place] = "MantellaSubtitles.dll: " + dllReports[j]
        j += 1
    endWhile
    SKSE_HTTP.setStringArray(handle, conversation.mConsts.KEY_GAME_VOICE_CHECKS, all)
EndFunction

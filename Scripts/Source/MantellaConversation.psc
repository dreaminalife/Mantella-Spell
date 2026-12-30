Scriptname MantellaConversation extends Quest hidden

Import SKSE_HTTP
Import Utility

Topic property MantellaDialogueLine1 auto
Topic property MantellaDialogueLine2 auto
MantellaRepository property repository auto
MantellaConstants property mConsts auto
Faction Property MantellaConversationParticipantsFaction Auto
FormList Property Participants auto
Quest Property MantellaConversationParticipantsQuest auto
SPELL Property MantellaIsTalkingSpell Auto
MantellaEquipmentDescriber Property EquipmentDescriber auto
Actor Property PlayerRef Auto
VoiceType Property MantellaVoice00  Auto  
MantellaInterface property EventInterface Auto
ReferenceAlias Property Narrator Auto
MantellaListenerScript Property Listener Auto

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;           Globals           ;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

String[] _ingameEvents
String[] _extraRequestActions
int[] _actorHandles = None
Form[] _actorHandleActors ; Who each of _actorHandles is for, in the same order
Form[] _staleActors ; Were in the conversation before the last join or leave: their actor settings are built again by RefreshStaleActors
bool _actorsUpdated = false
int _contextHandle = 0
bool _does_accept_player_input = false
bool _isTalking = false
bool _hasBeenStopped = true
; Each start takes the next number, and ending a conversation moves it on too. So a start still being built when the conversation is ended,
; or when a save made while it was being built is loaded (EndAfterSaveLoad ends it), sees that and isn't sent: what it built is gone by then
int _startNumber = 0
Actor _lastNpcToSpeak = None
; Who spoke the last line out loud (never the narrator) and who they faced, so someone saying more than one sentence keeps facing the
; same person (GetNpcToLookAt)
Actor _lastLookSpeaker = None
Actor _lastLookTarget = None
bool _hasPlayerSpokenSince = false ; The player said something since the last NPC line: the next NPC faces the player
string _lastSpeakerName = ""
string _repeatingMessage = ""
string _location = ""
int _initialTime = 0
int _initialDay = 0 ; Whole days passed in the game, read with the hour
bool _useNarrator = False
int _lastTopicInfo = 0
float httpReceivedTime = 0.0
string lineToSpeakError = "Error: No line transmitted for actor to speak"
bool microphoneEnabledLastKnownStatus = false
Actor[] _cachedNearbyActors ; The people near the player at the last context, for actions aimed at someone not in the conversation
bool _waitingForActionResponse = true
int _actionResponseTimeout = 0
bool _npcInitiative = false
bool _isStoryVisit = false ; They walk up because of a story of World Stories, not picked by NPC Initiative
int _npcEventId = 0 ; The NPC Event the conversation acts out. 0 for any other conversation
bool _npcEventPlayerNoticeable = false
bool _hasNpcEventMonitorValues = false ; Set once MantellaListenerScript has checked the scene
bool _sendQuestChecksCatchUp = false ; Set when the start reply brought a new quest check list: fresh answers go with the next continue request
bool _isGroupStart = false ; The next conversation may start with more than one NPC (Talk to my companions in the Conversation Wheel)
bool _isShouting = false ; Shout (Conversation Wheel): anyone nearby can answer or join in. See MantellaShout
Actor[] _shoutNearby ; Who was last found nearby
int[] _shoutNearbyRefids ; Start with a 0 and an empty name, so they are never empty and "nobody nearby" still reaches the server
string[] _shoutNearbyNames
string[] _shoutBusyNames ; Nearby but busy (MantellaShout.FindNearbyForShout): they can hear, but can't join now. Sent with the nearby list
string[] _shoutBusyReasons ; Why, in the same order, for the log
string[] _shoutCantJoinNames ; Nearby by the Shout Mode page's Who Is Nearby, free to talk, but Who Can Join keeps them out (MantellaShout.FindNearbyForShout). Sent with the nearby list
string[] _shoutCantJoinReasons ; Why, in the same order, for the log
string _shoutNearbyShown = "" ; The names last shown with Show Who Can Join
bool _hasShownShoutNearby = false ; Show Who Can Join showed its note since Shout was cleared. Without it, the first "nobody can join" was never shown
Form[] _shoutSentActors ; The people nearby whose actor settings were sent, so the server has their bios and memories
int[] _shoutSentHandles ; Their full actor settings, in the same order, for someone who then joins instead of building them again. 0 for those sent with only their basics (buildNearbySetting)
bool _isShoutNearbyByShoutRules = false ; _shoutNearby was found with the Shout Mode page's rules, so a Nearby or Random Event can use it instead of scanning
int[] _shoutAddFailedRefids ; Who of the people picked could not be added. Sent with the next request
string[] _shoutAddFailedReasons ; Why, in the same order
bool _isRoomStart = false ; The next conversation starts with only the player, who says something to the room (Just saying something)
string _roomLine = "" ; What the player typed to say to the room. Sent as soon as the conversation is ready. Empty with a microphone
bool _isRoomFirstTurn = false ; The room conversation is waiting for the player's first line, which the player already asked to say
Actor[] _roomNearby ; Who MantellaShout.SayToRoom found nearby, so the start doesn't scan again
int _shoutScanId = 0 ; The room scan finding who is nearby for Shout, while it runs: since Shout was switched on, or while the player says something to the room with the microphone. Requests don't wait for it, except the player's line (WaitForShoutScan). 0 for none
Form[] _prebuiltActors ; People whose full actor settings were built before the start: the player, by the room scan while the player typed, or the people nearby, by the NPC Event check
int[] _prebuiltHandles ; Their actor settings, used by the start instead of building them again
string[] _fullBasicsKeys ; The keys SKSE_HTTP.FillActorBasics writes for buildActorSetting (FullBasicsKeys). Made once a conversation and save load
string[] _nearbyBasicsKeys ; The same for buildNearbySetting (NearbyBasicsKeys)
bool _basicsWithoutExtras = false ; SKSE_HTTP.FillActorBasics took only 12 keys (an older SKSE_HTTP.dll): the race and the rest are asked for here
bool _actorExtrasTrusted = false ; SKSE_HTTP's race and the rest were the game's own for enough people (MantellaListenerScript.ActorExtrasChecks)
bool _isAddingByShout = false ; AddShoutActors is adding people: Shout's search every 5 seconds waits, as it slowed the adding down
int _questChecksInstalled = 0 ; Whether MantellaQuestChecks.dll is loaded: 0 not asked yet, 1 yes, 2 no. Asked once a conversation and save load, not with every request
int _heardLinesInstalled = 0 ; The same for MantellaHeardLines.dll
; The text box gathers the game's details for the player's line while the player types (StartLineDetails), so Enter only adds the events
int _lineDetailsId = 0 ; Counts the gatherings started when the text box opens. Taking one, or the box closing, changes it, so one still running is unused
int _lineDetailsSentId = 0 ; The last gathering asked for. A newer _lineDetailsId was never asked for, so there is nothing to wait for
int _lineDetailsStartedId = 0 ; The last gathering that began running
int _lineDetailsDoneId = 0 ; The last gathering that finished
int _lineDetailsContext = 0 ; What it gathered: the line's context, without the events
int _lineDetailsMs = 0 ; How long its details took, but the search for people nearby, for the Timings log
int _lineDetailsSearchMs = 0 ; How long its search for people nearby for NPC actions took, for the Timings log. Counts the typing too: see OnLineDetails
bool _isGatheringLineDetails = false ; A gathering runs (OnLineDetails). Others wait for it: see WaitForLineDetailsGathering
int _freshPlayerHandle = 0 ; The player's actor settings the room scan built seconds before the start: not built again on the next ticks (RefreshStaleActors)
Form[] _nearbyBuiltActors ; The nearest people the room scan found, whose basics it built (buildNearbySetting): only what the Game Master needs for their bios and memories
int[] _nearbyBuiltHandles ; Their basics, in the same order. Sent by Shout (AddNewShoutActors), never used for someone who joins
Actor[] _npcEventNearby ; Who the NPC Event check found nearby, so the start doesn't scan again
bool _isRoomConversation = false ; Started by saying something to the room, until the first Private. Everyone in it joined by shouting, so that Private sends nobody away
bool _isGameMasterMode = false ; From MantellaSoftware's replies. Conversation, Nearby and Random Events need it
string _pendingEventKind = "" ; A Conversation, Nearby or Random Event picked on the wheel, until its result arrives. "" for none
string _pendingEventHint = ""
bool _isEventHintDone = false ; The hint was typed or cancelled, or not asked for
bool _isEventTurn = false ; It is the player's turn, so the event can be sent
bool _isEventSent = false
Actor[] _eventNearby ; Nearby and Random: who the event can be about, nearest first
Form[] _eventSentActors ; The people nearby sent in full with the event
int[] _eventSentHandles ; Their actor settings, in the same order
int _eventBuildId = 0 ; Counts the event builds asked for (StartEventBuild). The event ending changes it, so its build stops and the result is unused
int _eventBuildStartedId = 0 ; The last event build that began running
int _eventBuildDoneId = 0 ; The last event build whose people for the event itself are built
int _eventBuildAllDoneId = 0 ; The last event build whose people for Shout are built too
int _eventScanId = 0 ; Counts the searches started when the wheel opens (StartEventScan). A newer one changes it, so an older one's result is unused
int _eventScanSentId = 0 ; The last search asked for. A newer _eventScanId was never asked for, so there is nothing to wait for
int _eventScanStartedId = 0 ; The last search that began running
int _eventScanDoneId = 0 ; The last search that finished
Actor[] _eventScanNearby ; What the last finished search found: the people nearby, nearest first
bool _eventScanHasFollowers = false ; Whether that search included the active followers
float _eventScanTime = 0.0 ; When it finished, in real time
Form[] _eventPrebuiltActors ; People the pending event is about, built while the NPCs finished their line and the player typed the hint
int[] _eventPrebuiltHandles ; Their actor settings, in the same order
Form[] _shoutJoiners ; Who joined by shouting and is still in the conversation. Kept when Shout is switched off
string _confirmPrivateText = "" ; The text for the message box of ConfirmPrivate while it is open. "" otherwise
bool _holdForEventText = false ; An event's Show What Happened box is open: nobody speaks, and the player doesn't get the turn, until it is closed
bool _isParticipantsQuestRestartDue = false ; People joined or left while an event's box was open: WaitForEventText restarts the quest once it is closed
int _readingMs = 0 ; With the Timings log at Full: how long the game waited for the player to close an event's Show What Happened box. Sent with the next request, so the wait isn't the game's
; The player's turn before the start: with Automatic Greeting off the player speaks first, so they can type or speak while the game
; gathers the details for the start. What they said goes out once MantellaSoftware has the conversation (EndEarlyTurn)
bool _isEarlyTurnPending = false ; This start can give the early turn, once MantellaSoftware's reply to the first request says the player speaks first
bool _isEarlyTurn = false ; The early turn is on. Ends with the first reply after the start
string _earlyLine = "" ; Typed during the early turn
bool _isEarlyListening = false ; The microphone started listening during the early turn
Actor[] _startActors ; Who the conversation starts with, so the microphone hears their names from the first line
bool _isWalkingOver = false ; NPCs Walk Over to Talk sent someone over to the player who hasn't arrived yet
bool _isTimingOn = false ; This script's copy of whether MantellaSoftware's Timings log is at Full, kept by MantellaListenerScript (see Timings)
bool _isVoiceCheckOn = false ; This script's copy of whether MantellaSoftware's Voices log is at Full, kept by MantellaListenerScript (see Voice checks)
float _checkSayAt = 0.0 ; Voice checks: the real time just before the last checked line's Say. 0 before the first
float _checkTalkStartedAt = 0.0 ; When the talking check first saw someone talking after that Say. 0 if it didn't
float _checkTalkEndedAt = 0.0 ; When it last saw them stop. 0 if it didn't
int _checkTalkStarts = 0 ; How often it saw someone start talking after that Say
bool _checkWasTalkingAtSay = false ; The talking check said someone was talking right before that Say
bool _checkFinishWaitGaveUp = false ; The wait for the speaker to finish reached its limit (NPC speaking too long)
int _checkLineNumber = 0 ; Lines checked in this conversation
string _checkLastSpeaker = "" ; Who said the last checked line, until its end was noted (CheckLineEnd)
float _checkLastLength = 0.0 ; How long that line is, as MantellaSoftware sent it, in seconds

; Never assigned, so always None: arrays are cleared with these. Assigning None to an array fails in the game ("Cannot cast from None to
; Actor[]"), and a local array declared "= None" then can't take an array at all, so it stays None
Actor[] _noActors
Form[] _noForms
int[] _noInts
string[] _noStrings

event OnInit()
    RegisterForConversationEvents()
EndEvent

; Also called by MantellaListenerScript on every save load: a quest script never gets OnPlayerLoadGame. Without it, a save where this
; script stopped getting MantellaSoftware's replies could never end its conversation, so it could never start a new one either
Function RegisterForConversationEvents()
    _isAddingByShout = false ; A save made while people were being added: nothing is adding them now
    ; Made again with this load's MantellaVoiceClips.dll, installed or not. Kept in a save made while no conversation ran
    _fullBasicsKeys = _noStrings
    _nearbyBasicsKeys = _noStrings
    _basicsWithoutExtras = false ; This load's SKSE_HTTP.dll may be newer
    _questChecksInstalled = 0
    _heardLinesInstalled = 0
    _isGatheringLineDetails = false ; A save made while the details for a line were gathered: nothing gathers them now
    RegisterForModEvent("SKSE_HTTP_OnHttpReplyReceived","OnHttpReplyReceived")
    RegisterForModEvent("SKSE_HTTP_OnHttpErrorReceived","OnHttpErrorReceived")
    RegisterForModEvent(EventInterface.EVENT_ACTIONS_PREFIX + mConsts.ACTION_RELOADCONVERSATION,"OnReloadConversationActionReceived")
    RegisterForModEvent(EventInterface.EVENT_ACTIONS_PREFIX + mConsts.ACTION_ENDCONVERSATION,"OnEndConversationActionReceived")
    RegisterForModEvent(EventInterface.EVENT_ACTIONS_PREFIX + mConsts.ACTION_REMOVECHARACTER,"OnRemoveCharacterActionReceived")
    RegisterForModEvent(EventInterface.EVENT_ADD_EVENT,"OnAddEventReceived")
    RegisterForModEvent(EventInterface.EVENT_ACTION_RESPONSE_COMPLETED,"OnActionResponseCompleted")
    RegisterForModEvent(EVENT_BUILD_EVENT(),"OnEventBuild")
    RegisterForModEvent(EVENT_SCAN_EVENT(),"OnEventScan")
    RegisterForModEvent(LINE_DETAILS_EVENT(),"OnLineDetails")
EndFunction

string Function ROOM_SCAN_EVENT() global
    return "Mantella_RoomScan"
EndFunction

string Function EVENT_BUILD_EVENT() global
    return "Mantella_EventBuild"
EndFunction

string Function EVENT_SCAN_EVENT() global
    return "Mantella_EventScan"
EndFunction

string Function LINE_DETAILS_EVENT() global
    return "Mantella_LineDetails"
EndFunction

event OnUpdate()
    If (_repeatingMessage != "")
        Debug.Notification(_repeatingMessage)
        RegisterForSingleUpdate(10)
    EndIf
endEvent

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;    Start new conversation   ;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

; The next conversation is started by the NPC walking up to the player (NPC Initiative)
Function SetNpcInitiative()
    _npcInitiative = true
EndFunction

; Together with SetNpcInitiative: the NPC comes because of their story (World Stories), so they walk up whatever the settings about walking are
Function SetStoryVisit()
    _isStoryVisit = true
EndFunction

; What the NPC Initiative check built moments ago: the player's and the chosen one's actor settings. The start uses them instead of building
; them again, as an NPC Event's start does with its check's (SetNpcEventScan). Someone whose kept settings are no longer theirs is built anew
Function SetNpcInitiativeBuilt(Form[] builtActors, int[] builtHandles)
    _prebuiltActors = builtActors
    _prebuiltHandles = builtHandles
EndFunction

; The next conversation may start with more than one NPC
Function SetGroupStart()
    _isGroupStart = true
EndFunction

; The next conversation starts with only the player, who says something to the room. Someone nearby may answer, or nobody does.
; line is what the player typed, or empty when they speak with the microphone. nearby is who can hear it (MantellaShout.FindNearby)
; Called after the quest has started, as starting it resets this script's values. What the room scan built while the player typed
; (MantellaListenerScript keeps it), so the start doesn't build it again: builtActors and builtHandles, the basics of the nearest, and
; playerHandle, the player's full actor settings (0 if it didn't build them)
Function SetRoomStart(string line, Actor[] nearby, Form[] builtActors, int[] builtHandles, int playerHandle)
    _isRoomStart = true
    _roomLine = line
    _roomNearby = nearby
    _nearbyBuiltActors = builtActors
    _nearbyBuiltHandles = builtHandles
    if playerHandle != 0
        Form[] players = Utility.CreateFormArray(1)
        players[0] = PlayerRef
        int[] playerHandles = Utility.CreateIntArray(1)
        playerHandles[0] = playerHandle
        _prebuiltActors = players
        _prebuiltHandles = playerHandles
        _freshPlayerHandle = playerHandle
    endIf
EndFunction

bool _isSayingToRoom = false ; MantellaShout.SayToRoom is getting ready: the text box, or finding who is nearby

; False if a Say to the room is already getting ready. Checked and set in one step, so two presses can't both go ahead
bool Function BeginSayToRoom()
    if _isSayingToRoom
        return false
    endIf
    _isSayingToRoom = true
    return true
EndFunction

Function EndSayToRoom()
    _isSayingToRoom = false
EndFunction

; The next conversation acts out an NPC Event (see MantellaListenerScript). The id is sent with the start request
Function SetNpcEvent(int eventId)
    _npcEventId = eventId
EndFunction

; What the NPC Event check found and built moments ago: who is nearby, nearest first, and the actor settings of the nearest.
; The start uses them instead of scanning and building again, which took long in a crowded place
Function SetNpcEventScan(Actor[] nearby, Form[] builtActors, int[] builtHandles)
    _npcEventNearby = nearby
    _prebuiltActors = builtActors
    _prebuiltHandles = builtHandles
EndFunction

bool Function IsNpcEvent()
    return _npcEventId != 0
EndFunction

; The end was requested and the conversation is waiting for MantellaSoftware to save it
bool Function IsEnding()
    return _hasBeenStopped
EndFunction

; It is the player's turn: the game waits for the text box or the push-to-talk key. Used by the in-game test (MantellaEventTest).
; Not the early turn: the conversation hasn't started yet
bool Function IsPlayersTurn()
    return _does_accept_player_input && !_isEarlyTurn
EndFunction

; Says the line as if the player typed it in the text box. Only during the player's turn. Used by the in-game test of the talk settings (MantellaTalkTest)
Function SayAsPlayer(string line)
    if !_does_accept_player_input || line == ""
        return
    endIf
    _does_accept_player_input = False ; As the text box does after Enter
    ClearRepeatingMessage()
    SendTypedLine(line)
EndFunction

; What the player typed. During the early turn it waits until MantellaSoftware has the conversation (EndEarlyTurn)
Function SendTypedLine(string line)
    if _isEarlyTurn
        _earlyLine = line
    else
        sendRequestForPlayerInput(line, updateContext=True)
    endIf
EndFunction

; How many NPC lines have arrived from MantellaSoftware. Used by the in-game test (MantellaEventTest) to pick an event while one is spoken
int _npcLinesReceived = 0
int Function NpcLinesReceived()
    return _npcLinesReceived
EndFunction

; The people the last Nearby or Random Event that happened sent in full, nearest first. Used by the in-game test (MantellaEventTest)
Form[] _lastEventSentActors
Form[] Function LastEventSentActors()
    return _lastEventSentActors
EndFunction

; A Conversation, Nearby or Random Event was picked and its result has not arrived yet
bool Function IsEventPending()
    return _pendingEventKind != ""
EndFunction

; Sent with every continue request of an NPC Event: whether the player can be noticed. Who is nearby goes with the Shout values,
; as the scene runs in Shout from the start
Function SetNpcEventMonitorValues(bool playerNoticeable)
    _npcEventPlayerNoticeable = playerNoticeable
    _hasNpcEventMonitorValues = true
EndFunction

; The server picked the player watching the scene. They join before anyone speaks again. People nearby join by Shout (AddShoutActor)
Function AddNpcEventActor(Actor actorToAdd)
    Actor[] actors = new Actor[1]
    actors[0] = actorToAdd
    AddActors(actors)
    RequestContinueConversation()
EndFunction

function StartConversation(Actor[] actorsToStartConversationWith)
    _isTimingOn = Listener.IsTimingOn() ; Starting the quest reset this script's copy
    _isVoiceCheckOn = Listener.IsVoiceCheckOn()
    _startNumber += 1
    int thisStart = _startNumber
    ; Cleared right away, so an early return can't leave it set for the next conversation
    bool isNpcInitiative = _npcInitiative
    _npcInitiative = false
    bool isGroupStart = _isGroupStart
    _isGroupStart = false
    bool isRoomStart = _isRoomStart
    _isRoomStart = false
    string roomLine = _roomLine
    _roomLine = ""
    Actor[] roomNearby = _roomNearby
    _roomNearby = _noActors
    Actor[] npcEventNearby = _npcEventNearby
    _npcEventNearby = _noActors
    _isRoomFirstTurn = false
    if !isRoomStart && !isNpcInitiative && !IsNpcEvent()
        ClearPrebuiltActors() ; Only a room start, NPC Initiative and an NPC Event use them
    endIf
    if !isRoomStart && !isNpcInitiative && !IsNpcEvent() && _isTimingOn
        ; Steps from before aren't about this start. A room start keeps its room search, and NPC Initiative's and NPC Event's answers
        ; their own steps, added just before (their checks' steps went with the checks)
        ClearTimings()
    endIf
    float startedAt = TimingNow()
    _hasNpcEventMonitorValues = false
    _sendQuestChecksCatchUp = false
    ClearShout()
    _isEarlyTurn = false
    _earlyLine = ""
    _isEarlyListening = false
    _startActors = actorsToStartConversationWith
    ; Not when an NPC speaks first (NPC Initiative, NPC Events), or the player already said their line (saying something to the room)
    _isEarlyTurnPending = !isNpcInitiative && !IsNpcEvent() && !isRoomStart && actorsToStartConversationWith.Length >= 2 && ContainsActor(actorsToStartConversationWith, PlayerRef)
    _actorHandleActors = _noForms ; Everyone is built fresh, or taken from _prebuiltActors
    _staleActors = _noForms
    if(actorsToStartConversationWith.Length > 2 && !IsNpcEvent() && !isGroupStart) ; An NPC Event or a group start can start with more people
        Debug.Notification("Cannot start conversation. Conversation is already running.")
        return
    endIf

    int handle = SKSE_HTTP.createDictionary()
    SKSE_HTTP.setString(handle, mConsts.KEY_REQUESTTYPE, mConsts.KEY_REQUESTTYPE_INIT)
    ; send request to initialize Mantella settings (set LLM connection, start up TTS service, load character_df etc) 
    ; while waiting for actor info and context to be prepared below
    SKSE_HTTP.sendLocalhostHttpRequest(handle, repository.HttpPort, mConsts.HTTP_ROUTE_MAIN)
    
    AddActors(actorsToStartConversationWith)
    if isNpcInitiative
        ClearPrebuiltActors() ; Used by AddActors. Anyone who joins later is built fresh
    endIf
    _isStoryVisit = false ; Only for who starts the conversation, not for those who join

    if(actorsToStartConversationWith.Length < 2 && !isRoomStart) ; Saying something to the room starts with only the player
        Debug.Notification("Not enough characters to start a conversation.")
        _npcEventId = 0
        return
    endIf

    SKSE_HTTP.setString(handle, mConsts.KEY_REQUESTTYPE, mConsts.KEY_REQUESTTYPE_STARTCONVERSATION)
    SKSE_HTTP.setString(handle, mConsts.KEY_STARTCONVERSATION_WORLDID, PlayerRef.GetDisplayName() + repository.worldID)
    if (isNpcInitiative)
        SKSE_HTTP.setBool(handle, mConsts.KEY_STARTCONVERSATION_NPCINITIATIVE, true)
    endIf
    if (IsNpcEvent())
        SKSE_HTTP.setInt(handle, mConsts.KEY_NPCEVENT_ID, _npcEventId)
    endIf
    float contextStartedAt = TimingNow()
    BuildContext(true)
    int contextMs = MsSince(contextStartedAt)
    AddCurrentActorsAndContext(handle, true)
    float shoutStartedAt = TimingNow()
    if isRoomStart
        ; Starts already shouting, so MantellaSoftware starts it as a Shout conversation and its Game Master decides whether anyone answers
        _isShouting = true
        _shoutSentActors = Utility.CreateFormArray(0)
        _shoutSentHandles = Utility.CreateIntArray(0)
        SetShoutNearby(roomNearby) ; Found just before by MantellaShout.SayToRoom. Scanning again would delay the start
        AddShoutValues(handle) ; Uses the actor settings the room scan built while the player typed
        if roomLine != "" && Listener.StartTakesLine()
            ; The typed line goes with the start, so MantellaSoftware takes it at once. Waiting for the player's turn to send it took another
            ; request and reply, and the game's details were gathered again for it. The topic is for the line, if the player's lines are voiced
            SKSE_HTTP.setString(handle, mConsts.KEY_STARTCONVERSATION_PLAYERLINE, roomLine)
            SKSE_HTTP.setInt(handle, mConsts.KEY_CONTINUECONVERSATION_TOPICINFOFILE, GetNextTopicID())
        else
            _roomLine = roomLine ; The microphone, or an older MantellaSoftware: sent when the player's turn comes (GivePlayerTheTurn)
            _isRoomFirstTurn = true
        endIf
        _isRoomConversation = true
        ClearPrebuiltActors() ; Built while the player typed. Later requests build them fresh
        if !roomNearby || roomNearby.Length == 0
            _shoutScanId = StartRoomScan() ; Microphone: nobody was looked for yet. Found while the player speaks (WaitForShoutScan)
        endIf
    elseIf IsNpcEvent()
        ; An NPC Event runs in Shout from the start, so its Game Master can draw in anyone nearby. While the player watches,
        ; MantellaShout finds them with the NPC Event's rules. Sent with the start, so people who join heard the whole scene
        _isShouting = true
        _shoutSentActors = Utility.CreateFormArray(0)
        _shoutSentHandles = Utility.CreateIntArray(0)
        if npcEventNearby
            SetShoutNearby(NotInConversation(npcEventNearby)) ; Found by the NPC Event check moments ago. Scanning again would delay the start
        else
            RefreshShoutNearby()
        endIf
        AddShoutValues(handle) ; Uses the actor settings the check built
        ClearPrebuiltActors() ; Later requests build them fresh
    endIf
    int shoutMs = MsSince(shoutStartedAt)

    if repository.microphoneEnabled
        if repository.useHotkeyToStartMic
            SKSE_HTTP.setString(handle, mConsts.KEY_INPUTTYPE, mConsts.KEY_INPUTTYPE_PTT)
        else
            SKSE_HTTP.setString(handle, mConsts.KEY_INPUTTYPE, mConsts.KEY_INPUTTYPE_MIC)
        endIf
    Else
        SKSE_HTTP.setString(handle, mConsts.KEY_INPUTTYPE, mConsts.KEY_INPUTTYPE_TEXT)
    endIf
    microphoneEnabledLastKnownStatus = repository.microphoneEnabled

    if thisStart != _startNumber
        Debug.Trace("Mantella: a conversation start was ended, or its save loaded, while it was built. Not sent")
        return
    endIf
    AddVoiceChecks(handle) ; Before the timings, which go right before the heard lines
    if _isTimingOn
        AddTiming("Getting the start ready, putting the people in included", MsSince(startedAt))
        AddTiming("- the game's details for the start (location, weather, events, people nearby for actions)", contextMs)
        if isRoomStart || IsNpcEvent()
            AddTiming("- Shout's lists and the details of people nearby", shoutMs)
        endIf
        float lineFinishedAt = Listener.LineFinishedAt()
        if isRoomStart && roomLine != "" && lineFinishedAt > 0.0
            SKSE_HTTP.setInt(handle, mConsts.KEY_GAME_LINE_READY_MS, MsSince(lineFinishedAt)) ; The wait for an answer starts at Enter
        endIf
        AddTimings(handle)
    endIf
    AddHeardLines(handle)
    SKSE_HTTP.sendLocalhostHttpRequest(handle, repository.HttpPort, mConsts.HTTP_ROUTE_MAIN)
    ; string address = "http://localhost:" + mConsts.HTTP_PORT + "/" + mConsts.HTTP_ROUTE_MAIN
    ; Debug.Notification("Sent StartConversation http request to " + address)
    int eventHandle = ModEvent.Create(EventInterface.EVENT_CONVERSATION_STARTED)
    if (eventHandle)        
        ModEvent.Send(eventHandle)
    endIf
endFunction

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;    Continue conversation    ;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

Function AddActorsToConversation(Actor[] actorsToAdd)
    AddActors(actorsToAdd)    
EndFunction

Function RemoveActorsFromConversation(Actor[] actorsToRemove)
    RemoveActors(actorsToRemove)  
EndFunction

Function SetIsTalking(bool isTalking)
    _isTalking = isTalking
    if _isVoiceCheckOn ; Voice checks: when the speaker of the last line started and stopped talking
        if _checkSayAt > 0.0
            float now = Utility.GetCurrentRealTime()
            if isTalking
                if _checkTalkStartedAt <= 0.0
                    _checkTalkStartedAt = now
                endIf
                _checkTalkStarts += 1
            else
                _checkTalkEndedAt = now
            endIf
        endIf
    endIf
EndFunction

bool Function GetIsTalking()
    return _isTalking
EndFunction

int Function GetNextTopicID()
    If (_lastTopicInfo == 0 || _lastTopicInfo == 2)
        return 1
    Else
        return 2
    EndIf
EndFunction

Topic Function GetTopicToUse(int transmittedID)
    If (transmittedID == 2)
        return MantellaDialogueLine2
    Else
        return MantellaDialogueLine1
    EndIf
EndFunction

event OnHttpReplyReceived(int typedDictionaryHandle)
    ; httpReceivedTime = Utility.GetCurrentRealTime()
    ; NOTE: When testing run times, remember to factor in the time it takes to trace a message (noted below) and subtract this number to get the "true" operation run time
    ; Debug.Trace((Utility.GetCurrentRealTime() - httpReceivedTime) + " seconds to trace a message", 2)
    string replyType = SKSE_HTTP.getString(typedDictionaryHandle, mConsts.KEY_REPLYTYPE ,"error")
    ; Debug.Trace((Utility.GetCurrentRealTime() - httpReceivedTime) + " seconds to determine reply type", 2)
    IF replyType == mConsts.KEY_REPLYTTYPE_INITCOMPLETED
        SetTimingOn(SKSE_HTTP.getBool(typedDictionaryHandle, mConsts.KEY_TIMINGS_FULL, false))
        _isVoiceCheckOn = SKSE_HTTP.getBool(typedDictionaryHandle, mConsts.KEY_VOICE_CHECKS_ON, false) ; MantellaListenerScript tells MantellaSubtitles.dll
        Listener.SetStartTakesLine(SKSE_HTTP.getBool(typedDictionaryHandle, mConsts.KEY_STARTTAKESLINE, false))
        Listener.SetAnswerAgainWaits(SKSE_HTTP.getBool(typedDictionaryHandle, mConsts.KEY_ANSWERAGAIN_WAITS, false))
        if _isEarlyTurnPending
            _isEarlyTurnPending = false
            int thisStart = _startNumber
            if SKSE_HTTP.getBool(typedDictionaryHandle, mConsts.KEY_PLAYERSPEAKSFIRST, false) && thisStart == _startNumber ; Not ended meanwhile
                _isEarlyTurn = true
                GivePlayerTheTurn()
            endIf
        endIf
    ElseIf replyType == mConsts.KEY_REPLYTYPE_INTERRUPTRECEIVED || replyType == mConsts.KEY_REPLYTYPE_LISTENINGBEFORESTART
        None
    ElseIf replyType == mConsts.KEY_REPLYTYPE_WORLDSTORIES
        None ; Not about the conversation. MantellaListenerScript answers it
    ElseIf replyType == mConsts.KEY_REPLYTYPE_ANSWERAGAIN
        AnswerAgainFromEditor()
    ElseIf replyType == mConsts.KEY_REPLYTYPE_SHOWRECEIVED
        ; Shown once the picture is taken, so the note isn't in it
        If SKSE_HTTP.getBool(typedDictionaryHandle, mConsts.KEY_SHOW_TAKEN, false)
            Debug.Notification("You show them what you see")
        ElseIf IsRunning()
            Debug.Notification("Mantella couldn't take a picture of the game")
        EndIf
    ElseIf (replyType != "error")
        ContinueConversation(replyType, typedDictionaryHandle)        
    Else
        If (!IsRunning())
            return ; Not about a conversation, e.g. a failed NPC Initiative check
        EndIf
        string errorMessage = SKSE_HTTP.getString(typedDictionaryHandle, "mantella_message","Error: Received an error reply from MantellaSoftware but there was no error message attached.")
        Debug.Notification(errorMessage)
        CleanupConversation()
    EndIf
endEvent

; Show What You Said: the player's line, as the NPCs got it, as a subtitle over the player. The DLL call doesn't wait for the next frame.
; Mantella.exe doesn't send it with the player's voiced line (Voice Player Input), whose own subtitle shows the same words
function ShowWhatYouSaid(string line)
    if line == "" || line == "." || !repository.showWhatYouSaid
        return
    endIf
    int ms = mConsts.PLAYER_LINE_SUBTITLE_BASE_MS + StringUtil.GetLength(line) * mConsts.PLAYER_LINE_SUBTITLE_MS_PER_CHARACTER
    if ms > mConsts.PLAYER_LINE_SUBTITLE_LONGEST_MS
        ms = mConsts.PLAYER_LINE_SUBTITLE_LONGEST_MS
    endIf
    MantellaSubtitles.AddTopicAndSubtitleForSpeaker(PlayerRef, line, ms)
endFunction

function ContinueConversation(string nextAction, int handle)
    ; Debug.Notification(nextAction)
    ; An event's box is still open (OnConversationEventResult asked to go on as it opened): a line, the player's turn or the end waits until
    ; it is closed. Adding whoever joins doesn't wait, so they are added and their first line is written while the player reads
    if _holdForEventText && (nextAction == mConsts.KEY_REPLYTYPE_NPCTALK || nextAction == mConsts.KEY_REPLYTYPE_NPCACTION || nextAction == mConsts.KEY_REPLYTYPE_PLAYERTALK || nextAction == mConsts.KEY_REPLYTYPE_ENDCONVERSATION || nextAction == mConsts.KEY_REQUESTTYPE_TTS)
        WaitForEventTextClosed(nextAction == mConsts.KEY_REPLYTYPE_NPCTALK || nextAction == mConsts.KEY_REPLYTYPE_NPCACTION)
    endIf
    if _isShouting && SKSE_HTTP.getBool(handle, mConsts.KEY_SHOUT_UNAVAILABLE, false)
        ClearShout()
        Debug.Notification("Shout needs the Game Master model. Set it up in Mantella's settings")
    endIf
    if SKSE_HTTP.hasKey(handle, mConsts.KEY_GAMEMASTERMODE) ; In the start, continue and event replies. It can change mid-conversation
        _isGameMasterMode = SKSE_HTTP.getBool(handle, mConsts.KEY_GAMEMASTERMODE, false)
    endIf
    if SKSE_HTTP.hasKey(handle, mConsts.KEY_PLAYER_LINE) ; Only on the reply that took the player's line
        ShowWhatYouSaid(SKSE_HTTP.getString(handle, mConsts.KEY_PLAYER_LINE, ""))
    endIf
    ; Only a reply in which an NPC speaks, or the end, takes the early turn back. Every other reply reaches this script too, such as the voice
    ; clips' (voice_clip_delivered_result): one that arrived before player_talk took the turn back and dropped what the player had typed
    if _isEarlyTurn && (nextAction == mConsts.KEY_REPLYTYPE_NPCTALK || nextAction == mConsts.KEY_REPLYTYPE_NPCACTION || nextAction == mConsts.KEY_REPLYTYPE_ENDCONVERSATION)
        EndEarlyTurn(false) ; An NPC speaks first after all
    endIf
    if(nextAction == mConsts.KEY_REPLYTTYPE_STARTCONVERSATIONCOMPLETED)
        _hasBeenStopped = false
        _isEarlyTurnPending = false ; A late reply to the first request doesn't give the turn now
        if(SKSE_HTTP.hasKey(handle,mConsts.KEY_STARTCONVERSATION_USENARRATOR))
            _useNarrator = SKSE_HTTP.getBool(handle, mConsts.KEY_STARTCONVERSATION_USENARRATOR, false)
        endif
        if(SKSE_HTTP.hasKey(handle, mConsts.KEY_QUESTCHECKS_LIST))
            ; The quest check list was out of date, so the answers sent with the start were unusable
            if repository.SetQuestCheckList(SKSE_HTTP.getNestedDictionary(handle, mConsts.KEY_QUESTCHECKS_LIST), mConsts)
                _sendQuestChecksCatchUp = true
                _actorsUpdated = true ; So MantellaSoftware can update what the NPCs know
            endIf
        endif
        ;Debug.Notification("Conversation started.")
        ; An NPC Event's text is still being read. MantellaSoftware writes and voices the first line meanwhile, so it is ready once the box is closed
        float holdStartedAt = TimingNow()
        bool wasHeld = _holdForEventText
        while _holdForEventText
            Utility.WaitMenuMode(0.02) ; Each look is about a frame, so the box closing is noticed at once
        endWhile
        _readingMs = 0
        if _isTimingOn
            if wasHeld
                _readingMs = MsSince(holdStartedAt)
                AddTiming("Waiting while you read what happened (Show What Happened), before asking for the first line", _readingMs)
            endIf
        endIf
        RequestContinueConversation()
    elseIf(nextAction == mConsts.KEY_REPLYTYPE_NPCTALK)
        ; The NPCs have the turn: "Listening..." isn't true anymore. Answer again in MantellaSoftware's conversation editor answers the
        ; request that listened for the player's voice with this
        ClearRepeatingMessage()
        _npcLinesReceived += 1
        ; Debug.Trace((Utility.GetCurrentRealTime() - httpReceivedTime) + " seconds to realise NPC needs to respond", 2)
        int npcTalkHandle = SKSE_HTTP.getNestedDictionary(handle, mConsts.KEY_REPLYTYPE_NPCTALK)
        ; Debug.Trace((Utility.GetCurrentRealTime() - httpReceivedTime) + " seconds to get NPC talk handle", 2)
        ProcessNpcSpeak(npcTalkHandle)
        RequestContinueConversation()
    elseIf(nextAction == mConsts.KEY_REPLYTYPE_PLAYERTALK)
        If (_isEarlyTurn)
            EndEarlyTurn(true)
        ElseIf (_pendingEventKind != "")
            ; An event was picked: it is sent now, in the player's turn, instead of listening to the player
            _isEventTurn = true
            TrySendPendingEvent()
        Else
            GivePlayerTheTurn()
        EndIf
    elseIf(nextAction == mConsts.KEY_REPLYTYPE_CONVERSATIONEVENT)
        OnConversationEventResult(handle)
    elseIf (nextAction == mConsts.KEY_REQUESTTYPE_TTS)
        ClearRepeatingMessage()
        string transcribe = SKSE_HTTP.getString(handle, mConsts.KEY_TRANSCRIBE, "*Complete gibberish*")
        sendRequestForPlayerInput(transcribe, updateContext=True)
    elseIf(nextAction == mConsts.KEY_REPLYTYPE_NPCACTION)
        int npcActionHandle = SKSE_HTTP.getNestedDictionary(handle, mConsts.KEY_REPLYTYPE_NPCACTION)
        bool updateInGameEvents = SKSE_HTTP.getBool(npcActionHandle, mConsts.ACTION_REQUIRES_RESPONSE, false)
        if updateInGameEvents
            _waitingForActionResponse = true ; Before the actions go out: their answer can come back before RequestContinueConversation waits
        endIf
        ProcessNpcAction(npcActionHandle)
        RequestContinueConversation(updateInGameEvents=updateInGameEvents)
    elseIf(nextAction == mConsts.KEY_REPLYTYPE_SHOUT_ADDACTOR)
        AddShoutActors(SKSE_HTTP.getIntArray(handle, mConsts.KEY_SHOUT_ADDACTOR_REFIDS))
    elseIf(nextAction == mConsts.KEY_REPLYTYPE_ENDCONVERSATION)
        if !IsRunning()
            return ; Already ended in the game, e.g. by loading a save (EndAfterSaveLoad)
        endIf
        if !_hasBeenStopped && Participants.GetSize() < 2 && IsPlayerInConversation()
            Debug.Notification("Nobody answers") ; The player said something to the room. Not when the player ended it
        endIf
        CleanupConversation()
    endIf
endFunction

; The player's turn: what they typed to say to the room is sent, the microphone starts listening, or the game waits for the text box
Function GivePlayerTheTurn()
    _does_accept_player_input = True
    If (_isRoomFirstTurn)
        ; The player asked to say something to the room: what they typed is sent now, or the microphone starts listening
        _isRoomFirstTurn = false
        string line = _roomLine
        _roomLine = ""
        If (line != "")
            _does_accept_player_input = False
            sendRequestForPlayerInput(line, updateContext=True)
        Else
            sendRequestForVoiceTranscribe()
        EndIf
    ElseIf (repository.microphoneEnabled && !repository.useHotkeyToStartMic)
        sendRequestForVoiceTranscribe()
    Else
        ShowRepeatingMessage("Awaiting player input...")
        WaitForAnswerAgain()
    EndIf
EndFunction

; The player types or uses push to talk, so nothing reaches MantellaSoftware until their line, and Answer again in its conversation editor
; couldn't reach the game. So the game asks now, and the reply comes once Answer again is clicked (AnswerAgainFromEditor). Whatever the game
; sends next ends the wait, with a reply that is ignored. One request per turn, nothing repeats. Not with an older MantellaSoftware: it
; doesn't know the request, and its error reply would end the conversation
Function WaitForAnswerAgain()
    if _hasBeenStopped || _isEarlyTurn || !Listener.AnswerAgainWaits()
        return
    endIf
    int handle = SKSE_HTTP.createDictionary()
    SKSE_HTTP.setString(handle, mConsts.KEY_REQUESTTYPE, mConsts.KEY_REQUESTTYPE_WAITFORANSWERAGAIN)
    SKSE_HTTP.sendLocalhostHttpRequest(handle, repository.HttpPort, mConsts.HTTP_ROUTE_MAIN)
EndFunction

; Answer again was clicked in MantellaSoftware's conversation editor during the player's turn (WaitForAnswerAgain). The game sends "." as if
; the player typed it, and the NPCs answer again. A line still being typed in the text box isn't sent (GetPlayerTextInput)
Function AnswerAgainFromEditor()
    if !IsRunning() || _hasBeenStopped || !_does_accept_player_input || _isEarlyTurn
        return ; The player's line, an event or the end went out first
    endIf
    _does_accept_player_input = False ; The text box and the push-to-talk key do nothing now
    _answerAgainCount += 1
    ClearRepeatingMessage()
    sendRequestForPlayerInput(".", updateContext=True)
EndFunction

; The first reply after the start ends the early turn. With the player's turn, what the player typed meanwhile is sent now, and a
; microphone already listening gets the request for what was said. Otherwise the turn is taken back
Function EndEarlyTurn(bool isPlayersTurn)
    _isEarlyTurn = false
    string line = _earlyLine
    _earlyLine = ""
    bool wasListening = _isEarlyListening
    _isEarlyListening = false
    If (!isPlayersTurn)
        _does_accept_player_input = false
        ClearRepeatingMessage()
        If (line != "")
            Debug.Notification("Your line wasn't sent")
        EndIf
    ElseIf (line != "")
        sendRequestForPlayerInput(line, updateContext=True)
    ElseIf (wasListening)
        _does_accept_player_input = True
        sendRequestForVoiceTranscribe()
    Else
        ; The player still has the turn: the text box or the push-to-talk key works as usual from now on
        WaitForAnswerAgain()
    EndIf
EndFunction

; Without buildNewNearby, the people nearby whose actor settings aren't built yet go with a later request (AddShoutValues)
function RequestContinueConversation(bool updateInGameEvents = false, bool buildNewNearby = true)
    if(!_hasBeenStopped)
        float startedAt = TimingNow()
        int actionWaitMs = 0
        int handle = SKSE_HTTP.createDictionary()
        SKSE_HTTP.setString(handle, mConsts.KEY_REQUESTTYPE, mConsts.KEY_REQUESTTYPE_CONTINUECONVERSATION)

        ; _lastTopicInfo is only updated once a voiceline actually plays (see ProcessNpcSpeak)
        ; If this request does not result in a voiceline (eg the reply is "playertalk"),
        ; the same topic ID is re-sent on the next request instead of being skipped,
        ; keeping the alternation in sync with what was last heard in-game
        SKSE_HTTP.setInt(handle, mConsts.KEY_CONTINUECONVERSATION_TOPICINFOFILE, GetNextTopicID())

        if(_extraRequestActions && _extraRequestActions.Length > 0)
            ;Debug.Notification("_extraRequestActions contains items. Sending them along with continue!")
            SKSE_HTTP.setStringArray(handle, mConsts.KEY_REQUEST_EXTRA_ACTIONS, _extraRequestActions)
            ClearExtraRequestAction()
            ;Debug.Notification("_extraRequestActions got cleared. Remaining items: " + _extraRequestActions.Length)
        endif

        if updateInGameEvents
            _contextHandle = SKSE_HTTP.createDictionary()

            ; Wait for action to complete with timeout
            float actionWaitStartedAt = TimingNow()
            _actionResponseTimeout = 0
            while _waitingForActionResponse && _actionResponseTimeout < 50
                Utility.Wait(0.1)
                _actionResponseTimeout += 1
            endWhile
            actionWaitMs = MsSince(actionWaitStartedAt)

            _waitingForActionResponse = true ; Reset for next action

            string[] past_events = deepcopy(_ingameEvents)
            SKSE_HTTP.setStringArray(_contextHandle, mConsts.KEY_CONTEXT_INGAMEEVENTS, past_events)
            ClearIngameEvent()
            AddStoryPlace(_contextHandle)
            SKSE_HTTP.setNestedDictionary(handle, mConsts.KEY_CONTEXT, _contextHandle)
        endIf

        if _sendQuestChecksCatchUp
            AddQuestCheckResults(handle)
            _sendQuestChecksCatchUp = false
        endIf

        if _actorsUpdated
            SKSE_HTTP.setNestedDictionariesArray(handle, mConsts.KEY_ACTORS, _actorHandles)
            _actorsUpdated = false
        endIf

        if IsNpcEvent() && _hasNpcEventMonitorValues
            SKSE_HTTP.setBool(handle, mConsts.KEY_NPCEVENT_PLAYERNOTICEABLE, _npcEventPlayerNoticeable)
        endIf

        float shoutStartedAt = TimingNow()
        bool wasShouting = _isShouting
        AddShoutValues(handle, buildNewNearby)
        int shoutMs = MsSince(shoutStartedAt)

        if repository.microphoneEnabled != microphoneEnabledLastKnownStatus
            if repository.microphoneEnabled
                if repository.useHotkeyToStartMic
                    SKSE_HTTP.setString(handle, mConsts.KEY_INPUTTYPE, mConsts.KEY_INPUTTYPE_PTT)
                else
                    SKSE_HTTP.setString(handle, mConsts.KEY_INPUTTYPE, mConsts.KEY_INPUTTYPE_MIC)
                endIf
            Else
                SKSE_HTTP.setString(handle, mConsts.KEY_INPUTTYPE, mConsts.KEY_INPUTTYPE_TEXT)
            endIf
            microphoneEnabledLastKnownStatus = repository.microphoneEnabled
        endIf

        AddVoiceChecks(handle) ; Before the timings, which go right before the heard lines
        if _isTimingOn
            if wasShouting
                AddTiming("Getting the next request ready", MsSince(startedAt))
                if updateInGameEvents
                    AddTiming("- waiting for the game's answer to an action", actionWaitMs)
                endIf
                AddTiming("- Shout's lists and the details of newcomers", shoutMs)
            endIf
            if _readingMs > 0
                SKSE_HTTP.setInt(handle, mConsts.KEY_GAME_READING_MS, _readingMs)
                _readingMs = 0
            endIf
            AddTimings(handle)
        endIf
        AddHeardLines(handle)
        SKSE_HTTP.sendLocalhostHttpRequest(handle, repository.HttpPort, mConsts.HTTP_ROUTE_MAIN)
    EndIf
endFunction

function ProcessNpcSpeak(int handle)
    string speakerName = SKSE_HTTP.getString(handle, mConsts.KEY_ACTOR_SPEAKER, "Error: No speaker transmitted for action 'NPC talk'")
    ; Debug.Trace((Utility.GetCurrentRealTime() - httpReceivedTime) + " seconds to get speaker name", 2)
    ;Debug.Notification("Transmitted speaker name: "+ speakerName)
    Actor speaker = None
    bool isNarration = False
    float lineDuration = 0
    if _useNarrator
        isNarration = SKSE_HTTP.getBool(handle, mConsts.KEY_ACTOR_ISNARRATION, false)
    endIf
    if isNarration
        speaker = Narrator.GetReference() as Actor
        speakerName = "MantellaNarrator"
        lineDuration = SKSE_HTTP.getFloat(handle, mConsts.KEY_ACTOR_DURATION, 0)
        ;Debug.Notification("Using Narrator.")
    ; If actor is already loaded, do not load again from actors list
    elseif speakerName == _lastSpeakerName
        speaker = _lastNpcToSpeak
    else
        speaker = GetActorInConversation(speakerName)
    endIf
    
    ; Debug.Trace((Utility.GetCurrentRealTime() - httpReceivedTime) + " to get actor based on speaker name", 2)
    ;Debug.Notification("Chosen Actor: "+ speaker.GetDisplayName())

    StopArrivedWalkOvers()
    if speaker != none
        WaitForNpcToFinishSpeaking(speaker, _lastNpcToSpeak)
        ; Debug.Trace((Utility.GetCurrentRealTime() - httpReceivedTime) + " seconds to wait for last NPC to finish speaking", 2)
        string lineToSpeak = SKSE_HTTP.getString(handle, mConsts.KEY_ACTOR_LINETOSPEAK, lineToSpeakError)
        ; Debug.Trace((Utility.GetCurrentRealTime() - httpReceivedTime) + " seconds to prepare response data", 2)
        int topicID = SKSE_HTTP.getInt(handle, mConsts.KEY_CONTINUECONVERSATION_TOPICINFOFILE, 1)

        if lineToSpeak != lineToSpeakError
            Topic topicToUse = GetTopicToUse(topicID)
            bool isPlayer = speaker == PlayerRef
            ; Voice checks: the voice type before and right after setting MantellaVoice00, read back from the game. Only read after
            ; setting it, so the time between setting it, Say and switching it back stays as it is without the checks
            bool checking = _isVoiceCheckOn && !isNarration
            VoiceType voiceBefore = None
            VoiceType voiceSet = None
            if isPlayer
                VoiceType orgRaceDefaultVoice = SKSE_HTTP.GetRaceDefaultVoiceType(speaker)
                SKSE_HTTP.SetRaceDefaultVoiceType(speaker,MantellaVoice00)
                if checking
                    voiceBefore = orgRaceDefaultVoice
                    voiceSet = SKSE_HTTP.GetRaceDefaultVoiceType(speaker)
                endIf

                NpcSpeak(speaker, lineToSpeak, topicToUse, false, lineDuration)
                SKSE_HTTP.SetRaceDefaultVoiceType(speaker,orgRaceDefaultVoice)
            else
                VoiceType orgVoice = SKSE_HTTP.GetVoiceType(speaker)
                ; Debug.Trace((Utility.GetCurrentRealTime() - httpReceivedTime) + " seconds to get orinal voice type", 2)
                SKSE_HTTP.SetVoiceType(speaker, MantellaVoice00)
                ; Debug.Trace((Utility.GetCurrentRealTime() - httpReceivedTime) + " seconds to set voice type", 2)
                if checking
                    voiceBefore = orgVoice
                    voiceSet = SKSE_HTTP.GetVoiceType(speaker)
                endIf

                NpcSpeak(speaker, lineToSpeak, topicToUse, isNarration, lineDuration)
                SKSE_HTTP.SetVoiceType(speaker, orgVoice)
            endif
            if checking
                float switchedBackAt = Utility.GetCurrentRealTime()
                CheckLine(speaker, speakerName, isPlayer, topicID, SKSE_HTTP.getFloat(handle, mConsts.KEY_ACTOR_DURATION, 0), voiceBefore, voiceSet, switchedBackAt)
            endIf
            _lastNpcToSpeak = speaker
            _lastSpeakerName = speakerName
            ; Track the topic of the last voiceline actually played so that GetNextTopicID()
            ; always alternates relative to the last audible line
            ; Playing the same topic twice in a row can cause the engine to replay the
            ; previous (cached) voiceline instead of the newly written audio file
            _lastTopicInfo = topicID
        endIf
        ; Get actions only after the NPC starts speaking to improve response times. Not for a speaker who isn't in the conversation:
        ; RaiseActionEvent would give them to someone else
        int[] actionsHandles = SKSE_HTTP.getNestedDictionariesArray(handle, mConsts.KEY_ACTOR_ACTIONS)
        if actionsHandles && actionsHandles.Length > 0
            RaiseActionEvent(speaker, actionsHandles)
        endIf
    endIf
endFunction


function ProcessNpcAction(int handle)
    int[] actionsHandles = SKSE_HTTP.getNestedDictionariesArray(handle, mConsts.KEY_ACTOR_ACTIONS)
    if actionsHandles && actionsHandles.Length > 0
        ; Who acts, when given: the last NPC to speak may be someone else in a group. None falls back in RaiseActionEvent
        Actor speaker = GetActorInConversation(SKSE_HTTP.getString(handle, mConsts.KEY_ACTOR_SPEAKER, ""))
        RaiseActionEvent(speaker, actionsHandles)
    endIf
endFunction

function WaitForVoiceAssignment(Actor speaker, bool isPlayer)
    bool hasVoiceChanged = false
    float totalWaitTime = 0
    VoiceType currentVoice
    while hasVoiceChanged == false
        if isPlayer
            currentVoice = SKSE_HTTP.GetRaceDefaultVoiceType(speaker)
        else
            currentVoice = SKSE_HTTP.GetVoiceType(speaker)
        endIf

        if currentVoice == MantellaVoice00
            hasVoiceChanged = true
        elseIf totalWaitTime > 5
            Debug.Notification("Could not assign voiceline to NPC")
            hasVoiceChanged = true
        else
            Utility.Wait(0.01)
            totalWaitTime += 0.01
        endIf
    endWhile
endFunction

function NpcSpeak(Actor actorSpeaking, string lineToSay, Topic topicToUse, bool isSpokenByNarrator, float lineDuration)
    MantellaSubtitles.SetInjectTopicAndSubtitleForSpeaker(actorSpeaking, topicToUse, lineToSay)
    if _isVoiceCheckOn ; Voice checks: everything about this line is timed from here. Not a narration's: it isn't checked
        if !isSpokenByNarrator
            _checkTalkStartedAt = 0.0
            _checkTalkEndedAt = 0.0
            _checkTalkStarts = 0
            _checkWasTalkingAtSay = _isTalking
            _checkSayAt = Utility.GetCurrentRealTime()
        endIf
    endIf
    actorSpeaking.Say(topicToUse, abSpeakInPlayersHead=isSpokenByNarrator)
    ; Debug.Trace((Utility.GetCurrentRealTime() - httpReceivedTime) + " seconds to start speaking", 2)
    If (!isSpokenByNarrator)
        Actor NpcToLookAt = GetNpcToLookAt(actorSpeaking)
        _lastLookSpeaker = actorSpeaking
        _lastLookTarget = NpcToLookAt
        if actorSpeaking != PlayerRef
            _hasPlayerSpokenSince = false
        endIf
        actorSpeaking.SetLookAt(NpcToLookAt)
        NpcToLookAt.SetLookAt(actorSpeaking)
        WaitForNpcToStartSpeaking(actorSpeaking)
    Else
        ; Narrations do not have an actor to apply the IsTalking spell to, so a wait time needs to be forced here
        Utility.Wait(lineDuration)
    EndIf
endfunction

function WaitForNpcToStartSpeaking(Actor actorSpeaking)
    actorSpeaking.RemoveSpell(MantellaIsTalkingSpell)
    actorSpeaking.AddSpell(MantellaIsTalkingSpell, False)
    Utility.Wait(0.02)
    float waited = 0.02
    while !_isTalking && waited < 0.5
        actorSpeaking.RemoveSpell(MantellaIsTalkingSpell)
        actorSpeaking.AddSpell(MantellaIsTalkingSpell, False)
        Utility.Wait(0.05)
        waited += 0.05
    endWhile
    ; The spell stays on: a line that starts later is still noticed at the spell's next check
endfunction

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;        Voice checks         ;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; For MantellaSoftware's Voices log at Full (see MantellaListenerScript's Voice checks): what this script saw of each line. With
; MantellaSubtitles.dll's own report of the line, it tells apart why an NPC is silent while the subtitle races by: the voice type wasn't
; MantellaVoice00 when the game picked the file, the game played another file than the one MantellaSoftware wrote, or the NPC was busy
; with something else

; The line that just started: the voice types, when the NPC started talking and when the voice type was switched back, all counted from
; Say, and where the NPC is
Function CheckLine(Actor speaker, string speakerName, bool isPlayer, int topicID, float lineLength, VoiceType voiceBefore, VoiceType voiceSet, float switchedBackAt)
    _checkLineNumber += 1
    string check = "Line " + _checkLineNumber + " by " + speakerName + " (" + MantellaActorChecks.FormIdHex(speaker.GetFormID()) + "), topic " + topicID + ", " + lineLength + " s long."
    string voiceKind = "Voice type"
    if isPlayer
        voiceKind = "The player's race's voice type"
    endIf
    check += " " + voiceKind + " before: " + VoiceTypeName(voiceBefore) + "; read back after setting MantellaVoice00: " + VoiceTypeName(voiceSet)
    if voiceSet != MantellaVoice00
        check += " (NOT MantellaVoice00: the game looks for the line's voice file in another folder)"
    endIf
    check += "."
    if _checkWasTalkingAtSay
        check += " The talking check already said someone was talking right before Say."
    endIf
    if _checkTalkStartedAt > 0.0
        check += " Seen talking " + MsBetween(_checkSayAt, _checkTalkStartedAt) + " ms after Say."
    else
        check += " Not seen talking within the half second waited."
    endIf
    check += " Voice type switched back " + MsBetween(_checkSayAt, switchedBackAt) + " ms after Say."
    ; Someone with no body loaded or far away can't be heard, and someone in a scene or in the game's own dialogue may say other lines
    check += " Body loaded: " + speaker.Is3DLoaded()
    if !isPlayer
        check += ", " + (speaker.GetDistance(PlayerRef) as int) + " units from the player"
        string sceneNote = MantellaActorChecks.SceneDetails(speaker)
        if sceneNote != ""
            check += ", in " + sceneNote
        endIf
        if speaker.IsInDialogueWithPlayer()
            check += ", in the game's own dialogue with the player"
        endIf
    endIf
    check += "."
    if _checkLineNumber == 1
        ; How busy the game's scripts are: every wait in the line's checks takes at least this long
        float waitStartedAt = Utility.GetCurrentRealTime()
        Utility.Wait(0.01)
        check += " A 0.01 s wait took " + MsBetween(waitStartedAt, Utility.GetCurrentRealTime()) + " ms. MantellaSubtitles.dll checks lines too: " + Listener.HasLineCheckDll() + "."
    endIf
    Listener.AddVoiceCheck(check)
    _checkLastSpeaker = speakerName
    _checkLastLength = lineLength
EndFunction

; The end of the last checked line, once the next line has waited for it, or the conversation ends: when the talking check saw the NPC
; stop, and how long the wait took. The talking check looks about once a second, so the times are a second off at most
Function CheckLineEnd(string when, float waitStartedAt)
    if _checkLastSpeaker == ""
        return
    endIf
    float now = Utility.GetCurrentRealTime()
    string check = "Line " + _checkLineNumber + " by " + _checkLastSpeaker + " (" + _checkLastLength + " s long): "
    if _checkFinishWaitGaveUp
        check += "the talking check still said they were talking when the wait gave up (NPC speaking too long)"
    elseIf _checkTalkEndedAt > 0.0 && _checkTalkEndedAt >= _checkTalkStartedAt
        check += "the talking check saw them stop " + MsBetween(_checkSayAt, _checkTalkEndedAt) + " ms after Say"
    elseIf _checkTalkStartedAt > 0.0
        check += "the talking check never saw them stop"
    else
        check += "the talking check never saw them talk"
    endIf
    check += " (it looks about once a second; seen starting " + _checkTalkStarts + " time(s))."
    if waitStartedAt > 0.0
        check += " The next line waited " + MsBetween(waitStartedAt, now) + " ms for them to finish."
    endIf
    check += " Noted " + MsBetween(_checkSayAt, now) + " ms after Say, " + when + "."
    Listener.AddVoiceCheck(check)
    _checkLastSpeaker = ""
EndFunction

string Function VoiceTypeName(VoiceType voice)
    if !voice
        return "none"
    elseIf voice == MantellaVoice00
        return "MantellaVoice00"
    endIf
    return MantellaActorChecks.FormIdHex(voice.GetFormID())
EndFunction

int Function MsBetween(float startedAt, float endedAt)
    return ((endedAt - startedAt) * 1000.0) as int
EndFunction

Function AddVoiceChecks(int handle)
    if _isVoiceCheckOn
        Listener.AddVoiceChecks(handle)
    endIf
EndFunction

string function GetActorName(actor actorToGetName)
    string actorName = actorToGetName.GetDisplayName()
    int actorID = actorToGetName.GetFactionRank(MantellaConversationParticipantsFaction)
    if actorID > 0
        actorName = actorName + " " + actorID
    endIf
    return actorName
endFunction

Actor function GetActorInConversation(string actorName)
    int i = 0
    While i < Participants.GetSize()
        Actor currentActor = Participants.GetAt(i) as Actor
        if GetActorName(currentActor) == actorName
            return currentActor
        endIf
        i += 1
    EndWhile
    return none
endFunction

Actor function GetActorByName(string actorName)
    ; First, search conversation participants
    Actor currentActor = GetActorInConversation(actorName)
    if currentActor != None
        return currentActor
    endIf

    ; If not in conversation, search the most recent nearby actors cache
    if _cachedNearbyActors
        int i = 0
        While i < _cachedNearbyActors.Length
            Actor nearbyActor = _cachedNearbyActors[i]
            if nearbyActor != None
                ; Match by display name (nearby actors don't have numbered suffixes)
                if nearbyActor.GetDisplayName() == actorName
                    return nearbyActor
                endIf
            endIf
            i += 1
        EndWhile
    endIf

    ; Not found in conversation or nearby - return None
    return None
endFunction

Actor function GetFirstGuardActor()
    ; Check each NPC in the conversation to see if they are a guard, returning the first result
    int i = 0
    While i < Participants.GetSize()
        Actor currentActor = Participants.GetAt(i) as Actor
        if currentActor != None && currentActor.IsGuard()
            return currentActor
        endIf
        i += 1
    EndWhile
    return None
endFunction

Actor[] function GetCachedNearbyActors()
    ; Returns the most recent cached nearby actors (populated by BuildContext)
    return _cachedNearbyActors
endFunction

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;           Timings           ;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; For MantellaSoftware's Timings log at Full: how long the game's own steps took, such as finding who is nearby for Shout, preparing
; people's details and adding them. Each step is kept until the next request carries it. A step starting with "- " is a part of the
; step added just before it.
; Only while the log is at Full, which every init reply says (one at each conversation start), and the replies when a save loads and to the
; NPC Initiative and NPC Event checks (MantellaListenerScript.OnHttpReplyReceived). Otherwise
; nothing is measured, so players who don't look pay nothing: the clock is never read, and every step is skipped with a true/false check.
; The switch and the steps are kept by MantellaListenerScript: starting this quest resets this script's values, which switched measuring
; off at every start and lost the steps of the room search before it. _isTimingOn is this script's copy of the switch, so its own checks
; don't call another script: taken at each start (StartConversation) and with each init reply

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

; Asks MantellaListenerScript, so it is right while no conversation runs too, when this script's copy may have been reset
bool Function IsTimingOn()
    return Listener.IsTimingOn()
EndFunction

Function AddTiming(string step, int ms)
    Listener.AddTiming(step, ms)
EndFunction

; Puts the steps kept so far on the request, and forgets them
Function AddTimings(int handle)
    Listener.AddTimings(handle)
EndFunction

Function ClearTimings()
    Listener.ClearTimings()
EndFunction

; The player pressed Enter on what they say to the room. The start request says how long it took from here (KEY_GAME_LINE_READY_MS)
Function SetLineFinished()
    Listener.SetLineFinished()
EndFunction

; The init reply says whether the Timings log is at Full
Function SetTimingOn(bool isOn)
    _isTimingOn = isOn
    Listener.SetTimingOn(isOn)
EndFunction

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;            Shout            ;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Switched on and off from the Conversation Wheel. While the player shouts, the server's Game Master may pick someone nearby,
; who is added here and then speaks. See MantellaShout and docs/conversation_wheel.md in the Mantella repository

bool Function IsShouting()
    return _isShouting
EndFunction

; Saying something to the room, or Shout switched on: finds who is nearby, and builds the basics of the nearest (Most People Described,
; buildNearbySetting), on another thread, so it runs while the player types. With withPlayer, also the player's full actor settings, which
; the start needs. MantellaListenerScript runs it and keeps what it found: starting this quest resets this script's values, which threw away
; what the scan built while the player typed, so the start built everyone again. Returns the scan's id, for FinishRoomScan or CancelRoomScan
int Function StartRoomScan(bool withPlayer = false)
    return Listener.StartRoomScan(withPlayer)
EndFunction

; The text box was cancelled, or the line can't be said. The scan stops at its next step, and what it found is unused
Function CancelRoomScan(int scanId)
    Listener.CancelRoomScan(scanId)
EndFunction

; Waits for the scan to finish. GetRoomScanResult then has who it found. Returns false if a newer scan replaced it
bool Function FinishRoomScan(int scanId)
    return Listener.FinishRoomScan(scanId)
EndFunction

; Who the finished scan found, nearest first. The basics it built are used as the nearest are sent (NearbyHandle)
Actor[] Function GetRoomScanResult()
    _nearbyBuiltActors = Listener.RoomScanBuiltActors()
    _nearbyBuiltHandles = Listener.RoomScanBuiltHandles()
    return Listener.TakeRoomScanNearby()
EndFunction

Function ClearPrebuiltActors()
    _prebuiltActors = _noForms
    _prebuiltHandles = _noInts
    _freshPlayerHandle = 0
    _nearbyBuiltActors = _noForms
    _nearbyBuiltHandles = _noInts
EndFunction

; On: anyone nearby can answer or join in. Off (Private): nobody new joins, and the people who joined by shouting leave, once the player says yes
; in a list menu. Everyone else stays: the people the conversation started with, and anyone the player brought in themselves. In a conversation
; started by saying something to the room, everyone joined by shouting, so the first Private keeps everyone and makes them the people the
; conversation is with: a later Shout and Private sends away only who joined after it. MantellaSoftware learns about it with the next request
Function SetShout(bool isOn)
    if isOn == _isShouting || !IsRunning()
        return
    endIf
    if _pendingEventKind != "" ; Its result can switch Shout on, which would undo Private
        Debug.Notification("Wait for the event first")
        return
    endIf
    if isOn
        _isShouting = true
        _shoutSentActors = Utility.CreateFormArray(0)
        _shoutSentHandles = Utility.CreateIntArray(0)
        ; Finding who is nearby and building the nearest takes many seconds in a crowded place. It runs on another thread, so the NPCs
        ; go on and the player gets the turn without waiting. The first request after it is done sends it, or the player's line waits for it
        ClearPrebuiltActors()
        _shoutScanId = StartRoomScan()
        Debug.Notification("Shouting: anyone nearby can answer or join in")
        return
    endIf
    Actor[] leaving
    if !_isRoomConversation
        leaving = ShoutJoinersInConversation()
        if leaving && leaving.Length > 0
            if !ConfirmPrivate(leaving)
                return ; No: keeps shouting
            endIf
            ; The conversation went on while the menu was open: it may have ended, or someone may have joined or left
            if !IsRunning() || _hasBeenStopped || !_isShouting
                return
            endIf
            leaving = ShoutJoinersInConversation() ; Everyone who joined by shouting leaves, so only the people named as staying stay
        endIf
    else
        _isRoomConversation = false
        _shoutJoiners = _noForms ; Everyone here now counts as who the conversation is with
    endIf
    ClearShout()
    if leaving && leaving.Length > 0
        RemoveActors(leaving) ; Ends the conversation if nobody else is left
        if Participants.GetSize() >= 2
            Debug.Notification("Private: nobody new joins")
        endIf
    elseIf Participants.GetSize() < 2
        EndConversation() ; The player said something to the room and nobody has joined yet
    else
        Debug.Notification("Private: nobody new joins")
    endIf
EndFunction

; The people who joined by shouting and are still in the conversation. Not the people the conversation started with, nor anyone the player
; brought in themselves (Talk / Add, Companions, the spell)
Actor[] Function ShoutJoinersInConversation()
    int count = 0
    if _shoutJoiners
        count = _shoutJoiners.Length
    endIf
    Actor[] found = PapyrusUtil.ActorArray(count)
    int foundCount = 0
    int i = 0
    while i < count
        Actor npc = _shoutJoiners[i] as Actor
        if npc && Participants.HasForm(npc)
            found[foundCount] = npc
            foundCount += 1
        endIf
        i += 1
    endWhile
    Actor[] result = PapyrusUtil.ActorArray(foundCount)
    i = 0
    while i < foundCount
        result[i] = found[i]
        i += 1
    endWhile
    return result
EndFunction

; Asks before the people who joined by shouting are sent away, in a message box with Yes and No buttons. The box is a record in Mantella.esp,
; whose text is fixed, so OnMenuOpen puts the text with the names in once the box is on the screen
bool Function ConfirmPrivate(Actor[] leaving)
    int count = Participants.GetSize()
    Actor[] staying = PapyrusUtil.ActorArray(count)
    int stayingCount = 0
    int i = 0
    while i < count
        Actor npc = Participants.GetAt(i) as Actor
        if npc && npc != PlayerRef && leaving.Find(npc) < 0
            staying[stayingCount] = npc
            stayingCount += 1
        endIf
        i += 1
    endWhile
    string text = "Go private?\n\nIf you do, " + NamesText(leaving, leaving.Length) + Verb(" leaves", " leave", leaving.Length) + " the conversation"
    if stayingCount > 0
        text += ", and only " + NamesText(staying, stayingCount) + Verb(" stays", " stay", stayingCount) + "."
    else
        text += ", and the conversation ends."
    endIf
    Message box = Game.GetFormFromFile(0x18B645, "Mantella.esp") as Message ; MantellaConfirmPrivateMessage
    if !box
        Debug.Notification("Mantella.esp is out of date: can't ask before going private")
        return false
    endIf
    _confirmPrivateText = text
    RegisterForMenu("MessageBoxMenu")
    int answer = box.Show() ; Waits for a button. 0 is Yes, 1 is No
    UnregisterForMenu("MessageBoxMenu")
    _confirmPrivateText = ""
    return answer == 0
EndFunction

; The message box of ConfirmPrivate is on the screen with its fixed text: shows the text with the names instead
Event OnMenuOpen(string menuName)
    if menuName == "MessageBoxMenu" && _confirmPrivateText != ""
        UI.InvokeString("MessageBoxMenu", "_root.MessageMenu.SetMessage", _confirmPrivateText)
    endIf
EndEvent

; Show What Happened on the Events page: what an event's generator wrote, in the same kind of message box as ConfirmPrivate, with an OK button.
; Waits until the player closes it. The game is paused meanwhile. kind is "npc", "conversation", "nearby" or "random"
Function ShowEventText(string kind, string text)
    OpenEventText(kind, text)
    WaitForEventText()
EndFunction

; Opens the box and waits until it is shown, so WaitForEventText can't miss a box closed before it looks
Function OpenEventText(string kind, string text)
    Debug.MessageBox(EventTitle(kind) + "\n\n" + text) ; Doesn't wait: the box opens a moment later
    float waited = 0.0
    while !UI.IsMenuOpen("MessageBoxMenu") && waited < 2.0
        Utility.WaitMenuMode(0.02)
        waited += 0.02
    endWhile
EndFunction

; Until the box OpenEventText opened is closed. Then the replies held for it go on (WaitForEventTextClosed)
Function WaitForEventText()
    while UI.IsMenuOpen("MessageBoxMenu")
        Utility.WaitMenuMode(0.02) ; Each look is about a frame, so the box closing is noticed at once rather than up to 0.1 s later
    endWhile
    _holdForEventText = false
    ; Right after the line above, with nothing in between that lets another thread run, so a restart left for the box is never missed
    if _isParticipantsQuestRestartDue
        _isParticipantsQuestRestartDue = false
        if IsRunning() && !_hasBeenStopped
            float startedAt = TimingNow()
            RestartParticipantsQuest()
            if _isTimingOn
                AddTiming("Restarting the quest that holds the people talking, left until the box was closed", MsSince(startedAt))
            endIf
        endIf
    endIf
EndFunction

; A reply held until the event's box is closed (ContinueConversation). sendsReading: the reply leads to a continue request, which tells
; MantellaSoftware how long the game waited for the player, so that isn't counted as the game's time
Function WaitForEventTextClosed(bool sendsReading)
    float holdStartedAt = TimingNow()
    while _holdForEventText
        Utility.WaitMenuMode(0.02)
    endWhile
    if _isTimingOn
        int heldMs = MsSince(holdStartedAt)
        AddTiming("Waiting while you read what happened (Show What Happened), with Mantella's answer ready", heldMs)
        if sendsReading
            _readingMs = heldMs
        endIf
    endIf
EndFunction

; The event's name, as the player sees it. kind is "npc", "conversation", "nearby" or "random"
string Function EventTitle(string kind)
    if kind == "npc"
        return "NPC Event"
    elseIf kind == "conversation"
        return "Conversation Event"
    elseIf kind == "nearby"
        return "Nearby Event"
    endIf
    return "Random Event"
EndFunction

; An NPC Event's text is about to be shown (ShowEventText) while its conversation starts. Called before the start request is sent, so the
; reply can't arrive first. Nobody speaks until the box is closed
Function HoldForEventText()
    _holdForEventText = true
EndFunction

; The names of the first count actors: "Hulda", "Hulda and Mikael", "Hulda, Mikael and Lydia"
string Function NamesText(Actor[] actors, int count)
    string names = ""
    int i = 0
    while i < count
        names = AddToNames(names, actors[i].GetDisplayName(), i == count - 1)
        i += 1
    endWhile
    return names
EndFunction

; singular for one person, plural for several. Both are passed in full: Papyrus treats strings that differ only in case as the same string,
; so a lone "s" literal comes out as "S" when some other script has an "S"
string Function Verb(string singular, string plural, int count)
    if count == 1
        return singular
    endIf
    return plural
EndFunction

string Function AddToNames(string names, string name, bool isLast)
    if names == ""
        return name
    elseIf isLast
        return names + " and " + name
    endIf
    return names + ", " + name
EndFunction

Function ClearShout()
    if _shoutScanId != 0
        CancelRoomScan(_shoutScanId) ; Private before it was done: what it finds is unused
        _shoutScanId = 0
    endIf
    _isShouting = false
    _shoutNearby = _noActors
    _shoutNearbyRefids = _noInts
    _shoutNearbyNames = _noStrings
    _shoutBusyNames = _noStrings
    _shoutBusyReasons = _noStrings
    _shoutCantJoinNames = _noStrings
    _shoutCantJoinReasons = _noStrings
    _shoutNearbyShown = ""
    _hasShownShoutNearby = false
    _shoutSentActors = _noForms
    _shoutSentHandles = _noInts
    _shoutAddFailedRefids = _noInts
    _shoutAddFailedReasons = _noStrings
    _isShoutNearbyByShoutRules = false
EndFunction

; Finds who is nearby now. Called on every tick of MantellaListenerScript (fromTick), so requests only attach the last list
Function RefreshShoutNearby(bool fromTick = false)
    if !_isShouting || _shoutScanId != 0 ; The room scan is already looking
        return
    elseIf fromTick && _isAddingByShout ; Looked for again on the next tick: the people being added come first
        return
    endIf
    float startedAt = TimingNow()
    bool byShoutRules = !MantellaShout.IsWatchingNpcEvent(self) ; As FindNearby decides it
    Actor[] busy = new Actor[30]
    Actor[] cantJoin = new Actor[30]
    Actor[] nearby = MantellaShout.FindNearbyForShout(repository, self, busy, cantJoin)
    float listStartedAt = TimingNow()
    SetShoutLists(nearby, busy, cantJoin)
    _isShoutNearbyByShoutRules = byShoutRules
    if _isTimingOn
        ; Both read first: adding a line can wait for MantellaListenerScript while it builds a request, which the second would count
        int totalMs = MsSince(startedAt)
        int listMs = MsSince(listStartedAt)
        if fromTick
            AddTiming("Shout's search every 5 seconds, in total", totalMs)
        else
            AddTiming("Shout's search, in total", totalMs)
        endIf
        AddTiming("- names and reasons for Shout's lists", listMs)
    endIf
EndFunction

; Someone picked who turned out busy, listed as busy straight away: the next scan may come after the next request
Function AddShoutBusy(Actor npc, string reason)
    string name = npc.GetDisplayName()
    if !_shoutBusyNames || !_shoutBusyReasons || _shoutBusyNames.Length != _shoutBusyReasons.Length
        _shoutBusyNames = Utility.CreateStringArray(0)
        _shoutBusyReasons = Utility.CreateStringArray(0)
    elseIf _shoutBusyNames.Find(name) >= 0
        return
    endIf
    ; The place is worked out first: an index of "Length - 1" written in place stores the length (the compiler reuses one temporary)
    int last = _shoutBusyNames.Length
    _shoutBusyNames = Utility.ResizeStringArray(_shoutBusyNames, last + 1)
    _shoutBusyNames[last] = name
    _shoutBusyReasons = Utility.ResizeStringArray(_shoutBusyReasons, last + 1)
    _shoutBusyReasons[last] = reason
EndFunction

; Keeps who is nearby, so requests attach it. Nobody is listed as busy until RefreshShoutNearby looks again
Function SetShoutNearby(Actor[] nearby)
    SetShoutLists(nearby, PapyrusUtil.ActorArray(0), PapyrusUtil.ActorArray(0))
EndFunction

; Keeps who can join, who is nearby but busy, and who is nearby but can't join (busy and cantJoin from their start up to their first None),
; so requests attach them. Slow to work out: each check on a person in Papyrus waits for a frame, and another thread can send a request
; meanwhile. So the lists are built first and kept together at the end, and a request never pairs the people of one scan with the busy of another
Function SetShoutLists(Actor[] nearby, Actor[] busy, Actor[] cantJoin)
    _isShoutNearbyByShoutRules = false ; Unless RefreshShoutNearby found it
    int busyCount = CountUntilEmpty(busy)
    string[] busyNames = _noStrings
    string[] busyReasons = _noStrings
    if busyCount > 0
        busyNames = NamesOfFirst(busy, busyCount)
        ; One call for everyone: one by one, each person's checks took about 10 frames, 0.7 s for 4 busy people every 5 seconds
        busyReasons = MantellaActorChecks.UnavailableReasons(FirstActors(busy, busyCount), true)
    endIf
    int cantJoinCount = CountUntilEmpty(cantJoin)
    string[] cantJoinNames = _noStrings
    string[] cantJoinReasons = _noStrings
    if cantJoinCount > 0
        cantJoinNames = NamesOfFirst(cantJoin, cantJoinCount)
        cantJoinReasons = MantellaShout.CantJoinReasons(FirstActors(cantJoin, cantJoinCount), repository, self)
    endIf
    if !nearby
        nearby = PapyrusUtil.ActorArray(0)
    endIf
    int[] refids = Utility.CreateIntArray(nearby.Length + 1)
    string[] names = Utility.CreateStringArray(nearby.Length + 1)
    ; One call each for everyone: one by one, it took two calls a person, each waiting for a frame (0.8 s for 24 people)
    string[] foundNames
    int[] foundIds
    if nearby.Length > 0
        foundNames = SKSE_HTTP.GetDisplayNames(nearby)
        foundIds = SKSE_HTTP.GetFormIDs(nearby)
    endIf
    bool isInPlugin = foundNames && foundIds && foundNames.Length == nearby.Length && foundIds.Length == nearby.Length ; Not with an older SKSE_HTTP.dll
    string shown = ""
    int i = 0
    while i < nearby.Length
        if isInPlugin
            refids[i + 1] = foundIds[i]
            names[i + 1] = foundNames[i]
        else
            refids[i + 1] = (nearby[i] as Form).GetFormID()
            names[i + 1] = nearby[i].GetDisplayName()
        endIf
        if i < 5 ; The rest are counted, so a crowded room still fits in a note
            if i > 0
                shown += ", "
            endIf
            shown += names[i + 1]
        endIf
        i += 1
    endWhile
    if nearby.Length > 5
        shown += " and " + (nearby.Length - 5) + " more"
    endIf
    _shoutNearby = nearby
    _shoutNearbyRefids = refids
    _shoutNearbyNames = names
    _shoutBusyNames = busyNames
    _shoutBusyReasons = busyReasons
    _shoutCantJoinNames = cantJoinNames
    _shoutCantJoinReasons = cantJoinReasons
    if repository.showShoutCanJoinList && (shown != _shoutNearbyShown || !_hasShownShoutNearby)
        if shown == ""
            Debug.Notification("Shout: nobody can join")
        else
            Debug.Notification("Shout: can join: " + shown)
        endIf
        _hasShownShoutNearby = true
    endIf
    _shoutNearbyShown = shown
EndFunction

; Sent with every continue and player input request. Without buildNewNearby, the nearest people not described yet whose actor settings
; aren't built already are left for a later request (AddNewShoutActors)
Function AddShoutValues(int handle, bool buildNewNearby = true)
    SKSE_HTTP.setBool(handle, mConsts.KEY_SHOUT_ENABLED, _isShouting)
    if !_isShouting
        return
    endIf
    bool tookScan = TakeShoutScan()
    if _shoutScanId != 0
        AddShoutSettings(handle) ; Still looking: who is nearby goes with a later request. MantellaSoftware keeps the list it has
        return
    endIf
    if !_shoutNearbyRefids
        RefreshShoutNearby()
    endIf
    ; Both taken before any call, so a refresh in between can't pair the names of one scan with the refids of another
    int[] refids = _shoutNearbyRefids
    string[] names = _shoutNearbyNames
    Actor[] nearby = _shoutNearby
    string[] busyNames = _shoutBusyNames
    string[] busyReasons = _shoutBusyReasons
    string[] cantJoinNames = _shoutCantJoinNames
    string[] cantJoinReasons = _shoutCantJoinReasons
    SKSE_HTTP.setIntArray(handle, mConsts.KEY_SHOUT_NEARBY_REFIDS, refids)
    SKSE_HTTP.setStringArray(handle, mConsts.KEY_SHOUT_NEARBY_NAMES, names)
    if busyNames && busyNames.Length > 0 && busyReasons && busyReasons.Length == busyNames.Length
        SKSE_HTTP.setStringArray(handle, mConsts.KEY_SHOUT_BUSY_NAMES, busyNames)
        SKSE_HTTP.setStringArray(handle, mConsts.KEY_SHOUT_BUSY_REASONS, busyReasons)
    endIf
    if cantJoinNames && cantJoinNames.Length > 0 && cantJoinReasons && cantJoinReasons.Length == cantJoinNames.Length
        SKSE_HTTP.setStringArray(handle, mConsts.KEY_SHOUT_CANTJOIN_NAMES, cantJoinNames)
        SKSE_HTTP.setStringArray(handle, mConsts.KEY_SHOUT_CANTJOIN_REASONS, cantJoinReasons)
    endIf
    AddNewShoutActors(handle, nearby, buildNewNearby) ; Uses the actor settings the scan built
    if tookScan
        ClearPrebuiltActors() ; Kept with the people sent (AddShoutSent). Later requests build people fresh
    endIf
    AddShoutSettings(handle)
    if _shoutAddFailedRefids && _shoutAddFailedRefids.Length > 0
        SKSE_HTTP.setIntArray(handle, mConsts.KEY_SHOUT_ADDFAILED_REFIDS, _shoutAddFailedRefids)
        SKSE_HTTP.setStringArray(handle, mConsts.KEY_SHOUT_ADDFAILED_REASONS, _shoutAddFailedReasons)
        _shoutAddFailedRefids = _noInts
        _shoutAddFailedReasons = _noStrings
    endIf
EndFunction

; The Shout Mode page's settings Mantella needs. Also sent by a Nearby or Random Event while Shout is off, as MantellaSoftware switches it on with the event.
; Most People in Conversation, People Who Must Answer a Group Line and Newcomers Remember are Mantella's own settings (Conversation page)
Function AddShoutSettings(int handle)
    SKSE_HTTP.setInt(handle, mConsts.KEY_SHOUT_MAXDESCRIBED, repository.shoutMaxCandidates)
EndFunction

; The actor settings of the nearest people (Most People Described) who were not sent yet. The server puts their bios and memories in the Game Master's prompt.
; Full ones if they are built already, otherwise only their basics (buildNearbySetting): the Game Master needs nothing more, and their clothes
; and spells took about a second a person to find. Someone who joins is built in full then. The others nearby are only sent by name.
; Without buildMissing, only those whose actor settings are built already are sent: the request that brings people in by shouting holds up
; the reply. The rest go with the next request, which the game sends while the first reply plays
Function AddNewShoutActors(int handle, Actor[] nearby, bool buildMissing = true)
    if !nearby
        return
    endIf
    int described = repository.shoutMaxCandidates
    if described > nearby.Length
        described = nearby.Length
    endIf
    if described <= 0
        return
    endIf
    if !_shoutSentActors
        _shoutSentActors = Utility.CreateFormArray(0)
        _shoutSentHandles = Utility.CreateIntArray(0)
    endIf
    int[] handles = Utility.CreateIntArray(described)
    int count = 0
    int i = 0
    while i < described
        Actor npc = nearby[i]
        if npc && _shoutSentActors.Find(npc) < 0
            int built = BuiltHandle(npc) ; In full: by the NPC Event check, or for the pending event
            int kept = built ; Only full actor settings are kept for someone who joins
            if built == 0
                built = NearbyHandle(npc) ; Their basics, built by the room scan while the player typed
            endIf
            if built == 0 && buildMissing
                built = buildNearbySetting(npc)
            endIf
            if built != 0
                handles[count] = built
                count += 1
                AddShoutSent(npc, kept)
            endIf
        endIf
        i += 1
    endWhile
    if count > 0
        SKSE_HTTP.setNestedDictionariesArray(handle, mConsts.KEY_SHOUT_NEARBY_ACTORS, Utility.ResizeIntArray(handles, count))
    endIf
EndFunction

; Someone's basics, built by the room scan (buildNearbySetting), or 0. Only for the Game Master: someone who joins is built in full
int Function NearbyHandle(Actor npc)
    if !_nearbyBuiltActors
        return 0
    endIf
    int i = _nearbyBuiltActors.Find(npc)
    if i >= 0 && _nearbyBuiltHandles && i < _nearbyBuiltHandles.Length
        return HandleIfTheirs(npc, _nearbyBuiltHandles[i])
    endIf
    return 0
EndFunction

; Someone's full actor settings, already built during this conversation, or 0 if they weren't: by the room scan or the NPC Event check
; (_prebuiltActors), for the pending event (StartEventBuild), or sent by Shout or with an event. Building someone takes a moment
int Function BuiltHandle(Actor npc)
    int i = -1
    int handle = 0
    if _prebuiltActors
        i = _prebuiltActors.Find(npc)
        if i >= 0 && i < _prebuiltHandles.Length
            handle = HandleIfTheirs(npc, _prebuiltHandles[i])
        endIf
    endIf
    if handle == 0 && _eventPrebuiltActors
        i = _eventPrebuiltActors.Find(npc)
        if i >= 0 && i < _eventPrebuiltHandles.Length
            handle = HandleIfTheirs(npc, _eventPrebuiltHandles[i])
        endIf
    endIf
    if handle == 0 && _shoutSentActors
        i = _shoutSentActors.Find(npc)
        if i >= 0 && _shoutSentHandles && i < _shoutSentHandles.Length
            handle = HandleIfTheirs(npc, _shoutSentHandles[i])
        endIf
    endIf
    return handle
EndFunction

; The kept number, if it still holds npc's actor settings, otherwise 0, so they are built again. Once a kept number held something else (see
; AddShoutSent), so a request went out with that person as null or as someone else's settings, and MantellaSoftware failed it
int Function HandleIfTheirs(Actor npc, int handle)
    if handle != 0 && SKSE_HTTP.getInt(handle, mConsts.KEY_ACTOR_REFID, 0) == (npc as Form).GetFormID()
        return handle
    endIf
    return 0
EndFunction

; The server now has their bios and memories, so they are not sent in full again
Function AddShoutSent(Form npc, int handle)
    if !_shoutSentActors
        _shoutSentActors = Utility.CreateFormArray(0)
    endIf
    if !_shoutSentHandles || _shoutSentHandles.Length != _shoutSentActors.Length
        _shoutSentHandles = Utility.CreateIntArray(_shoutSentActors.Length) ; A 0 for anyone whose actor settings were not kept
    endIf
    _shoutSentActors = Utility.ResizeFormArray(_shoutSentActors, _shoutSentActors.Length + 1)
    _shoutSentActors[_shoutSentActors.Length - 1] = npc
    ; The place is worked out first: "_shoutSentHandles[_shoutSentHandles.Length - 1] = handle" compiles so the length overwrites the
    ; handle before it's stored (the Papyrus compiler reuses one temporary for both), so everyone kept got their place + 1 as their number
    int last = _shoutSentHandles.Length
    _shoutSentHandles = Utility.ResizeIntArray(_shoutSentHandles, last + 1)
    _shoutSentHandles[last] = handle
EndFunction

; Joins as someone the Game Master brought in by shouting: Private sends them away again. The next request carries them.
; Also used by the in-game test (MantellaEventTest), to bring in someone an event described
Function JoinByShouting(Actor npc)
    Actor[] actors = new Actor[1]
    actors[0] = npc
    AddActors(actors)
    if !_shoutJoiners
        _shoutJoiners = Utility.CreateFormArray(0)
    endIf
    _shoutJoiners = Utility.ResizeFormArray(_shoutJoiners, _shoutJoiners.Length + 1)
    _shoutJoiners[_shoutJoiners.Length - 1] = npc
EndFunction

; The server's Game Master picked the people nearby a line was spoken to. They all join in one step, before any of them speaks.
; Whoever no longer can is skipped, and the server is told with the next request
Function AddShoutActors(int[] refids)
    _isAddingByShout = true
    float startedAt = TimingNow()
    int total = 0
    if refids
        total = refids.Length
    endIf
    ; Who they are, from Shout's list of people nearby. Its ids and names were taken with the list, so the game isn't asked again
    Actor[] nearbyNow = _shoutNearby
    int[] idsNow = _shoutNearbyRefids
    string[] namesNow = _shoutNearbyNames
    bool hasIds = nearbyNow && idsNow && idsNow.Length == nearbyNow.Length + 1 && namesNow && namesNow.Length == idsNow.Length
    Actor[] picked = PapyrusUtil.ActorArray(total)
    string[] pickedNames = Utility.CreateStringArray(total)
    int r = 0
    while r < total
        int refid = refids[r]
        if hasIds
            int at = idsNow.Find(refid)
            if at >= 1 ; The lists keep their first place empty
                picked[r] = nearbyNow[at - 1]
                pickedNames[r] = namesNow[at]
            endIf
        else
            int i = 0
            while _shoutNearby && i < _shoutNearby.Length && !picked[r]
                if (_shoutNearby[i] as Form).GetFormID() == refid
                    picked[r] = _shoutNearby[i]
                endIf
                i += 1
            endWhile
        endIf
        r += 1
    endWhile
    ; Whether each can still join, in one call with an SKSE_HTTP.dll that has it. Why someone can't is worked out only for them
    int[] canJoin
    if _isShouting && total > 0
        canJoin = MantellaShout.CheckCanJoin(picked, repository, self)
    endIf
    bool isChecked = canJoin && canJoin.Length == total
    Actor[] found = PapyrusUtil.ActorArray(total)
    int[] failedRefids = Utility.CreateIntArray(total)
    string[] failedReasons = Utility.CreateStringArray(total)
    int joinCount = 0
    int failCount = 0
    r = 0
    while r < total
        int refid = refids[r]
        Actor npc = picked[r]
        string reason = ""
        if !_isShouting
            reason = "Shout is off"
        elseIf !npc
            reason = "no longer in the nearby list"
        elseIf !isChecked || canJoin[r] != 1
            reason = MantellaShout.WhyCantJoin(npc, repository, self) ; Says why. With the plugin, only for someone it found can't join
        endIf
        if reason == ""
            if found.Find(npc) < 0
                found[joinCount] = npc
                joinCount += 1
            endIf
            if repository.showShoutMessages
                string shownName = pickedNames[r]
                if shownName == ""
                    shownName = npc.GetDisplayName()
                endIf
                Debug.Notification("Shout: " + shownName + " joins the conversation")
            endIf
        else
            failedRefids[failCount] = refid
            failedReasons[failCount] = reason
            failCount += 1
            if npc
                string plainReason = MantellaActorChecks.UnavailableReason(npc, true)
                if MantellaActorChecks.IsBusyReason(plainReason)
                    AddShoutBusy(npc, plainReason)
                endIf
            endIf
            if repository.showShoutMessages
                if npc
                    Debug.Notification("Shout: " + npc.GetDisplayName() + " can't join: " + reason)
                else
                    Debug.Notification("Shout: someone picked can't join: " + reason)
                endIf
            endIf
        endIf
        r += 1
    endWhile
    int checksMs = MsSince(startedAt)
    float joinStartedAt = TimingNow()
    Form[] added
    if joinCount > 0
        Actor[] joiners = PapyrusUtil.ActorArray(joinCount)
        int j = 0
        while j < joinCount
            joiners[j] = found[j]
            j += 1
        endWhile
        added = JoinAllByShouting(joiners)
    endIf
    if failCount > 0
        _shoutAddFailedRefids = Utility.ResizeIntArray(failedRefids, failCount)
        _shoutAddFailedReasons = Utility.ResizeStringArray(failedReasons, failCount)
    endIf
    if _isTimingOn
        AddTiming("Adding the people picked by Shout: " + joinCount + " joined, " + failCount + " couldn't", MsSince(startedAt))
        AddTiming("- checking each can still join, and the notes on screen", checksMs)
        AddTiming("- adding them to the conversation", MsSince(joinStartedAt))
    endIf
    ; The first reply waits for this request. Who is newly among the nearest is described with the next one, while that reply plays
    RequestContinueConversation(buildNewNearby = false)
    _isAddingByShout = false
    ; After the request: walking over changes nothing in it, and the first reply takes longer to come back than this does
    if added && added.Length > 0
        float walkStartedAt = TimingNow()
        WalkOverToPlayer(added, true)
        if _isTimingOn
            AddTiming("Sending the people who joined by Shout over to you (NPCs Walk Over to Talk), after the request", MsSince(walkStartedAt))
        endIf
    endIf
EndFunction

; Everyone joins in one step, as people the Game Master brought in by shouting: Private sends them away again. The next request carries them.
; They don't walk over yet: AddShoutActors sends them once the request is out. Returns who was added
Form[] Function JoinAllByShouting(Actor[] joiners)
    Form[] added = AddActors(joiners, walkOver = false)
    if !_shoutJoiners
        _shoutJoiners = Utility.CreateFormArray(0)
    endIf
    int first = _shoutJoiners.Length
    _shoutJoiners = Utility.ResizeFormArray(_shoutJoiners, first + joiners.Length)
    int i = 0
    while i < joiners.Length
        _shoutJoiners[first + i] = joiners[i]
        i += 1
    endWhile
    return added
EndFunction

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;           Events            ;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Conversation, Nearby and Random Events, picked on the Conversation Wheel. The NPCs stop and, with that event's Ask for a Hint, a text box
; asks what should happen. In the player's turn, MantellaSoftware's event generator writes what happens, and its Game Master picks who
; reacts first, the player included. Nearby and Random switch Shout on. Set up on the Events page.
; See docs/conversation_wheel.md in the Mantella repository

; kind is "conversation", "nearby" or "random"
Function RequestConversationEvent(string kind)
    if _hasBeenStopped || !IsRunning() || _pendingEventKind != "" || !IsPlayerInConversation()
        return
    endIf
    if !_isGameMasterMode
        Debug.Notification("Events need Game Master Mode")
        return
    endIf
    repository.EnsureEventDefaults()
    Actor[] nearby
    float searchStartedAt = TimingNow()
    if kind == "nearby"
        ; Found before the NPCs are stopped: with nobody nearby, nothing happens. Random always goes ahead, so it looks after stopping them
        nearby = FindEventNearby(kind)
        if _isTimingOn
            AddTiming("Nearby Event: finding who is nearby, before the NPCs stop and the text box opens", MsSince(searchStartedAt))
        endIf
        if !nearby || nearby.Length == 0
            Debug.Notification("Nobody is nearby")
            return
        endIf
        if _hasBeenStopped || _pendingEventKind != "" ; Finding who is nearby can take a moment
            return
        endIf
    endIf
    _pendingEventKind = kind
    _eventNearby = nearby
    _eventBuildId += 1 ; No build from an earlier event is used
    _eventPrebuiltActors = _noForms
    _eventPrebuiltHandles = _noInts
    _pendingEventHint = ""
    _isEventHintDone = false
    _isEventSent = false
    _isEventTurn = _does_accept_player_input ; Already the player's turn (text, or push-to-talk not pressed yet)
    _does_accept_player_input = false ; Talking and the text box are ignored until the event arrives
    ClearRepeatingMessage()
    if !_isEventTurn
        ; The NPCs are talking, or the microphone waits for the player to speak. Both stop, and the turn comes back to the player
        int handle = SKSE_HTTP.createDictionary()
        SKSE_HTTP.setString(handle, mConsts.KEY_REQUESTTYPE, mConsts.KEY_REQUESTTYPE_INTERRUPT)
        SKSE_HTTP.setString(handle, mConsts.KEY_EVENT_KIND, kind)
        SKSE_HTTP.sendLocalhostHttpRequest(handle, repository.HttpPort, mConsts.HTTP_ROUTE_MAIN)
    endIf
    if kind == "random"
        searchStartedAt = TimingNow()
        nearby = FindEventNearby(kind)
        if _isTimingOn
            AddTiming("Random Event: finding who is nearby, before the text box opens", MsSince(searchStartedAt))
        endIf
        if _pendingEventKind != kind
            return ; Ended meanwhile
        endIf
        _eventNearby = nearby
    endIf
    if kind != "conversation"
        StartEventBuild() ; While the NPCs finish their line and the player types the hint
    endIf
    if EventAsksForHint(kind)
        UIExtensions.InitMenu("UITextEntryMenu")
        UIExtensions.OpenMenu("UITextEntryMenu")
        string hint = UIExtensions.GetMenuResultString("UITextEntryMenu") ; Cancelled or empty: a surprise
        if _pendingEventKind != kind
            return ; Ended meanwhile
        endIf
        _pendingEventHint = hint
    endIf
    _isEventHintDone = true
    Debug.Notification("An event is generating...")
    TrySendPendingEvent()
EndFunction

; Sent once the hint is done and it is the player's turn, whichever comes last
Function TrySendPendingEvent()
    if _pendingEventKind == "" || !_isEventHintDone || !_isEventTurn || _isEventSent || _hasBeenStopped
        return
    endIf
    _isEventSent = true
    float startedAt = TimingNow() ; Once the hint is in and the NPCs have finished their line: from here the player waits for the game
    string kind = _pendingEventKind
    int handle = SKSE_HTTP.createDictionary()
    SKSE_HTTP.setString(handle, mConsts.KEY_REQUESTTYPE, mConsts.KEY_REQUESTTYPE_CONVERSATIONEVENT)
    SKSE_HTTP.setString(handle, mConsts.KEY_EVENT_KIND, kind)
    if _pendingEventHint != ""
        SKSE_HTTP.setString(handle, mConsts.KEY_EVENT_HINT, _pendingEventHint)
    endIf
    int buildMs = 0
    if kind != "conversation"
        ; Before Shout's values, as Shout may send some of the same people. While shouting, Shout's new people go with the event, so its
        ; Game Master knows them from the first pick. Otherwise they go with the first request after the event, and are built meanwhile
        FinishEventBuild(_isShouting)
        buildMs = MsSince(startedAt)
        if _hasBeenStopped || _pendingEventKind != kind
            return ; Ended while waiting
        endIf
    endIf
    float stepStartedAt = TimingNow()
    AddShoutValues(handle) ; Before the event's nearby list, so nobody Shout sends in full is sent twice
    int shoutMs = MsSince(stepStartedAt)
    stepStartedAt = TimingNow()
    if kind != "conversation"
        if !_isShouting
            AddShoutSettings(handle) ; MantellaSoftware switches Shout on with the event, with these settings
        endIf
        AddEventNearby(handle, kind)
    endIf
    int nearbyMs = MsSince(stepStartedAt)
    ; The actors and the context, as with the player's input
    stepStartedAt = TimingNow()
    if repository.targetTrackingAngerState
        UpdateNpcsInConversationArray()
    endIf
    SKSE_HTTP.setNestedDictionariesArray(handle, mConsts.KEY_ACTORS, _actorHandles)
    BuildContext()
    SKSE_HTTP.setNestedDictionary(handle, mConsts.KEY_CONTEXT, _contextHandle)
    int contextMs = MsSince(stepStartedAt)
    if _isTimingOn
        AddTiming(EventTitle(kind) + ": getting the event ready, after the hint and the NPCs' line", MsSince(startedAt))
        if kind != "conversation"
            AddTiming("- waiting for the people built while you typed", buildMs)
        endIf
        AddTiming("- Shout's lists", shoutMs)
        if kind != "conversation"
            AddTiming("- who is nearby, by name, and the nearest in full", nearbyMs)
        endIf
        AddTiming("- the people in the conversation and the game's details", contextMs)
        SKSE_HTTP.setInt(handle, mConsts.KEY_GAME_REQUEST_READY_MS, MsSince(startedAt))
        AddTimings(handle)
    endIf
    ; Gathering the above takes a moment. If the player ended the conversation meanwhile, MantellaSoftware was told to cancel the event
    ; before this request existed, so it would write the event anyway. Only AddVoiceChecks and AddHeardLines come between this check and
    ; the send. AddHeardLines can wait for a moment, but both go after the check, so nothing is taken for a request that isn't sent
    if _hasBeenStopped || _pendingEventKind != kind
        return
    endIf
    AddVoiceChecks(handle)
    AddHeardLines(handle)
    SKSE_HTTP.sendLocalhostHttpRequest(handle, repository.HttpPort, mConsts.HTTP_ROUTE_MAIN)
EndFunction

; Who the event can be about, nearest first, with the full actor settings of the nearest who are not in the conversation (Most People Described).
; Not of those Shout has already sent: MantellaSoftware keeps them. Most were built while the player typed the hint (StartEventBuild)
Function AddEventNearby(int handle, string kind)
    Actor[] nearby = _eventNearby
    int count = 0
    if nearby
        count = nearby.Length
    endIf
    int described = EventDescribedCount(kind, count)
    ; Start with a 0 and an empty name, so they are never empty
    int[] refids = Utility.CreateIntArray(count + 1)
    string[] names = Utility.CreateStringArray(count + 1)
    int[] handles = Utility.CreateIntArray(described + 1)
    Form[] sent = Utility.CreateFormArray(0)
    ; One call each for everyone's ids and names, and one for who is in the conversation: one by one, it took three calls a person
    int[] foundIds
    string[] foundNames
    if count > 0
        foundIds = SKSE_HTTP.GetFormIDs(nearby)
        foundNames = SKSE_HTTP.GetDisplayNames(nearby)
    endIf
    bool isInPlugin = foundIds && foundNames && foundIds.Length == count && foundNames.Length == count ; Not with an older SKSE_HTTP.dll
    Form[] inConversation = Participants.ToArray()
    int i = 0
    while i < count
        Actor npc = nearby[i]
        if !isInPlugin
            refids[i + 1] = (npc as Form).GetFormID()
            names[i + 1] = GetActorName(npc)
        else
            refids[i + 1] = foundIds[i]
            if IsListedInConversation(npc, inConversation)
                names[i + 1] = GetActorName(npc) ; With their number if someone else in it has the same name (Random has the people in it too)
            else
                names[i + 1] = foundNames[i] ; Only people in the conversation have a number
            endIf
        endIf
        if i < described && NeedsEventActorSettings(npc, inConversation)
            int built = BuiltHandle(npc)
            if built == 0
                built = buildActorSetting(npc)
            endIf
            handles[sent.Length] = built
            sent = Utility.ResizeFormArray(sent, sent.Length + 1)
            sent[sent.Length - 1] = npc
        endIf
        i += 1
    endWhile
    SKSE_HTTP.setIntArray(handle, mConsts.KEY_EVENT_NEARBY_REFIDS, refids)
    SKSE_HTTP.setStringArray(handle, mConsts.KEY_EVENT_NEARBY_NAMES, names)
    SKSE_HTTP.setInt(handle, mConsts.KEY_EVENT_MAXDESCRIBED, EventMaxDescribed(kind))
    if sent.Length > 0
        SKSE_HTTP.setNestedDictionariesArray(handle, mConsts.KEY_EVENT_NEARBY_ACTORS, Utility.ResizeIntArray(handles, sent.Length))
    endIf
    _eventSentActors = sent
    _eventSentHandles = Utility.ResizeIntArray(handles, sent.Length)
EndFunction

; How many of the nearest the event describes in full (Most People Described), out of count
int Function EventDescribedCount(string kind, int count)
    int described = EventMaxDescribed(kind)
    if described > count
        described = count
    endIf
    if described < 0
        described = 0
    endIf
    return described
EndFunction

; MantellaSoftware already has the people in the conversation, and those Shout sent. inConversation: Participants.ToArray(), taken once
bool Function NeedsEventActorSettings(Actor npc, Form[] inConversation)
    return npc && !IsListedInConversation(npc, inConversation) && !(_isShouting && _shoutSentActors && _shoutSentActors.Find(npc) >= 0)
EndFunction

; Whether npc is in the conversation, by inConversation (Participants.ToArray(), one call for everyone): Participants.HasForm waits for a
; frame each time. If the list couldn't be taken, the game is asked
bool Function IsListedInConversation(Actor npc, Form[] inConversation)
    if inConversation
        return inConversation.Find(npc) >= 0
    endIf
    return Participants.HasForm(npc)
EndFunction

; The NPCs in the conversation, the player left out. One call for everyone (Participants.ToArray) when the game gives the list
Actor[] Function NpcsInConversation()
    Form[] inConversation = Participants.ToArray()
    int count = 0
    if inConversation
        count = inConversation.Length
    else
        count = Participants.GetSize()
    endIf
    Actor[] found = PapyrusUtil.ActorArray(count)
    int foundCount = 0
    int i = 0
    while i < count
        Actor npc
        if inConversation
            npc = inConversation[i] as Actor
        else
            npc = Participants.GetAt(i) as Actor
        endIf
        if npc && npc != PlayerRef
            found[foundCount] = npc
            foundCount += 1
        endIf
        i += 1
    endWhile
    return FirstActors(found, foundCount)
EndFunction

; Builds the full actor settings of the people the pending event will describe, on another thread, so it runs while the NPCs finish their
; line and the player types the hint. Building someone takes a moment: with Most People Described at 6, it held up the event for seconds
Function StartEventBuild()
    _eventBuildId += 1
    _eventPrebuiltActors = _noForms
    _eventPrebuiltHandles = _noInts
    RegisterForModEvent(EVENT_BUILD_EVENT(), "OnEventBuild") ; Again here, in case this save never ran RegisterForConversationEvents with it
    int eventHandle = ModEvent.Create(EVENT_BUILD_EVENT())
    if eventHandle
        ModEvent.PushInt(eventHandle, _eventBuildId)
        ModEvent.Send(eventHandle)
    endIf
EndFunction

; First the people the event describes, then the people Shout will describe (Shout's Most People Described), who are sent with the event
; when Shout is on, or with the first request after it when the event switches Shout on. The event's are ready first, so the event
; never waits for Shout's: those are built while the event is generated
Event OnEventBuild(int buildId)
    if buildId != _eventBuildId || _eventBuildDoneId == buildId || _eventBuildStartedId == buildId
        return
    endIf
    _eventBuildStartedId = buildId
    ; Worked out now: the event may end, and clear what it found, while this runs
    Actor[] forEvent = EventBuildList()
    Actor[] forShout = ShoutBuildList(forEvent)
    int total = forEvent.Length + forShout.Length
    Form[] built = Utility.CreateFormArray(total)
    int[] handles = Utility.CreateIntArray(total)
    ; Each group in one call to the game with a new SKSE_HTTP.dll (BuildUnlessBuilt)
    int[] eventHandles = BuildUnlessBuilt(forEvent)
    if buildId != _eventBuildId || _eventBuildAllDoneId == buildId || _eventBuildDoneId == buildId
        return ; The event ended, a newer one replaced it, or FinishEventBuild gave up waiting
    endIf
    int i = 0
    while i < forEvent.Length
        built[i] = forEvent[i]
        handles[i] = eventHandles[i]
        i += 1
    endWhile
    ; Handles first: BuiltHandle reads the actors' place in the handles, so a reader in between finds nothing rather than a wrong one
    _eventPrebuiltHandles = Utility.ResizeIntArray(handles, forEvent.Length)
    _eventPrebuiltActors = Utility.ResizeFormArray(built, forEvent.Length)
    _eventBuildDoneId = buildId
    int[] shoutHandles = BuildUnlessBuilt(forShout)
    i = 0
    while i < forShout.Length
        built[forEvent.Length + i] = forShout[i]
        handles[forEvent.Length + i] = shoutHandles[i]
        i += 1
    endWhile
    if buildId != _eventBuildId || _eventBuildAllDoneId == buildId
        return
    endIf
    _eventPrebuiltHandles = handles
    _eventPrebuiltActors = built
    _eventBuildDoneId = buildId
    _eventBuildAllDoneId = buildId
EndEvent

; The full actor settings of people, in their order: the ones built already (BuiltHandle) are kept, the others are built together
; (BuildActorSettings)
int[] Function BuildUnlessBuilt(Actor[] people)
    int count = 0
    if people
        count = people.Length
    endIf
    int[] handles = Utility.CreateIntArray(count)
    Actor[] missing = PapyrusUtil.ActorArray(count)
    int[] places = Utility.CreateIntArray(count)
    int missingCount = 0
    int i = 0
    while i < count
        handles[i] = BuiltHandle(people[i]) ; Shout may have built them meanwhile
        if handles[i] == 0 && people[i]
            missing[missingCount] = people[i]
            places[missingCount] = i
            missingCount += 1
        endIf
        i += 1
    endWhile
    if missingCount > 0
        int[] fresh = BuildActorSettings(missing, missingCount)
        i = 0
        while i < missingCount
            handles[places[i]] = fresh[i]
            i += 1
        endWhile
    endIf
    return handles
EndFunction

; The nearest the pending event describes in full (Most People Described) who MantellaSoftware doesn't have yet
Actor[] Function EventBuildList()
    Actor[] nearby = _eventNearby
    int count = 0
    if nearby
        count = nearby.Length
    endIf
    int described = EventDescribedCount(_pendingEventKind, count)
    Actor[] found = PapyrusUtil.ActorArray(described)
    int foundCount = 0
    Form[] inConversation = Participants.ToArray()
    int i = 0
    while i < described
        if NeedsEventActorSettings(nearby[i], inConversation)
            found[foundCount] = nearby[i]
            foundCount += 1
        endIf
        i += 1
    endWhile
    return FirstActors(found, foundCount)
EndFunction

; The nearest Shout will describe in full that it hasn't sent yet, and the event doesn't build already (alreadyListed). AddNewShoutActors takes
; them from Shout's list: the list it has now when shouting, otherwise the one the event will give it (the people the event found who aren't
; in the conversation)
Actor[] Function ShoutBuildList(Actor[] alreadyListed)
    Actor[] shoutNearby
    if _isShouting
        shoutNearby = _shoutNearby
    else
        shoutNearby = NotInConversation(_eventNearby)
    endIf
    int count = 0
    if shoutNearby
        count = shoutNearby.Length
    endIf
    int described = repository.shoutMaxCandidates
    if described > count
        described = count
    endIf
    if described < 0
        described = 0
    endIf
    Actor[] found = PapyrusUtil.ActorArray(described)
    int foundCount = 0
    int i = 0
    while i < described
        Actor npc = shoutNearby[i]
        if npc && alreadyListed.Find(npc) < 0 && !(_isShouting && _shoutSentActors && _shoutSentActors.Find(npc) >= 0)
            found[foundCount] = npc
            foundCount += 1
        endIf
        i += 1
    endWhile
    return FirstActors(found, foundCount)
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

; How many places of actors are filled, up to the first empty one
int Function CountUntilEmpty(Actor[] actors)
    int count = 0
    while count < actors.Length && actors[count]
        count += 1
    endWhile
    return count
EndFunction

; The names of the first count actors, in one call for everyone (one by one, each name waited for a frame)
string[] Function NamesOfFirst(Actor[] actors, int count)
    string[] names = Utility.CreateStringArray(count)
    string[] found = SKSE_HTTP.GetDisplayNames(actors) ; actors may end in empty places
    bool isInPlugin = found && found.Length == actors.Length
    int i = 0
    while i < count
        if isInPlugin
            names[i] = found[i]
        else ; An older SKSE_HTTP.dll
            names[i] = actors[i].GetDisplayName()
        endIf
        i += 1
    endWhile
    return names
EndFunction

; Waits for the build: the event's people, or with all, Shout's too. If it never began (the mod event didn't arrive), or is still running
; after MAX_BUILD_WAIT (it should never take that long), it is given up: AddEventNearby and AddNewShoutActors build whoever is missing
Function FinishEventBuild(bool all)
    int buildId = _eventBuildId
    float waited = 0.0
    while _eventBuildDoneId != buildId && buildId == _eventBuildId && (_eventBuildStartedId == buildId || waited < 2.0) && waited < MAX_BUILD_WAIT()
        Utility.WaitMenuMode(0.1)
        waited += 0.1
    endWhile
    while all && _eventBuildDoneId == buildId && _eventBuildAllDoneId != buildId && buildId == _eventBuildId && waited < MAX_BUILD_WAIT()
        Utility.WaitMenuMode(0.1)
        waited += 0.1
    endWhile
    if buildId == _eventBuildId && (_eventBuildDoneId != buildId || (all && _eventBuildAllDoneId != buildId))
        ; Never began, or given up. Marked done, so the build stops at its next step and later waits don't wait for it
        _eventBuildDoneId = buildId
        _eventBuildAllDoneId = buildId
    endIf
EndFunction

; Seconds. The longest a background build or search is waited for. Building 12 people takes about 25 seconds
float Function MAX_BUILD_WAIT() global
    return 30.0
EndFunction

; The build is no longer needed: the event ended, and the first request after it has gone
Function StopEventBuild()
    _eventBuildId += 1 ; A build still running stops
    _eventPrebuiltActors = _noForms
    _eventPrebuiltHandles = _noInts
EndFunction

; Nearby and Random: who the event can be about, nearest first. They join, so found with the Shout Mode page's Who Can Join (Joining
; Distance, Must Be in Sight), its Most People Listed, and the event's own Include Followers. Random: the NPCs in the conversation too.
; While shouting, Shout's own list from the last tick is used instead of scanning, as it was found with the same settings
Actor[] Function FindEventNearby(string kind)
    bool includeFollowers = repository.nearbyEventIncludeFollowers
    if kind == "random"
        includeFollowers = repository.randomEventIncludeFollowers
    endIf
    Actor[] others
    if CanUseShoutList(includeFollowers)
        others = NotInConversation(_shoutNearby) ; Someone may have joined since
        if !repository.shoutExcludeFollowers && !includeFollowers
            others = WithoutFollowers(others)
        endIf
    elseIf TakeEventScan(includeFollowers)
        others = NotInConversation(_eventScanNearby)
        if _eventScanHasFollowers && !includeFollowers
            others = WithoutFollowers(others)
        endIf
    else
        others = MantellaShout.FindNearbyWith(repository, self, MantellaShout.JoinDistance(repository), includeFollowers, MantellaShout.JoinRequiresSight(repository), repository.shoutMaxListed, true)
    endIf
    if kind != "random"
        return others
    endIf
    int otherCount = 0
    if others
        otherCount = others.Length
    endIf
    Actor[] members = NpcsInConversation()
    int total = otherCount + members.Length
    Actor[] everyone = PapyrusUtil.ActorArray(total)
    int i = 0
    while i < total
        if i < otherCount
            everyone[i] = others[i]
        else
            everyone[i] = members[i - otherCount]
        endIf
        i += 1
    endWhile
    ; Everyone's distance in one call: one by one, it took a frame a person
    float[] measured = SKSE_HTTP.GetDistancesTo(PlayerRef, everyone)
    bool isMeasured = measured && measured.Length == total ; Not with an older SKSE_HTTP.dll
    Actor[] found = PapyrusUtil.ActorArray(total)
    float[] distances = Utility.CreateFloatArray(total)
    int count = 0
    i = 0
    while i < total
        Actor npc = everyone[i]
        if npc
            float distance
            if isMeasured
                distance = measured[i]
            else
                distance = PlayerRef.GetDistance(npc)
            endIf
            count = MantellaWheel.InsertByDistance(found, distances, count, total, npc, distance)
        endIf
        i += 1
    endWhile
    Actor[] result = PapyrusUtil.ActorArray(count)
    i = 0
    while i < count
        result[i] = found[i]
        i += 1
    endWhile
    return result
EndFunction

; Shout's list from the last tick can stand in for a search: found with the Shout Mode page's rules, with the followers the event needs.
; _shoutNearbyRefids is set with every list, also one where nobody is nearby
bool Function CanUseShoutList(bool includeFollowers)
    return _isShouting && _isShoutNearbyByShoutRules && _shoutNearbyRefids && (includeFollowers || !repository.shoutExcludeFollowers)
EndFunction

; Opening the Conversation Wheel starts searching for who is nearby, on another thread, so a Nearby or Random Event picked on it doesn't
; wait for the search: it took a second or more, and a Nearby Event searches before the NPCs are told to stop. Not needed when Shout's own
; list can be used
Function StartEventScan()
    if _hasBeenStopped || !IsRunning() || !_isGameMasterMode || _pendingEventKind != "" || !IsPlayerInConversation()
        return
    endIf
    if CanUseShoutList(repository.nearbyEventIncludeFollowers) && CanUseShoutList(repository.randomEventIncludeFollowers)
        return
    endIf
    _eventScanId += 1
    RegisterForModEvent(EVENT_SCAN_EVENT(), "OnEventScan") ; Again here, in case this save never ran RegisterForConversationEvents with it
    int eventHandle = ModEvent.Create(EVENT_SCAN_EVENT())
    if eventHandle
        ModEvent.PushInt(eventHandle, _eventScanId)
        ModEvent.Send(eventHandle)
        _eventScanSentId = _eventScanId
    endIf
EndFunction

; With the followers if either event includes them: FindEventNearby leaves them out for an event that doesn't
Event OnEventScan(int scanId)
    if scanId != _eventScanId || _eventScanStartedId == scanId || _eventScanDoneId == scanId
        return
    endIf
    _eventScanStartedId = scanId
    bool includeFollowers = repository.nearbyEventIncludeFollowers || repository.randomEventIncludeFollowers
    Actor[] found = MantellaShout.FindNearbyWith(repository, self, MantellaShout.JoinDistance(repository), includeFollowers, MantellaShout.JoinRequiresSight(repository), repository.shoutMaxListed, true)
    if scanId != _eventScanId
        return
    endIf
    _eventScanNearby = found
    _eventScanHasFollowers = includeFollowers
    _eventScanTime = Utility.GetCurrentRealTime()
    _eventScanDoneId = scanId
EndEvent

; True if the search started when the wheel opened can be used: it found the followers the event needs, and is recent. Waits for it if
; it is still running. A search that never began, or still runs after MAX_BUILD_WAIT, is given up, and FindEventNearby searches itself
bool Function TakeEventScan(bool includeFollowers)
    int scanId = _eventScanId
    if scanId == 0 || (_eventScanDoneId != scanId && _eventScanSentId != scanId)
        return false ; None was asked for: the conversation ended since, the last one was given up, or the wheel didn't need one
    endIf
    float waited = 0.0
    while _eventScanDoneId != scanId && scanId == _eventScanId && (_eventScanStartedId == scanId || waited < 0.5) && waited < MAX_BUILD_WAIT()
        Utility.WaitMenuMode(0.1)
        waited += 0.1
    endWhile
    if _eventScanDoneId != scanId
        if scanId == _eventScanId
            _eventScanId += 1 ; So its result is unused if it begins or finishes after all
        endIf
        return false
    endIf
    return (_eventScanHasFollowers || !includeFollowers) && Utility.GetCurrentRealTime() - _eventScanTime <= 15.0
EndFunction

Function OnConversationEventResult(int handle)
    string kind = _pendingEventKind
    Actor[] nearby = _eventNearby
    Form[] sentActors = _eventSentActors
    int[] sentHandles = _eventSentHandles
    ClearPendingEvent(keepBuild = true) ; Shout's people may still be building, for the request below
    if _hasBeenStopped || kind == ""
        StopEventBuild()
        return ; Ended meanwhile
    endIf
    if !SKSE_HTTP.getBool(handle, mConsts.KEY_EVENT_RESULT, false)
        StopEventBuild()
        if _isGameMasterMode
            Debug.Notification("Nothing happened")
        else
            Debug.Notification("Events need Game Master Mode")
        endIf
        GivePlayerTheTurn()
        return
    endIf
    string text = SKSE_HTTP.getString(handle, mConsts.KEY_EVENT_TEXT, "")
    _readingMs = 0
    bool showsText = text != "" && repository.ShowsEventText(kind)
    if showsText
        ; The game asks to go on as the box opens, not once it is closed: MantellaSoftware's Game Master picks who reacts while the player
        ; reads, whoever it brings in is added meanwhile, and their first line is written. A line, the player's turn or the end waits until
        ; the box is closed (ContinueConversation). The game is paused meanwhile, so people who join walk over once it is closed
        _holdForEventText = true
        OpenEventText(kind, text)
    else
        Debug.Notification("Something happened") ; Show What Happened is off: never what happened
    endIf
    float startedAt = TimingNow()
    if kind != "conversation"
        if !_isShouting
            ; MantellaSoftware switched Shout on with the event, and its Game Master may already bring in someone the event was about.
            ; The next tick finds who is nearby with the Shout Mode page's settings
            _isShouting = true
            SetShoutNearby(NotInConversation(nearby))
            _shoutSentActors = Utility.CreateFormArray(0)
            _shoutSentHandles = Utility.CreateIntArray(0)
        endIf
        ; MantellaSoftware keeps them for Shout too, so they are not sent again. And someone who then joins uses the actor settings built for
        ; the event: the Game Master often brings in who the event was about
        AddShoutSentActors(sentActors, sentHandles)
        _lastEventSentActors = sentActors
        FinishEventBuild(true) ; Built while the event was generated, so usually done. The Shout values below send them
    endIf
    if _isTimingOn ; Go with the continue request below
        AddTiming(EventTitle(kind) + "'s answer: Shout's lists and waiting for the people built meanwhile", MsSince(startedAt))
    endIf
    RequestContinueConversation()
    if showsText
        WaitForEventText() ; The people built for the event stay at hand meanwhile, for whoever joins
    endIf
    if _pendingEventKind == "" ; Another event picked meanwhile has its own build running
        StopEventBuild()
    endIf
EndFunction

Function AddShoutSentActors(Form[] actors, int[] handles)
    int i = 0
    while actors && i < actors.Length
        if actors[i] && !(_shoutSentActors && _shoutSentActors.Find(actors[i]) >= 0)
            int handle = 0
            if handles && i < handles.Length
                handle = handles[i]
            endIf
            AddShoutSent(actors[i], handle)
        endIf
        i += 1
    endWhile
EndFunction

; Leaves out the active followers: a Nearby or Random Event without Include Followers, using Shout's list, which has them
Actor[] Function WithoutFollowers(Actor[] actors)
    int count = 0
    if actors
        count = actors.Length
    endIf
    Actor[] found = PapyrusUtil.ActorArray(count)
    int foundCount = 0
    int i = 0
    while i < count
        if actors[i] && !MantellaActorChecks.IsActiveFollower(actors[i], repository)
            found[foundCount] = actors[i]
            foundCount += 1
        endIf
        i += 1
    endWhile
    Actor[] result = PapyrusUtil.ActorArray(foundCount)
    i = 0
    while i < foundCount
        result[i] = found[i]
        i += 1
    endWhile
    return result
EndFunction

; Who in the conversation is, by one list taken from the game: asking about each person took a frame each, 0.35 s for 21 people
Actor[] Function NotInConversation(Actor[] actors)
    int count = 0
    if actors
        count = actors.Length
    endIf
    Actor[] found = PapyrusUtil.ActorArray(count)
    int foundCount = 0
    Form[] inConversation
    if count > 0
        inConversation = Participants.ToArray()
    endIf
    int i = 0
    while i < count
        if actors[i] && !IsListedInConversation(actors[i], inConversation)
            found[foundCount] = actors[i]
            foundCount += 1
        endIf
        i += 1
    endWhile
    Actor[] result = PapyrusUtil.ActorArray(foundCount)
    i = 0
    while i < foundCount
        result[i] = found[i]
        i += 1
    endWhile
    return result
EndFunction

; keepBuild: the event's build goes on (see OnConversationEventResult)
Function ClearPendingEvent(bool keepBuild = false)
    _pendingEventKind = ""
    _pendingEventHint = ""
    _isEventHintDone = false
    _isEventTurn = false
    _isEventSent = false
    _eventNearby = _noActors
    _eventSentActors = _noForms
    _eventSentHandles = _noInts
    if !keepBuild
        StopEventBuild()
    endIf
EndFunction

bool Function EventAsksForHint(string kind)
    if kind == "conversation"
        return repository.conversationEventAskForHint
    elseIf kind == "nearby"
        return repository.nearbyEventAskForHint
    endIf
    return repository.randomEventAskForHint
EndFunction

int Function EventMaxDescribed(string kind)
    if kind == "nearby"
        return repository.nearbyEventMaxDescribed
    endIf
    return repository.randomEventMaxDescribed
EndFunction

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;       End conversation      ;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

event OnEndConversationActionReceived(Form speaker, string sentence)
    EndConversation()
endEvent

; Without sendEndTime, the memories saved get the hour and the day read last
Function EndConversation(bool sendEndTime = true)
    if _pendingEventKind != ""
        ; Stops the event being generated. Sent right away, while the event request may still be running
        int cancelHandle = SKSE_HTTP.createDictionary()
        SKSE_HTTP.setString(cancelHandle, mConsts.KEY_REQUESTTYPE, mConsts.KEY_REQUESTTYPE_INTERRUPT)
        SKSE_HTTP.setBool(cancelHandle, mConsts.KEY_EVENT_CANCEL, true)
        SKSE_HTTP.sendLocalhostHttpRequest(cancelHandle, repository.HttpPort, mConsts.HTTP_ROUTE_MAIN)
        ClearPendingEvent()
    endIf
    _hasBeenStopped = true
    _startNumber += 1 ; A start still being built isn't sent
    _isEarlyTurnPending = false
    _isEarlyTurn = false ; Nothing more is sent for the early turn
    int handle = SKSE_HTTP.createDictionary()
    SKSE_HTTP.setString(handle, mConsts.KEY_REQUESTTYPE,mConsts.KEY_REQUESTTYPE_ENDCONVERSATION)
    if sendEndTime ; The hour and the day the conversation ended, for when its memories happened
        int context = SKSE_HTTP.createDictionary()
        AddWeatherAndHour(context, false, true)
        SKSE_HTTP.setNestedDictionary(handle, mConsts.KEY_CONTEXT, context)
    endIf
    if _isVoiceCheckOn
        CheckLineEnd("when the conversation was ended", 0.0)
        AddVoiceChecks(handle)
    endIf
    SKSE_HTTP.sendLocalhostHttpRequest(handle, repository.HttpPort, mConsts.HTTP_ROUTE_MAIN)
EndFunction

; A save was loaded with a conversation still on. It ends here in the game right away: MantellaSoftware has no conversation after a
; reload, so waiting for its reply gains nothing, and a reply that never arrives would leave the conversation on for good.
; MantellaSoftware is still told, so it saves what the NPCs remember of a conversation it still has. Its reply then finds the quest
; stopped and does nothing
Function EndAfterSaveLoad()
    EndConversation(false) ; The loaded save's hour isn't when the conversation ended
    CleanupConversation()
EndFunction

Function CleanupConversation()
    int i = 0
    if _isTimingOn
        ClearTimings()
    endIf
    if _isVoiceCheckOn ; MantellaSoftware ended it: the note goes with the next request
        CheckLineEnd("when the conversation ended", 0.0)
    endIf
    ClearParticipants()
    ClearRepeatingMessage()
    _ingameEvents = _noStrings
    _cooldownEvents = _noStrings ; So a cooldown from this conversation does not hide events in the next one
    _does_accept_player_input = false
    if _lastNpcToSpeak != None
        _lastNpcToSpeak.RemoveSpell(MantellaIsTalkingSpell)
    endIf
    _isTalking = false
    _lastNpcToSpeak = None
    _lastLookSpeaker = None
    _lastLookTarget = None
    _hasPlayerSpokenSince = false
    _lastTopicInfo = 0
    _cachedNearbyActors = _noActors
    _npcEventId = 0
    _hasNpcEventMonitorValues = false
    _sendQuestChecksCatchUp = false
    _isRoomFirstTurn = false
    _roomLine = ""
    _isEarlyTurnPending = false
    _isEarlyTurn = false
    _earlyLine = ""
    _isEarlyListening = false
    _startActors = _noActors
    _isRoomConversation = false
    _isGameMasterMode = false
    _holdForEventText = false ; ShowEventText clears it too. Also here, so a hold left behind can't stop the next conversation from starting
    _isParticipantsQuestRestartDue = false ; The quest is stopped below, and stays stopped
    _shoutJoiners = _noForms
    _actorHandleActors = _noForms ; So the next conversation builds everyone fresh
    _staleActors = _noForms
    ClearPendingEvent()
    _eventScanId += 1 ; A search from the wheel is about this conversation's people
    _eventScanNearby = _noActors
    _lastEventSentActors = _noForms
    ClearShout() ; Also stops a scan still looking for who is nearby, before what it built is cleared
    ClearPrebuiltActors()
    if _isWalkingOver ; Those still walking over stop where they are
        MantellaAdvancedAction_MoveTo walker = GetWalker()
        if walker
            walker.StopWalkOvers()
        endIf
        _isWalkingOver = false
    endIf
    ;SKSE_HTTP.clearAllDictionaries()
    If (MantellaConversationParticipantsQuest.IsRunning())
        MantellaConversationParticipantsQuest.Stop()
    EndIf
    int handle = ModEvent.Create(EventInterface.EVENT_CONVERSATION_ENDED)
    if (handle)        
        ModEvent.Send(handle)
    endIf 
    Debug.Notification("Conversation ended.")  
    Stop()
EndFunction

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;      Remove character       ;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

event OnRemoveCharacterActionReceived(Form speaker, string sentence)
    Actor[] actors = new Actor[2]
    actors[0] = speaker as Actor
    RemoveActors(actors)
endEvent

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;   Handle player speaking    ;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

function sendRequestForPlayerInput(string playerInput, bool updateContext)
    if(!_hasBeenStopped)
        float startedAt = TimingNow()
        if playerInput != "" && playerInput != "." ; A lone "." lets the NPCs go on: the player said nothing
            _hasPlayerSpokenSince = true
        endIf
        int handle = SKSE_HTTP.createDictionary()
        SKSE_HTTP.setString(handle, mConsts.KEY_REQUESTTYPE, mConsts.KEY_REQUESTTYPE_PLAYERINPUT)
        SKSE_HTTP.setString(handle, mConsts.KEY_REQUESTTYPE_PLAYERINPUT, playerinput)
        ; Send the topic to use in case the player's input is voiced
        ; (without this the server falls back to topic 1, which can break the topic alternation)
        SKSE_HTTP.setInt(handle, mConsts.KEY_CONTINUECONVERSATION_TOPICINFOFILE, GetNextTopicID())

        ; Typed in the text box: who is in a fight and the context were gathered while the player typed (StartLineDetails). Only the
        ; events are added now
        int gathered = 0
        float gatherWaitStartedAt = TimingNow()
        if updateContext
            gathered = TakeLineDetails()
        endIf
        int gatherWaitMs = MsSince(gatherWaitStartedAt)
        if gathered == 0 && repository.targetTrackingAngerState ; only the anger state of the NPCs is updated by UpdateNpcsInConversationArray()
            UpdateNpcsInConversationArray()
        endIf
        SKSE_HTTP.setNestedDictionariesArray(handle, mConsts.KEY_ACTORS, _actorHandles)

        float contextStartedAt = TimingNow()
        if gathered != 0
            AddEventsToContext(gathered)
            _contextHandle = gathered
        elseIf updateContext ; if context has not been refreshed recently
            BuildContext()
        endIf
        int contextMs = MsSince(contextStartedAt)
        SKSE_HTTP.setNestedDictionary(handle, mConsts.KEY_CONTEXT, _contextHandle)
        float waitStartedAt = TimingNow()
        WaitForShoutScan()
        int waitMs = MsSince(waitStartedAt)
        float shoutStartedAt = TimingNow()
        bool wasShouting = _isShouting
        AddShoutValues(handle)
        int shoutMs = MsSince(shoutStartedAt)

        AddVoiceChecks(handle) ; Before the timings, which go right before the heard lines
        if _isTimingOn
            if gathered != 0
                AddTiming("The game's details for the line, gathered while you typed (who is in a fight, weather, hour, quest checks)", _lineDetailsMs)
                AddTiming("Finding up to 5 people nearby for NPC actions: started while you typed, finished once you pressed Enter, so this counts your typing too", _lineDetailsSearchMs)
            endIf
            AddTiming("Getting your line ready to send", MsSince(startedAt))
            if gathered != 0
                AddTiming("- waiting for the game's details gathered while you typed", gatherWaitMs)
                AddTiming("- the events since the last line", contextMs)
            else
                AddTiming("- the game's details for the line (events, people nearby for actions)", contextMs)
            endIf
            if wasShouting
                AddTiming("- waiting for the search for people nearby", waitMs)
                AddTiming("- Shout's lists and the details of newcomers", shoutMs)
            endIf
            ; From Enter, or from the microphone's words arriving: this request is the first thing that happens after either
            SKSE_HTTP.setInt(handle, mConsts.KEY_GAME_LINE_READY_MS, MsSince(startedAt))
            AddTimings(handle)
        endIf
        AddHeardLines(handle)
        SKSE_HTTP.sendLocalhostHttpRequest(handle, repository.HttpPort, mConsts.HTTP_ROUTE_MAIN)
    EndIf
endFunction

; Who is nearby goes with the player's line, so the Game Master can pick someone to answer: found while the player typed or spoke, since
; Shout was switched on or the player said something to the room with the microphone. Waits if the scan is not done yet. AddShoutValues takes it
Function WaitForShoutScan()
    int scanId = _shoutScanId
    if scanId == 0
        return
    endIf
    if !FinishRoomScan(scanId)
        if _shoutScanId == scanId ; Not a new scan, from Private and Shout again while this waited
            _shoutScanId = 0
        endIf
        RefreshShoutNearby() ; Replaced by another scan: looked for here instead
    endIf
endFunction

; The scan is done: who it found becomes Shout's list, and the actor settings it built are used as the nearest are sent (BuiltHandle).
; Doesn't wait. Returns true if it was taken
bool Function TakeShoutScan()
    int scanId = _shoutScanId
    if scanId == 0 || !Listener.IsRoomScanDone(scanId)
        return false
    endIf
    _shoutScanId = 0
    SetShoutNearby(GetRoomScanResult())
    _isShoutNearbyByShoutRules = true ; Found with the Shout Mode page's rules, as RefreshShoutNearby does
    return true
endFunction

function RequestInterrupt()
    ; A bystander of an NPC Event steps in. MantellaSoftware learns they joined from the actors sent with their input
    if(!_hasBeenStopped && IsNpcEvent() && !IsPlayerInConversation())
        Actor[] actors = new Actor[1]
        actors[0] = PlayerRef
        AddActors(actors)
        Debug.Notification("Joining the conversation...")
    endif
    ; Nothing to interrupt during the player's turn or without the player (radiant conversations), nor while an event is on its way
    if(_hasBeenStopped || _does_accept_player_input || !IsPlayerInConversation() || _pendingEventKind != "")
        return
    endif

    ; Sent while the continue request is still running. MantellaSoftware stops the NPCs and that request gives the player the turn
    int handle = SKSE_HTTP.createDictionary()
    SKSE_HTTP.setString(handle, mConsts.KEY_REQUESTTYPE, mConsts.KEY_REQUESTTYPE_INTERRUPT)
    SKSE_HTTP.sendLocalhostHttpRequest(handle, repository.HttpPort, mConsts.HTTP_ROUTE_MAIN)
    Debug.Notification("Interrupting...")
endFunction

; Show (hotkey or wheel): MantellaSoftware takes a picture of the game window right away, and sends it with the player's next line.
; Only in a conversation the player is in. Sent while another request may still be running, like an interruption
function RequestShow()
    if !IsRunning() || _hasBeenStopped || !IsPlayerInConversation()
        return
    endIf
    int handle = SKSE_HTTP.createDictionary()
    SKSE_HTTP.setString(handle, mConsts.KEY_REQUESTTYPE, mConsts.KEY_REQUESTTYPE_SHOW)
    SKSE_HTTP.sendLocalhostHttpRequest(handle, repository.HttpPort, mConsts.HTTP_ROUTE_MAIN)
endFunction

; The microphone starts listening right away. Gathering the game details (events, who is nearby, quests) takes a few seconds in a crowded
; place, so none are sent now: once the player has spoken, MantellaSoftware sends back what was said (KEY_REQUESTTYPE_TTS) and the game
; sends it again with the details
function sendRequestForVoiceTranscribe()
    if(!_does_accept_player_input)
        return
    Else
        _does_accept_player_input = False
    endif

    if _isEarlyTurn
        ; MantellaSoftware has no conversation yet: it only starts listening. What was said is asked for once it has (EndEarlyTurn)
        _isEarlyListening = true
        SendListenBeforeStart()
    elseIf(!_hasBeenStopped)
        int handle = SKSE_HTTP.createDictionary()
        SKSE_HTTP.setString(handle, mConsts.KEY_REQUESTTYPE, mConsts.KEY_REQUESTTYPE_PLAYERINPUT)
        SKSE_HTTP.setString(handle, mConsts.KEY_REQUESTTYPE_PLAYERINPUT, "")
        SKSE_HTTP.setBool(handle, mConsts.KEY_PLAYERINPUT_DETAILSFOLLOW, true)
        SKSE_HTTP.sendLocalhostHttpRequest(handle, repository.HttpPort, mConsts.HTTP_ROUTE_MAIN)
    endIf
    ShowRepeatingMessage("Listening...")
endFunction

; With the names of who the conversation starts with, so the microphone hears them right from the first line
Function SendListenBeforeStart()
    int handle = SKSE_HTTP.createDictionary()
    SKSE_HTTP.setString(handle, mConsts.KEY_REQUESTTYPE, mConsts.KEY_REQUESTTYPE_LISTENBEFORESTART)
    if repository.useHotkeyToStartMic
        SKSE_HTTP.setString(handle, mConsts.KEY_INPUTTYPE, mConsts.KEY_INPUTTYPE_PTT)
    else
        SKSE_HTTP.setString(handle, mConsts.KEY_INPUTTYPE, mConsts.KEY_INPUTTYPE_MIC)
    endIf
    string[] names = Utility.CreateStringArray(_startActors.Length) ; The player's place stays empty: MantellaSoftware skips it
    int i = 0
    while i < _startActors.Length
        if _startActors[i] && _startActors[i] != PlayerRef
            names[i] = _startActors[i].GetDisplayName()
        endIf
        i += 1
    endWhile
    SKSE_HTTP.setStringArray(handle, mConsts.KEY_LISTEN_NAMES, names)
    SKSE_HTTP.setString(handle, mConsts.KEY_LISTEN_PLAYERNAME, PlayerRef.GetDisplayName())
    SKSE_HTTP.sendLocalhostHttpRequest(handle, repository.HttpPort, mConsts.HTTP_ROUTE_MAIN)
EndFunction

bool _isTextBoxOpen = false ; One text box at a time: presses while it is open are ignored
int _answerAgainCount = 0 ; Each Answer again from the conversation editor during the player's turn (AnswerAgainFromEditor)

; The text box opens right away. The game's details for the line are gathered on another thread while the player types (StartLineDetails),
; so after Enter only the events are added: gathering them took about a second, more in a crowded place
function GetPlayerTextInput()
    if(!_does_accept_player_input || _isTextBoxOpen)
        return
    endif
    _isTextBoxOpen = true
    int answerAgainCount = _answerAgainCount
    StartLineDetails()

    UIExtensions.InitMenu("UITextEntryMenu")
    UIExtensions.OpenMenu("UITextEntryMenu")
    string result = UIExtensions.GetMenuResultString("UITextEntryMenu")
    _isTextBoxOpen = false

    if (result && result != "" && _does_accept_player_input)
        _does_accept_player_input = False ; Before the details are gathered, so the talk key does nothing meanwhile
        ClearRepeatingMessage()
        SendTypedLine(result) ; Takes what was gathered (TakeLineDetails)
    elseIf (result && result != "" && answerAgainCount != _answerAgainCount)
        Debug.Notification("Your line wasn't sent: Answer again was clicked")
    endIf
    _lineDetailsId += 1 ; Closed without a line, or the line went out: what may still be being gathered is unused
endFunction

; Gathers the game's details for the player's line on another thread, while the player types: who in the conversation is in a fight, the
; weather, the hour and the quest checks, as they are when the box opens, then the people nearby for NPC actions. The game finishes that
; search only once the box closes (the text box pauses the game, and the search starts a quest), so it runs right after Enter, alongside
; the box handing back the line, as it did before. The events aren't gathered: the line takes them when it goes out, so one that happens
; while the player types still goes with it. Not in the early turn, whose line waits for the start, which gathers these details itself
; meanwhile
Function StartLineDetails()
    _lineDetailsId += 1
    ; Nothing here that waits for the next frame, as the text box opens after it: the player's turn means the conversation runs, and
    ; RegisterForConversationEvents registered the event on this save's load
    if _hasBeenStopped || _isEarlyTurn
        return
    endIf
    int eventHandle = ModEvent.Create(LINE_DETAILS_EVENT())
    if eventHandle
        ModEvent.PushInt(eventHandle, _lineDetailsId)
        ModEvent.Send(eventHandle)
        _lineDetailsSentId = _lineDetailsId
    endIf
EndFunction

Event OnLineDetails(int detailsId)
    if detailsId != _lineDetailsId || _lineDetailsStartedId == detailsId || _lineDetailsDoneId == detailsId || _hasBeenStopped
        return
    endIf
    _lineDetailsStartedId = detailsId
    WaitForLineDetailsGathering() ; One for a text box closed moments ago
    if detailsId != _lineDetailsId
        return
    endIf
    _isGatheringLineDetails = true
    float startedAt = TimingNow()
    if repository.targetTrackingAngerState
        UpdateNpcsInConversationArray()
    endIf
    int context = BuildContextDetails(addNearby = false)
    int detailsMs = MsSince(startedAt)
    ; Measured apart, and added to the Timings log by the line itself, so a box closed without a line logs nothing: the game finishes
    ; this search once the box closes, so its time counts the typing too
    int searchMs = AddNearbyActorsContext(context, addTiming = false)
    _isGatheringLineDetails = false
    if detailsId != _lineDetailsId
        return ; The box was closed without a line, or the line gave up waiting and gathered them itself
    endIf
    _lineDetailsContext = context
    _lineDetailsMs = detailsMs
    _lineDetailsSearchMs = searchMs
    _lineDetailsDoneId = detailsId
EndEvent

; The context gathered while the player typed (StartLineDetails), waiting for it if it is still running. 0 if there is none to use: none
; was asked for, it hasn't begun, or it runs on for more than 5 seconds. The line then gathers the details itself, as before. Used once
int Function TakeLineDetails()
    int detailsId = _lineDetailsId
    if detailsId == 0 || _lineDetailsSentId != detailsId
        return 0
    endIf
    float waited = 0.0
    while _lineDetailsDoneId != detailsId && _lineDetailsStartedId == detailsId && detailsId == _lineDetailsId && waited < 5.0
        Utility.WaitMenuMode(0.02)
        waited += 0.02
    endWhile
    if detailsId == _lineDetailsId
        _lineDetailsId += 1 ; So a gathering still running, or beginning only now, is unused
    endIf
    if _lineDetailsDoneId != detailsId
        return 0
    endIf
    return _lineDetailsContext
EndFunction

; Waits for a gathering still running (OnLineDetails), at most 5 seconds: one for a text box closed without a line runs on for a moment.
; The people nearby for NPC actions are found by starting and stopping a quest, so two searches at once can find nobody
Function WaitForLineDetailsGathering()
    float waited = 0.0
    while _isGatheringLineDetails && waited < 5.0
        Utility.WaitMenuMode(0.02)
        waited += 0.02
    endWhile
EndFunction

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;     Handle NPC speaking     ;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

; Each sentence is said on its own. The first sentence of a reply faces whoever spoke before, or the player if the player said something
; since. The speaker keeps facing that person for the rest of the reply
Actor function GetNpcToLookAt(Actor speaker)
    Actor lastNpcToSpeak = _lastLookSpeaker
    if _hasPlayerSpokenSince && speaker != PlayerRef && IsPlayerInConversation() ; Director Mode: the player's directions aren't said by anyone there
        lastNpcToSpeak = PlayerRef
    elseIf speaker == lastNpcToSpeak && _lastLookTarget
        return _lastLookTarget
    endIf
    Actor NpcToLookAt = None
    if (lastNpcToSpeak != speaker)
        if (lastNpcToSpeak != None)
            NpcToLookAt = lastNpcToSpeak
        else
            lastNpcToSpeak = speaker
            int i = 0
            while i < CountActorsInConversation()
                Actor tmpActor = GetActorInConversationByIndex(i)
                if GetActorName(tmpActor) != GetActorName(speaker)
                    NpcToLookAt = tmpActor
                endIf
                i += 1
            endWhile
            if IsPlayerInConversation()
                NpcToLookAt = PlayerRef
            endIf
        endIf
    elseIf IsPlayerInConversation()
        NpcToLookAt = PlayerRef
    endIf
    return NpcToLookAt
endFunction

function WaitForNpcToFinishSpeaking(Actor speaker, Actor lastNpcToSpeak)
    ; if this is the start of the conversation there is no need to wait, so skip this function entirely
    if lastNpcToSpeak != None
        float waitStartedAt = 0.0
        if _isVoiceCheckOn
            _checkFinishWaitGaveUp = false
            waitStartedAt = Utility.GetCurrentRealTime()
        endIf
        ; if the current NPC did not speak last in a multi-NPC conversation,
        ; wait for the last NPC to finish speaking to avoid interrupting
        ; and then cast the IsTalking spell on the current NPC (mainly to check that they are not speaking non-Mantella voicelines)
        if speaker != lastNpcToSpeak
            WaitForSpecificNpcToFinishSpeaking(lastNpcToSpeak)
            speaker.RemoveSpell(MantellaIsTalkingSpell)
            speaker.AddSpell(MantellaIsTalkingSpell, False)
            Utility.Wait(0.02) ; allow time for _isTalking to be set
        endIf
        ; wait for the current NPC to finish speaking before starting the next voiceline
        WaitForSpecificNpcToFinishSpeaking(speaker)
        if _isVoiceCheckOn
            string waitedFor = "before the next line"
            if speaker != lastNpcToSpeak
                waitedFor = "before the next line, by someone else, who was waited for too"
            endIf
            CheckLineEnd(waitedFor, waitStartedAt)
        endIf
    endIf
endFunction

function WaitForSpecificNpcToFinishSpeaking(Actor selectedNpc)
    float waitTime = 0.01
    float totalWaitTime = 0
    while _isTalking == true ; wait until the NPC has finished speaking
        Utility.Wait(waitTime)
        totalWaitTime += waitTime
        if totalWaitTime > 10 ; note that this isn't really in seconds due to the overhead of the loop running
            Debug.Notification("NPC speaking too long, ending wait...")
            _checkFinishWaitGaveUp = true
            _isTalking = false
        endIf
    endWhile
    selectedNpc.RemoveSpell(MantellaIsTalkingSpell)
endFunction

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;       Action handler        ;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

Function RaiseActionEvent(Actor speaker, int[] actionsHandles)
    ; Processes actions array, automatically detecting legacy vs advanced actions.
    ;
    ; Args:
    ;     speaker: The NPC who spoke (for context)
    ;     actionsHandles: Array of SKSE_HTTP dictionary handles, one per action
    ;
    ; Each action handle contains:
    ;     - "identifier": Action name (e.g., "mantella_npc_follow")
    ;     - "arguments" (optional): Dictionary with parameters
    ;       - If present = advanced action (sends to MantellaConversation_Advanced_Action_ prefix)
    ;       - If absent = legacy action (sends to MantellaConversation_Action_ prefix)
    ;
    ; Fallback Behavior:
    ;     If LLM forgets to include arguments for a built-in action, it will be routed
    ;     to the legacy handler, which will execute the action on the speaker only.

    if !actionsHandles || actionsHandles.Length == 0
        return ; dont send out an action event if there are no actions to act upon
    endIf

    if !(speaker)
        if _lastNpcToSpeak
            speaker = _lastNpcToSpeak
        else
            speaker = GetActorInConversationByIndex(1)
        endIf
    endIf

    int i = 0
    While i < actionsHandles.Length
        int actionHandle = actionsHandles[i]

        ; Extract action identifier
        string actionIdentifier = SKSE_HTTP.getString(actionHandle, mConsts.ACTION_IDENTIFIER, "")

        if actionIdentifier != ""
            ; Check for special handling (eg inventory action timing)
            if actionIdentifier == mConsts.ACTION_NPC_INVENTORY
                Utility.Wait(0.5)
                WaitForNpcToFinishSpeaking(speaker, _lastNpcToSpeak)
            endIf

            if actionIdentifier == mConsts.KEY_REQUESTTYPE_ENDCONVERSATION
                EndConversation()
            else
                int argumentsHandle = SKSE_HTTP.getNestedDictionary(actionHandle, mConsts.ACTION_ARGUMENTS, 0)
                ; Detect if this is an advanced action (has arguments) or legacy action (no arguments)
                if argumentsHandle != 0
                    string eventName = EventInterface.EVENT_ADVANCED_ACTIONS_PREFIX + actionIdentifier
                    int eventHandle = ModEvent.Create(eventName)
                    if eventHandle
                        ModEvent.PushForm(eventHandle, speaker)
                        ModEvent.PushForm(eventHandle, Self as Quest)  ; For name resolution
                        ModEvent.PushInt(eventHandle, argumentsHandle)
                        ModEvent.Send(eventHandle)
                    else
                        Debug.Notification("Mantella: ERROR - Failed to create advanced action event handle")
                    endIf
                else
                    ; LEGACY ACTION PATH
                    string eventName = EventInterface.EVENT_ACTIONS_PREFIX + actionIdentifier
                    ; Legacy action: no arguments, send with simple signature
                    ; This handles both:
                    ;   1. Player-created custom actions built when the old system was in place
                    ;   2. Built-in actions when LLM forgets arguments (fallback to speaker-only)
                    int eventHandle = ModEvent.Create(eventName)
                    if eventHandle
                        ModEvent.PushForm(eventHandle, speaker)
                        ModEvent.Send(eventHandle)
                    endIf
                endIf
            endIf
        else
            Debug.Trace("Mantella: Warning - Action missing identifier", 1)
        endIf

        i += 1
    EndWhile
EndFunction

Function AddExtraRequestAction(string extraAction)
    if(!_extraRequestActions)
        _extraRequestActions = Utility.CreateStringArray(1)
    Else
        _extraRequestActions = Utility.ResizeStringArray(_extraRequestActions, _extraRequestActions.Length + 1)
    endif
    _extraRequestActions[_extraRequestActions.Length - 1] = extraAction
EndFunction

Function ClearExtraRequestAction()
    _extraRequestActions = Utility.CreateStringArray(0)
EndFunction

Function SendActorAddedEvents(Form[] actorsAdded)
    int index = 0
    While (index < actorsAdded.Length)
        Actor speaker = actorsAdded[index] as Actor
        If (speaker)
            int handle = ModEvent.Create(EventInterface.EVENT_CONVERSATION_NPC_ADDED)
            if (handle)
                ModEvent.PushForm(handle, speaker)
                ModEvent.Send(handle)
            endIf 
        EndIf
        index += 1
    EndWhile
EndFunction

Function SendActorRemovedEvents(Form[] actorsRemoved)
    int index = 0
    While (index < actorsRemoved.Length)
        Actor speaker = actorsRemoved[index] as Actor
        int handle = ModEvent.Create(EventInterface.EVENT_CONVERSATION_NPC_REMOVED)
        if (handle)
            ModEvent.PushForm(handle, speaker)
            ModEvent.Send(handle)
        endIf 
        index += 1
    EndWhile
EndFunction

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;        Ingame events        ;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

Function AddIngameEvent(string eventText)
    if (eventText != "")
        if(!_ingameEvents)
            _ingameEvents = Utility.CreateStringArray(1)
        Else
            _ingameEvents = Utility.ResizeStringArray(_ingameEvents, _ingameEvents.Length + 1)
        endif
        _ingameEvents[_ingameEvents.Length - 1] = eventText
    endIf
EndFunction

; The hits, spell casts and bow shots added most recently and when, so one that keeps repeating (eg a continuous spell) is only added once per cooldown
String[] _cooldownEvents
float[] _cooldownEventTimes
int _nextCooldownEvent = 0

Function AddIngameEventWithCooldown(string eventText)
    float cooldown = repository.eventRepeatCooldown
    if cooldown <= 0 ; Not set yet: the MCM version update has not run on this save
        cooldown = 10
    endIf
    if !_cooldownEvents
        _cooldownEvents = new String[32]
        _cooldownEventTimes = new float[32]
    endIf
    float now = Utility.GetCurrentRealTime()
    int index = _cooldownEvents.Find(eventText)
    if index >= 0
        float elapsed = now - _cooldownEventTimes[index]
        if elapsed >= 0 && elapsed < cooldown ; Real time starts from 0 on every game launch, so a time kept in the save can be in the future
            return
        endIf
    else
        index = _nextCooldownEvent
        _cooldownEvents[index] = eventText
        _nextCooldownEvent = (index + 1) % _cooldownEvents.Length
    endIf
    _cooldownEventTimes[index] = now
    AddIngameEvent(eventText)
EndFunction

Function ClearIngameEvent()
    _ingameEvents = Utility.CreateStringArray(0)
EndFunction


event OnAddEventReceived(string text)
    AddIngameEvent(text)
endEvent

event OnActionResponseCompleted(string actionIdentifier)
    _waitingForActionResponse = false
endEvent

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Action: Reload conversation ;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

event OnReloadConversationActionReceived(Form speaker, string sentence)
    ; Debug.Notification("OnReloadConversationActionReceived triggered")
    AddExtraRequestAction(mConsts.ACTION_RELOADCONVERSATION)
endEvent

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;       Error handling        ;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

event OnHttpErrorReceived(int typedDictionaryHandle)
    If (!IsRunning())
        return ; Not about a conversation, e.g. a failed NPC Initiative check
    EndIf
    string errorMessage = SKSE_HTTP.getString(typedDictionaryHandle, mConsts.HTTP_ERROR ,"error")
    If (errorMessage != "error")
        Debug.Notification("Received SKSE_HTTP error: " + errorMessage)        
        CleanupConversation()
    Else
        Debug.Notification("Error: Received an error event from SKSE_HTTP but did not receive an error message.")
        CleanupConversation()
    EndIf
endEvent

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;            Access           ;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;



;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;            Utils            ;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

; One call: walking the list took two calls per person, each waiting for a frame, and in an NPC Event the player joins last
bool Function IsPlayerInConversation()
    return Participants.HasForm(PlayerRef)
EndFunction

; Restarting the quest gives the people now in the conversation its aliases. The game doesn't start a quest while it is paused, so while an
; event's Show What Happened box is open this waited until the box was closed (4 seconds once), and held up adding who joined, so their
; first line was only written then. It is left to WaitForEventText instead, once the box is closed: the game is paused meanwhile, so
; nobody moves either way. Returns false if it was left for later
bool Function CauseReassignmentOfParticipantAlias()
    if _holdForEventText && UI.IsMenuOpen("MessageBoxMenu")
        _isParticipantsQuestRestartDue = true
        if _holdForEventText ; Looked at again with nothing in between that lets WaitForEventText run, so it can't miss the restart
            return false
        endIf
        _isParticipantsQuestRestartDue = false ; The box was closed meanwhile
    endIf
    RestartParticipantsQuest()
    return true
EndFunction

Function RestartParticipantsQuest()
    If (MantellaConversationParticipantsQuest.IsRunning())
        ;Debug.Notification("Stopping MantellaConversationParticipantsQuest")
        MantellaConversationParticipantsQuest.Stop()
    EndIf
    ;Debug.Notification("Starting MantellaConversationParticipantsQuest to asign QuestAlias")
    MantellaConversationParticipantsQuest.Start()
EndFunction

; Returns who was added. walkOver false: they don't walk over (WalkOverToPlayer) here, as the caller sends them later
Form[] Function AddActors(Actor[] actorsToAdd, bool walkOver = true)
    float startedAt = TimingNow()
    int i = 0
    Form[] actorsAdded = Utility.CreateFormArray(0)
    While i < actorsToAdd.Length
        Actor possibleNewActor = actorsToAdd[i]
        ; An empty place is skipped: it would reach the Vanilla Dialogue plugin through SendActorAddedEvents, which can crash the game
        if possibleNewActor && Participants.Find(possibleNewActor) < 0
            Participants.AddForm(possibleNewActor)
            possibleNewActor.AddToFaction(MantellaConversationParticipantsFaction)
            actorsAdded = Utility.ResizeFormArray(actorsAdded, actorsAdded.Length + 1)
            actorsAdded[actorsAdded.Length - 1] = possibleNewActor

            ; check if there are multiple actors with the same name
            if (possibleNewActor != PlayerRef) ; ignore the player having the same name as an actor
                ; One call with an SKSE_HTTP.dll that has it. They were just added last, so it counts everyone with their name, as below
                int nameCount = SKSE_HTTP.CountSameName(Participants, possibleNewActor)
                if nameCount == 0 ; An older SKSE_HTTP.dll. Each name asked for here waited for a frame
                    int j = 0
                    bool break = false
                    While (j < Participants.GetSize()) && (break==false)
                        Actor currentActor = Participants.GetAt(j) as Actor
                        if (currentActor.GetDisplayName() == possibleNewActor.GetDisplayName())
                            nameCount += 1
                            if (currentActor == possibleNewActor) ; stop counting when the exact actor is found (not just the same name)
                                break = true
                            endIf
                        endIf
                        j += 1
                    EndWhile
                endIf

                if (nameCount > 1)
                    ; set an ID to this non-uniquely-named actor in the form of a faction rank
                    ; these uniquely ID'd names can be called via the GetActorName() function
                    possibleNewActor.SetFactionRank(MantellaConversationParticipantsFaction, nameCount)
                endIf
            endIf
        endIf
        i += 1
    EndWhile
    If (actorsAdded.Length > 0)
        int listMs = MsSince(startedAt)
        float stepStartedAt = TimingNow()
        bool isQuestRestarted = CauseReassignmentOfParticipantAlias()
        int questMs = MsSince(stepStartedAt)
        stepStartedAt = TimingNow()
        BuildNpcsInConversationArray()
        int detailsMs = MsSince(stepStartedAt)
        stepStartedAt = TimingNow()
        SendActorAddedEvents(actorsAdded)
        int eventsMs = MsSince(stepStartedAt)
        i = 0
        While i < actorsAdded.Length
            Actor newActor = actorsAdded[i] as Actor
            if newActor != PlayerRef
                MantellaActorChecks.StopPerforming(newActor) ; Else their lines would wait until the song is over
            endIf
            i += 1
        EndWhile
        int walkMs = 0
        if walkOver
            stepStartedAt = TimingNow()
            WalkOverToPlayer(actorsAdded)
            walkMs = MsSince(stepStartedAt)
        endIf
        if _isTimingOn
            AddTiming("Putting " + actorsAdded.Length + " people in the conversation", MsSince(startedAt))
            AddTiming("- the conversation's list, and same-name numbers", listMs)
            if isQuestRestarted
                AddTiming("- restarting the quest that holds the people talking", questMs)
            else
                AddTiming("- restarting the quest that holds the people talking: left until the event's box is closed", questMs)
            endIf
            AddTiming("- the details list of everyone in it", detailsMs)
            AddTiming("- telling other mods", eventsMs)
            if walkOver
                AddTiming("- sending people over to you (NPCs Walk Over to Talk)", walkMs)
            endIf
        endIf
    EndIf
    
    ;PrintActorsInConversation()
    return actorsAdded
EndFunction

; NPCs Walk Over to Talk: NPCs who join a conversation with the player from farther than about 4.5 m walk over to them first, also
; out of a chair or a bed. Then they stand still to talk, as NPCs Stop to Talk has them do, which it needs. Nobody NPCs Stop to Talk
; doesn't hold still walks over (its package's conditions): followers follow the player already. Nor anyone in combat, on a horse or
; in a scene
; Somebody who comes because of their story (SetStoryVisit) also walks up with both settings off: they came to talk to the player
; afterRequest: sent after the request that carries them, so the conversation may have ended meanwhile, or they may have left it
Function WalkOverToPlayer(Form[] actorsAdded, bool afterRequest = false)
    if !_isStoryVisit && (repository.NPCWalkOverOff || !repository.NPCPackage)
        return
    elseIf !Participants.HasForm(PlayerRef)
        return
    elseIf afterRequest && (!IsRunning() || _hasBeenStopped)
        return
    endIf
    Faction followerFaction = Game.GetFormFromFile(0x05C84E, "Skyrim.esm") as Faction ; CurrentFollowerFaction
    Keyword superFollower = Game.GetFormFromFile(0x153B3B, "Mantella.esp") as Keyword ; MantellaSuperFollower
    MantellaAdvancedAction_MoveTo walker
    int i = 0
    While i < actorsAdded.Length
        Actor npc = actorsAdded[i] as Actor
        if npc && npc != PlayerRef && npc.Is3DLoaded() && npc.GetDistance(PlayerRef) > MantellaAdvancedAction_MoveTo.WALK_OVER_DISTANCE() && (!afterRequest || Participants.HasForm(npc))
            bool isFollower = npc.IsInFaction(followerFaction) || npc.IsInFaction(repository.giafac_Following) || npc.IsInFaction(repository.giafac_AllowFollower) || npc.HasKeyword(superFollower)
            if !isFollower && !npc.IsInCombat() && !npc.IsOnMount() && !npc.GetCurrentScene()
                if !walker
                    walker = GetWalker()
                endIf
                if walker && walker.WalkOver(npc)
                    _isWalkingOver = true
                endIf
            endIf
        endIf
        i += 1
    EndWhile
EndFunction

; Those walking over who have reached the player stand still to talk. Run with each NPC line, so no timer is needed
Function StopArrivedWalkOvers()
    if _isWalkingOver
        MantellaAdvancedAction_MoveTo walker = GetWalker()
        if walker
            _isWalkingOver = walker.StopArrivedWalkOvers()
        else
            _isWalkingOver = false
        endIf
    endIf
EndFunction

MantellaAdvancedAction_MoveTo Function GetWalker()
    return Game.GetFormFromFile(0x22344E, "Mantella.esp") as MantellaAdvancedAction_MoveTo ; The MoveTo action's quest, which walks NPCs over
EndFunction

Function RemoveActors(Actor[] actorsToRemove)
    PrintActorsArray("Actors to remove: ",actorsToRemove)
    Form[] actorsRemoved = Utility.CreateFormArray(0)
    int i = 0
    While (i < actorsToRemove.Length)
        Actor actorInQuestion = actorsToRemove[i]
        If (Participants.HasForm(actorInQuestion))
            actorsRemoved = Utility.ResizeFormArray(actorsRemoved, actorsRemoved.Length + 1)
            actorsRemoved[actorsRemoved.Length - 1] = actorInQuestion
            Participants.RemoveAddedForm(actorInQuestion)
            actorInQuestion.RemoveFromFaction(MantellaConversationParticipantsFaction)
            ; Their everyday lines would otherwise hold up the conversation. Not the NPC who spoke last: the next line waits for them to
            ; finish first, then takes it off
            if actorInQuestion != _lastNpcToSpeak
                actorInQuestion.RemoveSpell(MantellaIsTalkingSpell)
            endIf
            if _isWalkingOver ; Stops where they are if they were walking over
                MantellaAdvancedAction_MoveTo walker = GetWalker()
                if walker
                    walker.StopWalkOver(actorInQuestion)
                endIf
            endIf
            Debug.Notification(actorInQuestion.GetDisplayName()+" left the conversation.")
            int joinerIndex = -1
            if _shoutJoiners
                joinerIndex = _shoutJoiners.Find(actorInQuestion)
            endIf
            if joinerIndex >= 0
                _shoutJoiners[joinerIndex] = None ; If the player brings them back in, they no longer count as joined by shouting
            endIf
        EndIf
        i += 1
    EndWhile
    if (Participants.GetSize() < 2)
        EndConversation()
    ElseIf (actorsRemoved.Length > 0)
        CauseReassignmentOfParticipantAlias()
        BuildNpcsInConversationArray()
        SendActorRemovedEvents(actorsRemoved)
    endIf
    ;PrintActorsInConversation()
EndFunction

Function ClearParticipants()
    int i = 0
    While i < Participants.GetSize()
        Actor participant = Participants.GetAt(i) as Actor
        if participant
            participant.RemoveFromFaction(MantellaConversationParticipantsFaction)
            participant.RemoveSpell(MantellaIsTalkingSpell)
        endIf
        i += 1
    EndWhile
    Participants.Revert()
EndFunction

bool Function ContainsActor(Actor[] arrayToCheck, Actor actorCheckFor)
    int i = 0
    While i < arrayToCheck.Length
        If (arrayToCheck[i] == actorCheckFor)
            return True
        EndIf
        i += 1
    EndWhile
    return False
EndFunction

Function PrintActorsArray(string prefix, Actor[] actors)
    int i = 0
    string actor_message = ""
    While i < actors.Length
        actor_message += GetActorName(actors[i]) + ", "
        i += 1
    EndWhile
    ;Debug.Notification(prefix + actor_message)
EndFunction

Function PrintActorsInConversation()
    int i = 0
    string actor_message = ""
    While i < Participants.GetSize()
        actor_message += GetActorName(Participants.GetAt(i) as Actor) + ", "
        i += 1
    EndWhile
    Debug.Notification(actor_message)
EndFunction

int Function CountActorsInConversation()
    return Participants.GetSize()
EndFunction

Actor Function GetActorInConversationByIndex(int indexOfActor) 
    If (indexOfActor >= 0 && indexOfActor < Participants.getSize())
        return Participants.GetAt(indexOfActor) as Actor
    EndIf
    return none
EndFunction

Function AddCurrentActorsAndContext(int handleToAddTo, bool isConversationStart = false)
    ;Add Actors
    SKSE_HTTP.setNestedDictionariesArray(handleToAddTo, mConsts.KEY_ACTORS, _actorHandles)
    ;add context
    SKSE_HTTP.setNestedDictionary(handleToAddTo, mConsts.KEY_CONTEXT, _contextHandle)
EndFunction

; Only who is new is built now: building someone's actor settings takes a moment, which held up joins and stepping into an NPC Event.
; Who was already in the conversation keeps theirs, and so does someone built earlier in it (BuiltHandle): by a room scan or the NPC Event
; check, or sent by Shout or with an event. Their actor settings are built again on the next ticks (RefreshStaleActors), as they used to be
; on every join and leave
function BuildNpcsInConversationArray()
    int count = Participants.GetSize()
    int[] handles = Utility.CreateIntArray(count)
    Form[] actors = Utility.CreateFormArray(count)
    Form[] stale = Utility.CreateFormArray(count)
    int staleCount = 0
    Actor[] missing = PapyrusUtil.ActorArray(count) ; Built together after the loop (BuildActorSettings)
    int[] places = Utility.CreateIntArray(count)
    int missingCount = 0
    int i = 0
    While i < count
        Actor npc = Participants.GetAt(i) as Actor
        actors[i] = npc
        int kept = -1
        if _actorHandleActors
            kept = _actorHandleActors.Find(npc)
        endIf
        int built = 0
        if kept >= 0 && kept < _actorHandles.Length
            built = _actorHandles[kept]
        else
            built = BuiltHandle(npc)
        endIf
        if built != 0
            handles[i] = built
            if built != _freshPlayerHandle ; Built while the player typed, moments ago: nothing to bring up to date
                stale[staleCount] = npc
                staleCount += 1
            endIf
        else
            missing[missingCount] = npc
            places[missingCount] = i
            missingCount += 1
        endIf
        i += 1
    EndWhile
    if missingCount > 0
        int[] fresh = BuildActorSettings(missing, missingCount)
        int j = 0
        while j < missingCount
            handles[places[j]] = fresh[j]
            j += 1
        endWhile
    endIf
    _actorHandles = handles
    _actorHandleActors = actors
    _staleActors = Utility.ResizeFormArray(stale, staleCount)
    _actorsUpdated = true
endFunction

; Called on the listener's ticks. Builds again the actor settings kept by the last join or leave (see BuildNpcsInConversationArray),
; and sends them with the next request
Function RefreshStaleActors()
    bool refreshed = false
    while _staleActors && _staleActors.Length > 0 && IsRunning() && !_hasBeenStopped
        ; All of them, built together (BuildActorSettings). Taken and cleared with no call in between, so someone who joins or leaves
        ; meanwhile lists them again (BuildNpcsInConversationArray), and the next round takes them
        Form[] taken = _staleActors
        _staleActors = _noForms
        int takenCount = taken.Length
        Actor[] people = PapyrusUtil.ActorArray(takenCount)
        int i = 0
        while i < takenCount
            people[i] = taken[i] as Actor
            i += 1
        endWhile
        int[] fresh = BuildActorSettings(people)
        i = 0
        while i < takenCount
            if people[i] && fresh[i] != 0
                int index = -1
                if _actorHandleActors
                    index = _actorHandleActors.Find(people[i]) ; Looked up after building: someone may have joined or left meanwhile
                endIf
                if index >= 0 && index < _actorHandles.Length
                    _actorHandles[index] = fresh[i]
                    refreshed = true
                endIf
            endIf
            i += 1
        endWhile
    endWhile
    if refreshed
        _actorsUpdated = true
    endIf
EndFunction

function UpdateNpcsInConversationArray()
    ; Update NPC details where variables are dynamic. In one call with an SKSE_HTTP.dll that has it: _actorHandleActors holds who each
    ; of _actorHandles is for, as Participants did when they were built (BuildNpcsInConversationArray)
    if SKSE_HTTP.SetInCombatFlags(_actorHandles, _actorHandleActors, mConsts.KEY_ACTOR_ISINCOMBAT) != 1 ; An older SKSE_HTTP.dll
        int i = 0
        While i < Participants.GetSize()
            Actor actorToBuild = Participants.GetAt(i) as Actor
            SKSE_HTTP.setBool(_actorHandles[i], mConsts.KEY_ACTOR_ISINCOMBAT, actorToBuild.IsInCombat())
            i += 1
        EndWhile
    endIf
endFunction

; For the voice effect: the game's ghost tags or the ghost glow. Not Actor.IsGhost(): quest scripts turn that on to make an NPC
; unkillable (Serana keeps it for good after Auriel's Bow), and Daedric Princes and Gelebor have it from the start
bool function IsAGhost(Actor actorToCheck)
    Keyword ghostTag = Game.GetFormFromFile(0x000D205E, "Skyrim.esm") as Keyword ; ActorTypeGhost
    if ghostTag && actorToCheck.HasKeyword(ghostTag)
        return true
    endIf
    Keyword dawnguardGhostTag = Game.GetFormFromFile(0x0000A2B4, "Dawnguard.esm") as Keyword ; DLC1LD_Ghost (Katria)
    if dawnguardGhostTag && actorToCheck.HasKeyword(dawnguardGhostTag)
        return true
    endIf
    MagicEffect ghostGlow = Game.GetFormFromFile(0x0005030E, "Skyrim.esm") as MagicEffect ; AbGhost, from GhostAbility
    if ghostGlow && actorToCheck.HasMagicEffect(ghostGlow)
        return true
    endIf
    MagicEffect collegeGhostGlow = Game.GetFormFromFile(0x0006A156, "Skyrim.esm") as MagicEffect ; MGAbGhost, from MGGhostAbility
    return collegeGhostGlow && actorToCheck.HasMagicEffect(collegeGhostGlow)
endFunction

; Several people's actor settings, as buildActorSetting builds each, with what reads the game in one call with an SKSE_HTTP.dll that has it
; (BuildActorsDetails): each person was about five calls, each waiting for the next frame, about 0.15 s a person. Someone SKSE_HTTP leaves
; out (someone leveled, or everyone with an older SKSE_HTTP.dll) is built by buildActorSetting, as before. SKSE_HTTP takes the base the
; person was placed with: the first ActorExtrasChecksNeeded people each session are checked against the game's own GetActorBase and
; GetLeveledActorBase, and if one differs, that person and everyone after them are built one by one until the next save load.
; count: the first count of people, all of them if -1. In people's order, 0 for an empty place
int[] Function BuildActorSettings(Actor[] people, int count = -1)
    if !people
        return Utility.CreateIntArray(0)
    endIf
    if count < 0 || count > people.Length
        count = people.Length
    endIf
    int[] handles = Utility.CreateIntArray(count)
    if count == 0
        return handles
    endIf
    bool measure = _isTimingOn
    if !measure
        measure = Listener.IsTimingOn() ; As in buildActorSetting
    endIf
    float startedAt = 0.0
    if measure
        startedAt = Utility.GetCurrentRealTime()
    endIf
    int checks = Listener.ActorBatchChecks()
    int[] batch
    if checks >= 0
        Actor[] asked = people
        if count < people.Length
            asked = FirstActors(people, count)
        endIf
        batch = SKSE_HTTP.BuildActorsDetails(asked, FullBasicsKeys(), MantellaConversationParticipantsFaction, EquipmentDescriber.ArmorSlots(), EquipmentDescriber.BatchKeys(), EquipmentDescriber.BatchTracking(repository), MantellaEquipmentDescriber.SPELL_CAP())
    endIf
    bool isBatch = batch && batch.Length == count ; Otherwise an older SKSE_HTTP.dll
    int callMs = MsSince(startedAt)
    int checkMs = 0
    int oneByOneMs = 0 ; Those have their own lines (buildActorSetting)
    int inBatch = 0
    int i = 0
    while i < count
        Actor npc = people[i]
        int handle = 0
        if isBatch && npc
            handle = batch[i]
        endIf
        if handle != 0 && checks >= 0 && checks < ActorExtrasChecksNeeded()
            float checkStartedAt = 0.0
            if measure
                checkStartedAt = Utility.GetCurrentRealTime()
            endIf
            ActorBase base = npc.GetActorBase()
            int baseId = 0
            if base
                baseId = (base as Form).GetFormID()
            endIf
            int builtId = SKSE_HTTP.getInt(handle, mConsts.KEY_ACTOR_BASEID, 0)
            bool same = base && base == npc.GetLeveledActorBase() && baseId == builtId
            if same
                Listener.NoteActorBatchCheck(true, "")
                checks += 1
            else
                Listener.NoteActorBatchCheck(false, npc.GetDisplayName() + ": the game's base " + baseId + ", SKSE_HTTP's " + builtId)
                checks = -1
                isBatch = false ; This one and everyone after them are built one by one
                handle = 0
            endIf
            checkMs += MsSince(checkStartedAt)
        endIf
        if handle != 0
            FinishActorSetting(handle, npc)
            inBatch += 1
        elseIf npc
            float oneStartedAt = 0.0
            if measure
                oneStartedAt = Utility.GetCurrentRealTime()
            endIf
            handle = buildActorSetting(npc)
            oneByOneMs += MsSince(oneStartedAt)
        endIf
        handles[i] = handle
        i += 1
    endWhile
    if measure
        if inBatch > 0
            AddTiming("Preparing the details of " + inBatch + " people in one call", MsSince(startedAt) - oneByOneMs)
            AddTiming("- the call to the game", callMs)
            if checkMs > 0
                AddTiming("- checking their base against the game's own, the first people after a save load", checkMs)
            endIf
        endIf
    endIf
    return handles
EndFunction

; What buildActorSetting adds after the values from the game, for someone SKSE_HTTP.BuildActorsDetails built: the race and the rest are
; checked against the game's own the first people each session (AddActorExtras), and the player's description and voice
Function FinishActorSetting(int handle, Actor npc)
    AddActorExtras(handle, npc, 2)
    int customActorValuesHandle = SKSE_HTTP.createDictionary()
    if npc == PlayerRef
        AddCustomPCValues(customActorValuesHandle, npc)
    endIf
    SKSE_HTTP.setNestedDictionary(handle, mConsts.KEY_ACTOR_CUSTOMVALUES, customActorValuesHandle)
EndFunction

int function buildActorSetting(Actor actorToBuild)
    bool measure = _isTimingOn
    if !measure
        measure = Listener.IsTimingOn() ; The room search and the NPC Event checks build people while no conversation runs, when this script's copy may have been reset
    endIf
    float startedAt = 0.0
    if measure
        startedAt = Utility.GetCurrentRealTime()
    endIf
    ; Each call to the game waits for the next frame, so each value is asked for once
    int handle = SKSE_HTTP.createDictionary()
    ActorBase base = actorToBuild.GetActorBase()
    ActorBase builtFrom = actorToBuild.GetLeveledActorBase()
    bool isPlayerCharacter = actorToBuild == PlayerRef
    string actorName = ""
    ; The plain values in one call with an SKSE_HTTP.dll that has it: ids, name, sex, ghost, one of a kind, own name, voice clip ids, in combat,
    ; and with a newer one the race, the relationship rank, the voice type and whether they fight the player
    int filled = FillBasics(handle, false, actorToBuild, base, builtFrom)
    if filled != 0
        if measure
            actorName = SKSE_HTTP.getString(handle, mConsts.KEY_ACTOR_NAME, "")
        endIf
    else ; An older SKSE_HTTP.dll
        actorName = FillActorBasicsOneByOne(handle, actorToBuild, base, builtFrom, isPlayerCharacter)
    endIf
    AddActorExtras(handle, actorToBuild, filled)
    float equipmentStartedAt = 0.0
    if measure
        equipmentStartedAt = Utility.GetCurrentRealTime()
    endIf
    int spellsMs = EquipmentDescriber.AddEquipmentDescription(handle, actorToBuild, isPlayerCharacter, repository, measure, base)
    int equipmentMs = MsSince(equipmentStartedAt)
    int customActorValuesHandle = SKSE_HTTP.createDictionary()
    int ownSettingsMs = 0
    If (isPlayerCharacter)
        float ownSettingsStartedAt = 0.0
        if measure
            ownSettingsStartedAt = Utility.GetCurrentRealTime()
        endIf
        AddCustomPCValues(customActorValuesHandle, actorToBuild)
        ownSettingsMs = MsSince(ownSettingsStartedAt)
    EndIf
    SKSE_HTTP.setNestedDictionary(handle, mConsts.KEY_ACTOR_CUSTOMVALUES, customActorValuesHandle)
    if measure
        int totalMs = MsSince(startedAt)
        AddTiming("Preparing the details of " + actorName, totalMs)
        AddTiming("- name, race, voice and the like", totalMs - equipmentMs - ownSettingsMs)
        AddTiming("- what they wear and hold", equipmentMs - spellsMs)
        if isPlayerCharacter
            AddTiming("- your description and voice from the settings", ownSettingsMs)
        else
            AddTiming("- their spells (" + EquipmentDescriber.LastSpellsLookedAt() + " listed)", spellsMs)
        endIf
    endIf
    return handle
endFunction

; The keys SKSE_HTTP.FillActorBasics writes for buildActorSetting, in its order. The voice clip ids only with MantellaVoiceClips.dll,
; as before. Made once a conversation (its values reset at each start) and save load, so it isn't asked for each person
string[] Function FullBasicsKeys()
    if !_fullBasicsKeys || _fullBasicsKeys.Length != BasicsKeyCount()
        string[] keys = NewBasicsKeys()
        keys[0] = mConsts.KEY_ACTOR_BASEID
        keys[1] = mConsts.KEY_ACTOR_REFID
        keys[2] = mConsts.KEY_ACTOR_NAME
        keys[3] = mConsts.KEY_ACTOR_ISPLAYER
        keys[4] = mConsts.KEY_ACTOR_GENDER
        keys[5] = mConsts.KEY_ACTOR_ISGHOST
        keys[6] = mConsts.KEY_ACTOR_ISUNIQUE
        keys[7] = mConsts.KEY_ACTOR_HASOWNNAME
        keys[8] = mConsts.KEY_ACTOR_CROWDNAME
        if repository.IsVoiceClipsInstalled()
            keys[9] = mConsts.KEY_ACTOR_PLUGIN
            keys[10] = mConsts.KEY_ACTOR_LOCALID
        endIf
        keys[11] = mConsts.KEY_ACTOR_ISINCOMBAT
        _fullBasicsKeys = keys
    endIf
    return _fullBasicsKeys
EndFunction

; The same for buildNearbySetting: no ghost, one of a kind or voice clip ids (an empty key is left out)
string[] Function NearbyBasicsKeys()
    if !_nearbyBasicsKeys || _nearbyBasicsKeys.Length != BasicsKeyCount()
        string[] keys = NewBasicsKeys()
        keys[0] = mConsts.KEY_ACTOR_BASEID
        keys[1] = mConsts.KEY_ACTOR_REFID
        keys[2] = mConsts.KEY_ACTOR_NAME
        keys[3] = mConsts.KEY_ACTOR_ISPLAYER
        keys[4] = mConsts.KEY_ACTOR_GENDER
        keys[7] = mConsts.KEY_ACTOR_HASOWNNAME
        keys[8] = mConsts.KEY_ACTOR_CROWDNAME
        keys[11] = mConsts.KEY_ACTOR_ISINCOMBAT
        _nearbyBasicsKeys = keys
    endIf
    return _nearbyBasicsKeys
EndFunction

; 16 keys: the 12 every SKSE_HTTP.dll with FillActorBasics takes, then the race, the relationship rank, the voice type and whether they fight
; the player, which an older one doesn't take (_basicsWithoutExtras)
int Function BasicsKeyCount()
    if _basicsWithoutExtras
        return 12
    endIf
    return 16
EndFunction

string[] Function NewBasicsKeys()
    if _basicsWithoutExtras
        return new string[12]
    endIf
    string[] keys = new string[16]
    keys[12] = mConsts.KEY_ACTOR_RACE
    keys[13] = mConsts.KEY_ACTOR_RELATIONSHIPRANK
    keys[14] = mConsts.KEY_ACTOR_VOICETYPE
    keys[15] = mConsts.KEY_ACTOR_ISENEMY
    return keys
EndFunction

; buildActorSetting's plain values with an older SKSE_HTTP.dll, one call each. Returns the name as sent
string Function FillActorBasicsOneByOne(int handle, Actor actorToBuild, ActorBase base, ActorBase builtFrom, bool isPlayerCharacter)
    SKSE_HTTP.setInt(handle, mConsts.KEY_ACTOR_BASEID, (base as form).getformid())
    SKSE_HTTP.setInt(handle, mConsts.KEY_ACTOR_REFID, (actorToBuild as form).getformid())
    string shownName = actorToBuild.GetDisplayName()
    string actorName = shownName ; As GetActorName, without asking for the name again
    int actorID = actorToBuild.GetFactionRank(MantellaConversationParticipantsFaction)
    if actorID > 0
        actorName = actorName + " " + actorID
    endIf
    SKSE_HTTP.setString(handle, mConsts.KEY_ACTOR_NAME, actorName)
    SKSE_HTTP.setBool(handle, mConsts.KEY_ACTOR_ISPLAYER, isPlayerCharacter)
    SKSE_HTTP.setInt(handle, mConsts.KEY_ACTOR_GENDER, builtFrom.getsex())
    int ghost = SKSE_HTTP.GhostCheck(actorToBuild) ; One call instead of eight
    if ghost == 0 ; An older SKSE_HTTP.dll
        SKSE_HTTP.setBool(handle, mConsts.KEY_ACTOR_ISGHOST, IsAGhost(actorToBuild))
    else
        SKSE_HTTP.setBool(handle, mConsts.KEY_ACTOR_ISGHOST, ghost == 2)
    endIf
    if !isPlayerCharacter
        SKSE_HTTP.setBool(handle, mConsts.KEY_ACTOR_ISUNIQUE, base.IsUnique())
        ; A name a mod or quest gave this one person ("Njordunn the Fox, Whiterun Guard"). It has to differ from both the name the game
        ; built for them (template included) and their base's name, so a plain Necromancer from a list never counts
        string crowdName = builtFrom.GetName()
        bool hasOwnName = shownName != "" && builtFrom && shownName != crowdName && shownName != base.GetName()
        SKSE_HTTP.setBool(handle, mConsts.KEY_ACTOR_HASOWNNAME, hasOwnName)
        if hasOwnName ; the people built like them (Whiterun Guard), whose bio they get when they have none of their own
            SKSE_HTTP.setString(handle, mConsts.KEY_ACTOR_CROWDNAME, crowdName)
        endIf
    endIf
    if !isPlayerCharacter && repository.IsVoiceClipsInstalled()
        SKSE_HTTP.setString(handle, mConsts.KEY_ACTOR_PLUGIN, MantellaVoiceClips.GetSourcePlugin(base))
        SKSE_HTTP.setInt(handle, mConsts.KEY_ACTOR_LOCALID, MantellaVoiceClips.GetLocalFormID(base))
    endIf
    SKSE_HTTP.setBool(handle, mConsts.KEY_ACTOR_ISINCOMBAT, actorToBuild.IsInCombat())
    return actorName
EndFunction

; The basics of an NPC nearby, for the Game Master's prompt: what MantellaSoftware needs to find their bio and memories (ids, name, sex,
; race, voice type, the name of the people built like them) and the values it always reads. Not their clothes, weapons and spells, nor the
; ghost and voice clip details, which only matter once they speak: about a second a person less. Someone who joins is built in full
; (buildActorSetting), as only full actor settings are kept for joining (BuiltHandle)
; Each call to the game waits for the next frame, so each value is asked for once
int function buildNearbySetting(Actor npc)
    int handle = SKSE_HTTP.createDictionary()
    ActorBase base = npc.GetActorBase()
    ActorBase builtFrom = npc.GetLeveledActorBase()
    ; The plain values in one call with an SKSE_HTTP.dll that has it, as buildActorSetting
    int filled = FillBasics(handle, true, npc, base, builtFrom)
    if filled == 0 ; An older SKSE_HTTP.dll
        SKSE_HTTP.setInt(handle, mConsts.KEY_ACTOR_BASEID, (base as form).getformid())
        SKSE_HTTP.setInt(handle, mConsts.KEY_ACTOR_REFID, (npc as form).getformid())
        string shownName = npc.GetDisplayName()
        string actorName = shownName ; As GetActorName, without asking for the name again
        int actorID = npc.GetFactionRank(MantellaConversationParticipantsFaction)
        if actorID > 0
            actorName = actorName + " " + actorID
        endIf
        SKSE_HTTP.setString(handle, mConsts.KEY_ACTOR_NAME, actorName)
        SKSE_HTTP.setBool(handle, mConsts.KEY_ACTOR_ISPLAYER, false)
        SKSE_HTTP.setInt(handle, mConsts.KEY_ACTOR_GENDER, builtFrom.getsex())
        ; A name a mod or quest gave this one person: the people built like them give the bio when they have none (as buildActorSetting)
        string crowdName = builtFrom.GetName()
        bool hasOwnName = shownName != "" && builtFrom && shownName != crowdName && shownName != base.GetName()
        SKSE_HTTP.setBool(handle, mConsts.KEY_ACTOR_HASOWNNAME, hasOwnName)
        if hasOwnName
            SKSE_HTTP.setString(handle, mConsts.KEY_ACTOR_CROWDNAME, crowdName)
        endIf
        SKSE_HTTP.setBool(handle, mConsts.KEY_ACTOR_ISINCOMBAT, npc.IsInCombat())
    endIf
    AddActorExtras(handle, npc, filled)
    return handle
endFunction

; SKSE_HTTP.FillActorBasics with FullBasicsKeys, or NearbyBasicsKeys for isNearby: 16 keys, unless an older SKSE_HTTP.dll took only 12. It
; gives 0 for 16, so it is asked again with 12, and only 12 from then on until the next conversation or save load. 2 when the race and the
; rest were written too, 1 when they weren't, 0 when nothing was
int Function FillBasics(int handle, bool isNearby, Actor npc, ActorBase base, ActorBase builtFrom)
    int filled = SKSE_HTTP.FillActorBasics(handle, BasicsKeys(isNearby), npc, base, builtFrom, MantellaConversationParticipantsFaction)
    if filled == 0 && !_basicsWithoutExtras
        _basicsWithoutExtras = true
        filled = SKSE_HTTP.FillActorBasics(handle, BasicsKeys(isNearby), npc, base, builtFrom, MantellaConversationParticipantsFaction)
    endIf
    return filled
EndFunction

string[] Function BasicsKeys(bool isNearby)
    if isNearby
        return NearbyBasicsKeys()
    endIf
    return FullBasicsKeys()
EndFunction

; How many people's race and the rest from SKSE_HTTP are checked against the game's own each game session. A function, not a variable with
; a starting value: a save made before it existed would have it at 0, and nothing would be checked
int Function ActorExtrasChecksNeeded()
    return 8
EndFunction

; The race, the relationship rank with the player, the voice type and whether they fight the player. With filled 2, SKSE_HTTP.FillActorBasics
; wrote them, without a call to the game. Until they were the same as the game's own answers for ActorExtrasChecksNeeded people this session,
; they are asked of the game too (a frame each), compared, and the game's are kept. If they ever differ, the game is asked for each person
; until the next save load
Function AddActorExtras(int handle, Actor npc, int filled)
    int checks = -1
    if filled == 2
        if _actorExtrasTrusted
            return
        endIf
        checks = Listener.ActorExtrasChecks()
        if checks >= ActorExtrasChecksNeeded()
            _actorExtrasTrusted = true
            return
        endIf
    endIf
    string raceText = npc.GetRace() as string
    int rank = npc.GetRelationshipRank(PlayerRef)
    string voiceTypeText = npc.GetVoiceType() as string
    bool isEnemy = npc.GetCombatTarget() == PlayerRef
    if checks >= 0 ; Being checked. -1: they differed once this session, or SKSE_HTTP didn't write them
        string dllRace = SKSE_HTTP.getString(handle, mConsts.KEY_ACTOR_RACE, "")
        int dllRank = SKSE_HTTP.getInt(handle, mConsts.KEY_ACTOR_RELATIONSHIPRANK, -99)
        string dllVoiceType = SKSE_HTTP.getString(handle, mConsts.KEY_ACTOR_VOICETYPE, "")
        bool dllIsEnemy = SKSE_HTTP.getBool(handle, mConsts.KEY_ACTOR_ISENEMY, !isEnemy)
        bool same = dllRace == raceText && dllRank == rank && dllVoiceType == voiceTypeText && dllIsEnemy == isEnemy
        Listener.NoteActorExtrasCheck(same, "the game: " + raceText + ", " + rank + ", " + voiceTypeText + ", " + isEnemy + ". SKSE_HTTP: " + dllRace + ", " + dllRank + ", " + dllVoiceType + ", " + dllIsEnemy)
    endIf
    SKSE_HTTP.setString(handle, mConsts.KEY_ACTOR_RACE, raceText)
    SKSE_HTTP.setInt(handle, mConsts.KEY_ACTOR_RELATIONSHIPRANK, rank)
    SKSE_HTTP.setString(handle, mConsts.KEY_ACTOR_VOICETYPE, voiceTypeText)
    SKSE_HTTP.setBool(handle, mConsts.KEY_ACTOR_ISENEMY, isEnemy)
EndFunction

Function AddCustomPCValues(int customActorValuesHandle, Actor actorToBuildCustomValuesFor)
    if(!repository.IsVR())
        string description = repository.playerCharacterDescription1
        If (repository.playerCharacterUsePlayerDescription2)
            description = repository.playerCharacterDescription2
        EndIf
        SKSE_HTTP.setString(customActorValuesHandle, mConsts.KEY_ACTOR_PC_DESCRIPTION, description)
        SKSE_HTTP.setBool(customActorValuesHandle, mConsts.KEY_ACTOR_PC_VOICEPLAYERINPUT, repository.playerCharacterVoicePlayerInput)
        If (repository.playerCharacterVoicePlayerInput)
            SKSE_HTTP.setString(customActorValuesHandle, mConsts.KEY_ACTOR_PC_VOICEMODEL, repository.playerCharacterVoiceModel)
        EndIf
    endIf
EndFunction

function BuildContext(bool isConversationStart = false)
    WaitForLineDetailsGathering()
    int context = BuildContextDetails(isConversationStart)
    AddEventsToContext(context)
    _contextHandle = context
endFunction

; The context of a request, but the events (AddEventsToContext): the place (at the start), the weather, the hour, the quest checks and
; the people nearby for NPC actions. Returns a new context
int Function BuildContextDetails(bool isConversationStart = false, bool addNearby = true)
    int context = SKSE_HTTP.createDictionary()
    if (isConversationStart)
        _location = ((Participants.GetAt(0) as Actor).GetCurrentLocation() as Form).getName()
        if _location == ""
            _location = "Skyrim"
        endIf
        SKSE_HTTP.setString(context, mConsts.KEY_CONTEXT_LOCATION, _location)
    endIf
    AddWeatherAndHour(context, isConversationStart || repository.playerTrackingOnWeatherChange, isConversationStart || repository.playerTrackingOnTimeChange)
    AddQuestCheckResults(context)
    AddStoryPlace(context)
    if addNearby
        AddNearbyActorsContext(context) ; For action targeting
    endIf
    return context
EndFunction

; Where somebody waits for the player. MantellaSoftware then knows whether a conversation takes place there. Nothing is asked of the game
Function AddStoryPlace(int context)
    if repository.storyPlaceHere != ""
        SKSE_HTTP.setString(context, mConsts.KEY_CONTEXT_STORYPLACE, repository.storyPlaceHere)
    endIf
EndFunction

; The events since the last request, which then start over
Function AddEventsToContext(int context)
    string[] past_events = deepcopy(_ingameEvents)
    SKSE_HTTP.setStringArray(context, mConsts.KEY_CONTEXT_INGAMEEVENTS, past_events)
    ClearIngameEvent()
EndFunction

; Outdoors the weather, and the hour and the day, in one call with an SKSE_HTTP.dll that has it. Without readHour, the hour and the day read
; last are sent again
Function AddWeatherAndHour(int context, bool addWeather, bool readHour)
    if addWeather || readHour
        string[] keys = new string[5] ; An empty key is left out
        if addWeather
            keys[0] = mConsts.KEY_CONTEXT_WEATHER
            keys[1] = mConsts.KEY_CONTEXT_WEATHER_ID
            keys[2] = mConsts.KEY_CONTEXT_WEATHER_CLASSIFICATION
        endIf
        if readHour
            keys[3] = mConsts.KEY_CONTEXT_TIME
            keys[4] = mConsts.KEY_CONTEXT_DAY
        endIf
        if SKSE_HTTP.FillWeatherAndHour(context, keys, PlayerRef) == 1
            if readHour
                _initialTime = SKSE_HTTP.getInt(context, mConsts.KEY_CONTEXT_TIME, _initialTime)
                _initialDay = SKSE_HTTP.getInt(context, mConsts.KEY_CONTEXT_DAY, _initialDay)
            endIf
        else ; An older SKSE_HTTP.dll
            if addWeather
                AddCurrentWeather(context)
            endIf
            if readHour
                float gameTime = Utility.GetCurrentGameTime()
                _initialDay = Math.Floor(gameTime)
                _initialTime = Math.Floor((gameTime - _initialDay) * 24)
            endIf
        endIf
    endIf
    SKSE_HTTP.setInt(context, mConsts.KEY_CONTEXT_TIME, _initialTime)
    SKSE_HTTP.setInt(context, mConsts.KEY_CONTEXT_DAY, _initialDay)
EndFunction

; The people nearby for NPC actions: their names and distances, in one call with an SKSE_HTTP.dll that has it. Returns how long the search
; took in milliseconds (0 unless the Timings log is at Full). Without addTiming, the caller logs it
int Function AddNearbyActorsContext(int context, bool addTiming = true)
    ; Scan for nearby actors (excludes Mantella conversation participants)
    float startedAt = TimingNow()
    Actor[] nearbyActors = Listener.ScanNearbyActors()
    _cachedNearbyActors = nearbyActors
    int searchMs = MsSince(startedAt)
    if _isTimingOn
        if addTiming
            AddTiming("Finding up to 5 people nearby for NPC actions", searchMs)
        endIf
    endIf
    if !nearbyActors || nearbyActors.Length == 0
        return searchMs
    endIf
    string[] keys = new string[3]
    keys[0] = mConsts.KEY_CONTEXT_NEARBYACTORS
    keys[1] = "name"
    keys[2] = "distance"
    if SKSE_HTTP.FillNearbyForActions(context, keys, nearbyActors, PlayerRef) == 1
        return searchMs
    endIf
    int[] nearbyActorHandles = BuildNearbyActorsContext(nearbyActors) ; An older SKSE_HTTP.dll
    if nearbyActorHandles && nearbyActorHandles.Length > 0
        SKSE_HTTP.setNestedDictionariesArray(context, mConsts.KEY_CONTEXT_NEARBYACTORS, nearbyActorHandles)
    endIf
    return searchMs
EndFunction

; The names and distances one call each, with an older SKSE_HTTP.dll
int[] function BuildNearbyActorsContext(Actor[] nearbyActors)
    int totalEntries = nearbyActors.Length
    int[] nearbyActorHandles = Utility.CreateIntArray(totalEntries)
    int handleIndex = 0
    float toMeters = 1.0 / 71.0210
    int i = 0
    While i < totalEntries
        Actor nearbyActor = nearbyActors[i]
        if nearbyActor != None
            int actorHandle = SKSE_HTTP.createDictionary()
            SKSE_HTTP.setString(actorHandle, "name", nearbyActor.GetDisplayName())
            float distanceInMeters = PlayerRef.GetDistance(nearbyActor) * toMeters
            SKSE_HTTP.setFloat(actorHandle, "distance", distanceInMeters)
            nearbyActorHandles[handleIndex] = actorHandle
            handleIndex += 1
        endIf
        i += 1
    EndWhile

    if handleIndex == 0
        return Utility.CreateIntArray(0)
    endIf

    if handleIndex != totalEntries
        nearbyActorHandles = Utility.ResizeIntArray(nearbyActorHandles, handleIndex)
    endIf

    return nearbyActorHandles
endFunction

; The lines the Vanilla Dialogues plugin caught since the last request. It forgets them once handed over, so call this only right before sending
Function AddHeardLines(int handle)
    if _heardLinesInstalled == 0 ; Asked once a conversation and save load (RegisterForConversationEvents), not with every request
        int installed = 2
        if repository.IsHeardLinesInstalled()
            installed = 1
        endIf
        _heardLinesInstalled = installed
    endIf
    if _heardLinesInstalled != 1
        return
    endIf
    string lines = MantellaHeardLines.TakeLines()
    if lines != ""
        SKSE_HTTP.setString(handle, mConsts.KEY_HEARDLINES, lines)
    endIf
EndFunction

; Adds the quest tag check plugin's answers, so MantellaSoftware can tell which quests moved on
Function AddQuestCheckResults(int handleToAddTo)
    if _questChecksInstalled == 0 ; Asked once a conversation and save load (RegisterForConversationEvents), not with every request
        int installed = 2
        if repository.IsQuestChecksInstalled()
            installed = 1
        endIf
        _questChecksInstalled = installed
    endIf
    if _questChecksInstalled != 1
        return
    endIf
    ; The version first: if a new list arrives in between, MantellaSoftware sees the old version and ignores these answers
    SKSE_HTTP.setString(handleToAddTo, mConsts.KEY_QUESTCHECKS_VERSION, MantellaQuestChecks.GetListVersion())
    SKSE_HTTP.setFloatArray(handleToAddTo, mConsts.KEY_QUESTCHECKS_RESULTS, MantellaQuestChecks.Evaluate())
EndFunction

function AddCurrentWeather(int contextHandle)
    If (!PlayerRef.IsInInterior())
        int handle = SKSE_HTTP.createDictionary()
        Weather currentWeather = Weather.GetCurrentWeather()
        SKSE_HTTP.setString(handle, mConsts.KEY_CONTEXT_WEATHER_ID, currentWeather.GetFormID())
        SKSE_HTTP.setInt(handle, mConsts.KEY_CONTEXT_WEATHER_CLASSIFICATION, currentWeather.GetClassification())
        SKSE_HTTP.setNestedDictionary(contextHandle, mConsts.KEY_CONTEXT_WEATHER, handle)
    EndIf
endFunction

int function GetCurrentHourOfDay()
	float Time = Utility.GetCurrentGameTime()
	Time -= Math.Floor(Time) ; Remove "previous in-game days passed" bit
	Time *= 24 ; Convert from fraction of a day to number of hours
	int Hour = Math.Floor(Time) ; Get whole hour
	return Hour
endFunction

string[] function deepcopy(string[] array_to_copy)
    string[] result = Utility.CreateStringArray(array_to_copy.Length)
    int i = 0
    While i < array_to_copy.Length
        result[i] = array_to_copy[i]
        i += 1
    EndWhile
    return result
endFunction

Function ShowRepeatingMessage(string messageToShow)
    _repeatingMessage = messageToShow
    Debug.Notification(_repeatingMessage)
    if repository.showReminderMessages ; OnUpdate repeats it until it is cleared
        RegisterForSingleUpdate(10)
    endIf
EndFunction

Function ClearRepeatingMessage()
    _repeatingMessage = ""
EndFunction

Scriptname MantellaConstants extends Quest hidden

string property HTTP_ROUTE_MAIN = "Mantella" auto
string property HTTP_ROUTE_STT = "stt" auto

string property HTTP_ERROR = "SKSE_HTTP_error" auto

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;          Mod events         ;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

; string property EVENT_ACTIONS = "MantellaConversation_Action_" auto
; string property EVENT_CONVERSATION_STARTED = "MantellaConversation_Started" auto
; string property EVENT_CONVERSATION_ENDED = "MantellaConversation_Ended" auto
; string property EVENT_CONVERSATION_NPC_ADDED = "MantellaConversation_NPC_Added" auto
; string property EVENT_CONVERSATION_NPC_REMOVED = "MantellaConversation_NPC_Removed" auto

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; JSON keys for communication ;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

string property PREFIX = "mantella_" auto
string property KEY_REQUESTTYPE = "mantella_request_type" auto
string property KEY_REPLYTYPE = "mantella_reply_type" auto
string property KEY_INPUTTYPE = "mantella_input_type" auto

string property KEY_REQUEST_EXTRA_ACTIONS = "mantella_extra_actions" auto

;Conversation
string property KEY_REQUESTTYPE_INIT = "mantella_initialize" auto
string property KEY_REQUESTTYPE_STARTCONVERSATION = "mantella_start_conversation" auto
string property KEY_REQUESTTYPE_CONTINUECONVERSATION = "mantella_continue_conversation" auto
string property KEY_REQUESTTYPE_PLAYERINPUT = "mantella_player_input" auto
string property KEY_REQUESTTYPE_ENDCONVERSATION = "mantella_end_conversation" auto
string property KEY_REQUESTTYPE_INTERRUPT = "mantella_interrupt" auto

string property KEY_REPLYTTYPE_INITCOMPLETED = "mantella_init_completed" auto
string property KEY_REPLYTTYPE_STARTCONVERSATIONCOMPLETED = "mantella_start_conversation_completed" auto
string property KEY_PLAYERSPEAKSFIRST = "mantella_player_speaks_first" auto ; In the reply to the first request: the player gets the turn before the start is sent
string property KEY_REQUESTTYPE_LISTENBEFORESTART = "mantella_listen_before_start" auto ; The microphone listens while the start is still on its way
string property KEY_REPLYTYPE_LISTENINGBEFORESTART = "mantella_listening_before_start" auto
string property KEY_LISTEN_NAMES = "mantella_listen_names" auto
string property KEY_LISTEN_PLAYERNAME = "mantella_listen_player_name" auto

string property KEY_REPLYTYPE_NPCTALK = "mantella_npc_talk" auto
string property KEY_REPLYTYPE_PLAYERTALK = "mantella_player_talk" auto
string property KEY_REPLYTYPE_NPCACTION = "mantella_npc_action" auto
string property KEY_REPLYTYPE_ENDCONVERSATION = "mantella_end_conversation" auto
string property KEY_REPLYTYPE_INTERRUPTRECEIVED = "mantella_interrupt_received" auto
; Show: the NPCs get a picture of what the player sees now, with the player's next line. Handled right away, like an interruption
string property KEY_REQUESTTYPE_SHOW = "mantella_show" auto
string property KEY_REPLYTYPE_SHOWRECEIVED = "mantella_show_received" auto
string property KEY_SHOW_TAKEN = "mantella_show_taken" auto ; False if the picture couldn't be taken
; Answer again in MantellaSoftware's conversation editor, while the player types or uses push to talk: sent at the start of the player's
; turn, and answered once Answer again is clicked. Any other request ends the wait
string property KEY_REQUESTTYPE_WAITFORANSWERAGAIN = "mantella_wait_for_answer_again" auto
string property KEY_REPLYTYPE_ANSWERAGAIN = "mantella_answer_again" auto
string property KEY_ANSWERAGAIN_WAITS = "mantella_answer_again_waits" auto ; In the init reply: MantellaSoftware takes the request above

string property KEY_REQUESTTYPE_NPCINITIATIVE = "mantella_npc_initiative_check" auto
string property KEY_REPLYTYPE_NPCINITIATIVE = "mantella_npc_initiative_result" auto
string property KEY_STARTCONVERSATION_NPCINITIATIVE = "mantella_npc_initiative" auto
string property KEY_NPCINITIATIVE_CHOSEN_REFID = "mantella_npc_initiative_chosen_refid" auto
string property KEY_NPCINITIATIVE_SKIPTHRESHOLD = "mantella_npc_initiative_skip_threshold" auto

string property KEY_REQUESTTYPE_NPCEVENT = "mantella_npc_event_check" auto
string property KEY_REPLYTYPE_NPCEVENT = "mantella_npc_event_result" auto
string property KEY_REPLYTYPE_NPCEVENT_ADDACTOR = "mantella_npc_event_add_actor" auto
string property KEY_NPCEVENT_ID = "mantella_npc_event_id" auto
string property KEY_NPCEVENT_PARTICIPANT_REFIDS = "mantella_npc_event_participant_refids" auto
string property KEY_NPCEVENT_ADDACTOR_REFID = "mantella_npc_event_add_actor_refid" auto ; Only the player watching: anyone else joins by Shout
string property KEY_NPCEVENT_NEARBY_REFIDS = "mantella_npc_event_nearby_refids" auto ; In the check: everyone nearby, nearest first
string property KEY_NPCEVENT_NEARBY_NAMES = "mantella_npc_event_nearby_names" auto ; In the same order as the refids
string property KEY_NPCEVENT_PLAYERNOTICEABLE = "mantella_npc_event_player_noticeable" auto
string property KEY_EVENT_HINT = "mantella_event_hint" auto ; What the player would like to happen (Ask for a Hint). Only for the event generator

; Conversation, Nearby and Random Events (Conversation Wheel). Sent during the player's turn
string property KEY_REQUESTTYPE_CONVERSATIONEVENT = "mantella_conversation_event" auto
string property KEY_REPLYTYPE_CONVERSATIONEVENT = "mantella_conversation_event_result" auto
string property KEY_EVENT_KIND = "mantella_event_kind" auto ; "conversation", "nearby" or "random". In an interrupt request: an event was picked, so a wait for the player to speak ends
string property KEY_EVENT_NEARBY_REFIDS = "mantella_event_nearby_refids" auto ; Nearby and Random: who the event can be about, nearest first
string property KEY_EVENT_NEARBY_NAMES = "mantella_event_nearby_names" auto
string property KEY_EVENT_NEARBY_ACTORS = "mantella_event_nearby_actors" auto ; Full actor settings of the nearest who are not in the conversation
string property KEY_EVENT_MAXDESCRIBED = "mantella_event_max_described" auto
string property KEY_EVENT_RESULT = "mantella_event_result" auto ; In the reply: true if something happened
string property KEY_EVENT_TEXT = "mantella_event_text" auto ; In the event and NPC Event replies: what happened, so it can be shown
string property KEY_EVENT_CANCEL = "mantella_event_cancel" auto ; In an interrupt request: the player ended the conversation while the event was being generated
string property KEY_GAMEMASTERMODE = "mantella_game_master_mode" auto ; In the start, continue and event replies

; Shout: sent with every continue and player input request. The rest only while the player shouts
string property KEY_SHOUT_ENABLED = "mantella_shout_enabled" auto
string property KEY_SHOUT_NEARBY_REFIDS = "mantella_shout_nearby_refids" auto
string property KEY_SHOUT_NEARBY_NAMES = "mantella_shout_nearby_names" auto
string property KEY_SHOUT_NEARBY_ACTORS = "mantella_shout_nearby_actors" auto ; Full actor settings, sent once for each person new to the list
string property KEY_SHOUT_BUSY_NAMES = "mantella_shout_busy_names" auto ; Nearby but busy: in a scene or in game dialogue. Left out when nobody is
string property KEY_SHOUT_BUSY_REASONS = "mantella_shout_busy_reasons" auto ; In the same order: why, for the log
string property KEY_SHOUT_CANTJOIN_NAMES = "mantella_shout_cant_join_names" autoReadonly ; Nearby by Who Is Nearby, but Who Can Join keeps them out. Left out when nobody is
string property KEY_SHOUT_CANTJOIN_REASONS = "mantella_shout_cant_join_reasons" autoReadonly ; In the same order: why, for the log
string property KEY_SHOUT_MAXDESCRIBED = "mantella_shout_max_described" auto ; How many of the nearest people the Game Master gets the bios and memories of
string property KEY_SHOUT_ADDFAILED_REFIDS = "mantella_shout_add_failed_refids" auto ; Who of the people asked for could not be added
string property KEY_SHOUT_ADDFAILED_REASONS = "mantella_shout_add_failed_reasons" auto ; In the same order: why, for the log
; Timings log at Full: how long the game's own steps took, sent with its next request (MantellaConversation.AddTimings)
string property KEY_GAME_TIMINGS = "mantella_game_timings" auto ; What each step was, in the order they ended
string property KEY_GAME_TIMINGS_MS = "mantella_game_timings_ms" auto ; In the same order: how long each took, in milliseconds
string property KEY_GAME_LINE_READY_MS = "mantella_game_line_ready_ms" auto ; With the player's line, or the start that leads to it: milliseconds from Enter to the request being sent
string property KEY_GAME_READING_MS = "mantella_game_reading_ms" auto ; With the first request after an event's Show What Happened box: milliseconds the player had it open
string property KEY_GAME_REQUEST_READY_MS = "mantella_game_request_ready_ms" auto ; With an NPC Initiative or NPC Event check, or a Conversation, Nearby or Random Event: milliseconds the game took to get it ready, not counting a text box
string property KEY_TIMINGS_FULL = "mantella_timings_full" auto ; In the init reply: the Timings log is at Full, so the game measures its steps. Otherwise it measures nothing
; Voices log at Full: what the game did with each NPC line (MantellaConversation's voice checks), sent with its next request
string property KEY_VOICE_CHECKS_ON = "mantella_voice_checks_on" auto ; In the init reply and the replies when a save loads: the Voices log is at Full, so the game checks each line
string property KEY_GAME_VOICE_CHECKS = "mantella_game_voice_checks" auto ; What the game found, one entry a line, in the order they happened
string property KEY_REPLYTYPE_SHOUT_ADDACTOR = "mantella_shout_add_actor" auto
string property KEY_SHOUT_ADDACTOR_REFIDS = "mantella_shout_add_actor_refids" auto ; Everyone the line was spoken to, added in one step
string property KEY_SHOUT_UNAVAILABLE = "mantella_shout_unavailable" auto

; Quest tags: the MantellaQuestChecks plugin answers the checks of the quest tag conditions
string property KEY_REQUESTTYPE_QUESTCHECKLIST = "mantella_quest_check_list_request" auto
string property KEY_REPLYTYPE_QUESTCHECKLIST = "mantella_quest_check_list_result" auto
string property KEY_QUESTCHECKS_LIST = "mantella_quest_check_list" auto
string property KEY_QUESTCHECKS_FUNCTIONS = "mantella_quest_check_functions" auto
string property KEY_QUESTCHECKS_REFERENCES = "mantella_quest_check_references" auto
string property KEY_QUESTCHECKS_PARAMS1 = "mantella_quest_check_params1" auto
string property KEY_QUESTCHECKS_PARAMS2 = "mantella_quest_check_params2" auto
string property KEY_QUESTCHECKS_VERSION = "mantella_quest_check_version" auto

; Voice clips: the MantellaVoiceClips plugin copies voice lines from the game for MantellaSoftware's voice services
string property KEY_VOICECLIP_REQUESTS = "mantella_voice_clip_requests" auto ; On any reply: JSON texts, each handed to MantellaVoiceClips.FetchClips
string property KEY_REQUESTTYPE_VOICECLIP_DELIVERED = "mantella_voice_clip_delivered" auto ; Sent when the plugin has copied a request's lines
string property KEY_VOICECLIP_REQUESTID = "mantella_voice_clip_request_id" auto
string property KEY_VOICE_NOTICES = "mantella_voice_notices" auto ; On any reply: short notices about the voice service, shown once
string property KEY_REQUESTTYPE_VOICECLIP_SAVELOADED = "mantella_voice_clip_save_loaded" auto ; Sent once when a save loads: its reply carries voice clip work waiting
string property KEY_QUESTCHECKS_RESULTS = "mantella_quest_check_results" auto
; World Stories: the message sent once a day in the game and when a save is loaded, MantellaSoftware's questions in the reply, and the answers
string property KEY_REQUESTTYPE_WORLDSTORIES_DAY = "mantella_world_stories_day" auto
string property KEY_REQUESTTYPE_WORLDSTORIES_ANSWERS = "mantella_world_stories_answers" auto
string property KEY_REPLYTYPE_WORLDSTORIES = "mantella_world_stories_questions" auto
string property KEY_WORLDSTORIES_DAY = "mantella_world_stories_current_day" auto
string property KEY_WORLDSTORIES_HOLD = "mantella_world_stories_hold" auto
string property KEY_WORLDSTORIES_PLAYERNAME = "mantella_world_stories_player_name" auto
string property KEY_WORLDSTORIES_NOCONVERSATION = "mantella_world_stories_no_conversation" auto
string property KEY_WORLDSTORIES_ASKQUESTS = "mantella_world_stories_ask_quests" auto
string property KEY_WORLDSTORIES_NAMES = "mantella_world_stories_names" auto
string property KEY_WORLDSTORIES_BASEIDS = "mantella_world_stories_base_ids" auto
string property KEY_WORLDSTORIES_REFIDS = "mantella_world_stories_ref_ids" auto
string property KEY_WORLDSTORIES_ANSWERS = "mantella_world_stories_answer_texts" auto
; Who wants to talk to the player: the game's request for this stays open until MantellaSoftware has something new
; A save keeps the texts of these properties, so one that needs another text also needs another name
string property KEY_WORLDSTORIES_CANCOMEANDWAIT = "mantella_world_stories_can_come_and_wait" auto ; In the daily message: people from stories can walk up to the player and wait for them
string property KEY_WORLDSTORIES_HASWAITING = "mantella_world_stories_has_waiting" auto ; In the daily message: people from stories wait for the player in this save, or stories are in the journal
string property KEY_WORLDSTORIES_ASKNEWS = "mantella_world_stories_ask_news" auto ; In the replies: send the request for news now
string property KEY_REQUESTTYPE_WORLDSTORIES_NEWS = "mantella_world_stories_news" auto
string property KEY_WORLDSTORIES_NEWSNUMBER = "mantella_world_stories_news_number" auto ; Of the request, and in its reply
string property KEY_WORLDSTORIES_NEWSID = "mantella_world_stories_news_id" auto ; The news the game has
string property KEY_WORLDSTORIES_MESSAGES = "mantella_world_stories_messages" auto ; Shown in turns. The names of those who can come are in KEY_WORLDSTORIES_NAMES
string property KEY_WORLDSTORIES_WAITNAMES = "mantella_world_stories_wait_names" auto ; In the reply: who waits for the player. All lists with WAIT have the same order
string property KEY_WORLDSTORIES_WAITBASEIDS = "mantella_world_stories_wait_base_ids" auto
string property KEY_WORLDSTORIES_WAITREFIDS = "mantella_world_stories_wait_ref_ids" auto
string property KEY_WORLDSTORIES_WAITPLACES = "mantella_world_stories_wait_places" auto ; "" for somebody who is not brought anywhere
string property KEY_WORLDSTORIES_WAITLINES = "mantella_world_stories_wait_lines" auto ; For the journal
string property KEY_WORLDSTORIES_WAITIDS = "mantella_world_stories_wait_ids" auto ; Another one once the same person waits again, so their time begins anew
string property KEY_WORLDSTORIES_WAITPLACENAMES = "mantella_world_stories_wait_place_names" auto
string property KEY_WORLDSTORIES_WAITREASONS = "mantella_world_stories_wait_reasons" auto
string property KEY_WORLDSTORIES_WAITDAYS = "mantella_world_stories_wait_days" auto ; The day they have agreed on, as text. "-1" for none
string property KEY_WORLDSTORIES_WAITHOURS = "mantella_world_stories_wait_hours" auto ; The hour, as text. "-1" for none
string property KEY_WORLDSTORIES_DAYSWAITS = "mantella_world_stories_days_waits" auto ; How many days of 24 hours those without an agreed day wait. 0 for no limit
string property KEY_WORLDSTORIES_STORYMEETINGS = "mantella_world_stories_story_meetings" auto ; In the reply: the meetings that came of an agreed day, as in WAITIDS, as long as their story needs them
string property KEY_WORLDSTORIES_JOURNALNUMBERS = "mantella_world_stories_journal_numbers" auto ; In the reply: the stories in the journal. All lists with JOURNAL have the same order
string property KEY_WORLDSTORIES_JOURNALSTEPS = "mantella_world_stories_journal_steps" auto ; Another one with each new step
string property KEY_WORLDSTORIES_JOURNALTITLES = "mantella_world_stories_journal_titles" auto
string property KEY_WORLDSTORIES_JOURNALTEXTS = "mantella_world_stories_journal_texts" auto
string property KEY_WORLDSTORIES_JOURNALENDED = "mantella_world_stories_journal_ended" auto ; "1" for a story that is over
string property KEY_WORLDSTORIES_JOURNALCOUNTS = "mantella_world_stories_journal_counts" auto ; How many of the people in the next three lists belong to each story
string property KEY_WORLDSTORIES_JOURNALNAMES = "mantella_world_stories_journal_names" auto
string property KEY_WORLDSTORIES_JOURNALBASEIDS = "mantella_world_stories_journal_base_ids" auto
string property KEY_WORLDSTORIES_JOURNALREFIDS = "mantella_world_stories_journal_ref_ids" auto
string property KEY_WORLDSTORIES_MEETINGS = "mantella_world_stories_meetings" auto ; In the request: what was agreed on with MeetAt
string property KEY_WORLDSTORIES_MEETINGDAYS = "mantella_world_stories_meeting_days" auto ; On which day each of them begins, as text
string property KEY_WORLDSTORIES_CANMEET = "mantella_world_stories_can_meet" auto ; In the daily message: people can wait for the player in a building
string property KEY_WORLDSTORIES_ASKPLACES = "mantella_world_stories_ask_places" auto ; In the replies: send the list of places now
string property KEY_REQUESTTYPE_WORLDSTORIES_PLACES = "mantella_world_stories_places" auto
string property KEY_WORLDSTORIES_PLACES = "mantella_world_stories_place_list" auto
string property KEY_WORLDSTORIES_HOLDNAMES = "mantella_world_stories_hold_names" auto ; With the list: "FormID|name" for each hold
string property KEY_WORLDSTORIES_PLACENAME = "mantella_world_stories_place_name" auto ; With the list: look this one up. In the reply: as the game writes it
string property KEY_WORLDSTORIES_PLACEID = "mantella_world_stories_place_id" auto ; In the reply. "" if there is no such place
string property KEY_WORLDSTORIES_PLACENUMBER = "mantella_world_stories_place_number" auto ; Of the question, and in its reply

string property KEY_STARTCONVERSATION_WORLDID = "mantella_worldid" auto
string property KEY_STARTCONVERSATION_USENARRATOR = "mantella_use_narrator" auto
string property KEY_STARTCONVERSATION_PLAYERLINE = "mantella_start_player_line" auto ; In the start of a conversation said to the room: the typed line, which MantellaSoftware takes as the player's first line right away
string property KEY_STARTTAKESLINE = "mantella_start_takes_line" auto ; In the init reply: MantellaSoftware takes the line said to the room with the start
string property KEY_CONTINUECONVERSATION_TOPICINFOFILE = "mantella_topicinfofile" auto

;Actors
string property KEY_ACTORS = "mantella_actors" auto
string property KEY_ACTOR_BASEID = "mantella_actor_baseid" auto
string property KEY_ACTOR_REFID = "mantella_actor_refid" auto
string property KEY_ACTOR_NAME = "mantella_actor_name" auto
string property KEY_ACTOR_GENDER = "mantella_actor_gender" auto
string property KEY_ACTOR_RACE = "mantella_actor_race" auto
string property KEY_ACTOR_ISPLAYER = "mantella_actor_is_player" auto
string property KEY_ACTOR_RELATIONSHIPRANK = "mantella_actor_relationshiprank" auto
string property KEY_ACTOR_VOICETYPE = "mantella_actor_voicetype" auto
string property KEY_ACTOR_PLUGIN = "mantella_actor_plugin" auto ; The plugin the NPC comes from and their form ID in it, for a voice clip of their own
string property KEY_ACTOR_LOCALID = "mantella_actor_localid" auto
string property KEY_ACTOR_ISGHOST = "mantella_actor_is_ghost" auto ; For the voice effect: ghosts share their race with the living
string property KEY_ACTOR_ISUNIQUE = "mantella_actor_is_unique" auto ; One of a kind, not one of many with the same name (Bandit): gets a bio saved when they have none
string property KEY_ACTOR_HASOWNNAME = "mantella_actor_has_own_name" auto ; A mod or quest gave this one person a name of their own: gets a bio saved under it when they have none
string property KEY_ACTOR_CROWDNAME = "mantella_actor_crowd_name" auto ; For a renamed person: the name of the people built like them (Whiterun Guard), whose bio they get
string property KEY_ACTOR_ISINCOMBAT = "mantella_actor_is_in_combat" auto
string property KEY_ACTOR_ISENEMY = "mantella_actor_is_enemy" auto
string property KEY_ACTOR_CUSTOMVALUES = "mantella_actor_custom_values" auto

string property KEY_ACTOR_PC_DESCRIPTION = "mantella_pc_description" auto
string property KEY_ACTOR_PC_VOICEPLAYERINPUT = "mantella_pc_voiceplayerinput" auto
string property KEY_ACTOR_PC_VOICEMODEL = "mantella_pc_voicemodel" auto


;sentence
string property KEY_ACTOR_SPEAKER = "mantella_actor_speaker" auto
string property KEY_ACTOR_LINETOSPEAK = "mantella_actor_line_to_speak" auto
string property KEY_ACTOR_ISNARRATION = "mantella_is_narration" auto
string property KEY_ACTOR_VOICEFILE= "mantella_actor_voice_file" auto
string property KEY_ACTOR_DURATION = "mantella_actor_line_duration" auto
string property KEY_ACTOR_ACTIONS = "mantella_actor_actions" auto

;context
string property KEY_CONTEXT = "mantella_context" auto
string property KEY_CONTEXT_LOCATION = "mantella_location" auto
string property KEY_CONTEXT_WEATHER = "mantella_weather" auto
string property KEY_CONTEXT_WEATHER_ID = "mantella_weather_id" auto
string property KEY_CONTEXT_WEATHER_CLASSIFICATION = "mantella_weather_classification" auto
string property KEY_CONTEXT_TIME = "mantella_time" auto
string property KEY_CONTEXT_DAY = "mantella_day" auto ; Whole days passed in the game, sent with the hour
string property KEY_CONTEXT_STORYPLACE = "mantella_story_place" auto ; The building the player is in, if somebody from a story waits for them there
string property KEY_CONTEXT_INGAMEEVENTS = "mantella_ingame_events" auto
string property KEY_CONTEXT_NEARBYACTORS = "mantella_nearby_actors" auto
string property KEY_HEARDLINES = "mantella_heard_lines" auto ; What the Vanilla Dialogues plugin heard, handed over with a request

;player input
string property KEY_REQUESTTYPE_TTS = "mantella_tts" auto
string property KEY_INPUT_NAMESINCONVERSATION = "mantella_names_in_conversation" auto
string property KEY_TRANSCRIBE = "mantella_transcribe" auto
string property KEY_PLAYERINPUT_DETAILSFOLLOW = "mantella_player_input_details_follow" auto ; Microphone: the game details come after the player speaks
string property KEY_PLAYER_LINE = "mantella_player_line" auto ; The player's line as the NPCs got it, for Show What You Said
; How long Show What You Said keeps the player's line on screen: a base time plus time per character, at most the longest time
int property PLAYER_LINE_SUBTITLE_BASE_MS = 2000 auto
int property PLAYER_LINE_SUBTITLE_MS_PER_CHARACTER = 60 auto
int property PLAYER_LINE_SUBTITLE_LONGEST_MS = 10000 auto
string property KEY_INPUTTYPE_TEXT = "mantella_text_input" auto
string property KEY_INPUTTYPE_MIC = "mantella_mic_input" auto
string property KEY_INPUTTYPE_PTT = "mantella_push_to_talk" auto

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;       Possible actions      ;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

string property ACTION_RELOADCONVERSATION = "mantella_reload_conversation" auto
string property ACTION_ENDCONVERSATION = "mantella_end_conversation" auto
string property ACTION_REMOVECHARACTER = "mantella_remove_character" auto

string property ACTION_NPC_OFFENDED = "mantella_npc_offended" auto
string property ACTION_NPC_FORGIVEN = "mantella_npc_forgiven" auto
string property ACTION_NPC_FOLLOW = "mantella_npc_follow" auto
string property ACTION_NPC_INVENTORY = "mantella_npc_inventory" auto
string property ACTION_NPC_UNFOLLOW = "mantella_npc_unfollow" auto
string property ACTION_NPC_BARTER = "mantella_npc_barter" auto
string property ACTION_NPC_BRAWL = "mantella_npc_brawl" auto
string property ACTION_NPC_MOVETO = "mantella_npc_moveto" auto
string property ACTION_NPC_TRAVELTO = "mantella_npc_travelto" auto
string property ACTION_NPC_LEADTO = "mantella_npc_leadto" auto
string property ACTION_NPC_CANCELTRAVEL = "mantella_npc_canceltravel" auto
string property ACTION_NPC_MEETAT = "mantella_npc_meetat" auto
string property ACTION_NPC_TELEPORT = "mantella_npc_teleport" auto
string property ACTION_NPC_WAIT = "mantella_npc_wait" auto
string property ACTION_NPC_LOOT = "mantella_npc_loot" auto
string property ACTION_NPC_COLLECTINGREDIENTS = "mantella_npc_collectingredients" auto
string property ACTION_NPC_CASTSPELL = "mantella_npc_castspell" auto
string property ACTION_NPC_GIVEDIRECTIONS = "mantella_npc_givedirections" auto
string property ACTION_NPC_ADDTOCONVERSATION = "mantella_npc_addtoconversation" auto
string property ACTION_NPC_SHARECONVERSATION = "mantella_npc_shareconversation" auto
string property ACTION_NPC_REPORTCRIME = "mantella_npc_reportcrime" auto
string property ACTION_NPC_ABSOLVECRIME = "mantella_npc_absolvecrime" auto
string property ACTION_NPC_EMOTE = "mantella_npc_emote" auto
string property ACTION_NPC_FLEE = "mantella_npc_flee" auto

;arguments for actions
string property ACTION_IDENTIFIER = "identifier" auto
string property ACTION_ARGUMENTS = "arguments" auto
string property ACTION_ARG_SOURCE = "source" auto
string property ACTION_ARG_TARGET = "target" auto
string property ACTION_REQUIRES_RESPONSE = "mantella_actions_require_response" auto

Scriptname MantellaMCM extends SKI_ConfigBase 

;don't forget to set this in the CK!
MantellaRepository property repository auto

int property oid_microphoneEnabledToggle auto
int property oid_useHotkeyToStartMic auto
int property oid_responsetimeslider auto
int property oid_showReminderMessages auto
int property oid_showStoryMessages auto
int property oid_showStoryQuests auto

int property oid_keymapStartAddHotkey auto
int property oid_keymapPromptHotkey auto
int property oid_keymapEndHotkey auto
int property oid_keymapCustomGameEventHotkey auto
int property oid_keymapRadiantHotkey auto
int property oid_keymapInterruptHotkey auto
int property oid_keymapNpcInitiativeHotkey auto
int property oid_keymapNpcEventHotkey auto
int property oid_keymapWheelHotkey auto
int property oid_keymapShowHotkey auto

int property oid_showDialogueItems auto

int property oid_radiantenabled auto
int property oid_radiantdistance auto
int property oid_radiantfrequency auto
int property oid_showRadiantDialogueMessages auto

int property oid_npcInitiativeEnabled auto
int property oid_npcInitiativeOnLocationChange auto
int property oid_npcInitiativeIdleMinutes auto
int property oid_npcInitiativeMinInterval auto
int property oid_npcInitiativeSettleDelay auto
int property oid_npcInitiativeMaxDistance auto
int property oid_npcInitiativeMaxCandidates auto
int property oid_npcInitiativeIncludeFollowers auto
int property oid_npcInitiativeMaxFollowers auto
int property oid_showNpcInitiativeMessages auto
int property oid_npcInitiativeHotkeySkipsThreshold auto
int property oid_npcInitiativeIgnoreLineOfSight auto

int property oid_npcEventEnabled auto
int property oid_npcEventFrequency auto
int property oid_npcEventHearingDistance auto
int property oid_npcEventRequireLineOfSight auto
int property oid_npcEventIncludeFollowers auto
int property oid_npcEventMaxCandidates auto
int property oid_showNpcEventMessages auto
int property oid_npcEventAskForHint auto
int property oid_npcEventShowText auto
int property oid_conversationEventShowText auto
int property oid_nearbyEventShowText auto
int property oid_randomEventShowText auto

int property oid_conversationEventAskForHint auto
int property oid_nearbyEventAskForHint auto
int property oid_nearbyEventMaxDescribed auto
int property oid_nearbyEventIncludeFollowers auto
int property oid_randomEventAskForHint auto
int property oid_randomEventMaxDescribed auto
int property oid_randomEventIncludeFollowers auto

int property oid_showShoutMessages auto ; Show Who Joins
int property oid_showShoutCanJoinList auto ; Show Who Can Join
int property oid_shoutNearbyDistance auto ; Who Is Nearby
int property oid_shoutNearbyRequireLineOfSight auto
int property oid_shoutMaxListed auto
int property oid_shoutJoinDistance auto ; Who Can Join
int property oid_shoutJoinRequireLineOfSight auto
int property oid_shoutMaxCandidates auto
int property oid_shoutIncludeFollowers auto


int property oid_playerCharacterDescription1 auto
int property oid_playerCharacterDescription2 auto
int property oid_playerCharacterUsePlayerDescription2 auto
int property oid_playerCharacterVoicePlayerInput auto
int property oid_playerCharacterVoiceModel auto
int property oid_showWhatYouSaid auto

int property oid_worldID auto


int property oid_playerTrackingUsePCName auto
int property oid_playerTrackingOnItemAdded auto
int property oid_playerTrackingOnItemRemoved auto
int property oid_playerTrackingOnSpellCast auto
int property oid_playerTrackingOnHit auto
int property oid_playerTrackingOnObjectEquipped auto
int property oid_playerTrackingOnObjectUnequipped auto
int property oid_playerTrackingOnPlayerBowShot auto
int property oid_playerTrackingOnSit auto
int property oid_playerTrackingOnGetUp auto
int property oid_playerTrackingAll auto
bool property playerAllToggle auto

int property oid_playerTrackingOnLocationChange auto
int property oid_playerTrackingOnTimeChange auto
int property oid_playerTrackingOnWeatherChange auto
int property oid_eventRepeatCooldown auto


int property oid_playerEquipmentBody auto
int property oid_playerEquipmentHead auto
int property oid_playerEquipmentHands auto
int property oid_playerEquipmentFeet auto
int property oid_playerEquipmentAmulet auto
int property oid_playerEquipmentRightHand auto
int property oid_playerEquipmentLeftHand auto
int property oid_playerEquipmentAll auto
bool property playerEquipmentAllToggle auto


int property oid_targetTrackingItemAddedToggle auto
int property oid_targetTrackingItemRemovedToggle auto
int property oid_targetTrackingOnSpellCastToggle auto
int property oid_targetTrackingOnHitToggle auto
int property oid_targetTrackingOnCombatStateChangedToggle auto
int property oid_targetTrackingOnObjectEquippedToggle auto
int property oid_targetTrackingOnObjectUnequippedToggle auto
int property oid_targetTrackingOnSitToggle auto
int property oid_targetTrackingOnGetUpToggle auto
int property oid_targetTrackingOnDyingToggle auto
int property oid_targetTrackingAngerStateToggle auto
int property oid_targetTrackingAll auto
bool property targetAllToggle auto

int property oid_targetEquipmentBody auto
int property oid_targetEquipmentHead auto
int property oid_targetEquipmentHands auto
int property oid_targetEquipmentFeet auto
int property oid_targetEquipmentAmulet auto
int property oid_targetEquipmentRightHand auto
int property oid_targetEquipmentLeftHand auto
int property oid_targetEquipmentAll auto
bool property targetEquipmentAllToggle auto


int property oid_AllowForNPCtoFollowToggle auto ;gia
int property oid_NPCAngerToggle auto ;gia
int property oid_NPCInventoryToggle auto
int property oid_NPCPackageToggle auto
int property oid_NPCWalkOverToggle auto
int property oid_enableVanillaDialogueAwareness auto
int property oid_vanillaDialogueNearbyOverhear auto
int property oid_vanillaDialogueHearingDistance auto

int property oid_debugNPCSelectMode auto
int property oid_restartMantellaExe Auto
int property oid_httpPort auto

string property PAGE_GENERAL = "General" auto
string property PAGE_PLAYER = "Player" auto
string property PAGE_PLAYERTRACKING = "Player Tracking" auto
string property PAGE_TARGETTRACKING = "Target Tracking" auto
string property PAGE_EQUIPMENT = "Equipment" auto
string property PAGE_ADVANCED = "Advanced" auto
string property PAGE_NPCINITIATIVE = "NPC Initiative" auto
string property PAGE_EVENTS = "Events" autoReadonly ; Was the NPC Events page. Read-only, so a save keeps no old name
string property PAGE_SHOUT = "Shout Mode" auto
string property PAGE_VANILLA_DIALOGUES = "Vanilla Dialogues" autoReadonly ; Read-only, so a save keeps no old name
string property PAGE_WORLD = "World Stories/Events" autoReadonly



ReferenceAlias property PlayerAlias auto

string MantellaMCMcurrentPage


; Whenever a new repository value OR a new MCM setting is added, up the MCM version number returned by `ManatellaMCM.GetVersion()`
; and add the corresponding default value in 'MCMRepository.assignDefaultSettings' in a block corresponding to the version number like the examples
int Function GetVersion()
    Return 25
EndFunction

event OnVersionUpdate(int a_version)
    repository.assignDefaultSettings(CurrentVersion)
    self.OnConfigInit()
EndEvent

Event OnConfigOpen()
    ; SkyUI's version update does not run on every save, so what versions 10, 12, 13, 15, 16 and 18 added (and the pages Vanilla Dialogues and World Stories/Events) is also checked whenever the menu opens
    if Pages.Length < 11 || Pages[7] != PAGE_EVENTS
        OnConfigInit()
    endIf
    repository.EnsureEventDefaults()
    if repository.MantellaShowHotkey == 0 ; 0 is no key, but the menu shows it as Esc. A save the version 22 update never reached has it
        repository.MantellaShowHotkey = -1
    endIf
    if repository.vanillaDialogueHearingDistance == 0 ; Never 0 once set: its slider starts at 5
        repository.assignDefaultSettings(22) ; Only assigns the defaults added in version 23
    endIf
    if repository.shoutHearingDistance == 0 ; Never 0 once set: its slider starts at 5
        repository.assignDefaultSettings(14) ; Only assigns the defaults added in version 15 and later
    elseIf repository.shoutMaxListed == 0 ; Never 0 once set: its slider starts at 1
        repository.assignDefaultSettings(15) ; Only assigns the defaults added in version 16
    endIf
    if repository.shoutNearbyDistance == 0 ; Never 0 once set: its slider starts at 5
        repository.assignDefaultSettings(24) ; Only assigns the defaults added in version 25
    endIf
    if repository.npcInitiativeMaxCandidates == 0 ; Never 0 once set: its slider starts at 1
        repository.assignDefaultSettings(9) ; Only assigns the defaults added in version 10 and later
    elseIf repository.npcEventMaxCandidates == 0 ; Never 0 once set: its slider starts at 2
        repository.assignDefaultSettings(11) ; Only assigns the defaults added in version 12 and later
    elseIf repository.eventRepeatCooldown == 0 ; Never 0 once set: its slider starts at 1
        repository.assignDefaultSettings(12) ; Only assigns the defaults added in version 13
    endIf
EndEvent

Event OnConfigInit()
	;this part right here name all the pages we'll need (we can add more pages at the end as long as we update the numbers) and declares some variables
    ModName = "Mantella"
	Pages = new string[11]
    Pages[0] = PAGE_GENERAL
    Pages[1] = PAGE_PLAYER
	Pages[2] = PAGE_PLAYERTRACKING
	Pages[3] = PAGE_TARGETTRACKING
    Pages[4] = PAGE_EQUIPMENT
 	Pages[5] = PAGE_ADVANCED
 	Pages[6] = PAGE_NPCINITIATIVE
 	Pages[7] = PAGE_EVENTS
 	Pages[8] = PAGE_SHOUT
 	Pages[9] = PAGE_VANILLA_DIALOGUES
 	Pages[10] = PAGE_WORLD
 
    playerAllToggle=true
    playerEquipmentAllToggle=true
	targetAllToggle=true
    targetEquipmentAllToggle = true
EndEvent

Event OnPageReset(string page)
    ;this is the event that triggers when the pages get clicked, so I link to the other MCM scripts that are basically just used for global functions
	if page==""
		loadcustomcontent("Mantella/splash.dds")
		MantellaMCMcurrentPage="Intro"
	else 
		unloadcustomcontent()
	endif
	if page==PAGE_GENERAL
		MantellaMCM_GeneralSettings.Render(self, repository)
		MantellaMCMcurrentPage=PAGE_GENERAL
    elseif page==PAGE_PLAYER
		MantellaMCM_PlayerSettings.Render(self, repository)
		MantellaMCMcurrentPage=PAGE_PLAYER
	elseif page==PAGE_PLAYERTRACKING
		MantellaMCM_PlayerTrackingSettings.Render(self, repository)
		MantellaMCMcurrentPage=PAGE_PLAYERTRACKING
	elseif page==PAGE_TARGETTRACKING
		MantellaMCM_TargetTrackingSettings.Render(self, repository)
		MantellaMCMcurrentPage=PAGE_TARGETTRACKING
    elseif page==PAGE_EQUIPMENT
		MantellaMCM_EquipmentSettings.Render(self, repository)
		MantellaMCMcurrentPage=PAGE_EQUIPMENT
	elseif page==PAGE_ADVANCED
		MantellaMCM_AdvancedSettings.Render(self, repository)
		MantellaMCMcurrentPage=PAGE_ADVANCED
	elseif page==PAGE_NPCINITIATIVE
		MantellaMCM_NPCInitiativeSettings.Render(self, repository)
		MantellaMCMcurrentPage=PAGE_NPCINITIATIVE
	elseif page==PAGE_EVENTS
		MantellaMCM_NPCEventSettings.Render(self, repository)
		MantellaMCMcurrentPage=PAGE_EVENTS
	elseif page==PAGE_SHOUT
		MantellaMCM_ShoutSettings.Render(self, repository)
		MantellaMCMcurrentPage=PAGE_SHOUT
	elseif page==PAGE_VANILLA_DIALOGUES
		MantellaMCM_VanillaDialogueSettings.Render(self, repository)
		MantellaMCMcurrentPage=PAGE_VANILLA_DIALOGUES
	elseif page==PAGE_WORLD
		MantellaMCM_WorldSettings.Render(self, repository)
		MantellaMCMcurrentPage=PAGE_WORLD
 	endif
EndEvent

;This part of the MCM below is a bunch of event listeners, they all use functions to link to the appropriate MCM scripts 
Event OnOptionSelect(int optionID)
	if MantellaMCMcurrentPage ==PAGE_GENERAL
		MantellaMCM_GeneralSettings.OptionUpdate(self,optionID, repository)	
    elseif MantellaMCMcurrentPage ==PAGE_PLAYER
		MantellaMCM_PlayerSettings.OptionUpdate(self,optionID, repository)
	elseif MantellaMCMcurrentPage ==PAGE_PLAYERTRACKING
		MantellaMCM_PlayerTrackingSettings.OptionUpdate(self,optionID, repository)	
	elseif MantellaMCMcurrentPage ==PAGE_TARGETTRACKING
		MantellaMCM_TargetTrackingSettings.OptionUpdate(self,optionID, repository)
    elseif MantellaMCMcurrentPage ==PAGE_EQUIPMENT
		MantellaMCM_EquipmentSettings.OptionUpdate(self,optionID, repository)	
	elseif MantellaMCMcurrentPage ==PAGE_ADVANCED
		MantellaMCM_AdvancedSettings.OptionUpdate(self,optionID, repository)
	elseif MantellaMCMcurrentPage ==PAGE_NPCINITIATIVE
		MantellaMCM_NPCInitiativeSettings.OptionUpdate(self,optionID, repository)
	elseif MantellaMCMcurrentPage ==PAGE_EVENTS
		MantellaMCM_NPCEventSettings.OptionUpdate(self,optionID, repository)
	elseif MantellaMCMcurrentPage ==PAGE_SHOUT
		MantellaMCM_ShoutSettings.OptionUpdate(self,optionID, repository)
	elseif MantellaMCMcurrentPage ==PAGE_VANILLA_DIALOGUES
		MantellaMCM_VanillaDialogueSettings.OptionUpdate(self,optionID, repository)
	elseif MantellaMCMcurrentPage ==PAGE_WORLD
		MantellaMCM_WorldSettings.OptionUpdate(self,optionID, repository)
	endif
EndEvent 

Event OnOptionSliderOpen(Int optionId)
    If MantellaMCMcurrentPage == PAGE_GENERAL
		MantellaMCM_GeneralSettings.SliderOptionOpen(self,optionID, repository)
    elseif MantellaMCMcurrentPage == PAGE_PLAYER
        MantellaMCM_PlayerSettings.SliderOptionOpen(self,optionID, repository)
    elseif MantellaMCMcurrentPage == PAGE_PLAYERTRACKING
        MantellaMCM_PlayerTrackingSettings.SliderOptionOpen(self,optionID, repository)
    elseif MantellaMCMcurrentPage == PAGE_ADVANCED
        MantellaMCM_AdvancedSettings.SliderOptionOpen(self,optionID, repository)
    elseif MantellaMCMcurrentPage == PAGE_NPCINITIATIVE
        MantellaMCM_NPCInitiativeSettings.SliderOptionOpen(self,optionID, repository)
    elseif MantellaMCMcurrentPage == PAGE_EVENTS
        MantellaMCM_NPCEventSettings.SliderOptionOpen(self,optionID, repository)
    elseif MantellaMCMcurrentPage == PAGE_SHOUT
        MantellaMCM_ShoutSettings.SliderOptionOpen(self,optionID, repository)
    elseif MantellaMCMcurrentPage == PAGE_VANILLA_DIALOGUES
        MantellaMCM_VanillaDialogueSettings.SliderOptionOpen(self,optionID, repository)
    endIf
EndEvent

Event OnOptionSliderAccept(Int optionId, Float value)
	If MantellaMCMcurrentPage == PAGE_GENERAL
		MantellaMCM_GeneralSettings.SliderOptionAccept(self,optionID, value, repository)
    elseif MantellaMCMcurrentPage == PAGE_PLAYER
        MantellaMCM_PlayerSettings.SliderOptionAccept(self,optionID, value, repository)
    elseif MantellaMCMcurrentPage == PAGE_PLAYERTRACKING
        MantellaMCM_PlayerTrackingSettings.SliderOptionAccept(self,optionID, value, repository)
    elseif MantellaMCMcurrentPage == PAGE_ADVANCED
        MantellaMCM_AdvancedSettings.SliderOptionAccept(self,optionID, value, repository)
    elseif MantellaMCMcurrentPage == PAGE_NPCINITIATIVE
        MantellaMCM_NPCInitiativeSettings.SliderOptionAccept(self,optionID, value, repository)
    elseif MantellaMCMcurrentPage == PAGE_EVENTS
        MantellaMCM_NPCEventSettings.SliderOptionAccept(self,optionID, value, repository)
    elseif MantellaMCMcurrentPage == PAGE_SHOUT
        MantellaMCM_ShoutSettings.SliderOptionAccept(self,optionID, value, repository)
    elseif MantellaMCMcurrentPage == PAGE_VANILLA_DIALOGUES
        MantellaMCM_VanillaDialogueSettings.SliderOptionAccept(self,optionID, value, repository)
    endIf
EndEvent

Event OnOptionKeyMapChange(Int a_option, Int a_keyCode, String a_conflictControl, String a_conflictName)
    {Called when a key has been remapped}
    If 	MantellaMCMcurrentPage ==PAGE_GENERAL || MantellaMCMcurrentPage ==PAGE_NPCINITIATIVE || MantellaMCMcurrentPage ==PAGE_EVENTS ; The NPC Initiative and NPC Event hotkeys use the same conflict check
		MantellaMCM_GeneralSettings.KeyMapChange(self,a_option, a_keyCode, a_conflictControl, a_conflictName, repository)
	EndIf
EndEvent

event OnOptionInputAccept(int optionID, string inputText)
	if MantellaMCMcurrentPage ==PAGE_ADVANCED
		MantellaMCM_AdvancedSettings.OptionInputUpdate(self, optionID, inputText, repository)
    ; elseif MantellaMCMcurrentPage == PAGE_PLAYER
    ;     MantellaMCM_PlayerSettings.OptionInputUpdate(self, optionID, inputText, repository)
	endif
EndEvent

Event OnOptionHighlight (Int optionID)
	if optionID == oid_microphoneEnabledToggle	
		SetInfoText("Toggles microphone / text input.")
	elseIf optionID == oid_useHotkeyToStartMic
		SetInfoText("If this is unchecked recording from the mic will start automatically when it is the player's turn to speak. If this is checked recording will only start once the 'Open Text Prompt' hotkey is pressed.")
    elseIf optionID == oid_responsetimeslider
		SetInfoText("Time (in seconds) to enter a text response or start the microphone recording using the 'Open Text Prompt' hotkey if the options above are set accordingly. \nDefault: 180")
	elseIf optionID == oid_showReminderMessages
		SetInfoText("Periodically reminds the player it is their turn to speak / input text.")
    
    elseIf optionID == oid_keymapStartAddHotkey
		SetInfoText("Either starts a conversation or adds an NPC to a conversation.")
	elseIf optionID == oid_keymapPromptHotkey
		SetInfoText("Opens the text prompt or starts the mic recording depending on the context and the microphone options above. With no conversation running, what you say is said to anyone nearby. \nDefault: H")
	elseIf optionID == oid_keymapEndHotkey
		SetInfoText("Ends all Mantella conversations.")
	elseIf optionID == oid_keymapCustomGameEventHotkey	
		SetInfoText("Opens a text prompt to enter a custom game event (eg 'The house is on fire').")
	elseIf optionID == oid_keymapRadiantHotkey	
		SetInfoText("Deprecated: NPC Event (Events page) is the new radiant dialogue.\nToggle radiant conversations.")
	elseIf optionID == oid_keymapInterruptHotkey
		SetInfoText("Stops the NPCs mid-response and gives you the turn. Then reply with the Open Text Prompt hotkey or the mic.")
	elseIf optionID == oid_keymapWheelHotkey
		SetInfoText("Opens a wheel with the options that make sense right now: talk to your companions or the person you're looking at, interrupt, start an NPC Event, make something happen in the conversation (Events page), show them what you see. Companions are your followers plus anyone you add from the wheel. To end a conversation, use the End Conversation hotkey, say goodbye or walk away.")
	elseIf optionID == oid_keymapShowHotkey
		SetInfoText("In a conversation, shows the NPCs what you see right now: they get a picture of the game with the next thing you say. Works with Vision off, but needs a model that can read pictures. Same as Show on the Conversation Wheel.")

    elseIf optionID == oid_showDialogueItems	
		SetInfoText("Show the dialogue tree entries to start a conversation or add and remove NPCs from it.")

	elseIf optionID == oid_radiantenabled
		SetInfoText("Deprecated: NPC Event (Events page) is the new radiant dialogue.\nStarts a Mantella conversation between the nearest two NPCs to the player at a given frequency. \nNPCs must both be stationary when a radiant dialogue attempt is made.")
	elseIf optionID == oid_radiantdistance
		SetInfoText("How far from the player (in meters) radiant dialogues can begin. \nDefault: 20")
	elseIf optionID == oid_radiantfrequency
		SetInfoText("How frequently (in seconds) radiant dialogues should attempt to begin. \nDefault: 10")
    elseIf optionID == oid_showRadiantDialogueMessages
		SetInfoText("Enable radiant dialogue debuggging messages.")

	elseIf optionID == oid_npcInitiativeEnabled
		SetInfoText("Nearby NPCs who have a real reason to talk to you (from their memories, private thoughts, personal reflection or role) walk up and start a conversation. Uses the Game Master decision model set in Mantella's settings.")
	elseIf optionID == oid_npcInitiativeOnLocationChange
		SetInfoText("Check for an NPC who wants to talk to you when you enter a new location.")
	elseIf optionID == oid_npcInitiativeIdleMinutes
		SetInfoText("Also check when you have not talked to anyone for this many real minutes. 0 turns this check off. \nDefault: 10")
	elseIf optionID == oid_npcInitiativeMinInterval
		SetInfoText("The shortest time (in seconds) between two checks. \nDefault: 60")
	elseIf optionID == oid_npcInitiativeSettleDelay
		SetInfoText("How long (in seconds) to wait after a location change before checking, so the NPCs around you have loaded. \nDefault: 3")
	elseIf optionID == oid_npcInitiativeMaxDistance
		SetInfoText("How far from you (in meters) an NPC can be to walk up to you. \nDefault: 10")
	elseIf optionID == oid_npcInitiativeIgnoreLineOfSight
		SetInfoText("By default an NPC can only walk up to you if it can see you or you can see it. On: any NPC within Max Distance can, even behind a wall. \nDefault: Off")
	elseIf optionID == oid_npcInitiativeMaxCandidates
		SetInfoText("How many of the nearest NPCs are considered in each check. \nDefault: 5")
	elseIf optionID == oid_npcInitiativeIncludeFollowers
		SetInfoText("Followers who are following you can also walk up to you. Followers who are waiting somewhere, dismissed followers and potential followers can always approach. \nDefault: On")
	elseIf optionID == oid_npcInitiativeMaxFollowers
		SetInfoText("How many of the NPCs in each check can be followers who are following you. The other places go to the nearest other NPCs, so a big group of followers doesn't crowd them out. Only used with Include Active Followers. \nDefault: 2")
	elseIf optionID == oid_showNpcInitiativeMessages
		SetInfoText("Enable NPC Initiative debugging messages.")
	elseIf optionID == oid_keymapNpcInitiativeHotkey
		SetInfoText("Checks right away for a nearby NPC who wants to talk to you. Works even when NPC Initiative is turned off, and ignores Min Time Between Checks. Approach on the Conversation Wheel does the same.")
	elseIf optionID == oid_npcInitiativeHotkeySkipsThreshold
		SetInfoText("Hotkey checks ignore the NPC Initiative Threshold set in Mantella's settings: the NPC the decision model rates most likely approaches, unless Nobody is its top answer. Only used with a decision model. \nDefault: Off")

	elseIf optionID == oid_npcEventEnabled
		SetInfoText("Every so often, NPCs near you act out a scene among themselves. Watch, walk away, or step in with the Mantella spell or hotkey. They may also call you over.")
	elseIf optionID == oid_npcEventFrequency
		SetInfoText("How often (in real minutes) a new scene is tried, while you're not in a conversation. \nDefault: 20")
	elseIf optionID == oid_npcEventHearingDistance
		SetInfoText("How far from you (in meters) NPCs can be to take part. If you haven't stepped in, the scene ends once you're this far from everyone in it. \nDefault: 20")
	elseIf optionID == oid_npcEventRequireLineOfSight
		SetInfoText("On: the NPCs only notice you if one of you can see the other. Off: they notice you whenever you're close and not sneaking. \nDefault: Off")
	elseIf optionID == oid_npcEventIncludeFollowers
		SetInfoText("Your followers can take part in scenes. A scene with a follower in it keeps going when you walk away. \nDefault: On")
	elseIf optionID == oid_npcEventMaxCandidates
		SetInfoText("How many of the nearest people are described in detail when the scene is made up. Others nearby are known by name only. \nDefault: 6")
	elseIf optionID == oid_showNpcEventMessages
		SetInfoText("Show NPC Event debug messages.")
	elseIf optionID == oid_keymapNpcEventHotkey
		SetInfoText("Starts a scene right away, even when NPC Event is off. Same as NPC Event on the Conversation Wheel.")
	elseIf optionID == oid_npcEventAskForHint
		SetInfoText("When you start a scene yourself, you're asked what should happen, e.g. 'a thief grabs her purse'. Leave it empty for a surprise. \nDefault: Off")

	elseIf optionID == oid_npcEventShowText
		SetInfoText("Shows what's happening in a message box before the NPCs act it out. \nDefault: On")
	elseIf optionID == oid_conversationEventShowText || optionID == oid_nearbyEventShowText || optionID == oid_randomEventShowText
		SetInfoText("Shows what happened in a message box, instead of just 'Something happened'. \nDefault: On")

	elseIf optionID == oid_conversationEventAskForHint || optionID == oid_nearbyEventAskForHint || optionID == oid_randomEventAskForHint
		SetInfoText("When you pick this event on the Conversation Wheel, you're asked what should happen, e.g. 'a thief grabs her purse'. Leave it empty for a surprise. \nDefault: Off")
	elseIf optionID == oid_nearbyEventMaxDescribed || optionID == oid_randomEventMaxDescribed
		SetInfoText("How many of the nearest people are described in detail when the event is made up. Others nearby are known by name only. Who the event can be about is set by Who Can Join on the Shout Mode page. \nDefault: 6")
	elseIf optionID == oid_nearbyEventIncludeFollowers || optionID == oid_randomEventIncludeFollowers
		SetInfoText("Your followers nearby can be part of the event. \nDefault: On")

	elseIf optionID == oid_showShoutMessages
		SetInfoText("A note on screen when someone joins the conversation, or can't join and why. \nDefault: Off")
	elseIf optionID == oid_showShoutCanJoinList
		SetInfoText("A note on screen listing who can join, shown each time that changes. \nDefault: Off")
	elseIf optionID == oid_shoutNearbyDistance
		SetInfoText("How far from you (in meters) people can be and still hear the conversation. NPCs know they're around, even those who can't join in. \nDefault: 20")
	elseIf optionID == oid_shoutNearbyRequireLineOfSight
		SetInfoText("On: only people in sight count as nearby (you see them, or they see you). Turns on joining's Must Be in Sight too. Off: anyone within Hearing Distance counts. \nDefault: Off")
	elseIf optionID == oid_shoutMaxListed
		SetInfoText("How many of the nearest people NPCs know are around. Those of them who can join can answer you, even from across the room if you call them by name. \nDefault: 30")
	elseIf optionID == oid_shoutJoinDistance
		SetInfoText("How far from you (in meters) people can be and still answer you or join in. Never more than Hearing Distance. \nDefault: 20")
	elseIf optionID == oid_shoutJoinRequireLineOfSight
		SetInfoText("On: people must also be in sight to join (you see them, or they see you). Off: anyone within Joining Distance can join. \nDefault: Off")
	elseIf optionID == oid_shoutMaxCandidates
		SetInfoText("How many of the nearest people who can join are known in detail, to pick the right one to answer. Others are known by name only. \nDefault: 6")
	elseIf optionID == oid_shoutIncludeFollowers
		SetInfoText("Your followers nearby can join in. Off: NPCs still know they're around, but they don't join. \nDefault: On")

    elseIf optionID == oid_playerCharacterDescription1	
		SetInfoText("The description of the player used in the prompt for the LLM. This is not a bio of the player. \nTry to only put things here that are obvious about your character when the NPC meets them. e.g.'A tall and broad Nord man with long red hair''")
    elseIf optionID == oid_playerCharacterDescription2	
		SetInfoText("Alternative description of the player. Used in the same way as the first description. Can potentially be used if a player can change their appearance.")
    elseIf optionID == oid_playerCharacterUsePlayerDescription2
		SetInfoText("If checked the alternative player description will be used, otherwise the default one is selected.")
    elseIf optionID == oid_playerCharacterVoicePlayerInput
		SetInfoText("If checked the input of the player will be spoken aloud.")
    elseIf optionID == oid_showWhatYouSaid
		SetInfoText("Shows what you said, spoken or typed, as a subtitle over your character. With Proofread What You Said on in Mantella.exe, it shows the proofread words.")
	elseIf optionID == oid_playerCharacterDescription1	
		SetInfoText("The TTS voice model to use when the player speaks.")
    elseIf optionID == oid_playerTrackingUsePCName	
		SetInfoText("Use the name of the player character when tracking events. Uses 'Player' otherwise.")
    elseIf optionID == oid_worldID	
		SetInfoText("Used to uniquely identify a world/save game/player-through. The unique world id is the name of the player character followed by this number.\nIf you are using the same player character name for different playthroughs you can change this number to differentiate them.")

    elseIf optionID == oid_playerTrackingOnItemAdded	
		SetInfoText("Tracks items picked up / acquired while a Mantella conversation is active.")
	elseIf optionID == oid_playerTrackingOnItemRemoved	
		SetInfoText("Tracks items dropped / removed while a Mantella conversation is active.")
	elseIf optionID == oid_playerTrackingOnSpellCast	
		SetInfoText("Tracks spells / shouts / effects casted while a Mantella conversation is active.")
	elseIf optionID == oid_playerTrackingOnHit	
		SetInfoText("Tracks damage taken (and the source of the damage) while a Mantella conversation is active.")
	elseIf optionID == oid_playerTrackingOnObjectEquipped	
		SetInfoText("Tracks items / spells / shouts equipped while a Mantella conversation is active.")
	elseIf optionID == oid_playerTrackingOnObjectEquipped	
		SetInfoText("Tracks items / spells / shouts unequipped while a Mantella conversation is active.")
	elseIf optionID == oid_playerTrackingOnPlayerBowShot	
		SetInfoText("Tracks if player shoots an arrow while a Mantella conversation is active.")
	elseIf optionID == oid_playerTrackingOnSit
		SetInfoText("Tracks furniture rested on while a Mantella conversation is active.")
	elseIf optionID == oid_playerTrackingOnGetUp
		SetInfoText("Tracks furniture stood up from while a Mantella conversation is active.")
	elseIf optionID == oid_playerTrackingAll	
		SetInfoText("Enable / disable all tracking options for the player.")

    elseIf optionID == oid_playerTrackingOnLocationChange	
		SetInfoText("Tracks location changes while a Mantella conversation is active.")
    elseIf optionID == oid_playerTrackingOnTimeChange	
		SetInfoText("Tracks time changes while a Mantella conversation is active.")
    elseIf optionID == oid_playerTrackingOnWeatherChange	
		SetInfoText("Tracks weather changes while a Mantella conversation is active.")
    elseIf optionID == oid_eventRepeatCooldown
		SetInfoText("How long (in seconds) before the exact same hit, spell cast or bow shot (by or on the player or a target) can be tracked again, so one that keeps repeating (eg a continuous spell hitting someone) does not flood the conversation. Other events are always tracked. \nDefault: 10")

    elseIf optionID == oid_playerEquipmentBody	
		SetInfoText("Describe item in the body slot (32) of the player to the LLM.")
	elseIf optionID == oid_playerEquipmentHead	
		SetInfoText("Describe item in the helmet/hair slot (31) of the player to the LLM.")
	elseIf optionID == oid_playerEquipmentHands	
		SetInfoText("Describe item in the hands slot (33) of the player to the LLM.")
	elseIf optionID == oid_playerEquipmentFeet	
		SetInfoText("Describe item in the feet slot (37) of the player to the LLM.")
	elseIf optionID == oid_playerEquipmentAmulet
		SetInfoText("Describe item in the amulet slot (35) of the player to the LLM.")
	elseIf optionID == oid_playerEquipmentRightHand
		SetInfoText("Describe item in the right hand of the player to the LLM.")
	elseIf optionID == oid_playerEquipmentLeftHand
		SetInfoText("Describe item in the left hand of the player to the LLM.")
	elseIf optionID == oid_playerEquipmentAll
		SetInfoText("Enable / disable all description options for the player.")

	
	elseIf optionID == oid_targetTrackingItemAddedToggle	
		SetInfoText("Tracks items picked up / acquired while a Mantella conversation is active.")
	elseIf optionID == oid_targetTrackingItemRemovedToggle	
		SetInfoText("Tracks items dropped / removed while a Mantella conversation is active.")
	elseIf optionID == oid_targetTrackingOnSpellCastToggle	
		SetInfoText("Tracks spells / shouts / effects casted while a Mantella conversation is active.")
	elseIf optionID == oid_targetTrackingOnHitToggle	
		SetInfoText("Tracks damage taken (and the source of the damage) while a Mantella conversation is active.")
	elseIf optionID == oid_targetTrackingOnCombatStateChangedToggle	
		SetInfoText("Tracks combat state changes while a Mantella conversation is active.")
	elseIf optionID == oid_targetTrackingOnObjectEquippedToggle	
		SetInfoText("Tracks items / spells / shouts equipped while a Mantella conversation is active.")
	elseIf optionID == oid_targetTrackingOnObjectUnequippedToggle	
		SetInfoText("Tracks items / spells / shouts unequipped while a Mantella conversation is active.")
	elseIf optionID == oid_targetTrackingOnSitToggle	
		SetInfoText("Tracks furniture rested on while a Mantella conversation is active.")
	elseIf optionID == oid_targetTrackingOnGetUpToggle	
		SetInfoText("Tracks furniture stood up from while a Mantella conversation is active.")
	elseIf optionID == oid_targetTrackingOnGetUpToggle	
		SetInfoText("Enable / disable all tracking options for the target.")
	elseIf optionID == oid_targetTrackingAngerStateToggle	
		SetInfoText("Tracks anger state of target (used to apply anger emotions to xVASynth output). Causes minor response delays.")

    elseIf optionID == oid_targetEquipmentBody	
		SetInfoText("Describe item in the body slot (32) of the target to the LLM.")
	elseIf optionID == oid_targetEquipmentHead	
		SetInfoText("Describe item in the helmet/hair slot (31) of the target to the LLM.")
	elseIf optionID == oid_targetEquipmentHands	
		SetInfoText("Describe item in the hands slot (33) of the target to the LLM.")
	elseIf optionID == oid_targetEquipmentFeet	
		SetInfoText("Describe item in the feet slot (37) of the target to the LLM.")
	elseIf optionID == oid_targetEquipmentAmulet
		SetInfoText("Describe item in the amulet slot (35) of the target to the LLM.")
	elseIf optionID == oid_targetEquipmentRightHand
		SetInfoText("Describe item in the right hand of the target to the LLM.")
	elseIf optionID == oid_targetEquipmentLeftHand
		SetInfoText("Describe item in the left hand of the target to the LLM.")
	elseIf optionID == oid_targetEquipmentAll
		SetInfoText("Enable / disable all description options for the target.")


	elseIf optionID == oid_AllowForNPCtoFollowToggle ;gia
		SetInfoText("NPCs can be convinced to follow (not tested over long playthroughs).")
	elseIf optionID == oid_NPCAngerToggle ;gia
		SetInfoText("NPCs can attack the player if provoked.")
	elseIf optionID == oid_NPCInventoryToggle
		SetInfoText("NPCs can open their inventory to share items.")
	elseIf optionID == oid_NPCPackageToggle
		SetInfoText("NPCs will stop to talk to you and will not engage in non-Mantella conversations.")
	elseIf optionID == oid_NPCWalkOverToggle
		SetInfoText("NPCs who join from across the room walk over to you first, then stop to talk. Needs NPCs Stop to Talk.")
	elseIf optionID == oid_enableVanillaDialogueAwareness
		SetInfoText("NPCs remember the scenes and dialogue-menu talk they hear in the game. Off: nothing new is remembered.")
	elseIf optionID == oid_vanillaDialogueNearbyOverhear
		SetInfoText("NPCs near a scene also remember what was said. Off: only the speaker and the person spoken to do.")
	elseIf optionID == oid_vanillaDialogueHearingDistance
		SetInfoText("How far away an NPC still hears a line. Also decides whether you count as there. Default: 20")

	; Below the options of the General page, where these two used to be: until the World Stories/Events page is opened once, a save still has their old numbers there
	elseIf optionID == oid_showStoryMessages
		SetInfoText("Shows a message every ten seconds while somebody in a story wants to talk to you or is waiting for you. If this is off, they still come and wait.\nDefault: On")
	elseIf optionID == oid_showStoryQuests
		SetInfoText("Every running story is a quest in your journal, with a line for each of its people. If you turn this off, the stories disappear from your journal, but they still go on.\nDefault: On")

	elseIf optionID == oid_debugNPCSelectMode
		SetInfoText("Allows the player to speak to any NPC by initiating a conversation then entering the actor RefID and actor name that the player wishes to speak to")
	elseif optionID == oid_httpPort
		SetInfoText("HTTP port for Mantella to call. If you need to change the default port, change it here and the port for MantellaSoftware's server in its config.ini. Default: 4999")
	EndIf
endEvent

bool Function IsNotProperlyInitialised()
    if(!PlayerAlias);Checks if the PlayerAlias is not asssigned. Should only happen when updating from an old version of Mantella where the Quest is still running        
        return true
    Else
        return false
    endif
EndFunction


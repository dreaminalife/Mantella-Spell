scriptName SKSE_HTTP hidden

function sendLocalhostHttpRequest(int typedDictionaryHandle, int port, string route, int timeout = 0) global native

function raiseOnHttpReplyReceived(int typedDictionaryHandle) global
    int handle = ModEvent.Create("SKSE_HTTP_OnHttpReplyReceived")
    if (handle)
        ModEvent.PushInt(handle, typedDictionaryHandle)
        ModEvent.Send(handle)
    endIf    
endFunction

function raiseOnHttpErrorReceived(int typedDictionaryHandle) global
    int handle = ModEvent.Create("SKSE_HTTP_OnHttpErrorReceived")
    if (handle)
        ModEvent.PushInt(handle, typedDictionaryHandle)
        ModEvent.Send(handle)
    endIf    
endFunction

; Dictionary

Int function createDictionary() global native
function clearAllDictionaries() global native

;/  Returns the value associated with the @key. If not, returns @default value
/;
String function getString(Int object, String key, String default="") global native
Int function getInt(Int object, String key, Int default=0) global native
Float function getFloat(Int object, String key, Float default=0.0) global native
Bool function getBool(Int object, String key, Bool default=false) global native
Int function getNestedDictionary(Int object, String key, Int default=0) global native
Int[] function getIntArray(Int object, String key) global native
Float[] function getFloatArray(Int object, String key) global native
String[] function getStringArray(Int object, String key) global native
Bool[] function getBoolArray(Int object, String key) global native
Int[] function getNestedDictionariesArray(Int object, String key) global native

;/  Inserts @key: @value pair. Replaces existing pair with the same @key
/;
Bool function setString(Int object, String key, String value) global native
function setInt(Int object, String key, Int value) global native
function setFloat(Int object, String key, Float value) global native
function setBool(Int object, String key, Bool value) global native
function setNestedDictionary(Int object, String key, Int value) global native
function setIntArray(Int object, String key, Int[] value) global native
function setFloatArray(Int object, String key, Float[] value) global native
Bool function setStringArray(Int object, String key, String[] value) global native
function setBoolArray(Int object, String key, Bool[] value) global native
function setNestedDictionariesArray(Int object, String key, Int[] value) global native

;/  Returns true, if the container has @key: value pair
/;
Bool function hasKey(Int object, String key) global native

;/  Returns type of the value associated with the @key.
    0 - no value, 1 - none, 2 - int, 3 - float, 4 - form, 5 - object, 6 - string
/;
Int function valueType(Int object, String key) global native

Function TakeScreenshot() global native
Function RenameScreenshot(String filename) global native
VoiceType Function GetVoiceType(Actor actor) global native
Function SetVoiceType(Actor actor, VoiceType voice) global native
VoiceType Function GetRaceDefaultVoiceType(Actor actor) global native
Function SetRaceDefaultVoiceType(Actor actor, VoiceType voice) global native

;/  The living actors within radius game units of center (0 for any distance), in the same interior or worldspace, without the
    player. Outdoors it also finds people in the neighbouring cells. Needs an SKSE_HTTP.dll that has it: check HasNearbyActors first
/;
Actor[] Function GetNearbyActors(ObjectReference center, Float radius) global native

;/  True when this SKSE_HTTP.dll has GetNearbyActors. An older one returns false, as the function is unknown to it
/;
Bool Function HasNearbyActors() global native

;/  The people near center who can join a conversation, nearest first, at most maxCount (1 to 30), in one call: people only (ActorTypeNPC),
    within radius game units, never in exclude, followers only with includeFollowers (following: the faction of Mantella's follow action),
    and with requireLineOfSight only those who see the player or whom the player sees. With busy false, the people free to talk (alive,
    awake, not hostile, not in a fight unless allowInCombat, not in a scene or the game's dialogue with the player). With busy true, the
    people who would be found but are in a scene or in the game's dialogue with the player. The same checks as MantellaActorChecks and
    MantellaShout, which in Papyrus waited for a frame each. Needs an SKSE_HTTP.dll that has it: check HasFindPeopleNearby first
/;
Actor[] Function FindPeopleNearby(ObjectReference center, Float radius, Bool allowInCombat, Bool includeFollowers, Faction following, Bool requireLineOfSight, FormList exclude, Int maxCount, Bool busy) global native

;/  True when this SKSE_HTTP.dll has FindPeopleNearby. An older one returns false, as the function is unknown to it
/;
Bool Function HasFindPeopleNearby() global native

;/  People's details, one call each instead of one or more a person, spell or worn item: every call from Papyrus waits for a frame.
    An older SKSE_HTTP.dll doesn't have them, and Papyrus gets an empty list or 0: each says how to tell
/;

;/  The names people are shown with (GetDisplayName), in the same order. As many as actors, so an empty list means an older DLL
/;
String[] Function GetDisplayNames(Actor[] actors) global native

;/  Their form ids (GetFormID), in the same order. As many as actors, so an empty list means an older DLL
/;
Int[] Function GetFormIDs(Actor[] actors) global native

;/  The spells actor can cast (as MantellaEquipmentDescriber.GetSpellListFromActor): their added spells first, then those of base,
    their GetActorBase(). Always maxCount places, the ones left over empty, so an empty list means an older DLL
/;
String[] Function GetCastableSpellNames(Actor actor, ActorBase base, Int maxCount) global native

;/  The names of what actor wears in each of slots (30 to 61, as GetEquippedArmorInSlot), then of the weapon in their right hand and
    in their left hand (GetEquippedWeapon). "" where there is nothing. Always slots + 2 places, so an empty list means an older DLL
/;
String[] Function GetEquippedNames(Actor actor, Int[] slots) global native

;/  MantellaConversation.IsAGhost in one call: 2 if a ghost, 1 if not, 0 from an older DLL
/;
Int Function GhostCheck(Actor actor) global native

;/  The number people of the same name get in a conversation (MantellaConversation.AddActors): how many people in list are shown with
    the same name as actor, actor included. At least 1, so 0 means an older DLL
/;
Int Function CountSameName(FormList list, Actor actor) global native

;/  MantellaShout.WhyCantJoinWith for the people the Game Master picked, in one call: 1 for each who can join, 2 for each who can't.
    Measured from the player, radius in game units, never someone in exclude. Why someone can't is left to WhyCantJoin. As many as
    people, so an empty list means an older DLL
/;
Int[] Function CheckCanJoin(Actor[] people, Float radius, Bool allowInCombat, Bool includeFollowers, Faction following, Bool requireLineOfSight, FormList exclude) global native
; The plain values of someone's actor settings, written into handle under keys (MantellaConversation.FullBasicsKeys), in one call.
; With 16 keys, also the race, the relationship rank with the player, the voice type and whether they fight the player: then 2 when done.
; 1 when done with 12 keys; 0 from an older SKSE_HTTP.dll, which doesn't have it, or takes only 12 keys
Int Function FillActorBasics(Int handle, String[] keys, Actor actor, ActorBase base, ActorBase builtFrom, Faction participants) global native

; Several people's actor settings in one call (MantellaConversation.BuildActorSettings): for each, a new dictionary with the plain values
; (FillActorBasics, 16 keys), and under equipmentKeys[7] what they wear and hold (armorSlots under equipmentKeys[0] to [4], the right and
; left hand under [5] and [6], where tracking says so: the 7 options for NPCs, then the 7 for the player) and, but for the player, the spells
; they can cast under equipmentKeys[8] (spellCap places). 0 for someone leveled, or an empty place: Papyrus builds them. As many as people;
; an empty list from an older SKSE_HTTP.dll, which doesn't have it
Int[] Function BuildActorsDetails(Actor[] people, String[] basicsKeys, Faction participants, Int[] armorSlots, String[] equipmentKeys, Bool[] tracking, Int spellCap) global native
; Whether each person is in a fight, written under key into their actor settings (handles[i] is people[i]'s), in one call.
; 1 when done; 0 from an older SKSE_HTTP.dll, which doesn't have it
Int Function SetInCombatFlags(Int[] handles, Form[] people, String key) global native
; The people nearby for NPC actions, in one call: a dictionary for each with their name and their distance from `from` in meters, set as
; an array in handle if there is anyone. keys: the array, the name, the distance. 1 when done; 0 from an older SKSE_HTTP.dll
Int Function FillNearbyForActions(Int handle, String[] keys, Actor[] people, ObjectReference from) global native
; Outdoors, the weather (keys[0], with its form ID as text under keys[1] and Weather.GetClassification under keys[2]), and the hour of
; the day under keys[3], written into handle in one call. An empty keys[0] leaves out the weather, an empty keys[3] the hour. A 5th key,
; if not empty, gets the whole days passed in the game (an SKSE_HTTP.dll from before it returns 0 for 5 keys).
; 1 when done; 0 from an older SKSE_HTTP.dll
Int Function FillWeatherAndHour(Int handle, String[] keys, Actor player) global native
; MantellaActorChecks.UnavailableReason for each of people, in one call, as a number each (MantellaActorChecks.ReasonFromCode): 1 free
; to talk, 2 gone, 3 the player, 4 disabled, 5 dead, 6 unconscious, 7 bleeding out, 8 hostile to the player, 9 in combat (only without
; allowInCombat), 10 asleep, 11 in a scene, 12 in game dialogue with the player. As many as people, so an empty list means an older DLL
Int[] Function GetUnavailableReasons(Actor[] people, Bool allowInCombat) global native
; from.GetDistance(person) for each of people, in one call. The largest float for an empty place or someone in another interior or
; worldspace. As many as people, so an empty list means an older DLL
Float[] Function GetDistancesTo(ObjectReference from, Actor[] people) global native

scriptname MantellaQuestChecks hidden

; Functions of the MantellaQuestChecks SKSE plugin (MantellaQuestChecks.dll), which answers the checks behind quest tags.
; Check that the plugin is loaded (MantellaRepository.IsQuestChecksInstalled) before calling them.

; Keeps the check list MantellaSoftware sent, until the next one. The arrays are parallel, one entry per check:
; the game's condition function, what it runs on ("" for the player), and its first and second values
bool function SetCheckList(string version, string[] functions, string[] references, string[] params1, string[] params2) global native
; The version of the list the plugin holds, or "" when it has none
string function GetListVersion() global native
; Answers every check on the list, in about one frame
float[] function Evaluate() global native
; For World Stories: what the game knows about these people, wherever they are, in one call. The arrays are parallel: a name, and the last
; six digits of the base and the reference FormID ("" if not known). One text per person, "flags|reference id|name in this game", with these
; flags added up: 1 exists, 2 dead, 4 a child, 8 following the player (also with Mantella's follow action, whose faction is following),
; 16 in memory right now, 32 disabled (only known with 16). Nothing with a MantellaQuestChecks.dll older than 1.1.0
string[] function AskAboutPeople(string[] names, string[] baseIds, string[] refIds, Faction following) global native
; For World Stories: which of these people (as for AskAboutPeople) can walk up to the player now, in the same order. They live in the town,
; village or settlement the player is in, are at most maxDistance game units away (0 for any distance), and don't follow the player.
; Nobody in a dungeon or in open country. For nobody, the game may hand back no array at all. Whether they are free to talk isn't checked.
; Not in a MantellaQuestChecks.dll older than 1.2.0 (MantellaRepository.CanStoryPeopleCome)
Actor[] function FindWhoCanCome(string[] names, string[] baseIds, string[] refIds, Faction following, float maxDistance) global native

; For meeting people at a place. Not in a MantellaQuestChecks.dll older than 1.3.0. A spot is four numbers: x, y, z and the way to face in
; degrees. A place is named by its ID, such as "Skyrim.esm:01605E", which is the same in every game.

; The people themselves (as for AskAboutPeople), wherever they are, in the same order. None for those who aren't in memory
Actor[] function FindPeople(string[] names, string[] baseIds, string[] refIds) global native
; Every indoor place with a name and a door, as "id|name|hold|town". Hold and town are empty if the game doesn't say
string[] function ListPlaces() global native
; The door inside of the place, and the spot where somebody stands who has just come through it. Also while the place isn't loaded
ObjectReference function FindPlaceDoor(string place) global native
float[] function FindArrivalSpot(string place) global native
; Spots next to each other for people who wait: in front of the door, facing it, on ground where people can walk. Fewer than count if there
; is no more room, and none while the place isn't loaded
float[] function FindStandingSpots(string place, int count) global native
; A spot near the player from which somebody can walk up to them, and where the player doesn't see them appear. Empty if there is none
float[] function FindHiddenSpot() global native
; Changes the text of a line in the journal. It isn't kept in saves, so it has to be done again after the game has started
bool function SetObjectiveText(Quest questWithObjective, int objective, string text) global native

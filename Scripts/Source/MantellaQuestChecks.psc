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

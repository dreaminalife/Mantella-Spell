scriptName MantellaSubtitles hidden

; the next time the given topic would be spoken by the given speaker, replace
; its subtitle with the given subtitle
Bool function SetInjectTopicAndSubtitleForSpeaker(Actor speaker, Topic topic, String subtitle) global native
; shows a "custom" subtitle line spoken by a given speaker, for the amount of
; time specified
Bool function AddTopicAndSubtitleForSpeaker(Actor speaker, String subtitle, int ms_to_show) global native

; Voice checks, while Mantella.exe's Voices log is at Full: for each Mantella line, the voice files the game sees, the voice file it
; picked, whether its sound plays and when the line began and ended. Switched off, nothing is checked. Returns true; an older DLL
; without these functions gives false (and an error in the Papyrus log)
Bool function SetLineChecksOn(Bool isOn) global native
; The reports of the lines that finished since the last call, oldest first
String[] function TakeLineReports() global native
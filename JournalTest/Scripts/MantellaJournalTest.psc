Scriptname MantellaJournalTest extends Quest
{In-game test for the stories in the journal, started from the console with: startquest MantellaJournalTest
It finds out what part 5 of world-stories-next-doc.md depends on. The first version tried stories under Miscellaneous, and the second one as
normal quests: their names, selecting them, the arrows, lines that are ticked off, and the end of a story. This one tries whether a story can
have a text of its own, and in which order its people are listed. Two quests stand for two stories. They have no script of their own.
The text of their stages is only <Alias=Text>, which the game replaces with the name of the thing in this alias. For the first story, the
script gives the name to the kind of thing, and for the second one, only to the single thing.
What only the player can see, it asks in a message box. Everything is written to
SKSE\Plugins\StorageUtilData\MantellaJournalTest_results.txt}

string Function PLUGIN() global
    return "MantellaJournalTest.esp"
EndFunction
string Function RESULTS() global
    return "Data/SKSE/Plugins/StorageUtilData/MantellaJournalTest_results.txt"
EndFunction

; As in build_journal_test.py
int Function FIRST_PERSON() global
    return 1
EndFunction
int Function FIRST_LINE() global
    return 10
EndFunction
int Function TEXT_ALIAS() global
    return 6
EndFunction

string Function TITLE_LUTE() global
    return "Idolaf and the Stolen Lute"
EndFunction
string Function TITLE_DEBT() global
    return "A Debt in Riften"
EndFunction

string Function TEXT_LUTE() global
    return "Idolaf Battle-Born came home last night and found that the lute of his grandfather was gone from the chest next to his bed, although the lock was not broken. This morning in the market of Whiterun, he saw Brenuin with a lute that looks just like it, and Ysolda was standing next to him, counting her coins."
EndFunction
string Function TEXT_DEBT() global
    return "Keerava found a letter under the door of the Bee and Barb this morning. It says that Talen-Jei owes somebody four hundred septims, and that they will come for the money before the end of the week. Haelga saw who brought it."
EndFunction
string Function TEXT_LONG() global ; Longer than the longest one that the AI wrote in our tests, which had 546 letters
    return "THIS IS THE NEW TEXT. Idolaf Battle-Born came home last night and found that the lute of his grandfather was gone from the chest next to his bed, although the lock was not broken. This morning in the market of Whiterun, he saw Brenuin with a lute that looks just like it, and Ysolda was standing next to him, counting her coins. When Idolaf walked up to them, Brenuin hid the lute under his coat and said that he had won it in a game of cards at the Bannered Mare. Ysolda said nothing at all, but she put her coins away very quickly, and half of the market had already stopped to listen to the three of them. THE END"
EndFunction

bool _hasBegun = false
Quest _lute
Quest _debt

; Also runs once when the game first sees this add-on, without the quest being started. OnUpdate tells the two apart
Event OnInit()
    _hasBegun = false
    RegisterForSingleUpdate(0.5)
EndEvent

Event OnUpdate()
    if IsStarting()
        RegisterForSingleUpdate(0.5)
    elseIf IsRunning() && !_hasBegun
        _hasBegun = true
        Run()
        Stop()
    endIf
EndEvent

Function Run()
    if !CanRun()
        Ask(7)
        return
    elseIf Ask(0) != 0
        return
    endIf
    WriteLine("")
    WriteLine("=== The test begins, version 0.3, the text and the order. MantellaQuestChecks " + SKSE.GetPluginVersion("MantellaQuestChecks"))
    Actor idolaf = Game.GetFormFromFile(0x0001A689, "Skyrim.esm") as Actor
    Actor brenuin = Game.GetFormFromFile(0x0002C90F, "Skyrim.esm") as Actor
    Actor ysolda = Game.GetFormFromFile(0x0001A69A, "Skyrim.esm") as Actor
    Actor keerava = Game.GetFormFromFile(0x00019DC8, "Skyrim.esm") as Actor
    Actor talenJei = Game.GetFormFromFile(0x00019DC9, "Skyrim.esm") as Actor
    Actor haelga = Game.GetFormFromFile(0x00019DDA, "Skyrim.esm") as Actor
    _lute = Game.GetFormFromFile(0x801, PLUGIN()) as Quest
    _debt = Game.GetFormFromFile(0x802, PLUGIN()) as Quest
    if !IsAlive(idolaf) || !IsAlive(brenuin) || !IsAlive(ysolda) || !IsAlive(keerava) || !IsAlive(talenJei) || !IsAlive(haelga) || !Begin(_lute, TITLE_LUTE()) || !Begin(_debt, TITLE_DEBT())
        WriteLine("STOP somebody is missing, or a quest didn't start: " + idolaf + ", " + brenuin + ", " + ysolda + ", " + keerava + ", " + talenJei + ", " + haelga + ", " + _lute + ", " + _debt)
        Ask(7)
        return
    endIf

    ; The first story: the kind of thing gets the text as its name. The lines appear from the first person to the last
    Form luteText = Game.GetFormFromFile(0x803, PLUGIN())
    luteText.SetName(TEXT_LUTE())
    ObjectReference luteThing = PutText(_lute, luteText)
    WriteText("the lute", _lute, luteThing)
    ShowPerson(_lute, 0, idolaf)
    ShowPerson(_lute, 1, brenuin)
    ShowPerson(_lute, 2, ysolda)
    ; The second story: only the single thing gets it. The lines appear from the last person to the first
    ObjectReference debtThing = PlaceThing(Game.GetFormFromFile(0x804, PLUGIN()))
    WriteLine("The name of the single thing could be changed: " + debtThing.SetDisplayName(TEXT_DEBT(), true))
    FillText(_debt, debtThing)
    WriteText("the debt", _debt, debtThing)
    ShowPerson(_debt, 2, haelga)
    ShowPerson(_debt, 1, talenJei)
    ShowPerson(_debt, 0, keerava)
    Utility.Wait(8.0)

    Tell("Open your journal and look at " + TITLE_LUTE() + ".\n\nIt should have a text that begins with: Idolaf Battle-Born came home last night. It should end with: counting her coins.\n\nAlso remember in which order the three people are listed below it. Then close the journal.")
    WaitForJournal()
    WriteLine("PLAYER text of the lute: answer " + AskAfterLooking(1, 4))
    WriteLine("PLAYER order of the lute: answer " + AskAfterLooking(3, 3))
    Tell("Open your journal again and look at " + TITLE_DEBT() + ".\n\nIt should have a text that begins with: Keerava found a letter. It should end with: Haelga saw who brought it.\n\nAlso remember the order of the three people. Then close the journal.")
    WaitForJournal()
    WriteLine("PLAYER text of the debt: answer " + AskAfterLooking(2, 4))
    WriteLine("PLAYER order of the debt: answer " + AskAfterLooking(4, 3))

    ; The text changes later, and is very long
    luteText.SetName(TEXT_LONG())
    WriteText("the new lute", _lute, luteThing)
    Tell("The text of " + TITLE_LUTE() + " has just been changed.\n\nOpen your journal. The text should now begin with: THIS IS THE NEW TEXT. It should end with: THE END. You may have to scroll down. Then close the journal.")
    WaitForJournal()
    int answer = AskAfterLooking(5, 4)
    WriteLine("PLAYER new text: answer " + answer)
    if answer > 1 ; Perhaps the journal only reads it when a stage is set
        WriteLine("The second stage is set: " + _lute.SetStage(20))
        Tell("Please look once more at the text of " + TITLE_LUTE() + ". It should now begin with: THIS IS THE NEW TEXT. Then close the journal.")
        WaitForJournal()
        WriteLine("PLAYER new text after the second stage: answer " + AskAfterLooking(5, 4))
    endIf
    WriteLine("=== The test is done")
    Ask(6)
EndFunction


; ----------------------------------------------------------------- the stories

; Starts the quest of a story, and gives it the title as its name
bool Function Begin(Quest story, string title)
    if !story
        return false
    endIf
    story.Start()
    float waited = 0.0
    while !story.IsRunning() && waited < 5.0
        Utility.Wait(0.2)
        waited += 0.2
    endWhile
    story.SetName(title)
    WriteLine("The name of the quest: " + story.GetName())
    return story.IsRunning()
EndFunction

; The line of one person, who has this place in the story
Function ShowPerson(Quest story, int i, Actor person)
    int line = FIRST_LINE() + i
    (story.GetAlias(FIRST_PERSON() + i) as ReferenceAlias).ForceRefTo(person)
    string words = "Talk to " + person.GetDisplayName()
    if !MantellaQuestChecks.SetObjectiveText(story, line, words)
        WriteLine("FAIL the line " + line + " couldn't be written: " + words)
    endIf
    story.SetObjectiveDisplayed(line, true, true)
EndFunction

; A thing that nobody ever sees
ObjectReference Function PlaceThing(Form kind)
    return Game.GetPlayer().PlaceAtMe(kind, 1, true, true)
EndFunction

; The text in the journal is the name of this thing
ObjectReference Function PutText(Quest story, Form kind)
    ObjectReference thing = PlaceThing(kind)
    FillText(story, thing)
    return thing
EndFunction

Function FillText(Quest story, ObjectReference thing)
    (story.GetAlias(TEXT_ALIAS()) as ReferenceAlias).ForceRefTo(thing)
    WriteLine("The stage is set: " + story.SetStage(10))
EndFunction

Function WriteText(string label, Quest story, ObjectReference thing)
    ObjectReference inAlias = (story.GetAlias(TEXT_ALIAS()) as ReferenceAlias).GetReference()
    WriteLine("TEXT of " + label + ": in the alias " + (inAlias == thing) + ", stage " + story.GetStage() + ", length " + StringUtil.GetLength(thing.GetDisplayName()))
EndFunction

bool Function IsAlive(Actor person)
    return person && !person.IsDead() && !person.IsDisabled()
EndFunction


; ----------------------------------------------------------------- helpers

bool Function CanRun() global
    bool hasMantella = Game.GetFormFromFile(0x0022344E, "Mantella.esp") != None
    return hasMantella && PapyrusUtil.GetVersion() > 0 && SKSE.GetPluginVersion("MantellaQuestChecks") >= 16973824 ; 1.3.0
EndFunction

int Function Ask(int question) global
    return (Game.GetFormFromFile(0x810 + question, PLUGIN()) as Message).Show()
EndFunction

; Tells the player what to do, and goes on once they have closed the box: Utility.Wait stands still while it is open
Function Tell(string text)
    Debug.MessageBox(text)
    Utility.Wait(1.0)
EndFunction

; Until the player has opened the journal and closed it again. After three minutes, it goes on anyway
Function WaitForJournal()
    float waited = 0.0
    while !UI.IsMenuOpen("Journal Menu") && waited < 180.0
        Utility.WaitMenuMode(0.2)
        waited += 0.2
    endWhile
    while UI.IsMenuOpen("Journal Menu")
        Utility.WaitMenuMode(0.2)
    endWhile
    Utility.Wait(2.0)
EndFunction

; Asks again a little later as long as the player wants to look first, which is the answer with this number
int Function AskAfterLooking(int question, int lookFirst)
    int answer = Ask(question)
    while answer == lookFirst
        Debug.Notification("The question comes back in 15 seconds")
        Utility.Wait(15.0)
        answer = Ask(question)
    endWhile
    return answer
EndFunction

Function WriteLine(string text) global
    if !MiscUtil.WriteToFile(RESULTS(), text + "\n", true, false)
        Debug.Notification("Mantella journal test: couldn't write its results")
    endIf
EndFunction

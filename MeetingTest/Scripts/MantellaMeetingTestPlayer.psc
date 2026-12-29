Scriptname MantellaMeetingTestPlayer extends ReferenceAlias
{Tells the test that a save has been loaded}

Event OnPlayerLoadGame()
    (GetOwningQuest() as MantellaMeetingTest).OnLoaded()
EndEvent

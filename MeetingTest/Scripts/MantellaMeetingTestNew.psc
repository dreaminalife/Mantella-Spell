Scriptname MantellaMeetingTestNew extends Quest
{How many people can be brought in a new playthrough: startquest MantellaMeetingTestNew. Only counts, and changes nothing}

; Also runs once when the game first sees this add-on, without the quest being started. OnUpdate tells the two apart
Event OnInit()
    RegisterForSingleUpdate(0.5)
EndEvent

Event OnUpdate()
    if IsStarting()
        RegisterForSingleUpdate(0.5)
        return
    elseIf !IsRunning()
        return
    endIf
    if !MantellaMeetingTest.CanRun()
        MantellaMeetingTest.Ask(7)
    else
        MantellaMeetingTest.WriteLine("")
        MantellaMeetingTest.WriteLine("=== A new playthrough")
        MantellaMeetingTest.CountPeople("new-playthrough")
        MantellaMeetingTest.Ask(8)
    endIf
    Stop()
EndEvent

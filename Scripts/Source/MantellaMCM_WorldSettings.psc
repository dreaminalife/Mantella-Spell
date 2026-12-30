Scriptname MantellaMCM_WorldSettings  Hidden
{The World Stories/Events page. Everything that only Mantella uses is on the World tab of its settings}

function Render(MantellaMCM mcm, MantellaRepository Repository) global
    mcm.SetCursorFillMode(mcm.TOP_TO_BOTTOM)
    LeftColumn(mcm, Repository)
endfunction

function LeftColumn(MantellaMCM mcm, MantellaRepository Repository) global
    mcm.AddHeaderOption("World Stories")
    mcm.oid_showStoryMessages = mcm.AddToggleOption("Show Story Messages", !repository.hideStoryMessages)
    mcm.oid_showStoryQuests = mcm.AddToggleOption("Show Stories in the Journal", !repository.hideStoryQuests)
    mcm.AddEmptyOption()
    mcm.AddTextOption("More options, also for World Events:", "", mcm.OPTION_FLAG_DISABLED)
    mcm.AddTextOption("Mantella's settings, World tab.", "", mcm.OPTION_FLAG_DISABLED)
endfunction

function OptionUpdate(MantellaMCM mcm, int optionID, MantellaRepository Repository) global
    if optionID == mcm.oid_showStoryMessages
        repository.hideStoryMessages =! repository.hideStoryMessages
        mcm.SetToggleOptionValue(optionID, !repository.hideStoryMessages)
    elseIf optionID == mcm.oid_showStoryQuests
        repository.hideStoryQuests =! repository.hideStoryQuests
        mcm.SetToggleOptionValue(optionID, !repository.hideStoryQuests)
        MantellaStoryJournal journal = MantellaStoryJournal.Get()
        if journal
            journal.OnSwitched()
        endIf
    endif
endfunction

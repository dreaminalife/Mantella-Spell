Scriptname MantellaMCM_ShoutSettings  Hidden
{The Shout Mode page. Shout itself is switched on and off from the Conversation Wheel}

function Render(MantellaMCM mcm, MantellaRepository Repository) global
    mcm.SetCursorFillMode(mcm.TOP_TO_BOTTOM)
    LeftColumn(mcm, Repository)
    mcm.SetCursorPosition(1)
    RightColumn(mcm, Repository)
endfunction

; Who Is Nearby: who the NPCs know is around. Who Can Join (right) picks from them
function LeftColumn(MantellaMCM mcm, MantellaRepository Repository) global
    mcm.AddHeaderOption("Who Is Nearby")
    mcm.oid_shoutNearbyDistance = mcm.AddSliderOption("Hearing Distance (m)", MantellaShout.NearbyDistance(repository))
    mcm.oid_shoutNearbyRequireLineOfSight = mcm.AddToggleOption("Must Be in Sight", repository.shoutNearbyRequireLineOfSight)
    mcm.oid_shoutMaxListed = mcm.AddSliderOption("Most People Listed", repository.shoutMaxListed)
    mcm.AddEmptyOption()
    ; Most People in Conversation, People Who Must Answer a Group Line and Newcomers Remember moved to Mantella, as only Mantella uses them
    mcm.AddTextOption("More Shout options: Mantella's settings,", "", mcm.OPTION_FLAG_DISABLED)
    mcm.AddTextOption("Conversation page.", "", mcm.OPTION_FLAG_DISABLED)
endfunction

; Who Can Join: of the people nearby, who can answer or join in. Stored under the names the settings had before they were split
function RightColumn(MantellaMCM mcm, MantellaRepository Repository) global
    mcm.AddHeaderOption("Who Can Join")
    mcm.oid_shoutJoinDistance = mcm.AddSliderOption("Joining Distance (m)", MantellaShout.JoinDistance(repository))
    mcm.oid_shoutJoinRequireLineOfSight = mcm.AddToggleOption("Must Be in Sight", MantellaShout.JoinRequiresSight(repository))
    mcm.oid_shoutIncludeFollowers = mcm.AddToggleOption("Include Followers", !repository.shoutExcludeFollowers)
    mcm.oid_shoutMaxCandidates = mcm.AddSliderOption("Most People Described", repository.shoutMaxCandidates)
    mcm.oid_showShoutCanJoinList = mcm.AddToggleOption("Show Who Can Join", repository.showShoutCanJoinList)
    mcm.oid_showShoutMessages = mcm.AddToggleOption("Show Who Joins", repository.showShoutMessages)
    ; Nearby and Random Events (Events page) find the people they can be about with these too: those people join
    mcm.AddTextOption("Also decides who Nearby and Random", "", mcm.OPTION_FLAG_DISABLED)
    mcm.AddTextOption("Events can be about.", "", mcm.OPTION_FLAG_DISABLED)
endfunction

function SliderOptionOpen(MantellaMCM mcm, int optionID, MantellaRepository Repository) global
    if optionID == mcm.oid_shoutNearbyDistance
        mcm.SetSliderDialogStartValue(MantellaShout.NearbyDistance(repository))
        mcm.SetSliderDialogDefaultValue(20)
        mcm.SetSliderDialogRange(5, 100)
        mcm.SetSliderDialogInterval(1)
    elseIf optionID == mcm.oid_shoutJoinDistance
        ; Never past Hearing Distance: only people nearby can join
        float most = MantellaShout.NearbyDistance(repository)
        float defaultValue = 20.0
        if defaultValue > most
            defaultValue = most
        endIf
        mcm.SetSliderDialogStartValue(MantellaShout.JoinDistance(repository))
        mcm.SetSliderDialogDefaultValue(defaultValue)
        mcm.SetSliderDialogRange(5, most)
        mcm.SetSliderDialogInterval(1)
    elseIf optionID == mcm.oid_shoutMaxCandidates
        mcm.SetSliderDialogStartValue(repository.shoutMaxCandidates)
        mcm.SetSliderDialogDefaultValue(6)
        mcm.SetSliderDialogRange(0, 10)
        mcm.SetSliderDialogInterval(1)
    elseIf optionID == mcm.oid_shoutMaxListed
        mcm.SetSliderDialogStartValue(repository.shoutMaxListed)
        mcm.SetSliderDialogDefaultValue(30)
        mcm.SetSliderDialogRange(1, 30)
        mcm.SetSliderDialogInterval(1)
    endif
endfunction

function SliderOptionAccept(MantellaMCM mcm, int optionID, float value, MantellaRepository Repository) global
    mcm.SetSliderOptionValue(optionId, value)
    If optionId == mcm.oid_shoutNearbyDistance
        Repository.shoutNearbyDistance = value
        if Repository.shoutHearingDistance > value ; Joining Distance comes down with it, so the page shows what is used
            Repository.shoutHearingDistance = value
            mcm.SetSliderOptionValue(mcm.oid_shoutJoinDistance, value)
        endIf
    elseIf optionId == mcm.oid_shoutJoinDistance
        Repository.shoutHearingDistance = value
    elseIf optionId == mcm.oid_shoutMaxCandidates
        Repository.shoutMaxCandidates = value as int
    elseIf optionId == mcm.oid_shoutMaxListed
        Repository.shoutMaxListed = value as int
    EndIf
endfunction

function OptionUpdate(MantellaMCM mcm, int optionID, MantellaRepository Repository) global
    if optionID == mcm.oid_shoutNearbyRequireLineOfSight
        ; Only people nearby can join, so joining needs sight too while this is on
        Repository.shoutNearbyRequireLineOfSight = !Repository.shoutNearbyRequireLineOfSight
        mcm.SetToggleOptionValue(optionID, Repository.shoutNearbyRequireLineOfSight)
        if Repository.shoutNearbyRequireLineOfSight
            Repository.shoutRequireLineOfSight = true
        endIf
        mcm.SetToggleOptionValue(mcm.oid_shoutJoinRequireLineOfSight, MantellaShout.JoinRequiresSight(repository))
    elseIf optionID == mcm.oid_shoutJoinRequireLineOfSight
        ; Turned off while Who Is Nearby needs sight: that goes off too, or joining would still need it
        Repository.shoutRequireLineOfSight = !MantellaShout.JoinRequiresSight(repository)
        if !Repository.shoutRequireLineOfSight && Repository.shoutNearbyRequireLineOfSight
            Repository.shoutNearbyRequireLineOfSight = false
            mcm.SetToggleOptionValue(mcm.oid_shoutNearbyRequireLineOfSight, false)
        endIf
        mcm.SetToggleOptionValue(optionID, Repository.shoutRequireLineOfSight)
    elseIf optionID == mcm.oid_shoutIncludeFollowers
        Repository.shoutExcludeFollowers =! Repository.shoutExcludeFollowers
        mcm.SetToggleOptionValue(optionID, !Repository.shoutExcludeFollowers)
    elseIf optionID == mcm.oid_showShoutMessages
        Repository.showShoutMessages =! Repository.showShoutMessages
        mcm.SetToggleOptionValue(optionID, Repository.showShoutMessages)
    elseIf optionID == mcm.oid_showShoutCanJoinList
        Repository.showShoutCanJoinList =! Repository.showShoutCanJoinList
        mcm.SetToggleOptionValue(optionID, Repository.showShoutCanJoinList)
    endif
endfunction

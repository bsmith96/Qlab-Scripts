use scripting additions

--------------------------------------------------------------------------------
-- 📄 Script metadata
--------------------------------------------------------------------------------
property SCRIPT_VERSION : "1.3.4"
property SCRIPT_DESCRIPTION : "Selects show cue lists or cast members and updates control cue targets."
property SEPARATE_PROCESS : true
property SCRIPT_AUTHOR : "Antonio Nunes"
property URL : "https://github.com/antoniondc/Qlab-Scripts"
property QLAB_COMPATIBILITY : "4"
property REQUIRES_PERMISSIONS : "Automation (QLab)"
property DEPENDENCIES : "Applescript Utilities.scpt 1.23.1+, ShowCuePicker (list input)"

-- Previous macOS annotation: "10.14.6+" -- Compatibility target; not runtime-tested
-- Previous QLab annotation: "4.7+" -- Compatibility target; not runtime-tested

--------------------------------------------------------------------------------
-- Configuration
--------------------------------------------------------------------------------
-- Defaults supplied by Applescript Utilities: B / PROMPT.
-- Recall scripts may override both globals before loading this script.
global SHOW_SEL_MODE, RUN_MODE_DEFAULT, SHOW_CUE_INPUT_MODE, SHOW_EXCLUDED_LISTS, utils
property SCRIPT_FILES_LIST_NAME : "Script Files"
property SHOW_SELECT_GROUP_NAME : "Show Select"
property CHARACTER_GROUP_NAME : "Character"
property CAST_GROUP_NAME : "Cast"
property CURRENT_CAST_GROUP_NUMBER : "CAST.Current"
property CURRENT_CAST_GROUP_NAME : "Current Cast"
property STATUS_NUMBER_PREFIX : "Character|"

-- Target cues need another control as their target, not a media cue.
property CONTROL_TYPES : {"Fade", "Start", "Stop", "Devamp", "Pause", "Load", "Reset", "GoTo", "Arm", "Disarm"}
property MEDIA_TYPES : {"Audio", "Video", "Mic", "Mic Group", "Camera", "Network", "Text", "Light"}

--------------------------------------------------------------------------------
-- Entry point
--------------------------------------------------------------------------------
global EDIT_ONLY, QS_CONTEXT, QS_WORKSPACE, QS_LIBRARY
on run
	set modeUtils to my loadQLabUtilities()
	set QS_LIBRARY to modeUtils
	set QS_CONTEXT to modeUtils's beginExecution(4, true, false)
	if QS_CONTEXT is missing value then return
	set QS_WORKSPACE to item 3 of QS_CONTEXT

	try
		set utils to modeUtils
		modeUtils's initDialogFocus(true)
		modeUtils's initShowSelectionConfig()
		try
			set showMode to SHOW_SEL_MODE
			set requestedRunMode to RUN_MODE_DEFAULT
		on error
			error "Update Applescript Utilities.scpt to version 1.23.1 or later."
		end try
		if showMode is not in {"A", "B"} then error "Invalid SHOW_SEL_MODE. Use A or B."
		set runMode to my resolveRunMode(showMode, requestedRunMode)
		if runMode is missing value then return
		
		tell application id "com.figure53.QLab.4"
			if (count of workspaces) is 0 then error "No workspace is open."
			set ws to QS_WORKSPACE
		end tell
		
		if showMode is "A" then
			my selectCueList(ws, runMode)
		else
			set scriptList to my findNamedCue(ws, SCRIPT_FILES_LIST_NAME, "Cue List")
			set showGroup to my findNamedCue(scriptList, SHOW_SELECT_GROUP_NAME, "Group")
			set charGroup to my findNamedCue(showGroup, CHARACTER_GROUP_NAME, "Group")
			set castGroup to my findNamedCue(showGroup, CAST_GROUP_NAME, "Group")
			if runMode is "ADD" then
				my addEntry(ws, scriptList, charGroup, castGroup)
			else
				my selectCast(ws, scriptList, showGroup, charGroup, castGroup, runMode)
			end if
		end if
	on error errMsg number errNum
		if errNum is -128 then error number -128
		QS_LIBRARY's uiCastError(errMsg)
	end try
end run

on resolveRunMode(showMode, requestedRunMode)
	ignoring case
		if requestedRunMode is "AUTO" then return "AUTO"
		if requestedRunMode is "MANUAL" then return "MANUAL"
		if requestedRunMode is "ADD" then
			if showMode is "A" then error "ADD is only available in Show Selection Mode B."
			return "ADD"
		end if
		if requestedRunMode is not in {"", "PROMPT"} then error "Invalid RUN_MODE_DEFAULT. Use AUTO, MANUAL, ADD or PROMPT."
	end ignoring
	if showMode is "A" then return my chooseItem({"AUTO", "MANUAL"}, "Select run mode:", "MANUAL")
	return my chooseItem({"AUTO", "MANUAL", "ADD"}, "Select run mode:", "MANUAL")
end resolveRunMode

on loadQLabUtilities()
	global QS_LINK_LIBRARY
	set linkedLib to missing value
	try
		set linkedLib to QS_LINK_LIBRARY
	end try
	if linkedLib is not missing value then
		linkedLib's requireLibraryVersion("1.23.1")
		return linkedLib
	end if
	set rel to "Script Libraries:Qlab:Applescript Utilities.scpt"
	try
		set p to ((path to library folder from user domain as text) & rel) as alias
	on error
		set p to ((path to library folder from local domain as text) & rel) as alias
	end try
	set lib to load script p
	if not (lib's requireLibraryVersion("1.23.1")) then error "Utilities 1.23.1 required"
	return lib
end loadQLabUtilities

--------------------------------------------------------------------------------
-- Mode A: Cue Lists
--------------------------------------------------------------------------------
on selectCueList(ws, runMode)
	set availableCues to {}
	set labels to {}
	set thresholds to {}
	set nowDate to current date
	tell application id "com.figure53.QLab.4" to set allLists to every cue list of ws
	repeat with listRef in allLists
		set c to contents of listRef
		set scheduleText to my noteValue(c, "DATE::")
		if scheduleText is not "" then
			set eligible to true
			set threshold to 0
			if runMode is "AUTO" then
				set threshold to my eligibleThreshold(scheduleText, nowDate)
				set eligible to threshold is not missing value
			end if
			if eligible then
				set end of availableCues to c
				set end of labels to my cueName(c) & " [" & scheduleText & "]"
				set end of thresholds to threshold
			end if
		end if
	end repeat
	if availableCues is {} then error "No cue lists matched."
	if runMode is "AUTO" then
		set bestIndex to my latestEligibleIndex(thresholds)
		if bestIndex is 0 then error "Multiple cue lists have the same latest start time. No cue list was changed."
		set selectedList to item bestIndex of availableCues
	else
		set selectedList to my chooseCue(availableCues, labels, "Select cue list:")
		if selectedList is missing value then return
	end if
	tell application id "com.figure53.QLab.4" to set current cue list of ws to selectedList
end selectCueList

--------------------------------------------------------------------------------
-- Mode B: Cast selection
--------------------------------------------------------------------------------
on selectCast(ws, scriptList, showGroup, charGroup, castGroup, runMode)
	set charactersList to my childrenOfType(charGroup, "Memo")
	set actorsList to my childrenOfType(castGroup, "Memo")
	if actorsList is {} then error "No Cast entries found."
	set selectedActors to {}
	if runMode is "MANUAL" then
		set labels to {}
		repeat with actorRef in actorsList
			set a to contents of actorRef
			set end of labels to my actorLabel(a)
		end repeat
		set a to my chooseCue(actorsList, labels, "Select actor and character:")
		if a is missing value then return
		set selectedActors to {a}
	else
		set nowDate to current date
		repeat with charRef in charactersList
			set characterName to my cueName(contents of charRef)
			set matches to {}
			set thresholds to {}
			repeat with actorRef in actorsList
				set a to contents of actorRef
				if my noteValue(a, "CHARACTER::") is characterName then
					set scheduleText to my noteValue(a, "DATE::")
					if scheduleText is not "" then
						set threshold to my eligibleThreshold(scheduleText, nowDate)
						if threshold is not missing value then
							set end of matches to a
							set end of thresholds to threshold
						end if
					end if
				end if
			end repeat
			if matches is not {} then
				set bestIndex to my latestEligibleIndex(thresholds)
				if bestIndex is 0 then error "Multiple actors for '" & characterName & "' have the same latest start time. No cue targets were changed."
				set end of selectedActors to item bestIndex of matches
			end if
		end repeat
	end if
	if selectedActors is {} then error "No Cast entries matched current day/time."
	
	-- Validate all mappings before changing any cue target.
	set changesList to {}
	set usedControls to {}
	set statusPlans to {}
	set usedStatusNumbers to {}
	repeat with actorRef in selectedActors
		set a to contents of actorRef
		set characterName to my noteValue(a, "CHARACTER::")
		if characterName is "" then error "Missing CHARACTER:: in " & my cueName(a)
		set charMemo to my findNamedCue(charGroup, characterName, "Memo")
		set characterName to my cueName(charMemo)
		set statusNum to STATUS_NUMBER_PREFIX & characterName
		if statusNum is in usedStatusNumbers then error "Duplicate character status number: " & statusNum
		set end of usedStatusNumbers to statusNum
		set end of statusPlans to my planCastStatus(ws, statusNum, characterName, my cueName(a))
		set newChanges to my buildMappings(ws, my noteValue(charMemo, "CUE::"), my noteValue(a, "CUE::"))
		repeat with mappingRef in newChanges
			set mapping to contents of mappingRef
			set controlID to item 1 of mapping
			if controlID is in usedControls then error "A control cue is mapped more than once."
			set end of usedControls to controlID
			set end of changesList to mapping
		end repeat
	end repeat
	-- A missing status memo is created under Current Cast; existing memos stay in place.
	my applyCastSelection(ws, scriptList, showGroup, changesList, statusPlans)
end selectCast

on buildMappings(ws, controlText, mediaText)
	set controlNums to my parseNumbers(controlText)
	set mediaNums to my parseNumbers(mediaText)
	if (count controlNums) is not (count mediaNums) then error "Character and Cast must have the same number of CUE:: entries."
	set changesList to {}
	tell application id "com.figure53.QLab.4"
		repeat with i from 1 to count controlNums
			set controlNum to item i of controlNums
			set mediaNum to item i of mediaNums
			set controlCue to my findNumberedCue(ws, controlNum, my CONTROL_TYPES)
			set mediaCue to my findNumberedCue(ws, mediaNum, my MEDIA_TYPES)
			set end of changesList to {uniqueID of controlCue, uniqueID of mediaCue}
		end repeat
	end tell
	return changesList
end buildMappings

on applyMappings(ws, changesList)
	set previousTargets to {}
	tell application id "com.figure53.QLab.4"
		try
			repeat with mappingRef in changesList
				set controlID to item 1 of mappingRef
				set mediaID to item 2 of mappingRef
				set controlCue to cue id controlID of ws
				set mediaCue to cue id mediaID of ws
				set originalTarget to cue target of controlCue
				set end of previousTargets to {controlID, originalTarget}
				set cue target of controlCue to mediaCue
			end repeat
		on error errMsg number errNum
			if not my restoreMappings(ws, previousTargets) then set errMsg to errMsg & return & "Some original targets could not be restored. Check cue targets manually."
			error errMsg number errNum
		end try
	end tell
	return previousTargets
end applyMappings

on restoreMappings(ws, previousTargets)
	set restoreOK to true
	tell application id "com.figure53.QLab.4"
		repeat with itemRef in reverse of previousTargets
			try
				set controlID to item 1 of itemRef
				set cue target of cue id controlID of ws to item 2 of itemRef
			on error
				set restoreOK to false
			end try
		end repeat
	end tell
	return restoreOK
end restoreMappings

--------------------------------------------------------------------------------
-- Current Cast: status memos, independent of Character and Cast configuration
--------------------------------------------------------------------------------
on planCastStatus(ws, statusNum, characterName, actorName)
	if actorName is "" then error "Cast entry has no actor name for " & characterName
	set statusID to missing value
	tell application id "com.figure53.QLab.4"
		set matches to every cue of ws whose q number is statusNum
		if (count matches) > 1 then error "Duplicate status cue number: " & statusNum
		if matches is not {} then
			set statusCue to item 1 of matches
			if (q type of statusCue) is not "Memo" then error "Status cue '" & statusNum & "' already exists and is not a Memo cue."
			set statusID to uniqueID of statusCue
		end if
	end tell
	return {statusNum, characterName & " | " & actorName, statusID}
end planCastStatus

on applyCastSelection(ws, scriptList, showGroup, changesList, statusPlans)
	set statusGroup to missing value
	set missingStatus to false
	repeat with statusPlan in statusPlans
		if item 3 of statusPlan is missing value then set missingStatus to true
	end repeat
	-- Check the existing destination before changing any targets.
	set statusGroup to my numberedFolder(ws, CURRENT_CAST_GROUP_NUMBER, CURRENT_CAST_GROUP_NAME)
	set statusList to scriptList
	if statusGroup is not missing value then set statusList to my containingList(statusGroup)
	
	set previousTargets to my applyMappings(ws, changesList)
	set originalStatuses to {}
	set createdStatusIDs to {}
	set createdGroupID to missing value
	try
		if missingStatus and statusGroup is missing value then
			set statusGroup to my createChildCue(ws, scriptList, scriptList, "Group")
			tell application id "com.figure53.QLab.4"
				set createdGroupID to uniqueID of statusGroup
				set q name of statusGroup to my CURRENT_CAST_GROUP_NAME
				set q number of statusGroup to my CURRENT_CAST_GROUP_NUMBER
			end tell
		end if
		if statusGroup is not missing value then
			tell application id "com.figure53.QLab.4" to if q number of statusGroup is not my CURRENT_CAST_GROUP_NUMBER then set q number of statusGroup to my CURRENT_CAST_GROUP_NUMBER
		end if
		repeat with statusPlan in statusPlans
			set statusNum to item 1 of statusPlan
			set statusTitle to item 2 of statusPlan
			set statusID to item 3 of statusPlan
			if statusID is missing value then
				set statusCue to my createChildCue(ws, statusList, statusGroup, "Memo")
				tell application id "com.figure53.QLab.4"
					set statusID to uniqueID of statusCue
					set end of createdStatusIDs to statusID
					set q number of statusCue to statusNum
					if (q number of statusCue) is not statusNum then error "Could not assign status cue number: " & statusNum
					set q name of statusCue to statusTitle
					set notes of statusCue to "Last cast applied by Show Selection."
				end tell
			else
				tell application id "com.figure53.QLab.4"
					set statusCue to cue id statusID of ws
					-- Only change the display name; preserve user notes and position.
					set end of originalStatuses to {statusID, q name of statusCue}
					set q name of statusCue to statusTitle
				end tell
			end if
		end repeat
	on error errMsg number errNum
		set statusRestoreOK to my restoreCastStatus(ws, originalStatuses, createdStatusIDs, createdGroupID)
		set targetRestoreOK to my restoreMappings(ws, previousTargets)
		if not statusRestoreOK or not targetRestoreOK then
			error "Current Cast update failed: " & errMsg & return & "Rollback was incomplete. Check cue targets and status memos manually." number errNum
		end if
		error "Current Cast update failed: " & errMsg & return & "Original cue targets were restored." number errNum
	end try
end applyCastSelection

on restoreCastStatus(ws, originalStatuses, createdStatusIDs, createdGroupID)
	set restoreOK to true
	tell application id "com.figure53.QLab.4"
		repeat with oldStatus in reverse of originalStatuses
			try
				set statusID to item 1 of oldStatus
				set q name of cue id statusID of ws to item 2 of oldStatus
			on error
				set restoreOK to false
			end try
		end repeat
		repeat with createdID in reverse of createdStatusIDs
			try
				delete cue id (contents of createdID) of ws
			on error
				set restoreOK to false
			end try
		end repeat
		if createdGroupID is not missing value then
			try
				set groupRef to cue id createdGroupID of ws
				if (count of cues of groupRef) is 0 then delete groupRef
			on error
				set restoreOK to false
			end try
		end if
	end tell
	return restoreOK
end restoreCastStatus


on numberedFolder(ws, folderNumber, legacyName)
    if folderNumber is "" then error "Informe um número de grupo."
    tell application id "com.figure53.QLab.4"
        set hits to every cue of ws whose q number is folderNumber
        if (count hits) is 0 then
            set hits to every cue of ws whose q name is legacyName
            if (count hits) is 0 then return missing value
            if (count hits) > 1 then error "Defina manualmente o número " & folderNumber & " no grupo desejado."
        end if
        if (count hits) is not 1 then error "Número duplicado: " & folderNumber
        set found to item 1 of hits
        if q type of found is not "Group" then error "O destino deve ser um grupo: " & folderNumber
        set oldNumber to q number of found
        if oldNumber is not missing value and oldNumber is not "" and oldNumber is not folderNumber then error "Grupo já numerado: " & oldNumber & ". Confira a configuração."
        return found
    end tell
end numberedFolder

on containingList(groupRef)
    tell application id "com.figure53.QLab.4"
        set containerRef to parent of groupRef
        repeat while q type of containerRef is "Group"
            set containerRef to parent of containerRef
        end repeat
        return containerRef
    end tell
end containingList


--------------------------------------------------------------------------------
-- Mode B: Add Character / Cast
--------------------------------------------------------------------------------
on addEntry(ws, scriptList, charGroup, castGroup)
	set entryType to my chooseItem({"CHARACTER", "CAST"}, "What do you want to add?", "CHARACTER")
	if entryType is "CHARACTER" then
		my addCharacter(ws, scriptList, charGroup)
		return
	end if
	if entryType is not "CAST" then return
	set charactersList to my childrenOfType(charGroup, "Memo")
	if charactersList is {} then
		QS_LIBRARY's showDialog("Create a character before adding a cast member. Create one now?", {uiTitle:"Show Day & Cast Selector", uiButtons:{"Cancel", "Create Character"}, uiDefault:"Create Character", uiCancel:"Cancel"})
		set charMemo to my addCharacter(ws, scriptList, charGroup)
	else
		set labels to {}
		repeat with c in charactersList
			set end of labels to my cueName(contents of c)
		end repeat
		set charMemo to my chooseCue(charactersList, labels, "Select Character:")
	end if
	if charMemo is missing value then return
	set characterName to my cueName(charMemo)
	set controlText to my noteValue(charMemo, "CUE::")
	if controlText is "" then error "Character '" & characterName & "' has no control cues. Fill in CUE:: in its Memo with numbered control cues before adding a cast member."
	set actorName to my askText("Actor name:")
	set scheduleText to my trimText(text returned of (QS_LIBRARY's askInput("{friday}" & return & "{friday,20:00}" & return & "{friday-sunday,20:00}" & return & "{friday-sunday,14:00-18:00}" & return & "{saturday,22:00-02:00}", {uiTitle:"Performance Schedule", uiAnswer:""})))
	if scheduleText is not "" then my parseSchedule(scheduleText)
	repeat
		set mediaText to my cueInput(ws, MEDIA_TYPES, controlText)
		my buildMappings(ws, controlText, mediaText)
		set reviewText to my mappingSummary(controlText, mediaText)
		set choice to button returned of (QS_LIBRARY's showDialog(reviewText, {uiTitle:"Show Day & Cast Selector", uiButtons:{"Cancel", "Edit", "Save"}, uiDefault:"Save", uiCancel:"Cancel"}))
		if choice is "Save" then exit repeat
	end repeat
	set memoNotes to "CHARACTER:: " & characterName & linefeed & "DATE:: " & scheduleText & linefeed & "CUE:: " & mediaText
	my createMemo(ws, scriptList, castGroup, actorName, memoNotes)
end addEntry

on mappingSummary(controlText, mediaText)
	set controlsList to my parseNumbers(controlText)
	set mediaList to my parseNumbers(mediaText)
	set summaryText to "Review cue mapping"
	repeat with i from 1 to count controlsList
		set summaryText to summaryText & return & item i of controlsList & "  →  " & item i of mediaList
	end repeat
	return summaryText
end mappingSummary

on addCharacter(ws, scriptList, charGroup)
	set characterName to my askText("Character name:")
	repeat with c in my childrenOfType(charGroup, "Memo")
		if my cueName(contents of c) is characterName then error "Character already exists."
	end repeat
	set controlText to my cueInput(ws, CONTROL_TYPES, "")
	set seenNumbers to {}
	repeat with n in my parseNumbers(controlText)
		if contents of n is in seenNumbers then error "Duplicate control cue: " & n
		set end of seenNumbers to contents of n
		my findNumberedCue(ws, contents of n, CONTROL_TYPES)
	end repeat
	return my createMemo(ws, scriptList, charGroup, characterName, "CUE:: " & controlText)
end addCharacter

on cleanCell(v)
	if v is missing value then return ""
	set s to v as text
	repeat with sep in {tab, return, linefeed}
		if s contains (contents of sep) then set s to my joined(my splitText(s, contents of sep), " ")
	end repeat
	return s
end cleanCell

on joined(parts, separatorText)
	set oldDelim to AppleScript's text item delimiters
	set AppleScript's text item delimiters to separatorText
	try
		set resultText to parts as text
	on error msg number n
		set AppleScript's text item delimiters to oldDelim
		error msg number n
	end try
	set AppleScript's text item delimiters to oldDelim
	return resultText
end joined

on cueInput(ws, allowedTypes, controlText)
	set method to SHOW_CUE_INPUT_MODE
	if method is "PROMPT" then set method to my chooseItem({"Choose from List", "Enter Manually"}, "Select input method:", "Choose from List")
	if method is "MANUAL" or method is "Enter Manually" then
		if controlText is "" then return my askText("Control cue numbers, separated by commas:")
		return my askText("Media cue numbers in control order: " & controlText)
	end if
	if method is not "LIST" and method is not "Choose from List" then error "Invalid SHOW_CUE_INPUT_MODE. Use PROMPT, LIST or MANUAL."
	set excludedNames to SHOW_EXCLUDED_LISTS
	set numbersList to {}
	set rowsText to {}
	tell application id "com.figure53.QLab.4"
		set candidates to every cue of ws
		set kinds to q type of every cue of ws
		set nums to q number of every cue of ws
		if (count candidates) is not (count kinds) or (count candidates) is not (count nums) then error "Cue list changed. Please try again."
		repeat with i from 1 to count candidates
			set c to item i of candidates
			set cueKind to item i of kinds
			if cueKind is in allowedTypes then
				set numText to item i of nums
				if numText is not missing value and numText is not "" and numText does not contain "," then
					set listTitle to my cleanCell(q list name of (my containingList(c)))
					if listTitle is not in excludedNames then
						set end of numbersList to numText as text
						set end of rowsText to (my cleanCell(numText)) & tab & cueKind & tab & (my cleanCell(q list name of c)) & tab & listTitle
					end if
				end if
			end if
		end repeat
	end tell
	if rowsText is {} then
		if controlText is "" then error "No numbered control cues found. Assign a cue number to a Start, Stop, Fade or another compatible control cue, then try again. Cues without numbers are hidden."
		error "No numbered media cues found. Assign a cue number to an Audio, Video or another compatible media cue, then try again. Cues without numbers are hidden."
	end if
	set picked to QS_LIBRARY's pickShowCues(my joined(rowsText, linefeed), controlText)
	if picked is "" then error number -128
	set chosenNumbers to {}
	repeat with idx in my splitText(picked, ",")
		set end of chosenNumbers to item (idx as integer) of numbersList
	end repeat
	return my joined(chosenNumbers, ", ")
end cueInput

on createMemo(ws, scriptList, groupRef, memoTitle, memoNotes)
	set newMemo to my createChildCue(ws, scriptList, groupRef, "Memo")
	tell application id "com.figure53.QLab.4"
		try
			set q name of newMemo to memoTitle
			set notes of newMemo to memoNotes
		on error errMsg number errNum
			try
				delete newMemo
			end try
			error errMsg number errNum
		end try
	end tell
	return newMemo
end createMemo

on createChildCue(ws, scriptList, groupRef, typeName)
	set newID to missing value
	tell application id "com.figure53.QLab.4"
		set previousList to current cue list of ws
		set previousSelection to selected of ws as list
		set previousPlayhead to missing value
		set scriptPlayhead to missing value
		try
			set previousPlayhead to playback position of previousList
		end try
		try
			set scriptPlayhead to playback position of scriptList
		end try
		-- Record IDs to avoid modifying an existing cue if make did not select the new cue.
		try
			set existingIDs to (uniqueID of every cue of ws) as list
		on error
			set existingIDs to {}
			repeat with c in (every cue of ws)
				set end of existingIDs to uniqueID of c
			end repeat
		end try
		try
			set current cue list of ws to scriptList
			if uniqueID of groupRef is uniqueID of scriptList then
				if (count cues of scriptList) > 0 then set selected of ws to {last cue of scriptList}
			else
				set selected of ws to {groupRef}
			end if
			tell ws to make type typeName
			set newCue to last item of (selected of ws as list)
			set candidateID to uniqueID of newCue
			if candidateID is in existingIDs then error "New " & typeName & " cue was not selected."
			set newID to candidateID
			if (q type of newCue) is not typeName then error "Unexpected cue type after make."
			set parentRef to parent of newCue
			if (uniqueID of parentRef) is not (uniqueID of groupRef) then
				move cue id newID of parentRef to end of groupRef
			end if
			set newCue to cue id newID of ws
			my restoreCueListState(ws, scriptList, scriptPlayhead, previousList, previousSelection, previousPlayhead)
			return newCue
		on error errMsg number errNum
			if newID is not missing value then
				try
					delete cue id newID of ws
				end try
			end if
			try
				my restoreCueListState(ws, scriptList, scriptPlayhead, previousList, previousSelection, previousPlayhead)
			end try
			error errMsg number errNum
		end try
	end tell
end createChildCue

on restoreCueListState(ws, scriptList, scriptPlayhead, previousList, previousSelection, previousPlayhead)
	tell application id "com.figure53.QLab.4"
		-- Restore previous visible list and selection without changing the next GO.
		if scriptPlayhead is not missing value then set playback position of scriptList to scriptPlayhead
		set current cue list of ws to previousList
		set selected of ws to previousSelection
		if previousPlayhead is not missing value then set playback position of previousList to previousPlayhead
	end tell
end restoreCueListState

--------------------------------------------------------------------------------
-- QLab object helpers
--------------------------------------------------------------------------------
on childrenOfType(containerRef, typeName)
	set foundCues to {}
	tell application id "com.figure53.QLab.4"
		if typeName is "Cue List" then
			set childCues to every cue list of containerRef
		else
			set childCues to every cue of containerRef
		end if
		repeat with c in childCues
			set cueRef to contents of c
			if typeName is "Cue List" or (q type of cueRef) is typeName then set end of foundCues to cueRef
		end repeat
	end tell
	return foundCues
end childrenOfType

on findNamedCue(containerRef, cueTitle, typeName)
	set matches to {}
	repeat with c in my childrenOfType(containerRef, typeName)
		set cueRef to contents of c
		if my cueName(cueRef) is cueTitle then set end of matches to cueRef
	end repeat
	if (count matches) is not 1 then error "Expected exactly one " & typeName & " named '" & cueTitle & "'."
	return item 1 of matches
end findNamedCue

on findNumberedCue(ws, cueNum, allowedTypes)
	tell application id "com.figure53.QLab.4"
		try
			set c to cue cueNum of ws
			set cueType to q type of c
		on error
			error "Cue '" & cueNum & "' not found."
		end try
		if cueType is not in allowedTypes then
			set roleText to "media"
			if allowedTypes is my CONTROL_TYPES then set roleText to "control"
			error "Cue " & cueNum & " — " & (q list name of c) & " (" & cueType & ") cannot be used as a " & roleText & " cue here." & return & "Choose one of these types: " & my joined(allowedTypes, ", ")
		end if
		return c
	end tell
end findNumberedCue

on cueName(c)
	tell application id "com.figure53.QLab.4" to return q name of c
end cueName

on noteValue(c, keyText)
	tell application id "com.figure53.QLab.4" to set noteText to notes of c
	if noteText is missing value then return ""
	repeat with p in paragraphs of noteText
		set lineText to my trimText(contents of p)
		if lineText starts with keyText then
			if (length of lineText) is (length of keyText) then return ""
			return my trimText(text ((length of keyText) + 1) thru -1 of lineText)
		end if
	end repeat
	return ""
end noteValue

on actorLabel(c)
	set labelText to my noteValue(c, "CHARACTER::") & " - " & my cueName(c)
	set scheduleText to my noteValue(c, "DATE::")
	if scheduleText is "" then return labelText
	return labelText & " [" & scheduleText & "]"
end actorLabel

--------------------------------------------------------------------------------
-- Schedule: Sunday = 1, Saturday = 7, Sunday = 8 (alias)
-- DATE:: {sexta-domingo,20:00}; time is an inclusive minimum
--------------------------------------------------------------------------------
on scheduleMatches(scheduleText, nowDate)
	return (my eligibleThreshold(scheduleText, nowDate)) is not missing value
end scheduleMatches

on eligibleThreshold(scheduleText, nowDate)
	set spec to my parseSchedule(scheduleText)
	set dayIndex to my weekdayIndex(nowDate)
	set minuteNow to (time of nowDate) div 60
	set threshold to item 2 of spec
	set cutoff to item 3 of spec
	if dayIndex is in (item 1 of spec) and minuteNow >= threshold and minuteNow < cutoff then return threshold
	-- A crossing window belongs to the weekday on which it started.
	set yesterdayIndex to ((dayIndex + 5) mod 7) + 1
	if cutoff > 1440 and minuteNow < (cutoff - 1440) and yesterdayIndex is in (item 1 of spec) then return threshold - 1440
	return missing value
end eligibleThreshold

-- Returns 0 for a tie (or no eligible item), otherwise the 1-based winning index.
on latestEligibleIndex(thresholds)
	set bestThreshold to -1441
	set bestIndex to 0
	repeat with i from 1 to count thresholds
		set t to item i of thresholds
		if t is not missing value then
			if t > bestThreshold then
				set bestThreshold to t
				set bestIndex to i
			else if t is bestThreshold then
				set bestIndex to 0
			end if
		end if
	end repeat
	return bestIndex
end latestEligibleIndex

on weekdayIndex(d)
	set weekdaysList to {Sunday, Monday, Tuesday, Wednesday, Thursday, Friday, Saturday}
	set currentWeekday to weekday of d
	repeat with i from 1 to 7
		if currentWeekday is item i of weekdaysList then return i
	end repeat
	error "Invalid weekday."
end weekdayIndex

on parseSchedule(scheduleText)
	set s to my trimText(scheduleText)
	if s is "" then error "Empty DATE::."
	if (s starts with "{" and s does not end with "}") or (s ends with "}" and s does not start with "{") then error "Unbalanced braces in DATE::."
	if s starts with "{" and s ends with "}" then
		if (length of s) <= 2 then error "Empty DATE::."
		set s to text 2 thru -2 of s
	end if
	set fields to my splitText(s, ",")
	if (count fields) is 0 then error "Empty DATE::."
	if (count fields) > 2 then error "Invalid DATE:: " & scheduleText
	if (count fields) is 1 and (item 1 of fields contains ":") then set fields to {"1-8", item 1 of fields}
	set dayParts to my splitText(item 1 of fields, "-")
	if (count dayParts) is 0 or (count dayParts) > 2 then error "Invalid day range: " & scheduleText
	set firstDayText to my trimText(item 1 of dayParts)
	set lastDayText to my trimText(item -1 of dayParts)
	set firstDay to my dayNumber(firstDayText)
	set lastDay to my dayNumber(lastDayText)
	set dayList to {firstDay}
	if firstDayText is "1" and lastDayText is "8" then set dayList to {1, 2, 3, 4, 5, 6, 7}
	set d to firstDay
	repeat until d is lastDay
		set d to (d mod 7) + 1
		set end of dayList to d
	end repeat
	set threshold to 0
	set cutoff to 1440
	if (count fields) is 2 then
		set limits to my splitText(item 2 of fields, "-")
		if (count limits) > 2 then error "Invalid time range."
		set threshold to my clockMinutes(item 1 of limits)
		if (count limits) is 2 then
			set cutoff to my clockMinutes(item 2 of limits)
			if cutoff is threshold then error "Start and end times must differ."
			if cutoff < threshold then set cutoff to cutoff + 1440
		end if
	end if
	return {dayList, threshold, cutoff}
end parseSchedule

on clockMinutes(clockText)
	set timeParts to my splitText(clockText, ":")
	if (count timeParts) > 2 then error "Invalid time."
	set h to my unsignedInteger(my trimText(item 1 of timeParts))
	set m to 0
	if (count timeParts) is 2 then set m to my unsignedInteger(my trimText(item 2 of timeParts))
	if h > 23 or m > 59 then error "Invalid time."
	return h * 60 + m
end clockMinutes

on dayNumber(dayText)
	ignoring case and diacriticals
		if dayText is in {"1", "8", "domingo", "sunday"} then return 1
		if dayText is in {"2", "segunda", "monday"} then return 2
		if dayText is in {"3", "terca", "tuesday"} then return 3
		if dayText is in {"4", "quarta", "wednesday"} then return 4
		if dayText is in {"5", "quinta", "thursday"} then return 5
		if dayText is in {"6", "sexta", "friday"} then return 6
		if dayText is in {"7", "sabado", "saturday"} then return 7
	end ignoring
	error "Invalid day in DATE:: " & dayText
end dayNumber

on unsignedInteger(t)
	if t is "" then error "Missing number."
	repeat with ch in characters of t
		if (contents of ch) is not in characters of "0123456789" then error "Invalid number: " & t
	end repeat
	return t as integer
end unsignedInteger

--------------------------------------------------------------------------------
-- Text and dialog helpers
--------------------------------------------------------------------------------
on parseNumbers(t)
	if my trimText(t) is "" then error "CUE:: cannot be empty."
	set nums to {}
	repeat with v in my splitText(t, ",")
		set n to my trimText(contents of v)
		if n is "" then error "CUE:: cannot be empty or contain blank entries."
		set end of nums to n
	end repeat
	return nums
end parseNumbers

on trimText(t)
	set s to t as text
	repeat while s is not ""
		if character 1 of s is not in {space, tab, return, linefeed} then exit repeat
		if (length of s) is 1 then return ""
		set s to text 2 thru -1 of s
	end repeat
	repeat while s is not ""
		if character -1 of s is not in {space, tab, return, linefeed} then exit repeat
		if (length of s) is 1 then return ""
		set s to text 1 thru -2 of s
	end repeat
	return s
end trimText

on splitText(t, delim)
	set savedDelimiters to AppleScript's text item delimiters
	set AppleScript's text item delimiters to delim
	set pieces to text items of t
	set AppleScript's text item delimiters to savedDelimiters
	return pieces
end splitText

on chooseItem(itemsList, promptText, defaultItem)
	return item 1 of (QS_LIBRARY's uiCastChoice(itemsList, promptText, defaultItem))
end chooseItem

on chooseCue(cuesList, labelsList, promptText)
	set uniqueLabels to {}
	repeat with i from 1 to count labelsList
		set end of uniqueLabels to ((i as text) & ": " & item i of labelsList)
	end repeat
	set chosen to my chooseItem(uniqueLabels, promptText, item 1 of uniqueLabels)
	if chosen is missing value then return missing value
	repeat with i from 1 to count uniqueLabels
		if chosen is item i of uniqueLabels then return item i of cuesList
	end repeat
	return missing value
end chooseCue

on askText(promptText)
	set dialogResult to QS_LIBRARY's uiCastInput(promptText)
	set answerText to my trimText(text returned of dialogResult)
	if answerText is "" then error "A value is required."
	return answerText
end askText

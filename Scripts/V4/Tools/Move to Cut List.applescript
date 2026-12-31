--------------------------------------------------------------------------------
-- 📄 Script metadata
--------------------------------------------------------------------------------
property SCRIPT_VERSION : "5.2.1"
property SCRIPT_DESCRIPTION : "Moves selected cues to the cut list and disables their triggers."
property SEPARATE_PROCESS : false
property SCRIPT_AUTHOR : "Antonio Nunes"
property URL : "https://github.com/antoniondc/Qlab-Scripts"
property QLAB_COMPATIBILITY : "4"
property REQUIRES_PERMISSIONS : "Automation (QLab)"
property DEPENDENCIES : "Applescript Utilities.scpt 1.16.0+"

-- Previous macOS annotation: "10.14.6+"
-- Previous QLab annotation: "4.7+"

--------------------------------------------------------------------------------
-- 🛠️ Loader, Utility Init, and Globals Injection
--------------------------------------------------------------------------------
global TARGET_LIST_NAME, COLOR_NAME, EDIT_ONLY
global QS_CONTEXT, QS_WORKSPACE, QS_LIBRARY, QS_LINK_LIBRARY

on run
	try
		set QS_LIBRARY to my loadQLabUtilities()
		set QS_CONTEXT to QS_LIBRARY's beginExecution(4, true, false)
		if QS_CONTEXT is missing value then return
		set QS_WORKSPACE to item 3 of QS_CONTEXT
		QS_LIBRARY's initCueConfig()
		QS_LIBRARY's initColorConfig()
		my processSelection()
	on error errMsg number errNum
		if errNum is -128 then error number -128
		my notifyUser("Error " & errNum & ": " & errMsg)
	end try
end run

--------------------------------------------------------------------------------
-- Capture selection and validate cue IDs before editing
--------------------------------------------------------------------------------
on processSelection()
	using terms from application id "com.figure53.QLab.4"
		tell application id (item 1 of QS_CONTEXT)
			tell QS_WORKSPACE
				set selectedCues to selected as list
				if (count selectedCues) is 0 then
					my notifyUser("No cues selected.")
					return
				end if
				set selectedIDs to {}
				set positions to {}
				repeat with eachCue in selectedCues
					set end of selectedIDs to my cueIdentifier(contents of eachCue)
					set end of positions to my positionSnapshot(contents of eachCue)
				end repeat
				set cutList to my locateOrCreateCutList(TARGET_LIST_NAME)
				set cutID to my cueIdentifier(cutList)
				repeat with idx from 1 to count selectedIDs
					try
						set cueID to item idx of selectedIDs
						set eachCue to cue id cueID
						set currentListObj to my containingCueList(eachCue)
						set currentListID to my cueIdentifier(currentListObj)
						if currentListID is cutID then
							my restoreCue(eachCue, cueID, cutID)
						else
							my cutCue(eachCue, cueID, currentListObj, currentListID, cutList, cutID, item idx of positions)
						end if
					on error errMsg number errNum
						if errNum is -128 then error number -128
						my notifyUser("Cue " & (item idx of selectedIDs) & ": " & errNum & " — " & errMsg)
					end try
				end repeat
			end tell
		end tell
	end using terms from
end processSelection

--------------------------------------------------------------------------------
-- Resolve the QLab 4 cue identifier.
--------------------------------------------------------------------------------
on cueIdentifier(aCue)
	using terms from application id "com.figure53.QLab.4"
		tell application id (item 1 of QS_CONTEXT)
			set cueID to (get uniqueID of aCue) as text
		end tell
	end using terms from
	if cueID is "" then error "Cue ID unavailable."
	return cueID
end cueIdentifier

--------------------------------------------------------------------------------
-- Cut: preserve metadata, prevent partial edits if the move fails
--------------------------------------------------------------------------------
on cutCue(aCue, cueID, sourceList, sourceID, cutList, cutID, positionData)
	using terms from application id "com.figure53.QLab.4"
		tell application id (item 1 of QS_CONTEXT)
			tell QS_WORKSPACE
				set currentQName to q name of aCue
				set currentQNumber to q number of aCue
				set currentListName to q name of sourceList
				set previousNotes to notes of aCue
				set wasArmed to armed of aCue
				set wasMIDI to midi trigger of aCue
				set wasHotkey to hotkey trigger of aCue
				set wasTimecode to timecode trigger of aCue
				set wasWallClock to wall clock trigger of aCue
				set currentTarget to ""
				try
					set fileRef to file target of aCue
					if fileRef is not missing value then set currentTarget to fileRef as text
				end try
				if currentTarget is "" then
					try
						set targetRef to cue target of aCue
						if targetRef is not missing value then set currentTarget to my cueIdentifier(targetRef)
					end try
				end if
				
				-- Recover the original metadata if a previous cut failed in place.
				set origPairs to QS_LIBRARY's noteOperation(aCue, "", "getAll", "", item 1 of QS_CONTEXT)
				set savedName to QS_LIBRARY's valueForNoteKey(origPairs, "ORIG_Q_NAME")
				set savedNumber to QS_LIBRARY's valueForNoteKey(origPairs, "ORIG_Q_NUMBER")
				set savedListID to QS_LIBRARY's valueForNoteKey(origPairs, "ORIG_LIST_ID")
				set savedListName to QS_LIBRARY's valueForNoteKey(origPairs, "ORIG_LIST_NAME")
				set originalName to currentQName
				set originalNumber to currentQNumber
				if savedName is not missing value and savedNumber is not missing value then
					if savedListID is sourceID or ((savedListID is missing value or savedListID is "") and savedListName is currentListName) then
						set originalName to savedName
						set originalNumber to savedNumber
					else
						error "Existing cut metadata belongs to another cue list."
					end if
				end if
				set restoreValues to {{"ORIG_Q_NAME", originalName}, {"ORIG_Q_NUMBER", originalNumber}, {"ORIG_LIST_NAME", currentListName}, {"ORIG_LIST_ID", sourceID}, {"ORIG_TARGET", currentTarget}, {"ORIG_ARMED", wasArmed as text}, {"ORIG_MIDI", (wasMIDI is enabled) as text}, {"ORIG_HOTKEY", (wasHotkey is enabled) as text}, {"ORIG_TIMECODE", (wasTimecode is enabled) as text}, {"ORIG_CLOCK", (wasWallClock is enabled) as text}} & positionData
				
				-- Disarm before moving; rename only after a confirmed move.
				try
					QS_LIBRARY's noteOperation(aCue, "", "setMultiple", restoreValues, item 1 of QS_CONTEXT)
					set armed of aCue to false
					set midi trigger of aCue to disabled
					set hotkey trigger of aCue to disabled
					set timecode trigger of aCue to disabled
					set wall clock trigger of aCue to disabled
					move cue id cueID of parent of aCue to end of cutList
					set movedCue to cue id cueID
					if my cueIdentifier(my containingCueList(movedCue)) is not cutID then error "Move to Cut List was not confirmed."
				on error errMsg number errNum
					-- Roll back only when the cue is still in its original list.
					try
						set liveCue to cue id cueID
						if my cueIdentifier(my containingCueList(liveCue)) is sourceID then
							set notes of liveCue to previousNotes
							set midi trigger of liveCue to wasMIDI
							set hotkey trigger of liveCue to wasHotkey
							set timecode trigger of liveCue to wasTimecode
							set wall clock trigger of liveCue to wasWallClock
							set armed of liveCue to wasArmed
						end if
					on error rollbackMsg number rollbackNum
						my notifyUser("Rollback error " & rollbackNum & ": " & rollbackMsg)
					end try
					error errMsg number errNum
				end try
				
				if originalNumber is not "" then
					set q name of movedCue to "(" & originalNumber & ") " & originalName
					set q number of movedCue to "x" & originalNumber
				end if
			end tell
		end tell
	end using terms from
end cutCue

--------------------------------------------------------------------------------
-- Restore: locate the original list by ID, falling back to its exact name
--------------------------------------------------------------------------------
on restoreCue(aCue, cueID, cutID)
	using terms from application id "com.figure53.QLab.4"
		tell application id (item 1 of QS_CONTEXT)
			tell QS_WORKSPACE
				set origPairs to QS_LIBRARY's noteOperation(aCue, "", "getAll", "", item 1 of QS_CONTEXT)
				set originalID to QS_LIBRARY's valueForNoteKey(origPairs, "ORIG_LIST_ID")
				set originalListName to QS_LIBRARY's valueForNoteKey(origPairs, "ORIG_LIST_NAME")
				set originalName to QS_LIBRARY's valueForNoteKey(origPairs, "ORIG_Q_NAME")
				set originalNumber to QS_LIBRARY's valueForNoteKey(origPairs, "ORIG_Q_NUMBER")
				if originalName is missing value or originalNumber is missing value then error "Original cue metadata unavailable."
				
				set targetList to missing value
				if originalID is not missing value and originalID is not "" then
					repeat with candidate in (every cue list)
						if my cueIdentifier(contents of candidate) is originalID then
							set targetList to contents of candidate
							exit repeat
						end if
					end repeat
				end if
				if targetList is missing value and originalListName is not missing value and originalListName is not "" then
					set possibleLists to every cue list whose q name is originalListName
					if (count possibleLists) is 1 then set targetList to item 1 of possibleLists
				end if
				if targetList is missing value then error "Original list not found. Cue stays in Cut List."
				set targetID to my cueIdentifier(targetList)
				if targetID is cutID then error "Original list resolves to Cut List."
				
				-- Check number conflicts before moving.
				if originalNumber is not "" then
					set conflictingCues to every cue whose q number is originalNumber
					repeat with conflictingCue in conflictingCues
						if my cueIdentifier(contents of conflictingCue) is not cueID then error "Original cue number is already in use: " & originalNumber
					end repeat
				end if
				
				set stateKeys to {"ORIG_ARMED", "ORIG_MIDI", "ORIG_HOTKEY", "ORIG_TIMECODE", "ORIG_CLOCK"}
				set savedFlags to {}
				repeat with keyRef in stateKeys
					set token to QS_LIBRARY's valueForNoteKey(origPairs, contents of keyRef)
					if token is not missing value and token is not in {"true", "false"} then error "Invalid cut state."
					set end of savedFlags to token
				end repeat
				set savedParent to QS_LIBRARY's valueForNoteKey(origPairs, "ORIG_PARENT")
				set targetContainer to targetList
				if savedParent is not missing value and savedParent is not originalID then
					try
						set parentRef to cue id savedParent
						if q type of parentRef is "Group" and my cueIdentifier(my containingCueList(parentRef)) is targetID then set targetContainer to parentRef
					end try
					if my cueIdentifier(targetContainer) is targetID then error "Original Group unavailable. Cue stays in Cut List."
				end if
				set targetParentID to my cueIdentifier(targetContainer)
				set siblingIDs to {}
				repeat with sibling in (every cue of targetContainer)
					if my cueIdentifier(parent of sibling) is targetParentID then set end of siblingIDs to my cueIdentifier(contents of sibling)
				end repeat
				set savedNext to QS_LIBRARY's valueForNoteKey(origPairs, "ORIG_NEXT")
				set savedPrevious to QS_LIBRARY's valueForNoteKey(origPairs, "ORIG_PREV")
				set savedIndex to QS_LIBRARY's valueForNoteKey(origPairs, "ORIG_INDEX")
				set placement to my restorePlacement(siblingIDs, savedNext, savedPrevious, savedIndex)
				if placement > (count siblingIDs) then
					move cue id cueID of parent of aCue to end of targetContainer
				else
					set anchorID to item placement of siblingIDs
					move (cue id cueID of parent of aCue) to before (cue id anchorID of targetContainer)
				end if
				set restoredCue to cue id cueID
				if my cueIdentifier(my containingCueList(restoredCue)) is not targetID then error "Restore move was not confirmed."
				set q name of restoredCue to originalName
				set q number of restoredCue to originalNumber
				if my cueIdentifier(parent of restoredCue) is not targetParentID then error "Restored parent not confirmed."
				if item 2 of savedFlags is "true" then set midi trigger of restoredCue to enabled
				if item 3 of savedFlags is "true" then set hotkey trigger of restoredCue to enabled
				if item 4 of savedFlags is "true" then set timecode trigger of restoredCue to enabled
				if item 5 of savedFlags is "true" then set wall clock trigger of restoredCue to enabled
				if item 2 of savedFlags is "false" then set midi trigger of restoredCue to disabled
				if item 3 of savedFlags is "false" then set hotkey trigger of restoredCue to disabled
				if item 4 of savedFlags is "false" then set timecode trigger of restoredCue to disabled
				if item 5 of savedFlags is "false" then set wall clock trigger of restoredCue to disabled
				set armed of restoredCue to (item 1 of savedFlags is not "false")
				QS_LIBRARY's noteOperation(restoredCue, {"ORIG_Q_NAME", "ORIG_Q_NUMBER", "ORIG_LIST_NAME", "ORIG_LIST_ID", "ORIG_TARGET", "ORIG_ARMED", "ORIG_MIDI", "ORIG_HOTKEY", "ORIG_TIMECODE", "ORIG_CLOCK", "ORIG_PARENT", "ORIG_NEXT", "ORIG_PREV", "ORIG_INDEX"}, "remove", "", item 1 of QS_CONTEXT)
			end tell
		end tell
	end using terms from
end restoreCue

--------------------------------------------------------------------------------
-- Locate or create Cut List
--------------------------------------------------------------------------------
on locateOrCreateCutList(listName)
	if listName is missing value or listName is "" then error "TARGET_LIST_NAME is not set."
	set safeName to listName as text
	using terms from application id "com.figure53.QLab.4"
		tell application id (item 1 of QS_CONTEXT)
			tell QS_WORKSPACE
				set matches to every cue list whose q name is safeName
				if (count matches) is 1 then return item 1 of matches
				if (count matches) > 1 then error "Multiple Cut Lists named " & safeName
				set oldIDs to {}
				repeat with listRef in (every cue list)
					set end of oldIDs to my cueIdentifier(contents of listRef)
				end repeat
				make type "Cue List"
				set newLists to {}
				repeat with listRef in (every cue list)
					if my cueIdentifier(contents of listRef) is not in oldIDs then set end of newLists to contents of listRef
				end repeat
				if (count newLists) is not 1 then error "Cue List creation failed or is ambiguous."
				set newList to item 1 of newLists
				set q name of newList to safeName
				try
					set q color of newList to COLOR_NAME
					collapse newList
				end try
				return newList
			end tell
		end tell
	end using terms from
end locateOrCreateCutList

--------------------------------------------------------------------------------
-- Notifications and linked Utilities loader
--------------------------------------------------------------------------------
on notifyUser(msgText)
	QS_LIBRARY's uiCutList(msgText)
end notifyUser

on loadQLabUtilities()
	set linkedLib to missing value
	try
		set linkedLib to QS_LINK_LIBRARY
	end try
	if linkedLib is not missing value then
		linkedLib's requireLibraryVersion("1.16.0")
		return linkedLib
	end if
	set rel to "Script Libraries:Qlab:Applescript Utilities.scpt"
	try
		set p to ((path to library folder from user domain as text) & rel) as alias
	on error
		set p to ((path to library folder from local domain as text) & rel) as alias
	end try
	set lib to load script p
	if not (lib's requireLibraryVersion("1.16.0")) then error "Utilities 1.16.0 required"
	return lib
end loadQLabUtilities

on positionSnapshot(theCue)
	using terms from application id "com.figure53.QLab.4"
		tell application id (item 1 of QS_CONTEXT)
			set origin to parent of theCue
			set parentID to my cueIdentifier(origin)
			set sourceID to my cueIdentifier(theCue)
			set siblings to {}
			set originalIndex to 0
			repeat with childRef in (every cue of origin)
				if my cueIdentifier(parent of childRef) is parentID then
					set childID to my cueIdentifier(contents of childRef)
					set end of siblings to childID
					if childID is sourceID then set originalIndex to count siblings
				end if
			end repeat
		end tell
	end using terms from
	if originalIndex is 0 then error "Cannot identify cue position."
	set nextID to ""
	set previousID to ""
	if originalIndex < (count siblings) then set nextID to item (originalIndex + 1) of siblings
	if originalIndex > 1 then set previousID to item (originalIndex - 1) of siblings
	return {{"ORIG_PARENT", parentID}, {"ORIG_INDEX", originalIndex as text}, {"ORIG_PREV", previousID}, {"ORIG_NEXT", nextID}}
end positionSnapshot

on restorePlacement(ids, nextID, previousID, originalIndex)
	repeat with i from 1 to count ids
		if item i of ids is nextID then return i
	end repeat
	repeat with i from 1 to count ids
		if item i of ids is previousID then return i + 1
	end repeat
	if originalIndex is not missing value and originalIndex is not "" then
		set pos to originalIndex as integer
		if pos > 0 and pos ≤ (count ids) then return pos
	end if
	return (count ids) + 1
end restorePlacement

-- QLab 4 dictionaries may lack the parent list property.
on containingCueList(sourceCue)
	tell application id "com.figure53.QLab.4"
		set containerCue to sourceCue
		repeat while (q type of containerCue) is not in {"Cue List", "Cart", "Cue Cart"}
			set containerCue to parent of containerCue
		end repeat
		return containerCue
	end tell
end containingCueList

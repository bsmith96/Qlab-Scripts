--------------------------------------------------------------------------------
-- 📄 Script metadata
--------------------------------------------------------------------------------
property SCRIPT_VERSION : "2.4.1"
property SCRIPT_DESCRIPTION : "Adds a Memo before, after or at both ends of the selection."
property SEPARATE_PROCESS : false
property SCRIPT_AUTHOR : "Antonio Nunes"
property URL : "https://github.com/antoniondc/Qlab-Scripts"
property QLAB_COMPATIBILITY : "4"
property REQUIRES_PERMISSIONS : "Automation (QLab)"
property DEPENDENCIES : "Applescript Utilities.scpt 1.20.0+"

-- Previous macOS annotation: "10.15.7"

--------------------------------------------------------------------------------
-- 🛠 User Variables
--------------------------------------------------------------------------------
global HEADING_POSITION
global EDIT_ONLY, QS_CONTEXT, QS_WORKSPACE, QS_LIBRARY
set modeUtils to my loadQLabUtilities()
set QS_LIBRARY to modeUtils
set QS_CONTEXT to modeUtils's beginExecution(4, true, false)
if QS_CONTEXT is missing value then return
set QS_WORKSPACE to item 3 of QS_CONTEXT

global MEMO_AUTO_CONTINUE, SECTION_NAME
QS_LIBRARY's initHeadingConfig()

--------------------------------------------------------------------------------
-- 🚀 Main Logic
--------------------------------------------------------------------------------
tell application id "com.figure53.Qlab.4" to tell QS_WORKSPACE
	set selectedCues to (selected as list)
	if (count of selectedCues) = 0 then
		QS_LIBRARY's uiHeadingSelection(HEADING_POSITION)
		return
	end if
	
	-- Capture stable IDs before the dialog or make changes the selection.
	set firstID to uniqueID of first item of selectedCues
	set lastID to uniqueID of last item of selectedCues
	set {insertBefore, insertAfter} to my headingPlan(HEADING_POSITION)
	set sectionName to text returned of (QS_LIBRARY's uiHeadingName(SECTION_NAME))
	set startLabel to sectionName
	set endLabel to sectionName
	if insertBefore and insertAfter then
		set startLabel to sectionName & " (START)"
		set endLabel to sectionName & " (END)"
	end if
	set priorIDs to uniqueID of every cue
	set madeIDs to {}
	try
		if insertAfter then my insertHeading(lastID, false, endLabel, priorIDs, madeIDs)
		if insertBefore then my insertHeading(firstID, true, startLabel, priorIDs, madeIDs)
	on error msg number n
		repeat with newID in madeIDs
			try
				set memoID to contents of newID
				set cleanupContainer to parent of cue id memoID
				delete (cue id memoID of cleanupContainer)
			on error cleanupMessage
				set msg to msg & return & cleanupMessage
			end try
		end repeat
		try
			set selected to selectedCues
		end try
		error msg number n
	end try
	set selected to selectedCues
end tell

on headingPlan(placement)
	if placement is missing value or placement is "section" or placement is "" then return {true, true}
	if placement is "before" then return {true, false}
	if placement is "after" then return {false, true}
	error "HEADING_POSITION must be before, after or section."
end headingPlan

on insertHeading(anchorID, placeBefore, memoLabel, priorIDs, madeIDs)
	global QS_WORKSPACE, MEMO_AUTO_CONTINUE
	tell application id "com.figure53.QLab.4" to tell QS_WORKSPACE
		set anchorCue to cue id anchorID
		set selected to {anchorCue}
		make type "memo"
		set newSelection to selected as list
		if (count newSelection) is not 1 then error "Cannot identify the new Memo."
		set newMemo to first item of newSelection
		set memoID to uniqueID of newMemo
		if memoID is in priorIDs or memoID is in madeIDs or (q type of newMemo) is not "Memo" then error "Cannot verify the new Memo."
		set end of madeIDs to memoID
		set anchorContainer to parent of anchorCue
		set memoContainer to parent of newMemo
		set siblings to uniqueID of every cue of anchorContainer
		if not my isPlaced(siblings, anchorID, memoID, placeBefore) then
			-- Keep the insertion point relative to its parent in the move event.
			if placeBefore then
				move (cue id memoID of memoContainer) to before (cue id anchorID of anchorContainer)
			else
				move (cue id memoID of memoContainer) to after (cue id anchorID of anchorContainer)
			end if
			set siblings to uniqueID of every cue of anchorContainer
			my verifyPlacement(siblings, anchorID, memoID, placeBefore)
		end if
		set q name of cue id memoID to memoLabel
		if MEMO_AUTO_CONTINUE then set continue mode of cue id memoID to auto_continue
	end tell
end insertHeading

on verifyPlacement(siblings, anchorID, memoID, placeBefore)
	if my isPlaced(siblings, anchorID, memoID, placeBefore) then return true
	error "QLab did not position the Memo next to the selected cue."
end verifyPlacement

on isPlaced(siblings, anchorID, memoID, placeBefore)
	set pairIDs to {anchorID, memoID}
	if placeBefore then set pairIDs to {memoID, anchorID}
	repeat with i from 1 to ((count siblings) - 1)
		if (items i thru (i + 1) of siblings) is pairIDs then return true
	end repeat
	return false
end isPlaced

on loadQLabUtilities()
	global QS_LINK_LIBRARY
	set linkedLib to missing value
	try
		set linkedLib to QS_LINK_LIBRARY
	end try
	if linkedLib is not missing value then
		linkedLib's requireLibraryVersion("1.20.0")
		return linkedLib
	end if
	set rel to "Script Libraries:Qlab:Applescript Utilities.scpt"
	try
		set p to ((path to library folder from user domain as text) & rel) as alias
	on error
		set p to ((path to library folder from local domain as text) & rel) as alias
	end try
	set lib to load script p
	if not (lib's requireLibraryVersion("1.20.0")) then error "Utilities 1.20.0 required"
	return lib
end loadQLabUtilities

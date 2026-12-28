--------------------------------------------------------------------------------
-- 📄 Script metadata
--------------------------------------------------------------------------------
property SCRIPT_VERSION : "1.1.0"
property SCRIPT_DESCRIPTION : "Splits the selected audio cue at the waveform cursor."
property SEPARATE_PROCESS : true
property SCRIPT_AUTHOR : "Unknown"
property URL : "https://github.com/antoniondc/Qlab-Scripts"
property QLAB_COMPATIBILITY : "4"
property REQUIRES_PERMISSIONS : "Automation (QLab), Automation (System Events), Accessibility"
property DEPENDENCIES : "Applescript Utilities.scpt 1.16.0+"

-- Previous macOS annotation: "10.14.6+"
-- Previous QLab annotation: "4.7+"

-- This script will copy and paste the selected cue, setting the original to end at the cursor and the copy to start from there; it requires that UI scripting be allowed for QLab (Accessibility setting under Privacy in System Preferences)
--Shift+Ctrl+X- 

-- Only works properly when run as a separate process!

global EDIT_ONLY, QS_CONTEXT, QS_WORKSPACE, QS_LIBRARY
set modeUtils to my loadQLabUtilities()
set QS_LIBRARY to modeUtils
set QS_CONTEXT to modeUtils's beginExecution(4, true, false)
if QS_CONTEXT is missing value then return
set QS_WORKSPACE to item 3 of QS_CONTEXT

tell application id "com.figure53.QLab.4" to tell QS_WORKSPACE
	
	try -- This protects against no selection (can't get last item of (selected as list))
		
		if (count of (selected as list)) is not 1 then error "Select one Audio cue."
		set selectedCue to last item of (selected as list)
		set originalID to uniqueID of selectedCue
		set originalParent to parent of selectedCue
		set previousIDs to uniqueID of every cue of originalParent
		
		if q type of selectedCue is not "Audio" then error -- Need to escape the whole script
		
		set startTime to start time of selectedCue
		set endTime to end time of selectedCue
		
		set splitTime to startTime + ((percent action elapsed of selectedCue) * (endTime - startTime))
		-- ###FIXME### As of 4.4.1, "action elapsed" reports differently between clicking in waveform and loading to time when rate ≠ 1
		
		if splitTime - startTime ≤ 1.0E-3 or endTime - splitTime ≤ 1.0E-3 then error -- No point splitting if within 1ms of top/tail
		-- "percent action elapsed" reports 99.999% not 100% when a cue is loaded to its end time, so 1ms is a limit imposed by this rounding error
		
		stop selectedCue -- Just to make it clearer what's going on
		
		-- Now, a slightly bodgy way of making sure that focus is not in the Inspector – so copy/paste works properly – and only one cue selected
		
		moveSelectionUp
		if last item of (selected as list) is not selectedCue then -- Selected cue was at the top of a cue list!
			moveSelectionDown
		end if
		
	on error msg number n
		if n is not -128 then display alert "Cannot split" message msg
		return
		
	end try
	
end tell

-- Use UI scripting to copy & paste (yuck!)

try
	tell application "System Events" to tell (first application process whose bundle identifier is "com.figure53.QLab.4")
		-- set frontmost to true -- ###TESTING### Need this line if testing from Script Editor!
		if not (QS_LIBRARY's isWorkspaceFrontmost(QS_CONTEXT)) then return
		tell application id "com.figure53.QLab.4" to tell QS_WORKSPACE
			if (uniqueID of (selected as list)'s first item) is not originalID then error "Selection changed."
		end tell
		click menu item "Copy" of menu 1 of menu bar item "Edit" of menu bar 1
		if not (QS_LIBRARY's isWorkspaceFrontmost(QS_CONTEXT)) then return
		click menu item "Paste" of menu 1 of menu bar item "Edit" of menu bar 1
	end tell
on error msg number n
	if n is not -128 then display alert "Unable to copy the audio cue" message msg
	return
end try

-- Set the times

tell application id "com.figure53.QLab.4" to tell QS_WORKSPACE
	set selectedCue to cue id originalID
	set copiedCue to last item of (selected as list)
	if uniqueID of copiedCue is in previousIDs or q type of copiedCue is not "Audio" then error "Could not verify the new Audio cue."
	if uniqueID of parent of copiedCue is not uniqueID of originalParent then error "Unexpected paste location."
	if (file target of copiedCue as text) is not (file target of selectedCue as text) then error "Unexpected pasted file."
	set end time of copiedCue to endTime
	set start time of copiedCue to splitTime
	if (start time of copiedCue) - splitTime > 0.001 or splitTime - (start time of copiedCue) > 0.001 then error "Invalid second segment."
	set end time of selectedCue to splitTime
end tell


on loadQLabUtilities()
	global QS_LINK_LIBRARY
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

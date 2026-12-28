--------------------------------------------------------------------------------
-- 📄 Script metadata
--------------------------------------------------------------------------------
property SCRIPT_VERSION : "1.2.2"
property SCRIPT_DESCRIPTION : "Toggles the active workspace between Show Mode and Edit Mode."
-- Set either property to missing value to leave that mode unchanged.
property LOCK_PLAYHEAD_EDIT : true
property LOCK_PLAYHEAD_SHOW : false
property OSC_TEXT_PORT : 53535
property SEPARATE_PROCESS : true
property SCRIPT_AUTHOR : "Antonio Nunes"
property URL : "https://github.com/antoniondc/Qlab-Scripts"
property QLAB_COMPATIBILITY : "5"
property REQUIRES_PERMISSIONS : "Automation (QLab), local OSC control"
property DEPENDENCIES : "Applescript Utilities.scpt 1.20.0+"

--------------------------------------------------------------------------------
-- Main execution
--------------------------------------------------------------------------------
global SHOW_MODE_CHECK, EDIT_ONLY, QS_CONTEXT, QS_WORKSPACE, QS_LIBRARY
set modeUtils to my loadQLabUtilities()
set QS_LIBRARY to modeUtils
set QS_CONTEXT to modeUtils's beginExecution(5, true, true)
if QS_CONTEXT is missing value then return
set QS_WORKSPACE to item 3 of QS_CONTEXT
QS_LIBRARY's initShowModeConfig()
tell application id "com.figure53.QLab.5" to set wasShow to show mode of QS_WORKSPACE
if SHOW_MODE_CHECK and not wasShow then
	set wsKey to item 2 of QS_CONTEXT
	try
		set volumeInfo to QS_LIBRARY's showOperation({"status", wsKey})
	on error why
		set volumeInfo to "⚠ Main Volume unavailable • " & why
	end try
	tell application id "com.figure53.QLab.5" to tell QS_WORKSPACE
		set brokenCount to count (every cue whose broken is true)
		set offCount to count (every cue whose armed is false)
	end tell
	try
		display dialog (volumeInfo & return & return & "Broken • " & brokenCount & return & "Disarmed • " & offCount) buttons {"Cancel", "Enter Show Mode"} default button "Enter Show Mode" cancel button "Cancel" with title "Show Mode • Preflight"
	on error number -128
		return
	end try
	if not (QS_LIBRARY's isWorkspaceFrontmost(QS_CONTEXT)) then error "Workspace changed."
end if

try
	tell application id "com.figure53.QLab.5"

		if (count of workspaces) is 0 then return

		-- Identify the active workspace
		set workspaceID to item 2 of QS_CONTEXT

		-- Toggle between Show Mode and Edit Mode
		tell (first workspace whose unique id is workspaceID)
			if show mode is not wasShow then return
			set show mode to not wasShow
			set inShow to show mode
		end tell

	end tell

	my applyPlayheadLock(workspaceID, inShow)

on error errMsg number errNum
	QS_LIBRARY's uiShowModeError(errMsg)
end try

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

on applyPlayheadLock(wsID, inShow)
	set lockValue to LOCK_PLAYHEAD_EDIT
	if inShow then set lockValue to LOCK_PLAYHEAD_SHOW
	if lockValue is missing value then return
	set flag to "0"
	if lockValue then set flag to "1"
	set msg to "/workspace/" & wsID & "/settings/general/selectionIsPlayhead " & flag
	do shell script "/usr/bin/printf %s " & quoted form of msg & " | /usr/bin/nc -u -w 1 127.0.0.1 " & (OSC_TEXT_PORT as integer) & " >/dev/null 2>&1 &"
end applyPlayheadLock

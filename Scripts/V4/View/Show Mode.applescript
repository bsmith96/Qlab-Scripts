--------------------------------------------------------------------------------
-- 📄 Script metadata
--------------------------------------------------------------------------------
property SCRIPT_VERSION : "1.2.2"
property SCRIPT_DESCRIPTION : "Toggles the active workspace between Show Mode and Edit Mode."
property SEPARATE_PROCESS : true
property SCRIPT_AUTHOR : "Antonio Nunes"
property URL : "https://github.com/antoniondc/Qlab-Scripts"
property QLAB_COMPATIBILITY : "4.7+"
property REQUIRES_PERMISSIONS : "Automation (QLab)"
property DEPENDENCIES : "Applescript Utilities.scpt 1.20.0+"

--------------------------------------------------------------------------------
-- Main execution
--------------------------------------------------------------------------------
global SHOW_MODE_CHECK, EDIT_ONLY, QS_CONTEXT, QS_WORKSPACE, QS_LIBRARY
set modeUtils to my loadQLabUtilities()
set QS_LIBRARY to modeUtils
set QS_CONTEXT to modeUtils's beginExecution(4, true, true)
if QS_CONTEXT is missing value then return
set QS_WORKSPACE to item 3 of QS_CONTEXT
QS_LIBRARY's initShowModeConfig()
set workspaceID to item 2 of QS_CONTEXT
try
	tell application id "com.figure53.QLab.4"
		if (unique id of front workspace) is not workspaceID then error "Workspace changed."
		set wasShow to show mode of QS_WORKSPACE
		if SHOW_MODE_CHECK and not wasShow then
			tell QS_WORKSPACE
				set brokenCount to count (every cue whose broken is true)
				set offCount to count (every cue whose armed is false)
			end tell
		end if
	end tell
	if SHOW_MODE_CHECK and not wasShow then
		display dialog ("Broken • " & brokenCount & return & "Disarmed • " & offCount) buttons {"Cancel", "Enter Show Mode"} default button "Enter Show Mode" cancel button "Cancel" with title "Show Mode • Preflight"
	end if

	-- Resolve the workspace again after the dialog. Never toggle a changed state.
	tell application id "com.figure53.QLab.4"
		if (unique id of front workspace) is not workspaceID then error "Workspace changed."
		tell (first workspace whose unique id is workspaceID)
			if show mode is not wasShow then return
			set show mode to not wasShow
			if show mode is wasShow then error "QLab did not confirm the mode change."
		end tell
	end tell
on error errMsg number errNum
	if errNum is -128 then return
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

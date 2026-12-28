--------------------------------------------------------------------------------
-- 📄 Script metadata
--------------------------------------------------------------------------------
property SCRIPT_VERSION : "1.5"
property SCRIPT_DESCRIPTION : "Sends GO and advances past disarmed cues."
property SEPARATE_PROCESS : true
property SCRIPT_AUTHOR : "Mic Pool / Refactored by Antonio Nunes"
property URL : "https://qlab.app/cookbook/"
property QLAB_COMPATIBILITY : "4"
property REQUIRES_PERMISSIONS : "Automation (QLab)"
property DEPENDENCIES : "Applescript Utilities.scpt 1.9.0+"

-- Checks if the current cue is disarmed and skips to the next armed cue, with error handling for empty selection. Uses QLab ID from Applescript Utilities.
-- Previous macOS annotation: "10.15.7"

-- @changelog
--   v1.0  
--   v1.2  + added check for empty selection to prevent errors
--   v1.3  + converted to qlabCode string execution
--   v1.4  + fixed escaping for qlabCode string to avoid syntax error
--   v1.5  + integrated Applescript Utilities for QLab ID

--------------------------------------------------------------------------------
-- 🚀 QLab code string generation
--------------------------------------------------------------------------------
global EDIT_ONLY, QS_CONTEXT, QS_WORKSPACE, QS_LIBRARY
set modeUtils to my loadQLabUtilities()
set QS_LIBRARY to modeUtils
set QS_CONTEXT to modeUtils's beginExecution(4, true, false)
if QS_CONTEXT is missing value then return
set QS_WORKSPACE to item 3 of QS_CONTEXT

tell application id "com.figure53.QLab.4" to tell QS_WORKSPACE
	go
	set doSkip to true
	repeat until doSkip is false
		set selectedCues to (selected as list)
		if (count of selectedCues) is 0 then
			log "No cue selected. Exiting script."
			exit repeat
		end if
		set thecue to last item of selectedCues
		if armed of thecue is false then
			set previousID to unique id of thecue
			moveSelectionDown
			if (count of selected) is 0 then exit repeat
			if unique id of last item of (selected as list) is previousID then exit repeat
		else
			set doSkip to false
		end if
	end repeat
end tell

on loadQLabUtilities()
	global QS_LINK_LIBRARY
	set linkedLib to missing value
	try
		set linkedLib to QS_LINK_LIBRARY
	end try
	if linkedLib is not missing value then
		linkedLib's requireLibraryVersion("1.9.0")
		return linkedLib
	end if
	set rel to "Script Libraries:Qlab:Applescript Utilities.scpt"
	try
		set p to ((path to library folder from user domain as text) & rel) as alias
	on error
		set p to ((path to library folder from local domain as text) & rel) as alias
	end try
	set lib to load script p
	if not (lib's requireLibraryVersion("1.9.0")) then error "Utilities 1.9.0 required"
	return lib
end loadQLabUtilities

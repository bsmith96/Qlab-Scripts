--------------------------------------------------------------------------------
-- 📄 Script metadata
--------------------------------------------------------------------------------
property SCRIPT_VERSION : "1.0.0"
property SCRIPT_DESCRIPTION : "Assigns colors according to cue type."
property SEPARATE_PROCESS : false
property SCRIPT_AUTHOR : "Unknown"
property URL : "https://github.com/antoniondc/Qlab-Scripts"
property QLAB_COMPATIBILITY : "4"
property REQUIRES_PERMISSIONS : "Automation (QLab)"
property DEPENDENCIES : "Applescript Utilities.scpt 1.9.0+"

global EDIT_ONLY, QS_CONTEXT, QS_WORKSPACE, QS_LIBRARY
set modeUtils to my loadQLabUtilities()
set QS_LIBRARY to modeUtils
set QS_CONTEXT to modeUtils's beginExecution(4, true, false)
if QS_CONTEXT is missing value then return
set QS_WORKSPACE to item 3 of QS_CONTEXT

(*
Tested with QLab v3.2.14 Oct 2018
Please report any issues to robotlightsyou@gmail.com with subject "QLAB 3 template issues"
*)

-- Apply colors directly to the selected cues in the captured workspace.

tell application id "com.figure53.QLab.4" to tell QS_WORKSPACE
	set selectedCues to (selected as list)
	repeat with targetQ in selectedCues
		if q type of targetQ is "group" then
			set myColor to "green"
			set q color of targetQ to myColor
			
		else if q type of targetQ is in {"osc", "midi", "midi file", "timecode", "script"} then
			set myColor to "blue"
			set q color of targetQ to myColor
			
		else if q type of targetQ is in {"audio", "video", "camera", "titles", "mic", "fade"} then
			set myColor to "purple"
			set q color of targetQ to myColor
			
		else if q type of targetQ is in {"target", "stop", "start", "goto", "devamp", "load", "pause", "reset"} then
			set myColor to "gray"
			set q color of targetQ to myColor
			
		else if q type of targetQ is in {"arm", "disarm", "wait"} then
			set myColor to "orange"
			set q color of targetQ to myColor
			
		else if q type of targetQ is "memo" then
			set myColor to "yellow"
			set q color of targetQ to myColor
			
		else if q number of targetQ is "" then
			set myColor to "none"
			set q color of targetQ to myColor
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

--------------------------------------------------------------------------------
-- Global Define - Create Line Check Cues
--------------------------------------------------------------------------------
global SHOW_NOTIFICATIONS, EDIT_ONLY
set EDIT_ONLY to true -- Run only in Edit mode
--set SHOW_NOTIFICATIONS to false

global TARGET_LIST_NAME, SOUNDCHECK_MODE, LINE_CHECK_POPUP, FADE_DURATION, FOLLOW_WAIT
--set TARGET_LIST_NAME to ""
--set SOUNDCHECK_MODE to "speech" -- "audio", "speech"
--set LINE_CHECK_POPUP to false
set FADE_DURATION to 1
set FOLLOW_WAIT to 2 -- valor em segundos, "" para Manual

--------------------------------------------------------------------------------
-- Inicializa as Utilities
--------------------------------------------------------------------------------
set utils to my loadQLabUtilities()
utils's runRecall("Tools:Create Line Check Cues.scpt")

on loadQLabUtilities()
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

--------------------------------------------------------------------------------
-- Script metadata
--------------------------------------------------------------------------------
property SCRIPT_ID : "qlab.recall.create-line-check-cues"
property SCRIPT_VERSION : "4.3.4"
property SCRIPT_DESCRIPTION : "Builds a line check group in the target cue list."
property SEPARATE_PROCESS : false
property SCRIPT_AUTHOR : "Antonio Nunes / Based on Ben Smith & Rich Walsh"
property URL : "https://github.com/antoniondc/Qlab-Scripts/wiki/Create-Line-Check-Cues"
property QLAB_COMPATIBILITY : "4, 5"
property REQUIRES_PERMISSIONS : "Automation (QLab)"
property DEPENDENCIES : "Applescript Utilities.scpt 1.9.0+, Create Line Check Cues.scpt"

--------------------------------------------------------------------------------
-- Global Define - Add Disarm Cue
--------------------------------------------------------------------------------
global SHOW_NOTIFICATIONS, EDIT_ONLY
set EDIT_ONLY to true -- Run only in Edit mode
--set SHOW_NOTIFICATIONS to false

global TARGET_LIST_NAME, CUE_TYPE, APPEND_TARGET_TO_NAME, USE_DIRECT_SELECTION_TARGET, ADD_CUE_POPUP, CREATE_LIST_IF_MISSING, SET_CUE_ARMED, SET_CUE_CONTINUE, SET_CUE_AUTOLOAD, SET_CUE_FLAGGED, SKIP_IF_DISARMED

--set TARGET_LIST_NAME to ""
set CUE_TYPE to "disarm" -- "audio", "video", "start", "pause", "stop", "devamp", "fade"....
--set APPEND_TARGET_TO_NAME to true
--set USE_DIRECT_SELECTION_TARGET to true
--set ADD_CUE_POPUP to true -- Choose destination
--set CREATE_LIST_IF_MISSING to false
--set SET_CUE_ARMED to false
--set SET_CUE_CONTINUE to "continue" -- "continue", "follow", "do not continue"
--set SET_CUE_AUTOLOAD to true
--set SET_CUE_FLAGGED to true
--set SKIP_IF_DISARMED to false -- QLab 5

--------------------------------------------------------------------------------
-- Inicializa as Utilities
--------------------------------------------------------------------------------
set utils to my loadQLabUtilities()
utils's runRecall("Cue:Add Cue.scpt")

on loadQLabUtilities()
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

--------------------------------------------------------------------------------
-- Script metadata
--------------------------------------------------------------------------------
property SCRIPT_ID : "qlab.recall.add-cue-disarm"
property SCRIPT_VERSION : "5.0.3"
property SCRIPT_DESCRIPTION : "Creates a Disarm cue using the configured settings."
property SEPARATE_PROCESS : false
property SCRIPT_AUTHOR : "Antonio Nunes"
property URL : "https://github.com/antoniondc/Qlab-Scripts/wiki/Add-Cue"
property QLAB_COMPATIBILITY : "4, 5"
property REQUIRES_PERMISSIONS : "Automation (QLab)"
property DEPENDENCIES : "Applescript Utilities.scpt 1.16.0+, Add Cue.scpt"

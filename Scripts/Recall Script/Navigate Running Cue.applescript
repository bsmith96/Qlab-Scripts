--------------------------------------------------------------------------------
-- Global Define - Navigate Running Cue
--------------------------------------------------------------------------------
global SHOW_NOTIFICATIONS, EDIT_ONLY
set EDIT_ONLY to true -- Run only in Edit mode
--set SHOW_NOTIFICATIONS to false

global USER_CUE_MODE, NAVCUES_POPUP, USER_DIRECTION, USER_PRESELECT_CUE, USER_INCLUDE_INDIRECT_MEDIA, USER_OUTPUT_COLUMN, USER_THRESH
set USER_CUE_MODE to "RUNNING" -- "SHARED", "BROKEN", "LOADED", "PAUSED", "RUNNING", "AUDIO", "VIDEO", "OUTPUT"
--set NAVCUES_POPUP to false -- true = popup selection, false = direct navigation
--set USER_DIRECTION to "previous" -- "forward" or "previous"
--set USER_PRESELECT_CUE to false -- true = preselect next/previous cue in list
--set USER_INCLUDE_INDIRECT_MEDIA to true
--set USER_OUTPUT_COLUMN to 1 -- For "OUTPUT" mode only, 0 for "MASTER"
--set USER_THRESH to -100 -- Output level threshold (dB)

--------------------------------------------------------------------------------
-- Inicializa as Utilities
--------------------------------------------------------------------------------
set utils to my loadQLabUtilities()
utils's runRecall("View:Navigate Cues.scpt")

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
property SCRIPT_ID : "qlab.recall.navigate-running-cue"
property SCRIPT_VERSION : "3.6.2"
property SCRIPT_DESCRIPTION : "Selects cues using the running navigation filter."
property SEPARATE_PROCESS : false
property SCRIPT_AUTHOR : "Antonio Nunes"
property URL : "https://github.com/antoniondc/Qlab-Scripts/wiki/Navigate-Cues"
property QLAB_COMPATIBILITY : "4, 5"
property REQUIRES_PERMISSIONS : "Automation (QLab)"
property DEPENDENCIES : "Applescript Utilities.scpt 1.9.0+, Navigate Cues.scpt"

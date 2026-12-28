--------------------------------------------------------------------------------
-- Global Define - Navigate Fade Cue
--------------------------------------------------------------------------------
global SHOW_NOTIFICATIONS, EDIT_ONLY
set EDIT_ONLY to false -- Inspection is available in both modes
--set SHOW_NOTIFICATIONS to false

global USER_CUE_MODE, NAVCUES_POPUP, USER_DIRECTION, USER_PRESELECT_CUE, USER_INCLUDE_INDIRECT_MEDIA, USER_OUTPUT_COLUMN, USER_THRESH
set USER_CUE_MODE to "FADE"
set NAVCUES_POPUP to true
set USER_PRESELECT_CUE to false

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
property SCRIPT_ID : "qlab.recall.navigate-fade"
property SCRIPT_VERSION : "1.0.1"
property SCRIPT_DESCRIPTION : "Inspects Fades sharing the selected target."
property SEPARATE_PROCESS : false
property SCRIPT_AUTHOR : "Antonio Nunes"
property URL : "https://github.com/antoniondc/Qlab-Scripts/wiki/Navigate-Cues"
property QLAB_COMPATIBILITY : "5"
property REQUIRES_PERMISSIONS : "Automation (QLab)"
property DEPENDENCIES : "Applescript Utilities.scpt 1.9.0+, Navigate Cues.scpt"

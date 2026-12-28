--------------------------------------------------------------------------------
-- Global Define - Set Level
--------------------------------------------------------------------------------
global SHOW_NOTIFICATIONS, EDIT_ONLY
--set EDIT_ONLY to true -- Run only in Edit mode
--set SHOW_NOTIFICATIONS to false

global LEVEL_DB, LEVEL_MATRIX_LIST, RELATIVE_MODE, LEVEL_POPUP
set LEVEL_DB to -2.5
set LEVEL_MATRIX_LIST to {{0, 0}} -- {{0,0},{1,0},{2,0}}
set RELATIVE_MODE to true
--set LEVEL_POPUP to true

--------------------------------------------------------------------------------
-- Inicializa as Utilities
--------------------------------------------------------------------------------
set utils to my loadQLabUtilities()
utils's runRecall("Cue:Inspector:Audio Level:Set Level.scpt")

on loadQLabUtilities()
	set rel to "Script Libraries:Qlab:Applescript Utilities.scpt"
	try
		set p to ((path to library folder from user domain as text) & rel) as alias
	on error
		set p to ((path to library folder from local domain as text) & rel) as alias
	end try
	set lib to load script p
	if not (lib's requireLibraryVersion("1.16.1")) then error "Utilities 1.16.1 required"
	return lib
end loadQLabUtilities

--------------------------------------------------------------------------------
-- Script metadata
--------------------------------------------------------------------------------
property SCRIPT_ID : "qlab.recall.set-level-minus-2-5"
property SCRIPT_VERSION : "1.3.3"
property SCRIPT_DESCRIPTION : "Adjusts the configured level by -2.5 dB."
property SEPARATE_PROCESS : false
property SCRIPT_AUTHOR : "Antonio Nunes"
property URL : "https://github.com/antoniondc/Qlab-Scripts/wiki/Set-Level"
property QLAB_COMPATIBILITY : "4, 5"
property REQUIRES_PERMISSIONS : "Automation (QLab)"
property DEPENDENCIES : "Applescript Utilities.scpt 1.16.1+, Set Level.scpt"

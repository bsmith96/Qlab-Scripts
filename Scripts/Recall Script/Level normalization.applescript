--------------------------------------------------------------------------------
-- Global Define - Level Normalization
--------------------------------------------------------------------------------
global SHOW_NOTIFICATIONS, EDIT_ONLY
set EDIT_ONLY to true -- Run only in Edit mode
--set SHOW_NOTIFICATIONS to false

global LEVEL_MATRIX_LIST, REFERENCE_LEVEL
set LEVEL_MATRIX_LIST to {{1, 0}, {2, 0}} -- {{0,0},{1,0},{2,0}}
--set REFERENCE_LEVEL to -24 -- Default LUFS reference
--AUTO_CONVERT_AUDIO to false

--------------------------------------------------------------------------------
-- Inicializa as Utilities
--------------------------------------------------------------------------------
set utils to my loadQLabUtilities()
utils's runRecall("Cue:Inspector:Audio Level:Level Normalize:Level Normalize.scpt")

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
property SCRIPT_ID : "qlab.recall.level-normalization"
property SCRIPT_VERSION : "2024.3.2"
property SCRIPT_DESCRIPTION : "Measures loudness and adjusts selected audio cues to a reference LUFS level."
property SEPARATE_PROCESS : false
property SCRIPT_AUTHOR : "Mic pool + Refatorado por Antonio"
property URL : "https://github.com/antoniondc/Qlab-Scripts/wiki/Level-Normalize"
property QLAB_COMPATIBILITY : "4, 5"
property REQUIRES_PERMISSIONS : "Automation (QLab)"
property DEPENDENCIES : "Applescript Utilities.scpt 1.16.0+, Level Normalize.scpt"

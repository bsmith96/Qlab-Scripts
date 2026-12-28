--------------------------------------------------------------------------------
-- Global Define - Shuffles Child Cues Inside a Group
--------------------------------------------------------------------------------
global SHOW_NOTIFICATIONS, EDIT_ONLY
--set EDIT_ONLY to true -- Run only in Edit mode
--set SHOW_NOTIFICATIONS to false

global GROUP_CUE_NUMBER, OVERLAP_SECONDS, SHUFFLE_ENABLED, AUTO_START_GROUP, AVOID_SAME_ORDER
--set GROUP_CUE_NUMBER to "FOLD001"
--set OVERLAP_SECONDS to -1
--set SHUFFLE_ENABLED to true
--set AUTO_START_GROUP to true
--set AVOID_SAME_ORDER to true

--------------------------------------------------------------------------------
-- Inicializa as Utilities
--------------------------------------------------------------------------------
set utils to my loadQLabUtilities()
utils's runRecall("SFX Variations:Shuffles child cues inside a Group.scpt")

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
property SCRIPT_ID : "qlab.recall.shuffles-child-cues-inside-a-group"
property SCRIPT_VERSION : "1.3.3"
property SCRIPT_DESCRIPTION : "Shuffles child cues and configures auto-follow playback."
property SEPARATE_PROCESS : true
property SCRIPT_AUTHOR : "Antonio Nunes"
property URL : "https://github.com/antoniondc/Qlab-Scripts/wiki/Shuffles-child-cues-inside-a-Group"
property QLAB_COMPATIBILITY : "4, 5"
property REQUIRES_PERMISSIONS : "Automation (QLab)"
property DEPENDENCIES : "Applescript Utilities.scpt 1.9.0+, Shuffles child cues inside a Group.scpt"

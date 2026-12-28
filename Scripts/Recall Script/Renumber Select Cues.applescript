--------------------------------------------------------------------------------
-- Global Define - Renumber Select Cues
--------------------------------------------------------------------------------
global SHOW_NOTIFICATIONS, EDIT_ONLY
set EDIT_ONLY to true -- Run only in Edit mode
--set SHOW_NOTIFICATIONS to false

global APPLY_TO, DEFAULT_INCREMENT, PREFIX_POPUP, SUFFIX_POPUP, INCREMENT_POPUP, USE_GROUP_SUFFIX
--set APPLY_TO to "q name" -- "q name", "q number"
--set DEFAULT_INCREMENT to 10
--set PREFIX_POPUP to false
--set SUFFIX_POPUP to true
--set INCREMENT_POPUP to true
--set USE_GROUP_SUFFIX to false

--------------------------------------------------------------------------------
-- Inicializa as Utilities
--------------------------------------------------------------------------------
set utils to my loadQLabUtilities()
utils's runRecall("Tools:Renumber select cues.scpt")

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
property SCRIPT_ID : "qlab.recall.renumber-select-cues"
property SCRIPT_VERSION : "4.5.2"
property SCRIPT_DESCRIPTION : "Renumbers selected cues with configurable padding, prefixes and suffixes."
property SEPARATE_PROCESS : false
property SCRIPT_AUTHOR : "Antonio Nunes"
property URL : "https://github.com/antoniondc/Qlab-Scripts/wiki/Renumber-select-cues"
property QLAB_COMPATIBILITY : "4, 5"
property REQUIRES_PERMISSIONS : "Automation (QLab)"
property DEPENDENCIES : "Applescript Utilities.scpt 1.9.0+, Renumber select cues.scpt"

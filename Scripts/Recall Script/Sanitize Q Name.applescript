--------------------------------------------------------------------------------
-- Global Define - Sanitize Q Name
--------------------------------------------------------------------------------
global SHOW_NOTIFICATIONS, EDIT_ONLY
set EDIT_ONLY to true -- Run only in Edit mode
--set SHOW_NOTIFICATIONS to false

global FORBIDDEN_EXTENSIONS, NORMALIZE_TO_LOWER, REMOVE_DOUBLE_SPACES, REMOVE_LEADING_NUMBERS, ADD_PREFIX_SUFFIX, APPLY_TO -- Optional overrides
--set FORBIDDEN_EXTENSIONS to {".mp3", ".wav", ".mp4"}
--set NORMALIZE_TO_LOWER to true
--set REMOVE_DOUBLE_SPACES to true
--set REMOVE_LEADING_NUMBERS to true
--set ADD_PREFIX_SUFFIX to false
--set APPLY_TO to "q name" -- Renumber step only: "q name" or "q number"

--------------------------------------------------------------------------------
-- Inicializa as Utilities
--------------------------------------------------------------------------------
set utils to my loadQLabUtilities()
utils's runRecall("Tools:Sanitize Q Name.scpt")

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
property SCRIPT_ID : "qlab.recall.sanitize-q-name"
property SCRIPT_VERSION : "2.4.2"
property SCRIPT_DESCRIPTION : "Removes unwanted file extensions from cue names and optionally renumbers cues."
property SEPARATE_PROCESS : true
property SCRIPT_AUTHOR : "Antonio Nunes / Based on Sam Schloegel's work"
property URL : "https://github.com/antoniondc/Qlab-Scripts/wiki/Sanitize-Q-Name"
property QLAB_COMPATIBILITY : "4, 5"
property REQUIRES_PERMISSIONS : "Automation (QLab)"
property DEPENDENCIES : "Applescript Utilities.scpt 1.9.0+, Sanitize Q Name.scpt, Renumber select cues.scpt (optional)"

--------------------------------------------------------------------------------
-- Global Define - Cue Expiration Status
--------------------------------------------------------------------------------
global SHOW_NOTIFICATIONS, EDIT_ONLY
--set EDIT_ONLY to true -- Run only in Edit mode
--set SHOW_NOTIFICATIONS to false

global EXP_ACTION, EXP_RESULT
set EXP_RESULT to missing value
set EXP_ACTION to "status"

--------------------------------------------------------------------------------
-- Inicializa as Utilities
--------------------------------------------------------------------------------
set utils to my loadQLabUtilities()
utils's runRecallForVersion("Tools:Cue Expiration Control.scpt", 5, "Cue Expiration")
return EXP_RESULT

on loadQLabUtilities()
	set rel to "Script Libraries:Qlab:Applescript Utilities.scpt"
	try
		set p to ((path to library folder from user domain as text) & rel) as alias
	on error
		set p to ((path to library folder from local domain as text) & rel) as alias
	end try
	set lib to load script p
	if not (lib's requireLibraryVersion("1.23.0")) then error "Utilities 1.23.0 required"
	return lib
end loadQLabUtilities

--------------------------------------------------------------------------------
-- Script metadata
--------------------------------------------------------------------------------
property SCRIPT_ID : "qlab.recall.cue-expiration-status"
property SCRIPT_VERSION : "1.4.3"
property SEPARATE_PROCESS : true
property URL : "https://github.com/antoniondc/Qlab-Scripts/wiki/Cue-Expiration"
property QLAB_COMPATIBILITY : "5"
property SCRIPT_DESCRIPTION : "Cue Expiration status"
property SCRIPT_AUTHOR : "Antonio Nunes"
property REQUIRES_PERMISSIONS : "Automation (QLab)"
property DEPENDENCIES : "Applescript Utilities.scpt 1.23.0+, Cue Expiration Control.scpt, exp-engine.pl"

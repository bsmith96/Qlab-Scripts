--------------------------------------------------------------------------------
-- Global Define - Auto Save
--------------------------------------------------------------------------------
global SHOW_NOTIFICATIONS, EDIT_ONLY
--set EDIT_ONLY to true -- Run only in Edit mode
--set SHOW_NOTIFICATIONS to false

--------------------------------------------------------------------------------
-- Inicializa as Utilities
-------------------------------------------------------------------
set utils to my loadQLabUtilities()
utils's runRecallForVersion("Files:AutoSave.scpt", 4, "AutoSave")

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
property SCRIPT_ID : "qlab.recall.autosave"
property SCRIPT_VERSION : "1.1.3"
property SCRIPT_DESCRIPTION : "Creates a backup of the current QLab workspace."
property SEPARATE_PROCESS : false
property SCRIPT_AUTHOR : "Antonio Nunes"
property URL : "https://github.com/antoniondc/Qlab-Scripts/wiki/AutoSave"
property QLAB_COMPATIBILITY : "4"
property REQUIRES_PERMISSIONS : "Automation (QLab), Automation (Finder), Read/write access to project files"
property DEPENDENCIES : "Applescript Utilities.scpt 1.23.0+, AutoSave.scpt"

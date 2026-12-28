--------------------------------------------------------------------------------
-- Global Define - Startup Scripts
--------------------------------------------------------------------------------
global SHOW_NOTIFICATIONS, EDIT_ONLY
set EDIT_ONLY to false
--set SHOW_NOTIFICATIONS to false

global STARTUP_MODE, STARTUP_QNUMBER, STARTUP_CONFIG_NUMBER, TARGET_LIST_NAME, STARTUP_LIST_NAME, STARTUP_INTERVAL, STARTUP_SHOW_ERRORS
set STARTUP_MODE to "RUN" -- RUN | CONFIG (create or reveal Memo)
-- set STARTUP_INTERVAL to 0.2
-- set STARTUP_SHOW_ERRORS to true
-- set TARGET_LIST_NAME to "Script Files" -- Memo destination; default Script Files
-- STARTUP_LIST_NAME remains supported for older customized Recalls.
-- set STARTUP_QNUMBER to "Startup Scripts"
-- set STARTUP_CONFIG_NUMBER to "Startup Scripts|Config"

--------------------------------------------------------------------------------
-- Inicializa as Utilities
--------------------------------------------------------------------------------
set utils to my loadQLabUtilities()
utils's runRecallWithAlert("Tools:Startup Scripts.scpt", "Startup Scripts")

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
property SCRIPT_ID : "qlab.recall.startup-scripts"
property SCRIPT_VERSION : "1.0.5"
property SCRIPT_DESCRIPTION : "Starts configured scripts or reveals their configuration Memo."
property SEPARATE_PROCESS : true
property SCRIPT_AUTHOR : "Antonio Nunes"
property URL : "https://github.com/antoniondc/Qlab-Scripts/wiki/Startup-Scripts"
property QLAB_COMPATIBILITY : "4, 5"
property REQUIRES_PERMISSIONS : "Automation (QLab)"
property DEPENDENCIES : "Applescript Utilities.scpt 1.23.0+, Startup Scripts.scpt"

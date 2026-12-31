--------------------------------------------------------------------------------
-- Global Define - Show Logger (Create Marks)
--------------------------------------------------------------------------------
global SHOW_NOTIFICATIONS, EDIT_ONLY
set EDIT_ONLY to true -- Run only in Edit mode
--set SHOW_NOTIFICATIONS to false

global LOG_ACTION, LOG_LABEL
set LOG_ACTION to "create_marks"
set LOG_LABEL to ""

--------------------------------------------------------------------------------
-- Inicializa as Utilities
--------------------------------------------------------------------------------
set utils to my loadQLabUtilities()
-- Blank in generic Recalls. Setup binds Script Cues to their own workspace.
set loggerWorkspaceID to ""
set loggerMajor to last character of (utils's qlabIdentifier(missing value))
utils's runRecallForWorkspace("Tools:Show Logger.scpt", loggerMajor, loggerWorkspaceID)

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
property SCRIPT_ID : "qlab.recall.show-logger-create-marks"
property SCRIPT_VERSION : "1.0.3"
property SCRIPT_DESCRIPTION : "Create numbered marks or START and END pairs in Edit mode."
property SEPARATE_PROCESS : true
property SCRIPT_AUTHOR : "Antonio Nunes"
property URL : "https://github.com/antoniondc/Qlab-Scripts/wiki/Show-Logger"
property QLAB_COMPATIBILITY : "4, 5"
property REQUIRES_PERMISSIONS : "Automation (QLab), Documents folder"
property DEPENDENCIES : "Applescript Utilities.scpt 1.23.0+, Show Logger.scpt, Show Logger runtime"

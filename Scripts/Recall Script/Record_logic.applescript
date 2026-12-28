--------------------------------------------------------------------------------
-- Global Define - Record_Logic
--------------------------------------------------------------------------------
global SHOW_NOTIFICATIONS, EDIT_ONLY
set EDIT_ONLY to true -- Run only in Edit mode
--set SHOW_NOTIFICATIONS to false

--------------------------------------------------------------------------------
-- Inicializa as Utilities
--------------------------------------------------------------------------------
set utils to my loadQLabUtilities()
utils's runRecall("Control:Applications:Logic Pro:Record_logic.scpt")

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
property SCRIPT_ID : "qlab.recall.record-logic"
property SCRIPT_VERSION : "1.0.2"
property SCRIPT_DESCRIPTION : "Sends the record shortcut to Logic Pro X and returns focus to QLab."
property SEPARATE_PROCESS : false
property SCRIPT_AUTHOR : "Unknown"
property URL : "https://github.com/antoniondc/Qlab-Scripts/wiki/Record-logic"
property QLAB_COMPATIBILITY : "4, 5"
property REQUIRES_PERMISSIONS : "Automation (QLab), Automation (System Events), Accessibility, Automation (Logic Pro X)"
property DEPENDENCIES : "Applescript Utilities.scpt 1.9.0+, Record_logic.scpt, Logic Pro X"

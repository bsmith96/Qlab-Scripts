--------------------------------------------------------------------------------
-- Global Define - Show Selection
--------------------------------------------------------------------------------
global SHOW_NOTIFICATIONS, EDIT_ONLY
set EDIT_ONLY to true -- Run only in Edit mode
--set SHOW_NOTIFICATIONS to false

global FOCUS_DIALOGS, SHOW_SEL_MODE, RUN_MODE_DEFAULT, SHOW_CUE_INPUT_MODE, SHOW_EXCLUDED_LISTS
set SHOW_SEL_MODE to "B" -- A: Cue Lists | B: Character / Cast
set RUN_MODE_DEFAULT to "AUTO" -- AUTO | MANUAL | ADD | PROMPT
--set FOCUS_DIALOGS to true
--set SHOW_CUE_INPUT_MODE to "PROMPT" -- PROMPT | LIST | MANUAL
--set SHOW_EXCLUDED_LISTS to {"Script Cart", "Script File", "Script Files", "Cut List"}

--------------------------------------------------------------------------------
-- Initialise Utilities and run the installed version
--------------------------------------------------------------------------------
set utils to my loadQLabUtilities()
utils's runRecallWithAlert("Tools:Show Selection.scpt", "Show Selection")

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

-- Previous macOS annotation: "10.14.6+" -- Compatibility target; not runtime-tested
-- Previous QLab annotation: "4.7+" -- Compatibility target; not runtime-tested
--------------------------------------------------------------------------------
-- Script metadata
--------------------------------------------------------------------------------
property SCRIPT_ID : "qlab.recall.show-selection"
property SCRIPT_VERSION : "1.1.2"
property SCRIPT_DESCRIPTION : "Runs Show Selection in automatic cast selection mode."
property SEPARATE_PROCESS : true
property SCRIPT_AUTHOR : "Antonio Nunes"
property URL : "https://github.com/antoniondc/Qlab-Scripts/wiki/Show-Selection"
property QLAB_COMPATIBILITY : "4, 5"
property REQUIRES_PERMISSIONS : "Automation (QLab)"
property DEPENDENCIES : "Applescript Utilities.scpt 1.23.0+, Show Selection.scpt"

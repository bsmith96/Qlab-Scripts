--------------------------------------------------------------------------------
-- Global Define - Toggle Skip if Disarmed
--------------------------------------------------------------------------------
global SHOW_NOTIFICATIONS, EDIT_ONLY
EDIT_ONLY to true -- Run only in Edit mode
--set SHOW_NOTIFICATIONS to false

global CUE_PROPERTY, RELATIVE_MODE, MULTITOGGLE_POPUP, MULTITOGGLE_EXACT_MATCH, MULTITOGGLE_SCOPE_SELECTED_ONLY
set CUE_PROPERTY to "skipdiarm" -- "armed" | "flagged" | "autoload" | "skipdiarm" (QLab 5)
set RELATIVE_MODE to false -- true/false
--set MULTITOGGLE_POPUP to true -- true/false : if true, ask a search string before toggling
--set MULTITOGGLE_EXACT_MATCH to true -- true/false : match exactly vs contains
--set MULTITOGGLE_SCOPE_SELECTED_ONLY to  false -- true = s� atua dentro da sele��o atual, mesmo quando usar popup / false = pode buscar cues no workspace inteiro quando usar popup

--------------------------------------------------------------------------------
-- Inicializa as Utilities
--------------------------------------------------------------------------------
set utils to my loadQLabUtilities()
utils's runRecall("Cue:Inspector:Basics:QLab Multi Toggle.scpt")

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
property SCRIPT_ID : "qlab.recall.toggle-skip-if-disarmed"
property SCRIPT_VERSION : "1.0.2"
property SCRIPT_DESCRIPTION : "Toggles Skip If Disarmed of selected cues."
property SEPARATE_PROCESS : false
property SCRIPT_AUTHOR : "Antonio Nunes"
property URL : "https://github.com/antoniondc/Qlab-Scripts/wiki/QLab-Multi-Toggle"
property QLAB_COMPATIBILITY : "5"
property REQUIRES_PERMISSIONS : "Automation (QLab)"
property DEPENDENCIES : "Applescript Utilities.scpt 1.16.0+, QLab Multi Toggle.scpt"

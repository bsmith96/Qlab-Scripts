--------------------------------------------------------------------------------
-- Global Define - Apply Cue Template
--------------------------------------------------------------------------------
global SHOW_NOTIFICATIONS, EDIT_ONLY
set EDIT_ONLY to true -- Run only in Edit mode
--set SHOW_NOTIFICATIONS to false

global ROUTING_MODE, AUTO_ADAPT_ROUTING, MONO_ROUTING_MODE, PRESERVE_INPUT_LEVELS, COPY_GANGS, TARGET_LIST_NAME, TEMPLATE_GROUP_NAME, TEMPLATE_POPUP
set TARGET_LIST_NAME to "Script Files"
set TEMPLATE_GROUP_NAME to "Routing templates"
--set TEMPLATE_POPUP to false -- requires one template and a fixed ROUTING_MODE
--set ROUTING_MODE to "all" -- all | skip_master | skip_outputs | skip_inputs_master | skip_crosspoints
--set AUTO_ADAPT_ROUTING to false -- default true, use false for strict matching
--set MONO_ROUTING_MODE to "dual_mono" -- dual_mono | odd_even
--set PRESERVE_INPUT_LEVELS to true
--set COPY_GANGS to false


--------------------------------------------------------------------------------
-- Inicializa as Utilities
--------------------------------------------------------------------------------
set utils to my loadQLabUtilities()
utils's runRecall("Cue:Inspector:Audio Level:Apply Cue Template.scpt")

on loadQLabUtilities()
	set rel to "Script Libraries:Qlab:Applescript Utilities.scpt"
	try
		set p to ((path to library folder from user domain as text) & rel) as alias
	on error
		set p to ((path to library folder from local domain as text) & rel) as alias
	end try
	set lib to load script p
	if not (lib's requireLibraryVersion("1.9.7")) then error "Utilities 1.9.7 required"
	return lib
end loadQLabUtilities

-- Previous macOS annotation: "10.14.6+"
-- Previous QLab annotation: "4.7+"
--------------------------------------------------------------------------------
-- Script metadata
--------------------------------------------------------------------------------
property SCRIPT_ID : "qlab.recall.apply-cue-template"
property SCRIPT_VERSION : "4.2.0"
property SCRIPT_DESCRIPTION : "Applies template routing to the selected cues."
property SEPARATE_PROCESS : false
property SCRIPT_AUTHOR : "Antonio Nunes"
property URL : "https://github.com/antoniondc/Qlab-Scripts/wiki/Apply-Cue-Template"
property QLAB_COMPATIBILITY : "4, 5"
property REQUIRES_PERMISSIONS : "Automation (QLab)"
property DEPENDENCIES : "Applescript Utilities.scpt 1.9.7+, Apply Cue Template.scpt"

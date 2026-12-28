--------------------------------------------------------------------------------
-- Global Define - Reveal Target Audio File in Finder
--------------------------------------------------------------------------------
global SHOW_NOTIFICATIONS, EDIT_ONLY
set EDIT_ONLY to true -- Run only in Edit mode
--set SHOW_NOTIFICATIONS to false

--------------------------------------------------------------------------------
-- Inicializa as Utilities
--------------------------------------------------------------------------------
set utils to my loadQLabUtilities()
utils's runRecall("Cue:Inspector:Basics:Reveal target audio file in finder.scpt")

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
property SCRIPT_ID : "qlab.recall.reveal-target-audio-file-in-finder"
property SCRIPT_VERSION : "2.3.2"
property SCRIPT_DESCRIPTION : "Reveals the selected cue's file in Finder, following one cue target if needed."
property SEPARATE_PROCESS : true
property SCRIPT_AUTHOR : "Ben Smith (adapted & refactored by Antonio)"
property URL : "https://github.com/antoniondc/Qlab-Scripts/wiki/Reveal-target-audio-file-in-finder"
property QLAB_COMPATIBILITY : "4, 5"
property REQUIRES_PERMISSIONS : "Automation (QLab), Automation (Finder)"
property DEPENDENCIES : "Applescript Utilities.scpt 1.9.0+, Reveal target audio file in finder.scpt"

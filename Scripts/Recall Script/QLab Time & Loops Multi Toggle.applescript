--------------------------------------------------------------------------------
-- Global Define - Qlab Time & Loops Multi Toggle
--------------------------------------------------------------------------------
global SHOW_NOTIFICATIONS, EDIT_ONLY
--set EDIT_ONLY to true -- Run only in Edit mode
--set SHOW_NOTIFICATIONS to false

global CUE_PROPERTY, RELATIVE_MODE, LOOP_INFINITE, PLAY_COUNT, RATE_VALUE, PRESERVE_PITCH, USE_INTEGRATED_FADE, LOCK_FADE_TO_START_END
--set CUE_PROPERTY to "loop"
--set RELATIVE_MODE to true
--set LOOP_INFINITE to true
--set PLAY_COUNT to 1
--set RATE_VALUE to 1.0
--set PRESERVE_PITCH to true
--set USE_INTEGRATED_FADE to false
--set LOCK_FADE_TO_START_END to false

--------------------------------------------------------------------------------
-- Inicializa as Utilities
--------------------------------------------------------------------------------
set utils to my loadQLabUtilities()
utils's runRecall("Cue:Inspector:Time & Loops:QLab Time & Loops Multi Toggle.scpt")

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
property SCRIPT_ID : "qlab.recall.qlab-time-loops-multi-toggle"
property SCRIPT_VERSION : "1.4.2"
property SCRIPT_DESCRIPTION : "Adjusts timing, loops, playback rate and pitch for selected cues."
property SEPARATE_PROCESS : false
property SCRIPT_AUTHOR : "Antonio Nunes"
property URL : "https://github.com/antoniondc/Qlab-Scripts/wiki/QLab-Time-Loops-Multi-Toggle"
property QLAB_COMPATIBILITY : "4, 5"
property REQUIRES_PERMISSIONS : "Automation (QLab)"
property DEPENDENCIES : "Applescript Utilities.scpt 1.9.0+, QLab Time & Loops Multi Toggle.scpt"

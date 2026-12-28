--------------------------------------------------------------------------------
-- Global Define - Media Convert
--------------------------------------------------------------------------------
global SHOW_NOTIFICATIONS, EDIT_ONLY
set EDIT_ONLY to true -- Run only in Edit mode
--set SHOW_NOTIFICATIONS to false

global TARGET_FORMAT, BIT_DEPTH, SAMPLE_RATE, PREFERRED_TOOL, MEDIA_MODE, MEDIA_POPUP
set MEDIA_POPUP to true
set MEDIA_MODE to "AUTO" -- AUDIO, VIDEO, EXTRACT_AUDIO, EXTRACT_VIDEO, DEMUX, EXTRACT_SUBTITLES
set TARGET_FORMAT to "auto"
set BIT_DEPTH to "auto"
set SAMPLE_RATE to "auto"
set PREFERRED_TOOL to "auto" -- afconvert or ffmpeg

--------------------------------------------------------------------------------
-- Inicializa as Utilities
--------------------------------------------------------------------------------
set utils to my loadQLabUtilities()
utils's runRecall("Cue:Inspector:Audio Level:Media Convert.scpt")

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
property SCRIPT_ID : "qlab.recall.audio-convertion"
property SCRIPT_VERSION : "3.0.2"
property SCRIPT_DESCRIPTION : "Converts audio/video or extracts tracks into the project."
property SEPARATE_PROCESS : false
property SCRIPT_AUTHOR : "Antonio Nunes"
property URL : "https://github.com/antoniondc/Qlab-Scripts/wiki/Media-Convert"
property QLAB_COMPATIBILITY : "4, 5"
property REQUIRES_PERMISSIONS : "Automation (QLab), Automation (System Events), Read/write access to project files"
property DEPENDENCIES : "Applescript Utilities.scpt 1.16.0+, Media Convert.scpt"

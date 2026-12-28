--------------------------------------------------------------------------------
-- 📄 Script metadata
--------------------------------------------------------------------------------
property SCRIPT_VERSION : "1.7.5"
property SCRIPT_DESCRIPTION : "Sets absolute or relative levels for selected cues and matrix channels."
property SEPARATE_PROCESS : true
property SCRIPT_AUTHOR : "Antonio Nunes"
property URL : "https://github.com/antoniondc/Qlab-Scripts"
property QLAB_COMPATIBILITY : "5"
property REQUIRES_PERMISSIONS : "Automation (QLab)"
property DEPENDENCIES : "Applescript Utilities.scpt 1.20.0+"

-- Previous macOS annotation: "10.15.7"

--------------------------------------------------------------------------------
-- 🛠 Loader, Utility Init, and Globals Injection
--------------------------------------------------------------------------------
global LEVEL_SCOPE, LEVEL_MATRIX_LIST, LEVEL_DB, RELATIVE_MODE, LEVEL_POPUP

global EDIT_ONLY, QS_CONTEXT, QS_WORKSPACE, QS_LIBRARY
set modeUtils to my loadQLabUtilities()
set QS_LIBRARY to modeUtils
set QS_CONTEXT to modeUtils's beginExecution(5, true, false)
if QS_CONTEXT is missing value then return
set QS_WORKSPACE to item 3 of QS_CONTEXT

set utils to modeUtils
modeUtils's initLevelConfig()
if LEVEL_SCOPE is "main" then
	-- Legacy Main Volume Recalls used Set Level as their entry point.
	set mainScript to modeUtils's getScriptFromLibrary("Cue:Inspector:Audio Level:Main Volume.scpt")
	return modeUtils's runLinked(mainScript, QS_CONTEXT)
end if
if LEVEL_SCOPE is not "cue" then error "Invalid LEVEL_SCOPE"

--------------------------------------------------------------------------------
-- 🚀 Prompt for delta if enabled
--------------------------------------------------------------------------------
if LEVEL_POPUP then
	set modeLabel to "Absolute level"
	if RELATIVE_MODE then set modeLabel to "Relative change"
	set answerText to text returned of (display dialog (modeLabel & " (dB)" & return & "!-10 = absolute, @-10 = relative") default answer (LEVEL_DB as text) with title "Set Level")
	set {LEVEL_DB, RELATIVE_MODE} to my parseLevel(answerText, RELATIVE_MODE)
end if

on parseLevel(rawText, relativeFlag)
	if rawText starts with "!" or rawText starts with "@" then
		set relativeFlag to (rawText starts with "@")
		if (length of rawText) < 2 then error "Missing level."
		set rawText to text 2 thru -1 of rawText
	end if
	if rawText is "" then error "Missing level."
	return {rawText as real, relativeFlag}
end parseLevel

--------------------------------------------------------------------------------
-- 🚀 Main handler: setLevelsForCue (agora matriz)
--------------------------------------------------------------------------------
on setLevelsForCue(theCue)
	tell application id "com.figure53.Qlab.5"
		repeat with pair in LEVEL_MATRIX_LIST
			set r to item 1 of pair
			set c to item 2 of pair
			try
				if RELATIVE_MODE then
					set currentLevel to theCue getLevel row r column c
					theCue setLevel row r column c db (currentLevel + LEVEL_DB)
				else
					theCue setLevel row r column c db LEVEL_DB
				end if
			on error errMsg number errNum
				log "Level not set for cue: " & (q name of theCue) & " [Type: " & (q type of theCue) & "] Row: " & r & ", Col: " & c & " | Error: " & errMsg
			end try
		end repeat
		log "Finished setting levels for cue: " & (q name of theCue)
	end tell
end setLevelsForCue

--------------------------------------------------------------------------------
-- 🏷️ Handler para acessar metadados deste utilitário
--------------------------------------------------------------------------------
on getScriptMetadata()
	return {SCRIPT_DESCRIPTION, SCRIPT_AUTHOR, SCRIPT_VERSION, "Utility for setting output/input levels for cues. Supports relative dB adjustment and user prompt for delta."}
end getScriptMetadata

--------------------------------------------------------------------------------
-- 🏷️ Loader padrão para subpasta Script Libraries:Qlab:
--------------------------------------------------------------------------------
on loadQLabUtilities()
	global QS_LINK_LIBRARY
	set linkedLib to missing value
	try
		set linkedLib to QS_LINK_LIBRARY
	end try
	if linkedLib is not missing value then
		linkedLib's requireLibraryVersion("1.20.0")
		return linkedLib
	end if
	set rel to "Script Libraries:Qlab:Applescript Utilities.scpt"
	try
		set p to ((path to library folder from user domain as text) & rel) as alias
	on error
		set p to ((path to library folder from local domain as text) & rel) as alias
	end try
	set lib to load script p
	if not (lib's requireLibraryVersion("1.20.0")) then error "Utilities 1.20.0 required"
	return lib
end loadQLabUtilities

--------------------------------------------------------------------------------
-- ACTUALLY RUN THE HANDLER ON SELECTED CUES
--------------------------------------------------------------------------------
tell application id "com.figure53.Qlab.5"
	set selectedCues to (selected of QS_WORKSPACE)
	set seenIDs to {}
	repeat with c in selectedCues
		set resolvedCue to contents of c
		if q type of resolvedCue is not in {"Audio", "Video", "Fade", "Mic", "Group"} then
			try
				set resolvedCue to cue target of resolvedCue
			on error
				set resolvedCue to missing value
			end try
		end if
		if resolvedCue is not missing value then
			if q type of resolvedCue is in {"Audio", "Video", "Fade", "Mic"} and uniqueID of resolvedCue is not in seenIDs then
				set end of seenIDs to uniqueID of resolvedCue
				my setLevelsForCue(resolvedCue)
			end if
		end if
	end repeat
end tell

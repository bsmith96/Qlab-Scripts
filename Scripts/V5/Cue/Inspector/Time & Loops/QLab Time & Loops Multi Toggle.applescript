--------------------------------------------------------------------------------
-- 📄 Script metadata
--------------------------------------------------------------------------------
property SCRIPT_VERSION : "1.4.2"
property SCRIPT_DESCRIPTION : "Adjusts timing, loops, playback rate and pitch for selected cues."
property SEPARATE_PROCESS : false
property SCRIPT_AUTHOR : "Antonio Nunes"
property URL : "https://github.com/antoniondc/Qlab-Scripts"
property QLAB_COMPATIBILITY : "5"
property REQUIRES_PERMISSIONS : "Automation (QLab)"
property DEPENDENCIES : "Applescript Utilities.scpt 1.20.0+"

-- Previous macOS annotation: "10.14.6+"
-- Previous QLab annotation: "4.7+"

--------------------------------------------------------------------------------
-- ⚙️ User Configurations
--------------------------------------------------------------------------------
global CUE_PROPERTY, RELATIVE_MODE

-- defaults
global EDIT_ONLY, QS_CONTEXT, QS_WORKSPACE, QS_LIBRARY
set modeUtils to my loadQLabUtilities()
set QS_LIBRARY to modeUtils
set QS_CONTEXT to modeUtils's beginExecution(5, true, false)
if QS_CONTEXT is missing value then return
set QS_WORKSPACE to item 3 of QS_CONTEXT
global LOOP_INFINITE, PLAY_COUNT, RATE_VALUE, PRESERVE_PITCH, USE_INTEGRATED_FADE, LOCK_FADE_TO_START_END
QS_LIBRARY's initTimeLoopsConfig()

try
	set utils to modeUtils
	modeUtils's initLevelConfig()
	modeUtils's initToggleConfig()
end try

if CUE_PROPERTY is missing value then set CUE_PROPERTY to "loop"
if RELATIVE_MODE is missing value then set RELATIVE_MODE to true

-- Valores fixos quando não estiver em modo relativo

--------------------------------------------------------------------------------
-- 🚀 Main Logic
--------------------------------------------------------------------------------
tell application id "com.figure53.Qlab.5"
	tell QS_WORKSPACE
		set selectedCues to (selected as list)
		if selectedCues is {} then
			QS_LIBRARY's uiToggleSelection()
			return
		end if
		
		repeat with eachCue in selectedCues
			my toggleOrSetProperty(eachCue, CUE_PROPERTY, RELATIVE_MODE)
		end repeat
		
		QS_LIBRARY's uiTimeToggleDone(CUE_PROPERTY, (count of selectedCues))
	end tell
end tell

--------------------------------------------------------------------------------
-- 🧩 Handlers
--------------------------------------------------------------------------------
on toggleOrSetProperty(c, CUE_PROPERTY, RELATIVE_MODE)
	tell application id "com.figure53.Qlab.5"
		if CUE_PROPERTY is "loop" then
			if RELATIVE_MODE then
				set infinite loop of c to not (infinite loop of c)
			else
				set infinite loop of c to LOOP_INFINITE
				if not LOOP_INFINITE then set play count of c to PLAY_COUNT
			end if
			
		else if CUE_PROPERTY is "rate" then
			if RELATIVE_MODE then
				set currentRate to rate of c
				set rate of c to (round ((currentRate * 1.25) * 100) / 100)
			else
				set rate of c to RATE_VALUE
			end if
			
		else if CUE_PROPERTY is "pitch shift" then
			if RELATIVE_MODE then
				set pitch shift of c to not (pitch shift of c)
			else
				if PRESERVE_PITCH then
					set pitch shift of c to enabled
				else
					set pitch shift of c to disabled
				end if
			end if
			
		else if CUE_PROPERTY is "integrated fade" then
			if RELATIVE_MODE then
				set integrated fade of c to not (integrated fade of c)
			else
				if USE_INTEGRATED_FADE then
					set integrated fade of c to enabled
				else
					set integrated fade of c to disabled
				end if
			end if
			
		else if CUE_PROPERTY is "lock fade" then
			if RELATIVE_MODE then
				set lock fade to cue of c to not (lock fade to cue of c)
			else
				if LOCK_FADE_TO_START_END then
					set lock fade to cue of c to enabled
				else
					set lock fade to cue of c to disabled
				end if
			end if
			
		else if CUE_PROPERTY is "play count" then
			if RELATIVE_MODE then
				set play count of c to ((play count of c) + 1)
			else
				set play count of c to PLAY_COUNT
			end if
		end if
	end tell
end toggleOrSetProperty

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

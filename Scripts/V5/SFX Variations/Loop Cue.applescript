--------------------------------------------------------------------------------
-- 📄 Script metadata
--------------------------------------------------------------------------------
property SCRIPT_VERSION : "1.2.2"
property SCRIPT_DESCRIPTION : "Repeats a target cue indefinitely or for a configured number of plays."
property SEPARATE_PROCESS : true
property SCRIPT_AUTHOR : "Antonio Nunes"
property URL : "https://github.com/antoniondc/Qlab-Scripts"
property QLAB_COMPATIBILITY : "5"
property REQUIRES_PERMISSIONS : "Automation (QLab)"
property DEPENDENCIES : "Applescript Utilities.scpt 1.20.0+"

-- Previous macOS annotation: "10.14.6+"
-- Previous QLab annotation: "4.7+"

--------------------------------------------------------------------------------
-- 🌍 Global configuration (can be overridden by globals when called externally)
--------------------------------------------------------------------------------
global TARGET_CUE_NUMBER
global AUTO_START
global PLAY_COUNT

-- Optional: force infinite loop regardless of PLAY_COUNT
global FORCE_INFINITE_LOOP

global EDIT_ONLY, QS_CONTEXT, QS_WORKSPACE, QS_LIBRARY
set modeUtils to my loadQLabUtilities()
set QS_LIBRARY to modeUtils
set QS_CONTEXT to modeUtils's beginExecution(5, true, false)
if QS_CONTEXT is missing value then return
set QS_WORKSPACE to item 3 of QS_CONTEXT

QS_LIBRARY's initLoopConfig()

--------------------------------------------------------------------------------
-- ▶️ Run
--------------------------------------------------------------------------------
try
	tell application id "com.figure53.Qlab.5" to tell QS_WORKSPACE
		
		if TARGET_CUE_NUMBER is missing value or TARGET_CUE_NUMBER is "" then error "TARGET_CUE_NUMBER is empty."
		
		if not (exists cue TARGET_CUE_NUMBER) then
			QS_LIBRARY's uiTargetMissing(TARGET_CUE_NUMBER)
			return
		end if
		
		set myCue to cue TARGET_CUE_NUMBER
		
		if FORCE_INFINITE_LOOP then
			set infinite loop of myCue to true
		else
			if PLAY_COUNT is missing value then set PLAY_COUNT to 0
			
			if PLAY_COUNT ≤ 0 then
				-- Infinite
				set infinite loop of myCue to true
			else
				-- Play count drives (finite repeats)
				set infinite loop of myCue to false
				set play count of myCue to PLAY_COUNT
			end if
		end if
		
		if AUTO_START then start myCue
		
	end tell
on error errMsg number errNum
	if errNum is -128 then error number -128
	QS_LIBRARY's uiLoopError(errNum, errMsg)
end try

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

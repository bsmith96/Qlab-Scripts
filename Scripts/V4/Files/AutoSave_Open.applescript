--------------------------------------------------------------------------------
-- 📄 Script metadata
--------------------------------------------------------------------------------
property SCRIPT_VERSION : "1.1.1"
property SCRIPT_DESCRIPTION : "Launches the AutoSave_DEMO application."
property SEPARATE_PROCESS : false
property SCRIPT_AUTHOR : "Antonio Nunes"
property URL : "https://github.com/antoniondc/Qlab-Scripts"
property QLAB_COMPATIBILITY : "4"
property REQUIRES_PERMISSIONS : ""
property DEPENDENCIES : "Applescript Utilities.scpt 1.11.0+, AutoSave_DEMO.app"

-- Previous macOS annotation: "10.14.6+"

--------------------------------------------------------------------------------
-- 📄 Launch AutoSave_DEMO Automator App (home-relative, in Script Libraries)
--------------------------------------------------------------------------------

property AUTOSAVE_RELATIVE_PATH : "Library/Script Libraries/Qlab/Files/AutoSave_DEMO.app"

global EDIT_ONLY, QS_CONTEXT, QS_WORKSPACE, QS_LIBRARY
on run
	set modeUtils to my loadQLabUtilities()
	set QS_LIBRARY to modeUtils
	set QS_CONTEXT to modeUtils's beginExecution(4, false, false)
	if QS_CONTEXT is missing value then return
	set QS_WORKSPACE to item 3 of QS_CONTEXT

	try
		set homePOSIX to POSIX path of (path to home folder)
		set appPOSIX to homePOSIX & AUTOSAVE_RELATIVE_PATH
		do shell script "open -n " & quoted form of appPOSIX
	on error errMsg number errNum
		QS_LIBRARY's uiAutomatorError(errMsg)
	end try
end run

on loadQLabUtilities()
	global QS_LINK_LIBRARY
	set linkedLib to missing value
	try
		set linkedLib to QS_LINK_LIBRARY
	end try
	if linkedLib is not missing value then
		linkedLib's requireLibraryVersion("1.11.0")
		return linkedLib
	end if
	set rel to "Script Libraries:Qlab:Applescript Utilities.scpt"
	try
		set p to ((path to library folder from user domain as text) & rel) as alias
	on error
		set p to ((path to library folder from local domain as text) & rel) as alias
	end try
	set lib to load script p
	if not (lib's requireLibraryVersion("1.11.0")) then error "Utilities 1.11.0 required"
	return lib
end loadQLabUtilities

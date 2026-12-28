--------------------------------------------------------------------------------
-- 📄 Script metadata
--------------------------------------------------------------------------------
property SCRIPT_VERSION : "3.0.1"
property SCRIPT_DESCRIPTION : "Saves a new workspace version with an incremented version number."
property SEPARATE_PROCESS : true
property SCRIPT_AUTHOR : "Ben Smith"
property URL : "https://bensmithsound.uk"
property QLAB_COMPATIBILITY : "4"
property REQUIRES_PERMISSIONS : "Automation (QLab), Automation (Finder), Read/write access to project files"
property DEPENDENCIES : "Applescript Utilities.scpt 1.11.0+"

-- @testedmacos 10.13.6
-- @testedqlab 4.6.9
-- @about Saves a new version of your qlab file, incrementing a 2 digit version number, and allowing notes (such as a date, or "start of tech")

-- @changelog
--   v3.0  + moved common functions to external script
--   v2.0  + introduced a version of semantic versioning, allowing sub-version numbers for updates
--         + now works if ".qlab4" is visible in the file name in finder




-- RUN SCRIPT -----------------------------

-- NAMING SCHEME: Name v0.0 - note.
-- Ensure your existing project follows this scheme and it will create the new file correctly.

-- Get original filename & path
global EDIT_ONLY, QS_CONTEXT, QS_WORKSPACE, QS_LIBRARY
set modeUtils to my loadQLabUtilities()
set QS_LIBRARY to modeUtils
set QS_CONTEXT to modeUtils's beginExecution(4, true, false)
if QS_CONTEXT is missing value then return
set QS_WORKSPACE to item 3 of QS_CONTEXT

tell application id "com.figure53.Qlab.4" to tell QS_WORKSPACE
	set originalFileName to q number
	set originalPath to path
end tell

tell application "Finder"
	set originalPathAlias to POSIX file originalPath as alias
	set originalPath to (container of originalPathAlias) as alias
end tell

-- Remove note, if present

if originalFileName contains "-" then
	set theResult to QS_LIBRARY's splitString(originalFileName, " - ")
	set originalNote to item -1 of theResult
	set originalNameAndVersion to item 1 of theResult
else
	set originalNameAndVersion to originalFileName
end if

-- Remove version number

set theResult to QS_LIBRARY's splitString(originalNameAndVersion, " v")
set projectName to item 1 of theResult
set originalVersion to item -1 of theResult
set theResult to QS_LIBRARY's splitString(originalVersion, ".")
set originalMajor to item 1 of theResult
set originalMinor to item 2 of theResult

-- Update version number

set nextMajor to "v" & (originalMajor + 1) & ".0"
set nextMinor to "v" & originalMajor & "." & (originalMinor + 1)
set nextTest to "v" & originalMajor & ".t" & (originalMinor + 1)

-- Ask for new version type

tell application id "com.figure53.Qlab.4" to tell QS_WORKSPACE
	
	set nextVersionChoices to {"Minor (" & nextMinor & ")", "Major (" & nextMajor & ")"}
	set nextVersion to QS_LIBRARY's uiNextVersion(nextVersionChoices, nextMinor, projectName, originalVersion)
	
	if nextVersion is {"Minor (" & nextMinor & ")"} then
		set versionNumber to nextMinor
	else if nextVersion is {"Major (" & nextMajor & ")"} then
		set versionNumber to nextMajor
	else if nextVersion is {"Test (" & nextTest & ")"} then
		set versionNumber to nextTest
	end if
	
	-- Ask for note
	
	set newNote to text returned of (QS_LIBRARY's uiVersionNote())
	
end tell

-- Generate filename

set newFileName to projectName & " " & versionNumber

if newNote is not "" then
	set newFileName to newFileName & " - " & newNote
end if

-- Save a new version

tell application id "com.figure53.Qlab.4"
	tell QS_WORKSPACE
		save in ((originalPath as string) & (newFileName as string))
	end tell
	open ((originalPath as string) & (newFileName as string) & ".qlab4")
	close back workspace without saving
end tell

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

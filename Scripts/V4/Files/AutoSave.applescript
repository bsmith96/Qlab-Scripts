--------------------------------------------------------------------------------
-- 📄 Script metadata
--------------------------------------------------------------------------------
property SCRIPT_VERSION : "1.1.1"
property SCRIPT_DESCRIPTION : "Creates a backup of the current QLab workspace."
property SEPARATE_PROCESS : false
property SCRIPT_AUTHOR : "Antonio Nunes"
property URL : "https://github.com/antoniondc/Qlab-Scripts"
property QLAB_COMPATIBILITY : "4"
property REQUIRES_PERMISSIONS : "Automation (QLab), Automation (Finder), Read/write access to project files"
property DEPENDENCIES : "Applescript Utilities.scpt 1.11.0+"

-- Previous QLab annotation: "4.7+"
-- Original date: 2025-07-24
-- Backup QLab workspace file with timestamp, prunes old backups. Unicode-safe, compatible with external volumes, handles names with accents and spaces.

--------------------------------------------------------------------------------
-- ⚙️ USER CONFIGURATION
--------------------------------------------------------------------------------
property BACKUP_FOLDER_NAME : "backup" -- Name of backup folder
property BACKUP_KEEP_LIMIT : 10 -- How many backups to keep

--------------------------------------------------------------------------------
-- 🛠️ MAIN SCRIPT
--------------------------------------------------------------------------------
global EDIT_ONLY, QS_CONTEXT, QS_WORKSPACE, QS_LIBRARY
set modeUtils to my loadQLabUtilities()
set QS_LIBRARY to modeUtils
set QS_CONTEXT to modeUtils's beginExecution(4, true, false)
if QS_CONTEXT is missing value then return
set QS_WORKSPACE to item 3 of QS_CONTEXT

try
	-- 1. Detect current workspace/project path
	tell application id "com.figure53.QLab.4"
		set theDoc to QS_WORKSPACE
		save theDoc -- 🟢 Salva o projeto antes do backup!
		set wsPOSIX to path of theDoc
	end tell
on error msg number n
	error msg number n
end try
if wsPOSIX is missing value or wsPOSIX is "" then return

-- 2. Parse folder, base name, extension
set wsFolder to do shell script "dirname " & quoted form of wsPOSIX
set wsFileName to do shell script "basename " & quoted form of wsPOSIX
set AppleScript's text item delimiters to "."
set baseName to text 1 thru ((offset of "." in wsFileName) - 1) of wsFileName
set extName to last text item of wsFileName
set AppleScript's text item delimiters to ""

-- 3. Prepare backup folder
set backupFolder to wsFolder & "/" & BACKUP_FOLDER_NAME & "/"
do shell script "mkdir -p " & quoted form of backupFolder

-- 4. Timestamp and backup file path
set timeStamp to do shell script "date +%Y%m%d-%H%M%S"
set backupFileName to baseName & "_" & timeStamp & "." & extName
set backupFilePath to backupFolder & backupFileName

-- 5. Copy (backup) the project file
do shell script "cp -p " & quoted form of wsPOSIX & " " & quoted form of backupFilePath

--------------------------------------------------------------------------------
-- 🧹 Prune old backups (Finder, Unicode/accents safe)
--------------------------------------------------------------------------------
set backupFiles to {}
tell application "Finder"
	set backupFiles to files of folder (backupFolder as POSIX file) whose name starts with baseName & "_" and name ends with "." & extName
	-- Sort files by creation date, newest last (so oldest first)
	set backupFilesSorted to sort backupFiles by creation date
	set numBackups to count of backupFilesSorted
	if numBackups > BACKUP_KEEP_LIMIT then
		repeat with i from 1 to (numBackups - BACKUP_KEEP_LIMIT)
			set oldBackup to item i of backupFilesSorted
			try
				delete oldBackup
			end try
		end repeat
	end if
end tell

--------------------------------------------------------------------------------
-- ✅ Notify user
--------------------------------------------------------------------------------
QS_LIBRARY's uiBackupCreated(backupFileName)

--------------------------------------------------------------------------------
-- NOTES:
-- - Backups are stored in a 'backup' folder next to your project file.
-- - Script is Unicode-safe and works with external or network drives.
-- - Keeps only the most recent BACKUP_KEEP_LIMIT backups.
-- - No shell globbing: Finder handles all file matching for safety.
-- - Adapt for other cues/templates as needed.
--------------------------------------------------------------------------------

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

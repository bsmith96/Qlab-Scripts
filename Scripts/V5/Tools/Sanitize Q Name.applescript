--------------------------------------------------------------------------------
-- 📄 Script metadata
--------------------------------------------------------------------------------
property SCRIPT_VERSION : "2.4.2"
property SCRIPT_DESCRIPTION : "Removes unwanted file extensions from cue names and optionally renumbers cues."
property SEPARATE_PROCESS : true
property SCRIPT_AUTHOR : "Antonio Nunes / Based on Sam Schloegel's work"
property URL : "https://github.com/antoniondc/Qlab-Scripts"
property QLAB_COMPATIBILITY : "5"
property REQUIRES_PERMISSIONS : "Automation (QLab)"
property DEPENDENCIES : "Applescript Utilities.scpt 1.20.0+, Renumber select cues.scpt (optional)"

-- Removes file extensions, normalizes casing, replaces underscores, removes extra spaces, strips leading numbers. All config properties support global override.
-- Previous macOS annotation: "10.15.7"

--------------------------------------------------------------------------------
-- 🛠 Global configuration (with global override)
--------------------------------------------------------------------------------

global FORBIDDEN_EXTENSIONS, NORMALIZE_TO_LOWER, REMOVE_DOUBLE_SPACES, REMOVE_LEADING_NUMBERS, ADD_PREFIX_SUFFIX, APPLY_TO

global EDIT_ONLY, QS_CONTEXT, QS_WORKSPACE, QS_LIBRARY
set modeUtils to my loadQLabUtilities()
set QS_LIBRARY to modeUtils
set QS_CONTEXT to modeUtils's beginExecution(5, true, false)
if QS_CONTEXT is missing value then return
set QS_WORKSPACE to item 3 of QS_CONTEXT

QS_LIBRARY's initNamingFor("q name")




--------------------------------------------------------------------------------
-- 🚀 Main execution
--------------------------------------------------------------------------------



tell application id "com.figure53.Qlab.5" to tell QS_WORKSPACE
	set theSelection to (selected as list)
	set errorOccurred to false
	
	repeat with eachCue in theSelection
		try
			set theName to q display name of eachCue
			log "Original display name: " & theName
			if theName is not "" then
				set cleanedName to theName
				
				-- Remove extensions
				repeat with ext in FORBIDDEN_EXTENSIONS
					if cleanedName ends with ext then
						set cleanedName to text 1 thru -((length of ext) + 1) of cleanedName
						log "Removed extension: " & cleanedName
						exit repeat
					end if
				end repeat
				
				-- Replace underscores with spaces
				set cleanedName to QS_LIBRARY's findAndReplaceInText(cleanedName, "_", " ")
				
				-- Remove double spaces
				if REMOVE_DOUBLE_SPACES then
					repeat while cleanedName contains "  "
						set cleanedName to QS_LIBRARY's findAndReplaceInText(cleanedName, "  ", " ")
					end repeat
					log "Removed extra spaces: " & cleanedName
				end if
				
				-- Remove leading numbers
				if REMOVE_LEADING_NUMBERS then
					set cleanedName to do shell script "echo " & quoted form of cleanedName & " | sed 's/^[0-9]* *//'"
					log "Removed leading numbers: " & cleanedName
				end if
				
				-- Normalize casing
				if NORMALIZE_TO_LOWER then
					set cleanedName to do shell script "echo " & quoted form of cleanedName & " | awk '{for(i=1;i<=NF;i++){ $i=toupper(substr($i,1,1)) tolower(substr($i,2)) }}1'"
					log "Normalized casing: " & cleanedName
				end if
				
				set q name of eachCue to cleanedName
			end if
			
		on error errMsg
			log "Error: " & errMsg
			set errorOccurred to true
		end try
	end repeat
	
	if ADD_PREFIX_SUFFIX then
		try
			set rn to QS_LIBRARY's getScriptFromLibrary("Tools:Renumber select cues.scpt")
			QS_LIBRARY's runLinked(rn, QS_CONTEXT)
		on error errMsg number errNum
			if errNum is -128 then error number -128
			log "Error calling external script: " & errMsg
		end try
	end if
	
	if errorOccurred then
		QS_LIBRARY's uiRenameWarning()
	end if
end tell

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

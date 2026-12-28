--------------------------------------------------------------------------------
-- 📄 Script metadata
--------------------------------------------------------------------------------
property SCRIPT_VERSION : "1.0.1"
property SCRIPT_DESCRIPTION : "Starts the selected cue near its end."
property SEPARATE_PROCESS : false
property SCRIPT_AUTHOR : "Antonio Nunes"
property URL : "https://github.com/antoniondc/Qlab-Scripts"
property QLAB_COMPATIBILITY : "4"
property REQUIRES_PERMISSIONS : "Automation (QLab)"
property DEPENDENCIES : "Applescript Utilities.scpt 1.11.0+"

-- Previous macOS annotation: "10.14.6+"
-- Previous QLab annotation: "4.7+"

-- For help, bug reports, or feature suggestions, please visit https://github.com/samschloegel/qlab-scripts
-- Built for QLab 4. v211121-01 - Complete selected
-- to do, tem que funcionar com a função do pre wait or pos wait. atualemtne so para audio cue?

--------------------------------------------------------------------------------
-- 🚀 Main
--------------------------------------------------------------------------------
global EDIT_ONLY, QS_CONTEXT, QS_WORKSPACE, QS_LIBRARY
set modeUtils to my loadQLabUtilities()
set QS_LIBRARY to modeUtils
set QS_CONTEXT to modeUtils's beginExecution(4, true, false)
if QS_CONTEXT is missing value then return
set QS_WORKSPACE to item 3 of QS_CONTEXT

tell application id "com.figure53.QLab.4"
	try
		tell QS_WORKSPACE
			set selectedCues to selected
			if selectedCues is {} then
				QS_LIBRARY's uiWaitSelection()
				return
			end if
			
			repeat with theCue in selectedCues
				set cueType to q type of theCue
				
				-- Retrieve duration and waits
				set cueDuration to duration of theCue
				set cuePreWait to pre wait of theCue
				set cuePostWait to post wait of theCue
				
				-- Determine total time to wait before action
				if cuePreWait > 0 then
					set loadTime to cuePreWait * 0.999 -- Start near end of pre wait
				else if cuePostWait > 0 then
					set loadTime to cueDuration * 0.999 -- Start near end of duration
				else
					set loadTime to 0 -- No delay to skip
				end if
				
				load theCue time loadTime
				start theCue
			end repeat
		end tell
	on error errMsg number errNum
		if errNum is -128 then error number -128
		QS_LIBRARY's uiWaitError(errMsg)
	end try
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

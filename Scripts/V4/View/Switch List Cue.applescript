--------------------------------------------------------------------------------
-- 📄 Script metadata
--------------------------------------------------------------------------------
property SCRIPT_VERSION : "1.1.1"
property SCRIPT_DESCRIPTION : "Switches to a cue list by name or index."
property SEPARATE_PROCESS : false
property SCRIPT_AUTHOR : "Antonio Nunes"
property URL : "https://github.com/antoniondc/Qlab-Scripts"
property QLAB_COMPATIBILITY : "4"
property REQUIRES_PERMISSIONS : "Automation (QLab)"
property DEPENDENCIES : "Applescript Utilities.scpt 1.11.0+"

-- Previous macOS annotation: "10.14.6+"
-- Previous QLab annotation: "4.7+"

--------------------------------------------------------------------------------
-- 📄 Script: Go to Cue List by Name or Index
--------------------------------------------------------------------------------
--------------------------------------------------------------------------------
-- ⚙️ User Configuration
--------------------------------------------------------------------------------
global TARGET_LIST_NAME, USER_CUE_LIST_INDEX, PRESERVE_PLAYHEAD
global EDIT_ONLY, QS_CONTEXT, QS_WORKSPACE, QS_LIBRARY
set modeUtils to my loadQLabUtilities()
set QS_LIBRARY to modeUtils
set QS_CONTEXT to modeUtils's beginExecution(4, true, false)
if QS_CONTEXT is missing value then return
set QS_WORKSPACE to item 3 of QS_CONTEXT

set utils to modeUtils
modeUtils's initCueConfig()
modeUtils's initCueListConfig()

-- Helper variable
set previousPlayhead to missing value
--------------------------------------------------------------------------------
-- 🧠 Logic
--------------------------------------------------------------------------------
tell application id "com.figure53.QLab.4"
	tell QS_WORKSPACE
		-- Get all cue lists
		set allCueLists to every cue list
		set targetCueList to missing value
		
		-- Choose cue list by name, if provided
		if TARGET_LIST_NAME is not "" then
			try
				set targetCueList to first cue list whose q name is TARGET_LIST_NAME
			on error
				QS_LIBRARY's uiListNotFound(TARGET_LIST_NAME)
				return
			end try
		else
			-- Fallback to index
			if USER_CUE_LIST_INDEX > (count of allCueLists) or USER_CUE_LIST_INDEX < 1 then
				QS_LIBRARY's uiListIndex(USER_CUE_LIST_INDEX)
				return
			end if
			set targetCueList to item USER_CUE_LIST_INDEX of allCueLists
		end if
		
		-- Optional: store current playhead to preserve it
		if PRESERVE_PLAYHEAD is true then
			try
				set previousPlayhead to playback position of current cue list
			end try
		end if
		
		-- Set the target cue list as the current one
		set current cue list to targetCueList
		
		-- Restore previous playhead if needed
		if PRESERVE_PLAYHEAD is true and previousPlayhead is not missing value then
			try
				set playback position of current cue list to previousPlayhead
			end try
		end if
		
		-- Optional: notify user
		QS_LIBRARY's uiActiveList((q name of targetCueList))
	end tell
end tell

--------------------------------------------------------------------------------
-- 🛠️ Script loader from user Library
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

--------------------------------------------------------------------------------
-- 📄 Script metadata
--------------------------------------------------------------------------------
property SCRIPT_VERSION : "2.4.3"
property SCRIPT_DESCRIPTION : "Adds a Memo before, after or at both ends of the selection."
property SEPARATE_PROCESS : false
property SCRIPT_AUTHOR : "Antonio Nunes"
property URL : "https://github.com/antoniondc/Qlab-Scripts"
property QLAB_COMPATIBILITY : "5"
property REQUIRES_PERMISSIONS : "Automation (QLab)"
property DEPENDENCIES : "Applescript Utilities.scpt 1.20.0+"

-- Previous macOS annotation: "10.15.7"

--------------------------------------------------------------------------------
-- 🛠 User Variables
--------------------------------------------------------------------------------
global EDIT_ONLY, QS_CONTEXT, QS_WORKSPACE, QS_LIBRARY
set modeUtils to my loadQLabUtilities()
set QS_LIBRARY to modeUtils
set QS_CONTEXT to modeUtils's beginExecution(5, true, false)
if QS_CONTEXT is missing value then return
set QS_WORKSPACE to item 3 of QS_CONTEXT

global HEADING_POSITION
global MEMO_AUTO_CONTINUE, SECTION_NAME
QS_LIBRARY's initHeadingConfig()
set {insertBefore, insertAfter} to my headingPlan(HEADING_POSITION)

--------------------------------------------------------------------------------
-- 🚀 Main Logic
--------------------------------------------------------------------------------
tell application id "com.figure53.Qlab.5" to tell QS_WORKSPACE
	set selectedCues to (selected as list)
	if (count of selectedCues) = 0 then
		QS_LIBRARY's uiSectionSelection()
		return
	end if
	
	set sectionName to text returned of (QS_LIBRARY's uiHeadingName(SECTION_NAME))
	
	-- Save both anchors before making a Memo changes the selection.
	set firstCue to first item of selectedCues
	set lastCue to last item of selectedCues
	
	if insertAfter then
		set selected to {lastCue}
		make type "memo"
		set headingAfter to last item of (selected as list)
		set q name of headingAfter to sectionName
		if MEMO_AUTO_CONTINUE then set continue mode of headingAfter to auto_continue
	end if
	
	if insertBefore then
		set selected to {firstCue}
		make type "memo"
		set headingBefore to last item of (selected as list)
		move headingBefore to before firstCue
		set q name of headingBefore to sectionName
		if MEMO_AUTO_CONTINUE then set continue mode of headingBefore to auto_continue
	end if
	set selected to selectedCues
end tell

on headingPlan(placement)
	if placement is missing value or placement is "section" then return {true, true}
	if placement is "before" then return {true, false}
	if placement is "after" or placement is "" then return {false, true}
	error "HEADING_POSITION must be before, after or section."
end headingPlan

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

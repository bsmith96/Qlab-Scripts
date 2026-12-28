--------------------------------------------------------------------------------
-- 📄 Script metadata
--------------------------------------------------------------------------------
property SCRIPT_VERSION : "2.3.2"
property SCRIPT_DESCRIPTION : "Inserts a Memo cue as a section heading."
property SEPARATE_PROCESS : false
property SCRIPT_AUTHOR : "Antonio Nunes"
property URL : "https://github.com/antoniondc/Qlab-Scripts"
property QLAB_COMPATIBILITY : "4"
property REQUIRES_PERMISSIONS : "Automation (QLab)"
property DEPENDENCIES : "Applescript Utilities.scpt 1.20.0+"

-- Creates Memo cues as section headers before and/or after the selected cues. 'section' mode places both before and after, robust for groups and cue lists using moveSelectionUp.
-- Previous macOS annotation: "10.15.7"

--------------------------------------------------------------------------------
-- 🛠 User Variables
--------------------------------------------------------------------------------
global HEADING_POSITION
global EDIT_ONLY, QS_CONTEXT, QS_WORKSPACE, QS_LIBRARY
set modeUtils to my loadQLabUtilities()
set QS_LIBRARY to modeUtils
set QS_CONTEXT to modeUtils's beginExecution(4, true, false)
if QS_CONTEXT is missing value then return
set QS_WORKSPACE to item 3 of QS_CONTEXT

global MEMO_AUTO_CONTINUE, SECTION_NAME
QS_LIBRARY's initHeadingConfig()

--------------------------------------------------------------------------------
-- 🚀 Main Logic
--------------------------------------------------------------------------------
tell application id "com.figure53.Qlab.4" to tell QS_WORKSPACE
	set selectedCues to (selected as list)
	if (count of selectedCues) = 0 then
		QS_LIBRARY's uiHeadingSelection(HEADING_POSITION)
		return
	end if
	
	set sectionName to text returned of (QS_LIBRARY's uiHeadingName(SECTION_NAME))
	
	if HEADING_POSITION is in {"after", ""} then
		set anchorCue to last item of selectedCues
		set selected to {anchorCue}
		make type "memo"
		set headingCue to last item of (selected as list)
		set q name of headingCue to sectionName
		if MEMO_AUTO_CONTINUE then
			set continue mode of headingCue to auto_continue
		end if
		log "Added heading after: " & (q name of anchorCue)
		
	else if HEADING_POSITION is "before" then
		set anchorCue to item 1 of selectedCues
		set selected to anchorCue
		moveSelectionUp
		make type "memo"
		set headingCue to last item of (selected as list)
		set q name of headingCue to sectionName
		if MEMO_AUTO_CONTINUE then
			set continue mode of headingCue to auto_continue
		end if
		log "Added heading before: " & (q name of anchorCue)
		
	else if HEADING_POSITION is "section" then
		-- Primeiro, cria heading antes da seleção
		set anchorCue to item 1 of selectedCues
		set selected to anchorCue
		moveSelectionUp
		make type "memo"
		set headingBefore to last item of (selected as list)
		set q name of headingBefore to sectionName & " (START)"
		if MEMO_AUTO_CONTINUE then
			set continue mode of headingBefore to auto_continue
		end if
		log "Added heading before (section mode): " & (q name of anchorCue)
		
		-- Agora, cria heading depois da seleção
		set anchorCue to last item of selectedCues
		set selected to {anchorCue}
		make type "memo"
		set headingAfter to last item of (selected as list)
		set q name of headingAfter to sectionName & " (END)"
		if MEMO_AUTO_CONTINUE then
			set continue mode of headingAfter to auto_continue
		end if
		log "Added heading after (section mode): " & (q name of anchorCue)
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

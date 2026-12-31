--------------------------------------------------------------------------------
-- Global Define - Add Section Heading
--------------------------------------------------------------------------------
global SHOW_NOTIFICATIONS, EDIT_ONLY
--set EDIT_ONLY to true -- Run only in Edit mode
--set SHOW_NOTIFICATIONS to false

global TARGET_LIST_NAME, MEMO_AUTO_CONTINUE, HEADING_POSITION, SECTION_NAME
--set TARGET_LIST_NAME to ""
--set MEMO_AUTO_CONTINUE to true
--set HEADING_POSITION to "after" -- "after", "before", "section"
--set SECTION_NAME to "==== New Section ===="

--------------------------------------------------------------------------------
-- Inicializa as Utilities
--------------------------------------------------------------------------------
set utils to my loadQLabUtilities()
utils's runRecall("Tools:Add Section Heading.scpt")

on loadQLabUtilities()
	set rel to "Script Libraries:Qlab:Applescript Utilities.scpt"
	try
		set p to ((path to library folder from user domain as text) & rel) as alias
	on error
		set p to ((path to library folder from local domain as text) & rel) as alias
	end try
	set lib to load script p
	if not (lib's requireLibraryVersion("1.9.0")) then error "Utilities 1.9.0 required"
	return lib
end loadQLabUtilities

--------------------------------------------------------------------------------
-- Script metadata
--------------------------------------------------------------------------------
property SCRIPT_ID : "qlab.recall.add-section-heading"
property SCRIPT_VERSION : "2.3.3"
property SCRIPT_DESCRIPTION : "Inserts a Memo cue as a section heading."
property SEPARATE_PROCESS : false
property SCRIPT_AUTHOR : "Antonio Nunes"
property URL : "https://github.com/antoniondc/Qlab-Scripts/wiki/Add-Section-Heading"
property QLAB_COMPATIBILITY : "4, 5"
property REQUIRES_PERMISSIONS : "Automation (QLab)"
property DEPENDENCIES : "Applescript Utilities.scpt 1.9.0+, Add Section Heading.scpt"

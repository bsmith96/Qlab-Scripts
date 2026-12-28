--------------------------------------------------------------------------------
-- 📄 Script metadata
--------------------------------------------------------------------------------
property SCRIPT_VERSION : "1.0.0"
property SCRIPT_DESCRIPTION : "Adjusts the live master level of one output patch."
property SEPARATE_PROCESS : true
property SCRIPT_AUTHOR : "Antonio Nunes"
property URL : "https://github.com/antoniondc/Qlab-Scripts"
property QLAB_COMPATIBILITY : "5"
property REQUIRES_PERMISSIONS : "Automation (QLab)"
property DEPENDENCIES : "Applescript Utilities.scpt 1.20.0+, ShowControl.py"

-- Previous macOS annotation: "10.15.7"

--------------------------------------------------------------------------------
-- 🛠 Loader, Utility Init, and Globals Injection
--------------------------------------------------------------------------------
global SHOW_NOTIFICATIONS, PATCH_NAME
global LEVEL_DB, RELATIVE_MODE, LEVEL_POPUP

global EDIT_ONLY, QS_CONTEXT, QS_WORKSPACE, QS_LIBRARY
set modeUtils to my loadQLabUtilities()
set QS_LIBRARY to modeUtils
set QS_CONTEXT to modeUtils's beginExecution(5, true, false)
if QS_CONTEXT is missing value then return
set QS_WORKSPACE to item 3 of QS_CONTEXT

modeUtils's initLevelConfig()
try
	my mainLevel(item 2 of QS_CONTEXT)
on error number -128
	return
end try

on parseLevel(rawText, relativeFlag)
	if rawText starts with "!" or rawText starts with "@" then
		set relativeFlag to (rawText starts with "@")
		if (length of rawText) < 2 then error "Missing level."
		set rawText to text 2 thru -1 of rawText
	end if
	if rawText is "" then error "Missing level."
	return {rawText as real, relativeFlag}
end parseLevel
on getScriptMetadata()
	return {SCRIPT_DESCRIPTION, SCRIPT_AUTHOR, SCRIPT_VERSION, "Adjusts the master level of one output patch."}
end getScriptMetadata

--------------------------------------------------------------------------------
-- 🏷️ Loader padrão para subpasta Script Libraries:Qlab:
--------------------------------------------------------------------------------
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

-- Send via osascript so the notification is independent of QLab's script host.
on completionBanner(heading, bodyText)
	if not SHOW_NOTIFICATIONS then return
	try
		set codeText to "on run args" & linefeed & "display notification (item 2 of args) with title (item 1 of args)" & linefeed & "end run"
		do shell script "/usr/bin/osascript -e " & quoted form of codeText & " " & quoted form of heading & " " & quoted form of bodyText
	on error
		display notification bodyText with title heading
	end try
end completionBanner


on mainLevel(workspaceID)
	set wanted to PATCH_NAME as text
	set patchRows to paragraphs of (QS_LIBRARY's showOperation({"patches", workspaceID, wanted}))
	set rowText to item 1 of patchRows
	if (count patchRows) > 1 then
		set choices to {}
		repeat with idx from 1 to count patchRows
			set r to item idx of patchRows
			set end of choices to (idx as text) & " · " & (text ((offset of tab in r) + 1) thru -1 of r)
		end repeat
		set answerList to QS_LIBRARY's chooseItems(choices, {uiTitle:"Main Volume", uiPrompt:"Patch"})
		if answerList is false then return
		repeat with idx from 1 to count choices
			if item idx of choices is item 1 of answerList then set rowText to item idx of patchRows
		end repeat
	end if
	set sep to offset of tab in rowText
	set patchID to text 1 thru (sep - 1) of rowText
	set patchLabel to text (sep + 1) thru -1 of rowText
	set initialText to QS_LIBRARY's showOperation({"read", workspaceID, patchID})
	set oldDB to (initialText as integer) / 1000000
	set newDB to LEVEL_DB
	set deltaMode to RELATIVE_MODE
	if LEVEL_POPUP then
		set rawValue to text returned of (QS_LIBRARY's askInput(("🔊 " & patchLabel & return & "LIVE " & my dbLabel(oldDB) & " dB" & return & "!-6 absolute, @-3 relative") , {uiTitle:"Main Volume", uiAnswer:(LEVEL_DB as text), uiButtons:{"Cancel", "Continue"}, uiDefault:"Continue", uiCancel:"Cancel"}))
		set {newDB, deltaMode} to my parseLevel(rawValue, deltaMode)
	end if
	if deltaMode then set newDB to oldDB + newDB
	if newDB > 0 or newDB < -120 then error "Main Volume: −120 … 0 dB"
	QS_LIBRARY's showDialog((patchLabel & return & my dbLabel(oldDB) & " → " & my dbLabel(newDB) & " dB LIVE"), {uiTitle:"Main Volume", uiButtons:{"Cancel", "Apply"}, uiDefault:"Apply", uiCancel:"Cancel"})
	if not (QS_LIBRARY's isWorkspaceFrontmost(QS_CONTEXT)) then error "Workspace changed."
	set resultText to QS_LIBRARY's showOperation({"write", workspaceID, patchID, initialText, newDB})
	my completionBanner("Main Volume", patchLabel & " • " & resultText)
end mainLevel

on dbLabel(v)
	set tenths to round (v * 10)
	set signText to ""
	if tenths < 0 then
		set signText to "-"
		set tenths to -tenths
	end if
	return signText & (tenths div 10) & "," & (tenths mod 10)
end dbLabel

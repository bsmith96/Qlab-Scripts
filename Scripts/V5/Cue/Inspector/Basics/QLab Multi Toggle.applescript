--------------------------------------------------------------------------------
-- 📄 Script metadata
--------------------------------------------------------------------------------
property SCRIPT_VERSION : "2024.12.0"
property SCRIPT_DESCRIPTION : "Toggles armed, flagged, auto-load or Skip If Disarmed states for multiple cues."
property SEPARATE_PROCESS : false
property SCRIPT_AUTHOR : "Antonio Nunes"
property URL : "https://github.com/antoniondc/Qlab-Scripts"
property QLAB_COMPATIBILITY : "5"
property REQUIRES_PERMISSIONS : "Automation (QLab)"
property DEPENDENCIES : "Applescript Utilities.scpt 1.16.0+"

-- Previous macOS annotation: "10.14.6+"
-- Previous QLab annotation: "4.7+"

--------------------------------------------------------------------------------
-- ⚙️ User Configurations (Globals via Applescript Utilities)
--------------------------------------------------------------------------------
global CUE_PROPERTY -- "armed" | "flagged" | "autoload" | "skipdiarm"
global RELATIVE_MODE -- true/false

global MULTITOGGLE_POPUP -- true/false : if true, ask a search string before toggling
global MULTITOGGLE_EXACT_MATCH -- true/false : match exactly vs contains

global MULTITOGGLE_SCOPE_SELECTED_ONLY -- true/false :
-- true  = só atua dentro da seleção atual, mesmo quando usar popup
-- false = pode buscar cues no workspace inteiro quando usar popup

--------------------------------------------------------------------------------
-- 🔌 Load Utilities / Init Globals
--------------------------------------------------------------------------------
global EDIT_ONLY, QS_CONTEXT, QS_WORKSPACE, QS_LIBRARY
set modeUtils to my loadQLabUtilities()
set QS_LIBRARY to modeUtils
set QS_CONTEXT to modeUtils's beginExecution(5, true, false)
if QS_CONTEXT is missing value then return
set QS_WORKSPACE to item 3 of QS_CONTEXT

set utils to modeUtils
modeUtils's initLevelConfig()
modeUtils's initToggleConfig()

--------------------------------------------------------------------------------
-- 🚀 Main Logic
--------------------------------------------------------------------------------
tell application id "com.figure53.Qlab.5"
	tell QS_WORKSPACE
		
		--------------------------------------------------------------------------------
		-- 1. Captura seleção atual uma vez (vamos usar isso em ambos os modos)
		--------------------------------------------------------------------------------
		set currentSelection to (selected as list)
		
		--------------------------------------------------------------------------------
		-- 2. Resolver lista final de cues alvo (targetCues)
		--------------------------------------------------------------------------------
		set targetCues to {}
		set searchText to ""
		
		if MULTITOGGLE_POPUP is true then
			-- 🔎 modo popup: perguntar palavra-chave
			
			set matchDesc to (my toggleMatchDescription(MULTITOGGLE_EXACT_MATCH))
			set searchText to text returned of (QS_LIBRARY's uiToggleInput(matchDesc, searchText))
			
			if searchText is "" then
				QS_LIBRARY's uiToggleEmpty()
				return
			end if
			
			set wantedNumbers to my numberTokens(searchText)
			if MULTITOGGLE_SCOPE_SELECTED_ONLY then
				set pool to currentSelection
			else
				set pool to every cue
			end if
			repeat with candidate in pool
				set ident to q number of candidate as text
				if ident is not "" and ident is in wantedNumbers then set end of targetCues to contents of candidate
			end repeat
			-- An exact number takes priority. A comma list is always a number search.
			if targetCues is {} and searchText does not contain "," then
				repeat with candidate in pool
					set cueName to q name of candidate
					if cueName is searchText or (not MULTITOGGLE_EXACT_MATCH and cueName contains searchText) then set end of targetCues to contents of candidate
				end repeat
			end if
			if (count of targetCues) is 0 then
				QS_LIBRARY's uiToggleNoMatches(searchText)
				return
			end if
			
		else
			-- 🎯 modo sem popup: operar só na seleção atual
			set targetCues to currentSelection
			if targetCues is {} then
				QS_LIBRARY's uiToggleSelection()
				return
			end if
		end if
		
		--------------------------------------------------------------------------------
		-- 3. Aplicar toggle
		--------------------------------------------------------------------------------
		if RELATIVE_MODE then
			-- inverte cada cue individualmente
			repeat with eachCue in targetCues
				my toggleCueProperty(eachCue, CUE_PROPERTY)
			end repeat
		else
			-- modo binário em lote: se algum está ON => todos OFF, senão => todos ON
			set hasOn to my anyCueIsOn(targetCues, CUE_PROPERTY)
			set newValue to not hasOn
			repeat with eachCue in targetCues
				my setCueProperty(eachCue, CUE_PROPERTY, newValue)
			end repeat
		end if
		
		--------------------------------------------------------------------------------
		-- 4. Feedback visual
		--------------------------------------------------------------------------------
		set affectedCount to (count of targetCues)
		QS_LIBRARY's uiToggleDone(CUE_PROPERTY, affectedCount)
		
	end tell
end tell


--------------------------------------------------------------------------------
-- 🧠 Handlers
--------------------------------------------------------------------------------

-- Mostra no popup se é match exato ou contém substring
on toggleMatchDescription(isExact)
	if isExact then
		return "matches EXACTLY"
	else
		return "CONTAINS this text"
	end if
end toggleMatchDescription


-- Lê a propriedade alvo de um cue
on getCueProperty(aCue, propName)
	tell application id "com.figure53.Qlab.5"
		try
			if propName is "armed" then
				return (armed of aCue)
			else if propName is "flagged" then
				return (flagged of aCue)
			else if propName is "autoload" then
				return (autoload of aCue)
			else if propName is in {"skipdiarm", "skipdisarm", "skip if disarmed", "skip_if_disarmed"} then
				return (skip if disarmed of aCue)
			else
				return missing value
			end if
		on error
			return missing value
		end try
	end tell
end getCueProperty


-- Seta a propriedade alvo pra um valor booleano
on setCueProperty(aCue, propName, newVal)
	tell application id "com.figure53.Qlab.5"
		try
			if propName is "armed" then
				set armed of aCue to newVal
			else if propName is "flagged" then
				set flagged of aCue to newVal
			else if propName is "autoload" then
				set autoload of aCue to newVal
			else if propName is in {"skipdiarm", "skipdisarm", "skip if disarmed", "skip_if_disarmed"} then
				set skip if disarmed of aCue to newVal
			end if
		on error errMsg number errNum
			tell application "Script Editor"
				QS_LIBRARY's uiToggleError(propName, errMsg, errNum)
			end tell
		end try
	end tell
end setCueProperty


-- Inverte (toggle individual)
on toggleCueProperty(aCue, propName)
	set currentVal to my getCueProperty(aCue, propName)
	if currentVal is not missing value then
		my setCueProperty(aCue, propName, (not currentVal))
	end if
end toggleCueProperty


-- Retorna true se pelo menos 1 cue está ON pra aquela prop
on anyCueIsOn(cueList, propName)
	repeat with c in cueList
		set v to my getCueProperty(c, propName)
		if v is true then return true
	end repeat
	return false
end anyCueIsOn


--------------------------------------------------------------------------------
-- 📁 Script loader
--------------------------------------------------------------------------------
on loadQLabUtilities()
	global QS_LINK_LIBRARY
	set linkedLib to missing value
	try
		set linkedLib to QS_LINK_LIBRARY
	end try
	if linkedLib is not missing value then
		linkedLib's requireLibraryVersion("1.16.0")
		return linkedLib
	end if
	set rel to "Script Libraries:Qlab:Applescript Utilities.scpt"
	try
		set p to ((path to library folder from user domain as text) & rel) as alias
	on error
		set p to ((path to library folder from local domain as text) & rel) as alias
	end try
	set lib to load script p
	if not (lib's requireLibraryVersion("1.16.0")) then error "Utilities 1.16.0 required"
	return lib
end loadQLabUtilities

on numberTokens(rawText)
	set savedDelim to AppleScript's text item delimiters
	set AppleScript's text item delimiters to ","
	set fieldsList to text items of rawText
	set AppleScript's text item delimiters to savedDelim
	set numbersList to {}
	repeat with fieldRef in fieldsList
		set numText to contents of fieldRef
		repeat while numText starts with " "
			if length of numText < 2 then exit repeat
			set numText to text 2 thru -1 of numText
		end repeat
		repeat while numText ends with " "
			if length of numText < 2 then exit repeat
			set numText to text 1 thru -2 of numText
		end repeat
		if numText is not in {"", " "} then set end of numbersList to numText
	end repeat
	return numbersList
end numberTokens

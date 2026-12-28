--------------------------------------------------------------------------------
-- 📄 Script metadata
--------------------------------------------------------------------------------
property SCRIPT_VERSION : "1.0.1"
property SCRIPT_DESCRIPTION : "Cleans cue names or restores their defaults."
property SEPARATE_PROCESS : false
property SCRIPT_AUTHOR : "Antonio Nunes"
property URL : "https://github.com/antoniondc/Qlab-Scripts"
property QLAB_COMPATIBILITY : "4"
property REQUIRES_PERMISSIONS : "Automation (QLab)"
property DEPENDENCIES : "Applescript Utilities.scpt 1.11.0+"

-- Previous macOS annotation: "10.14.6+"
-- Previous QLab annotation: "4.7+"

--------------------------------------------------------------------------------
-- ⚙️ User Configurations
--------------------------------------------------------------------------------
-- Characters that are NOT allowed in cue names for your workflow.
-- Ex.: slashes can break file-based exports or OSC parsing.
property FORBIDDEN_CHARS : {"/", ":", "\\", tab, return, linefeed}

-- Replace forbidden chars with this:
property REPLACEMENT_CHAR : " " -- could also be "_"

-- Minimum "useful" length for a name. Below this, we consider it garbage and reset.
property MIN_VALID_LENGTH : 2

--------------------------------------------------------------------------------
-- 🔁 Public entry point
--------------------------------------------------------------------------------
global EDIT_ONLY, QS_CONTEXT, QS_WORKSPACE, QS_LIBRARY
set modeUtils to my loadQLabUtilities()
set QS_LIBRARY to modeUtils
set QS_CONTEXT to modeUtils's beginExecution(4, true, false)
if QS_CONTEXT is missing value then return
set QS_WORKSPACE to item 3 of QS_CONTEXT

try
	cleanOrResetSelectedCueNames()
on error errMsg number errNum
	if errNum is -128 then error number -128
	tell application "Script Editor"
		QS_LIBRARY's uiNameError(errMsg, errNum)
	end tell
end try


--------------------------------------------------------------------------------
-- 🧠 Main routine
--------------------------------------------------------------------------------
on cleanOrResetSelectedCueNames()
	-- We talk directly to QLab 4.x (bundle id com.figure53.QLab.4)
	tell application id "com.figure53.QLab.4"
		tell QS_WORKSPACE
			set selectedCues to (selected as list)
			
			if (count of selectedCues) is 0 then
				tell application "Script Editor"
					QS_LIBRARY's uiNoSelection()
				end tell
				return
			end if
			
			repeat with aCue in selectedCues
				my processSingleCue(aCue)
			end repeat
		end tell
	end tell
end cleanOrResetSelectedCueNames


--------------------------------------------------------------------------------
-- 🎯 Decide se reseta pro nome padrão ou apenas sanitiza
--------------------------------------------------------------------------------
on processSingleCue(aCue)
	tell application id "com.figure53.QLab.4"
		-- read current and default names from the cue
		set currentName to (q name of aCue as text)
		set fallbackName to (q default name of aCue as text)
		
		-- Figure out if currentName is "usable"
		set shouldReset to my shouldResetName(currentName, fallbackName)
		
		if shouldReset then
			-- Reset to QLab's default name
			set q name of aCue to fallbackName
		else
			-- Sanitize the existing name
			set sanitizedName to my sanitizeName(currentName)
			if sanitizedName is "" then
				-- Safety: if sanitizing killed everything, still fall back
				set q name of aCue to fallbackName
			else
				set q name of aCue to sanitizedName
			end if
		end if
	end tell
end processSingleCue


--------------------------------------------------------------------------------
-- 🧼 sanitizeName() -> limpa caracteres proibidos, espaços extras
--------------------------------------------------------------------------------
on sanitizeName(rawName)
	-- 1. Replace forbidden chars with REPLACEMENT_CHAR
	set cleanedName to rawName
	repeat with badChar in FORBIDDEN_CHARS
		set cleanedName to my replaceText(cleanedName, badChar as text, REPLACEMENT_CHAR)
	end repeat
	
	-- 2. Collapse runs of multiple spaces to a single space
	set cleanedName to my collapseSpaces(cleanedName)
	
	-- 3. Trim leading / trailing spaces
	set cleanedName to my trimSpaces(cleanedName)
	
	return cleanedName
end sanitizeName


--------------------------------------------------------------------------------
-- 🤔 shouldResetName() -> decide se ignora o nome atual e volta pro default
--------------------------------------------------------------------------------
on shouldResetName(currentName, fallbackName)
	set trimmedCurrent to my trimSpaces(currentName)
	
	-- Rule A: vazio ou só espaço -> reset
	if trimmedCurrent is "" then return true
	
	-- Rule B: muito curto pra ser útil (ex: "?", "-", etc.)
	if (length of trimmedCurrent) < MIN_VALID_LENGTH then return true
	
	-- Rule C: nomes genéricos/copias inúteis
	-- Ajusta essa lista pro teu fluxo
	set badPatterns to {"untitled", "new cue", "copy", "sem nome", "sem título"}
	set lowered to my toLowerSafe(trimmedCurrent)
	repeat with pat in badPatterns
		if lowered contains (pat as text) then return true
	end repeat
	
	-- Rule D: se já é igual ao fallback, obviamente não precisa resetar,
	-- mas também não precisa bloquear. Aqui retornamos false pra permitir só limpar.
	if trimmedCurrent is equal to fallbackName then return false
	
	return false
end shouldResetName


--------------------------------------------------------------------------------
-- 🔤 Helpers de string
--------------------------------------------------------------------------------
on trimSpaces(txt)
	-- remove espaços no começo e no fim
	set AppleScript's text item delimiters to {space}
	set tidList to every text item of txt
	set AppleScript's text item delimiters to " "
	set rebuilt to tidList as text
	set AppleScript's text item delimiters to {""}
	
	-- Agora remove espaços extras no início/fim sem quebrar dentro
	set rebuilt to my collapseSpaces(rebuilt)
	
	-- strip leading spaces
	repeat while rebuilt starts with " "
		set rebuilt to text 2 thru -1 of rebuilt
		if rebuilt is "" then exit repeat
	end repeat
	
	-- strip trailing spaces
	repeat while rebuilt ends with " "
		set rebuilt to text 1 thru -2 of rebuilt
		if rebuilt is "" then exit repeat
	end repeat
	
	return rebuilt
end trimSpaces


on collapseSpaces(txt)
	-- substitui múltiplos espaços consecutivos por 1 espaço
	set outText to ""
	set lastWasSpace to false
	
	repeat with c in characters of txt
		set ch to contents of c
		if ch is " " then
			if lastWasSpace is false then
				set outText to outText & " "
				set lastWasSpace to true
			end if
		else
			set outText to outText & ch
			set lastWasSpace to false
		end if
	end repeat
	
	return outText
end collapseSpaces


on replaceText(theText, findText, replaceText)
	-- simple global replace
	set AppleScript's text item delimiters to findText
	set tempList to every text item of theText
	set AppleScript's text item delimiters to replaceText
	set newText to tempList as text
	set AppleScript's text item delimiters to {""}
	return newText
end replaceText


on toLowerSafe(t)
	try
		return (do shell script "echo " & quoted form of t & " | tr '[:upper:]' '[:lower:]'")
	on error
		-- fallback sem shell, limitado a ASCII básico
		set lowerMap to "ABCDEFGHIJKLMNOPQRSTUVWXYZ"
		set upperMap to "abcdefghijklmnopqrstuvwxyz"
		set outT to ""
		repeat with ch in characters of t
			set c to contents of ch
			set idx to offset of c in lowerMap
			if idx is not 0 then
				set outT to outT & character idx of upperMap
			else
				set outT to outT & c
			end if
		end repeat
		return outT
	end try
end toLowerSafe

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

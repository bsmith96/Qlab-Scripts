--------------------------------------------------------------------------------
-- 📄 Script metadata
--------------------------------------------------------------------------------
property SCRIPT_VERSION : "4.5.1"
property SCRIPT_DESCRIPTION : "Renumbers selected cues with configurable padding, prefixes and suffixes."
property SEPARATE_PROCESS : false
property SCRIPT_AUTHOR : "Antonio Nunes"
property URL : "https://github.com/antoniondc/Qlab-Scripts"
property QLAB_COMPATIBILITY : "4"
property REQUIRES_PERMISSIONS : "Automation (QLab)"
property DEPENDENCIES : "Applescript Utilities.scpt 1.11.0+"

-- Previous macOS annotation: "10.14.6+"
-- Previous QLab annotation: "4.7+"


--------------------------------------------------------------------------------
-- Loader e configuração de globais
--------------------------------------------------------------------------------

global EDIT_ONLY, QS_CONTEXT, QS_WORKSPACE, QS_LIBRARY
set modeUtils to my loadQLabUtilities()
set QS_LIBRARY to modeUtils
set QS_CONTEXT to modeUtils's beginExecution(4, true, false)
if QS_CONTEXT is missing value then return
set QS_WORKSPACE to item 3 of QS_CONTEXT

on loadQLabUtilities()
	global QS_LINK_LIBRARY
	set linkedLib to missing value
	try
		set linkedLib to QS_LINK_LIBRARY
	end try
	if linkedLib is not missing value then
		linkedLib's requireLibraryVersion("1.13.0")
		return linkedLib
	end if
	set rel to "Script Libraries:Qlab:Applescript Utilities.scpt"
	try
		set p to ((path to library folder from user domain as text) & rel) as alias
	on error
		set p to ((path to library folder from local domain as text) & rel) as alias
	end try
	set lib to load script p
	if not (lib's requireLibraryVersion("1.13.0")) then error "Utilities 1.13.0 required"
	return lib
end loadQLabUtilities

set utils to modeUtils
modeUtils's initNamingConfig()
modeUtils's initRenumberConfig()

global DEFAULT_INCREMENT, PREFIX_POPUP, SUFFIX_POPUP, APPLY_TO, INCREMENT_POPUP, USE_GROUP_SUFFIX

--------------------------------------------------------------------------------
-- Handlers utilitários
--------------------------------------------------------------------------------

-- Converte 1 -> A, 27 -> AA, etc.
on numberToLetters(n)
	set alphabet to "ABCDEFGHIJKLMNOPQRSTUVWXYZ"
	set colLabel to ""
	set theNumber to n
	repeat while theNumber > 0
		set modulo to (theNumber - 1) mod 26
		set colLabel to character (modulo + 1) of alphabet & colLabel
		set theNumber to ((theNumber - modulo - 1) div 26)
	end repeat
	return colLabel
end numberToLetters

-- Converte "A" -> 1, "AA" -> 27, etc.
on lettersToNumber(txt)
	set alphabet to "ABCDEFGHIJKLMNOPQRSTUVWXYZ"
	set total to 0
	set len to (length of txt)
	repeat with i from 1 to len
		set thisChar to character i of txt
		set charPos to (offset of thisChar in alphabet)
		if charPos is 0 then error "Invalid letter: " & thisChar
		set total to total * 26 + charPos
	end repeat
	return total
end lettersToNumber

on padLeft(str, minLen, char)
	set str to (str as string)
	if (length of str) ≥ minLen then
		return str
	else
		set padCount to minLen - (length of str)
		set padStr to ""
		repeat padCount times
			set padStr to padStr & char
		end repeat
		return padStr & str
	end if
end padLeft

-- Pai imediato se for Group; senão, missing value
on directGroupParent(aCue)
	-- Versão mais verbosa e 100% dentro do contexto do QLab
	using terms from application "QLab"
		tell application id (item 1 of QS_CONTEXT)
		try
			set p to (parent of aCue)
			set parentType to (q type of p) as text
		on error
			return missing value
		end try
		if parentType is "Group" then
			return p
		else
			return missing value
		end if
		end tell
	end using terms from
end directGroupParent

-- Lê/Escreve rótulo conforme APPLY_TO
on getCueLabel(aCue)
	-- Sempre dentro do QLab e sem propriedades inline
	using terms from application "QLab"
		tell application id (item 1 of QS_CONTEXT)
		try
			if APPLY_TO is "q name" then
				set lbl to (q name of aCue) as text
			else
				set lbl to (q number of aCue) as text
			end if
		on error
			set lbl to ""
		end try
		end tell
	end using terms from
	return lbl
end getCueLabel

on setCueLabel(aCue, aText)
	-- Define rótulo de forma verbosa
	using terms from application "QLab"
		tell application id (item 1 of QS_CONTEXT)
		try
			if APPLY_TO is "q name" then
				set q name of aCue to (aText as text)
			else
				set q number of aCue to (aText as text)
			end if
		end try
		end tell
	end using terms from
end setCueLabel

on getUniqueID(aCue)
	using terms from application "QLab"
		tell application id (item 1 of QS_CONTEXT)
		try
			return (uniqueID of aCue) as text
		on error
			try
				return (uniqueID of aCue) as text
			on error
				return (q number of aCue) as text
			end try
		end try
		end tell
	end using terms from
end getUniqueID

-- Formata o rótulo de topo (A, 001, -02, etc.)
on formatTopLabel(n, useAlpha, minLen)
	set baseVal to ""
	if useAlpha then
		set baseVal to my numberToLetters(n)
		if (length of baseVal) < minLen then set baseVal to my padLeft(baseVal, minLen, "A")
	else
		if n < 0 then
			set valAbs to (n * -1) as string
			if (length of valAbs) < minLen then
				set baseVal to "-" & my padLeft(valAbs, minLen, "0")
			else
				set baseVal to "-" & valAbs
			end if
		else
			set valStr to n as string
			if (length of valStr) < minLen then
				set baseVal to my padLeft(valStr, minLen, "0")
			else
				set baseVal to valStr
			end if
		end if
	end if
	return baseVal
end formatTopLabel

-- Contador por grupo: mapeia id -> próximo índice
script GroupCounters
	property ids : {}
	property counts : {}
end script

on indexOfItem(theItem, theList)
	repeat with i from 1 to (count theList)
		if item i of theList is theItem then return i
	end repeat
	return 0
end indexOfItem

on nextIndexForGroup(groupCue)
	set gid to (my getUniqueID(groupCue)) as string
	set idx to my indexOfItem(gid, GroupCounters's ids)
	if idx is 0 then
		set end of GroupCounters's ids to gid
		set end of GroupCounters's counts to 1
		return 1
	else
		set cur to item idx of GroupCounters's counts
		set item idx of GroupCounters's counts to (cur + 1)
		return (cur + 1)
	end if
end nextIndexForGroup

-- Reinicia contadores por grupo a cada execução
on resetGroupCounters()
	set GroupCounters's ids to {}
	set GroupCounters's counts to {}
end resetGroupCounters

--------------------------------------------------------------------------------
-- MAIN SCRIPT (hierarquia correta: X, X.1, X.2, X.2.1, ...)
--------------------------------------------------------------------------------

using terms from application "QLab"
	tell application id (item 1 of QS_CONTEXT)
	set ws to QS_WORKSPACE
	set selectedCues to selected of ws
	if selectedCues is {} then
		QS_LIBRARY's uiSequenceSelection()
		return
	end if
	
	-- Popups condicionais
	set newPrefix to ""
	if PREFIX_POPUP is true then
		set newPrefix to text returned of (QS_LIBRARY's uiSequencePrefix())
	end if
	
	set newSuffix to ""
	if SUFFIX_POPUP is true then
		set newSuffix to text returned of (QS_LIBRARY's uiSequenceSuffix())
	end if
	
	set userInput to text returned of (QS_LIBRARY's uiSequenceStart())
	
	-- Detecta tipo e padding
	set useAlpha to false
	try
		set tmpVal to userInput as integer
	on error
		set useAlpha to true
	end try
	if useAlpha then
		set minLen to length of userInput
	else
		if userInput starts with "-" then
			set minLen to (length of userInput) - 1
		else
			set minLen to length of userInput
		end if
	end if
	
	-- Incremento
	set increment to DEFAULT_INCREMENT
	if INCREMENT_POPUP is true then
		set increment to (QS_LIBRARY's numberFromDialog(QS_LIBRARY's uiSequenceStep(DEFAULT_INCREMENT))) as integer
	end if
	
	-- Limpa q number se aplicável
	if APPLY_TO is "q number" then
		repeat with thisCue in selectedCues
			set q number of thisCue to ""
		end repeat
	end if
	end tell
end using terms from

-- Converte o input inicial
try
	if useAlpha then
		set n to my lettersToNumber(userInput)
		if n < 1 then error "Invalid starting letter."
	else
		set n to userInput as integer
	end if
on error errMsg
	QS_LIBRARY's uiSequenceInvalid(errMsg)
	return
end try

-- Numeração

-- Zera contadores por grupo para que cada execução recomece os índices .1, .2, ...
my resetGroupCounters()

using terms from application "QLab"
	tell application id (item 1 of QS_CONTEXT)
	repeat with thisCue in selectedCues
		set pGroup to my directGroupParent(thisCue)
		set isChildOfGroup to (pGroup is not missing value)
		
		if USE_GROUP_SUFFIX is true and isChildOfGroup then
			-- Filho de Group: usa label do pai + índice local .1, .2, ...
			set parentLabel to my getCueLabel(pGroup)
			if parentLabel is "" then
				-- Pai não numerado (não estava na seleção): mantém valor atual mesmo assim
				set parentLabel to my getCueLabel(pGroup)
			end if
			set idx to my nextIndexForGroup(pGroup)
			set val to parentLabel & "." & idx
			-- IMPORTANTE: não reaplicar prefix/suffix em filhos para evitar duplicação
			my setCueLabel(thisCue, val)
		else
			-- Topo: usa contador n (letras ou números)
			set baseVal to my formatTopLabel(n, useAlpha, minLen)
			my setCueLabel(thisCue, newPrefix & baseVal & newSuffix)
			set n to n + increment
		end if
	end repeat
	QS_LIBRARY's uiSequenceComplete()
	end tell
end using terms from

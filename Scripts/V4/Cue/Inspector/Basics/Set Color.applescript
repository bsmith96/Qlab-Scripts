--------------------------------------------------------------------------------
-- 📄 Script metadata
--------------------------------------------------------------------------------
property SCRIPT_VERSION : "2.1.1"
property SCRIPT_DESCRIPTION : "Applies a selected color to cues or cue lists."
property SEPARATE_PROCESS : false
property SCRIPT_AUTHOR : "Antonio Nunes"
property URL : "https://github.com/antoniondc/Qlab-Scripts"
property QLAB_COMPATIBILITY : "4"
property REQUIRES_PERMISSIONS : "Automation (QLab)"
property DEPENDENCIES : "Applescript Utilities.scpt 1.11.0+"

-- Previous macOS annotation: "10.14.6+"
-- Previous QLab annotation: "4.7+"

--------------------------------------------------------------------------------
-- ⚙️ Configurações Globais
--------------------------------------------------------------------------------
global EXTENDED_COLORS
--set EXTENDED_COLORS to false -- pode ser alterado dinamicamente em runtime
global EDIT_ONLY, QS_CONTEXT, QS_WORKSPACE, QS_LIBRARY
set modeUtils to my loadQLabUtilities()
set QS_LIBRARY to modeUtils
set QS_CONTEXT to modeUtils's beginExecution(4, true, false)
if QS_CONTEXT is missing value then return
set QS_WORKSPACE to item 3 of QS_CONTEXT

set utils to modeUtils
modeUtils's initColorConfig()
--------------------------------------------------------------------------------
-- 🎨 Paletas de Cores com Emoji
--------------------------------------------------------------------------------
property basicColors : {"⚪️ none", "🔴 red", "🟠 orange", "🟢 green", "🔵 blue", "🟣 purple"}
property extendedColors : {"⚫️ grey", "🟤 edgecombGray", "🌸 mauve", "🟡 chartreuse", "🟡 bastardAmber", "🌸 lilac", "🟡 maize", "🟦 glaucous", "🌸 fuchsia", "⚪️ ecru", "🟠 coral", "🟦 cerulean", "🟩 celadon", "⚪️ bisque", "🟩 avocado", "🟡 ochre", "🟩 olive", "🟫 puce", "🟥 rufous", "🟩 sage", "🔴 scarlet", "🟩 seaFoamGreen", "🟦 skyBlue", "🟫 taupe", "🟩 verdigris", "🔴 vermillion", "🟩 viridian", "🟫 fulvous", "🟫 wenge", "🔵 zaffre", "🔵 indigo"}

--------------------------------------------------------------------------------
-- 🚀 Função Principal (interativo ou externo)
--------------------------------------------------------------------------------
on applyColorToSelection(optionalColor)
	-- Determinar paleta com base no flag
	if EXTENDED_COLORS then
		set colorList to basicColors & extendedColors
	else
		set colorList to basicColors
	end if
	
	-- Modo interativo: escolher cor
	if optionalColor is missing value then
		set choiceText to item 1 of (QS_LIBRARY's uiColorChoice(colorList))
		
		set AppleScript's text item delimiters to " "
		set tokens to every text item of choiceText
		set AppleScript's text item delimiters to ""
		if (count of tokens) > 1 then
			set selectedColor to item 2 of tokens
		else
			set selectedColor to choiceText
		end if
	else
		set selectedColor to optionalColor
	end if
	
	-- Aplicar cor
	tell application id "com.figure53.QLab.4" to tell QS_WORKSPACE
		set selItems to selected as list
		if (count of selItems) is 0 then set selItems to {current cue list}
		
		repeat with itm in selItems
			try
				set q color of itm to selectedColor
			on error errMsg
				log "[Color Picker] Failed to set color for item: " & errMsg
			end try
		end repeat
		
		if optionalColor is missing value then
			QS_LIBRARY's uiColorApplied(selectedColor, (count of selItems))
		end if
	end tell
end applyColorToSelection

--------------------------------------------------------------------------------
-- 🟢 Execução direta
--------------------------------------------------------------------------------
applyColorToSelection(missing value)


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

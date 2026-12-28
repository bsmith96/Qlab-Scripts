--------------------------------------------------------------------------------
-- 📄 Script metadata
--------------------------------------------------------------------------------
property SCRIPT_VERSION : "2.2.0"
property SCRIPT_DESCRIPTION : "Applies a primary or second color to cues or cue lists."
property SEPARATE_PROCESS : false
property SCRIPT_AUTHOR : "Antonio Nunes"
property URL : "https://github.com/antoniondc/Qlab-Scripts"
property QLAB_COMPATIBILITY : "5"
property REQUIRES_PERMISSIONS : "Automation (QLab)"
property DEPENDENCIES : "Applescript Utilities.scpt 1.13.0+"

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
set QS_CONTEXT to modeUtils's beginExecution(5, true, false)
if QS_CONTEXT is missing value then return
set QS_WORKSPACE to item 3 of QS_CONTEXT

set utils to modeUtils
modeUtils's initColorConfig()
--------------------------------------------------------------------------------
-- 🎨 Paletas de Cores com Emoji
--------------------------------------------------------------------------------
property basicColors : {{"⚪ No color", "none"}, {"🔴 Red", "red"}, {"🟠 Orange", "orange"}, {"🟡 Yellow", "yellow"}, {"🟢 Green", "green"}, {"🩵 Cyan", "cyan"}, {"🔵 Blue", "blue"}, {"🟣 Purple", "purple"}, {"🩷 Magenta", "magenta"}, {"🔴 Crimson", "crimson"}, {"🟠 Peach", "peach"}, {"🟢 Olive", "olive"}, {"🟢 Forest", "forest"}, {"🩵 Sky Blue", "sky blue"}, {"🔵 Midnight", "midnight"}, {"🟣 Indigo", "indigo"}, {"🟣 Lavender", "lavender"}, {"🟣 Plum", "plum"}, {"🟣 Berry", "berry"}, {"🩷 Hot Pink", "hot pink"}, {"⚫ Gray", "gray"}}
property extendedColors : {{"🟤 edgecombGray", "edgecombGray"}, {"🌸 mauve", "mauve"}, {"🟡 chartreuse", "chartreuse"}, {"🟡 bastardAmber", "bastardAmber"}, {"🌸 lilac", "lilac"}, {"🟡 maize", "maize"}, {"🟦 glaucous", "glaucous"}, {"🌸 fuchsia", "fuchsia"}, {"⚪️ ecru", "ecru"}, {"🟠 coral", "coral"}, {"🟦 cerulean", "cerulean"}, {"🟩 celadon", "celadon"}, {"⚪️ bisque", "bisque"}, {"🟩 avocado", "avocado"}, {"🟡 ochre", "ochre"}, {"🟫 puce", "puce"}, {"🟥 rufous", "rufous"}, {"🟩 sage", "sage"}, {"🔴 scarlet", "scarlet"}, {"🟩 seaFoamGreen", "seaFoamGreen"}, {"🟫 taupe", "taupe"}, {"🟩 verdigris", "verdigris"}, {"🔴 vermillion", "vermillion"}, {"🟩 viridian", "viridian"}, {"🟫 fulvous", "fulvous"}, {"🟫 wenge", "wenge"}, {"🔵 zaffre", "zaffre"}}
property secondOption : "▶ Second cue color…"

on applyColorToSelection(optionalColor)
	-- Determinar paleta com base no flag
	if EXTENDED_COLORS then
		set palettePairs to basicColors & extendedColors
	else
		set palettePairs to basicColors
	end if
	
	set editSecond to false
	set selectedColor to optionalColor
	if optionalColor is missing value then
		set colorList to {}
		repeat with pairEntry in palettePairs
			set end of colorList to item 1 of pairEntry
		end repeat
		set choiceText to item 1 of (QS_LIBRARY's chooseItems({secondOption} & colorList, {uiTitle:"QLab Color Picker", uiPrompt:"Choose the primary color or edit the second color:", uiItems:{item 1 of colorList}}))
		if choiceText is secondOption then
			set editSecond to true
			set choiceText to item 1 of (QS_LIBRARY's chooseItems(colorList, {uiTitle:"Second Cue Color", uiPrompt:"Color after start. No color disables the second color.", uiItems:{item 1 of colorList}}))
		end if
		repeat with pairEntry in palettePairs
			if choiceText is item 1 of pairEntry then
				set selectedColor to item 2 of pairEntry
				exit repeat
			end if
		end repeat
	end if

	set appliedCount to 0
	set lastFailure to ""
	tell application id "com.figure53.Qlab.5" to tell QS_WORKSPACE
		set selItems to selected as list
		if (count of selItems) is 0 then set selItems to {current cue list}
		repeat with itm in selItems
			try
				if editSecond then
					set q color 2 of itm to selectedColor
					set use q color 2 of itm to (selectedColor is not "none")
				else
					set q color of itm to selectedColor
				end if
				set appliedCount to appliedCount + 1
			on error errMsg
				set lastFailure to errMsg
			end try
		end repeat
	end tell
	if appliedCount < (count of selItems) then
		QS_LIBRARY's showAlert("QLab Color Picker", {uiDetail:"Applied to " & appliedCount & " of " & (count of selItems) & ". " & lastFailure})
	else if optionalColor is missing value then
		if editSecond then set selectedColor to "Second — " & selectedColor
		QS_LIBRARY's uiColorApplied(selectedColor, appliedCount)
	end if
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

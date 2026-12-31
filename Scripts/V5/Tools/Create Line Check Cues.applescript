--------------------------------------------------------------------------------
-- 📄 Script metadata
--------------------------------------------------------------------------------
property SCRIPT_VERSION : "4.3.4"
property SCRIPT_DESCRIPTION : "Builds a line check group in the target cue list."
property SEPARATE_PROCESS : true
property SCRIPT_AUTHOR : "Antonio Nunes / Based on Ben Smith & Rich Walsh"
property URL : "https://github.com/antoniondc/Qlab-Scripts"
property QLAB_COMPATIBILITY : "5"
property REQUIRES_PERMISSIONS : "Automation (QLab)"
property DEPENDENCIES : "Applescript Utilities.scpt 1.11.0+"

-- Previous macOS annotation: "10.14.6+"
-- Previous QLab annotation: "4.7+"

--------------------------------------------------------------------------------
-- 🌍 Runtime configuration / globals
--------------------------------------------------------------------------------
global utils
global EDIT_ONLY, QS_CONTEXT, QS_WORKSPACE, QS_LIBRARY
set modeUtils to my loadQLabUtilities()
set QS_LIBRARY to modeUtils
set QS_CONTEXT to modeUtils's beginExecution(5, true, false)
if QS_CONTEXT is missing value then return
set QS_WORKSPACE to item 3 of QS_CONTEXT

set utils to modeUtils
modeUtils's initCueConfig()
modeUtils's initFadeConfig()
modeUtils's initLineCheckConfig()

-- Cue list destino
global TARGET_LIST_NAME, SOUNDCHECK_MODE, LINE_CHECK_POPUP, FADE_DURATION, FOLLOW_WAIT

--------------------------------------------------------------------------------
-- 🔌 Library loader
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

--------------------------------------------------------------------------------
-- 🔢 Constantes
--------------------------------------------------------------------------------
property CONST_START_CUE_NAME : "Start soundcheck"
property CONST_STOP_NAME : "Stop soundcheck"
property CONST_MIN_VOLUME : -120
property CONST_FILETYPE : ".wav"
property DIALOG_TITLE : "Make a soundcheck sequence"
property defaultFadeInBool : true

-- Nomes/pastas
property groupCueName : "Line Check"
property rigCheckTitleCue : "RIG CHECK"
property saveFolderRelative : "audio/Line Checks/"
property subFileName : "Sub v2.wav"

-- ⚙️ Controle do TTS (novo)
property SPEECH_RATE : 210 -- menor = mais lento (≈80–500)
property SPEECH_WORD_PAUSE_MS : 120 -- pausa entre palavras (ms)
property SPEECH_VOICE : "Daniel"

-- Cue list com variáveis ("Output channel names", etc.)
property variableCueListName : "Script Files"

on noteForOutputIndex(i)
	return "You are listening to Output " & (i as text)
end noteForOutputIndex

--------------------------------------------------------------------------------
-- 🔧 Helpers
--------------------------------------------------------------------------------
on zeroPad(n, digits)
	set nText to ("00" & n)
	return text -digits thru -1 of nText
end zeroPad

on trimString(t)
	set tid to AppleScript's text item delimiters
	set AppleScript's text item delimiters to {" ", tab, return, linefeed}
	set parts to text items of t
	set AppleScript's text item delimiters to " "
	set clean to parts as text
	set AppleScript's text item delimiters to tid
	return clean
end trimString

on correctOutputNameForSpeech(txt)
	if txt contains "Pros" then
		return utils's findAndReplaceInText(txt, "Pros", "Proz")
	else
		return txt
	end if
end correctOutputNameForSpeech

on deleteExistingLineCheck(groupNameToDelete, theList)
	tell application id "com.figure53.Qlab.5" to tell QS_WORKSPACE
		try
			set oldGroup to (first cue of theList whose q name is groupNameToDelete)
			set oldID to uniqueID of oldGroup
			tell theList to delete (cue id oldID)
		end try
	end tell
end deleteExistingLineCheck

on setSoloOutputLevelRow0(aCue, colIdx, levelDB)
	tell application id "com.figure53.Qlab.5" to tell QS_WORKSPACE
		set currentGang to getGang aCue row 0 column colIdx
		if currentGang is not missing value then setGang aCue row 0 column colIdx gang ""
		setLevel aCue row 0 column colIdx db levelDB
		if currentGang is not missing value then setGang aCue row 0 column colIdx gang currentGang
	end tell
end setSoloOutputLevelRow0

on muteAllOtherColumnsRow0(aCue, activeColIdx, totalCols)
	tell application id "com.figure53.Qlab.5" to tell QS_WORKSPACE
		repeat with c from 1 to totalCols
			if c is not activeColIdx then setLevel aCue row 0 column c db "-inf"
		end repeat
	end tell
end muteAllOtherColumnsRow0

on setCrosspointsRows12ForColumn(aCue, colIdx, totalCols, levelRow1, levelRow2)
	tell application id "com.figure53.Qlab.5" to tell QS_WORKSPACE
		repeat with c from 1 to totalCols
			if c = colIdx then
				setLevel aCue row 1 column c db levelRow1
			else
				setLevel aCue row 1 column c db "-inf"
			end if
		end repeat
		repeat with c from 1 to totalCols
			if c = colIdx then
				setLevel aCue row 2 column c db levelRow2
			else
				setLevel aCue row 2 column c db "-inf"
			end if
		end repeat
	end tell
end setCrosspointsRows12ForColumn

-- 🔊 TTS helpers (novo)
on addWordPauses(t, pauseMS)
	set tid to AppleScript's text item delimiters
	set AppleScript's text item delimiters to " "
	set parts to text items of t
	set AppleScript's text item delimiters to " [[slnc " & (pauseMS as text) & "]] "
	set joined to parts as text
	set AppleScript's text item delimiters to tid
	return joined
end addWordPauses

on applySpeechControls(t, rateNum, pauseMS)
	set paused to my addWordPauses(t, pauseMS)
	return "[[rate " & (rateNum as text) & "]]" & paused
end applySpeechControls

on ttsWithControls(textIn, outPathPOSIX)
	set ttsText to my applySpeechControls(textIn, SPEECH_RATE, SPEECH_WORD_PAUSE_MS)
	say ttsText using SPEECH_VOICE saving to (POSIX file outPathPOSIX)
end ttsWithControls

--------------------------------------------------------------------------------
-- 🧑‍🎤 Popup único
--------------------------------------------------------------------------------
on askAdvanceModeAndTime(FOLLOW_WAIT)
	tell application id "com.figure53.Qlab.5"
		set dlg to QS_LIBRARY's uiLineAdvance(DIALOG_TITLE, FOLLOW_WAIT)
		set btn to button returned of dlg
		set tText to text returned of dlg
	end tell
	
	if btn is "Manual" then return {false, ""}
	if tText is "" then set tText to "1"
	return {true, (tText as number)}
end askAdvanceModeAndTime


on askCrossfadeDuration(defaultDur)
	tell application id "com.figure53.Qlab.5"
		set dlg to QS_LIBRARY's uiLineCrossfade(DIALOG_TITLE, defaultDur)
		set durText to text returned of dlg
	end tell
	return durText as number
end askCrossfadeDuration

on askFadeInStart(defaultFadeInBool)
	if defaultFadeInBool then
		set btns to {"Cancel", "No", "Yes"}
		set defBtn to "Yes"
	else
		set btns to {"Cancel", "Yes", "No"}
		set defBtn to "No"
	end if
	tell application id "com.figure53.Qlab.5"
		set theBtn to button returned of (QS_LIBRARY's uiLineFadeIn(DIALOG_TITLE, btns, defBtn))
	end tell
	return (theBtn is "Yes")
end askFadeInStart

--------------------------------------------------------------------------------
-- 🗣 SPEECH MODE
--------------------------------------------------------------------------------
on buildSpeechSequence(parentGroup, channelList, outputCount, saveLocation, subBasePOSIX, AUTO_SEQUENCE, FOLLOW_WAIT, userLevel, subLevel)
	-- válidos
	set validMap to {}
	repeat with i from 1 to outputCount
		set nm to my trimString(item i of channelList)
		if nm is not "" then copy {i, nm} to end of validMap
	end repeat
	
	-- garantir arquivos (TTS/Sub) — usa cp -f direto pro destino
	repeat with k from 1 to (count of validMap)
		set idx to item 1 of item k of validMap
		set chanName to item 2 of item k of validMap
		set finalName to (my zeroPad(idx, 2) & " " & chanName & CONST_FILETYPE)
		set fullPathPOSIX to saveLocation & finalName
		try
			do shell script "test -f " & quoted form of fullPathPOSIX
		on error
			set spokenLabel to my correctOutputNameForSpeech(chanName)
			if spokenLabel does not contain "Sub" then
				my ttsWithControls(spokenLabel, fullPathPOSIX)
			else
				do shell script "cp -f " & quoted form of subBasePOSIX & " " & quoted form of fullPathPOSIX
			end if
		end try
	end repeat
	
	-- cues
	tell application id "com.figure53.Qlab.5" to tell QS_WORKSPACE
		set lastIndex to (count of validMap)
		repeat with k from 1 to lastIndex
			set idx to item 1 of item k of validMap
			set chanName to item 2 of item k of validMap
			set finalName to (my zeroPad(idx, 2) & " " & chanName & CONST_FILETYPE)
			set thisFileAlias to (POSIX file (saveLocation & finalName)) as alias
			
			make type "Audio"
			set thisCue to last item of (selected as list)
			set file target of thisCue to thisFileAlias
			set q name of thisCue to chanName
			set notes of thisCue to my noteForOutputIndex(idx)
			
			my setSoloOutputLevelRow0(thisCue, idx, userLevel)
			my muteAllOtherColumnsRow0(thisCue, idx, outputCount)
			my setCrosspointsRows12ForColumn(thisCue, idx, outputCount, 0, 0) -- crosspoints = 0 dB
			
			-- sequência: 1º sem pre-wait; último sem auto-follow
			if AUTO_SEQUENCE then
				if k = 1 then
					set pre wait of thisCue to 0
					set continue mode of thisCue to auto_follow
				else if k = lastIndex then
					set pre wait of thisCue to FOLLOW_WAIT
					set continue mode of thisCue to do_not_continue
				else
					set pre wait of thisCue to FOLLOW_WAIT
					set continue mode of thisCue to auto_follow
				end if
			else
				set pre wait of thisCue to 0
				set continue mode of thisCue to do_not_continue
			end if
			
			set thisID to uniqueID of thisCue
			set srcContainer to parent of thisCue
			set dstContainer to parentGroup
			tell srcContainer to move (cue id thisID) to end of dstContainer
		end repeat
	end tell
end buildSpeechSequence

--------------------------------------------------------------------------------
-- 🎚 AUDIO MODE
--------------------------------------------------------------------------------
on buildAudioSequence(parentGroup, channelList, outputCount, baseCueID, crossDur, fadeInAtStart, AUTO_SEQUENCE, FOLLOW_WAIT, userLevel)
	tell application id "com.figure53.Qlab.5" to tell QS_WORKSPACE
		set baseCue to (first cue whose uniqueID is baseCueID)
		
		-- zera row0
		repeat with c from 1 to outputCount
			baseCue setLevel row 0 column c db CONST_MIN_VOLUME
		end repeat
		
		-- válidos
		set validOutputs to {}
		repeat with i from 1 to outputCount
			set cleaned to my trimString(item i of channelList)
			if cleaned is not "" then copy {i, cleaned} to end of validOutputs
		end repeat
		if (count of validOutputs) = 0 then return
		
		-- 1) START (sem pre-wait; segue se AUTO_SEQUENCE)
		make type "Start"
		set startCue to last item of (selected as list)
		set cue target of startCue to baseCue
		set q name of startCue to CONST_START_CUE_NAME
		set notes of startCue to ("Start " & (q name of baseCue))
		set pre wait of startCue to 0
		if AUTO_SEQUENCE then
			set continue mode of startCue to auto_follow
		else
			set continue mode of startCue to do_not_continue
		end if
		set startID to uniqueID of startCue
		set srcContainer to parent of startCue
		set dstContainer to parentGroup
		tell srcContainer to move (cue id startID) to end of dstContainer
		
		-- 2) Fade-in primeiro output (sem pre-wait)
		set firstIdx to item 1 of item 1 of validOutputs
		set firstName to item 2 of item 1 of validOutputs
		make type "Fade"
		set fadeFirst to last item of (selected as list)
		set cue target of fadeFirst to baseCue
		if fadeInAtStart then
			set duration of fadeFirst to crossDur
		else
			set duration of fadeFirst to 0
		end if
		set q name of fadeFirst to ("Fade in " & firstName)
		set notes of fadeFirst to my noteForOutputIndex(firstIdx)
		fadeFirst setLevel row 0 column firstIdx db userLevel
		repeat with c from 1 to outputCount
			if c is not firstIdx then fadeFirst setLevel row 0 column c db CONST_MIN_VOLUME
		end repeat
		set pre wait of fadeFirst to 0
		if AUTO_SEQUENCE then
			set continue mode of fadeFirst to auto_follow
		else
			set continue mode of fadeFirst to do_not_continue
		end if
		set fadeFirstID to uniqueID of fadeFirst
		set srcContainer to parent of fadeFirst
		set dstContainer to parentGroup
		tell srcContainer to move (cue id fadeFirstID) to end of dstContainer
		
		-- 3) Demais outputs (pre-wait a partir daqui quando AUTO_SEQUENCE)
		if (count of validOutputs) > 1 then
			repeat with v from 2 to (count of validOutputs)
				set thisIdx to item 1 of item v of validOutputs
				set thisName to item 2 of item v of validOutputs
				set prevIdx to item 1 of item (v - 1) of validOutputs
				
				make type "Fade"
				set moveFade to last item of (selected as list)
				set cue target of moveFade to baseCue
				set duration of moveFade to crossDur
				set q name of moveFade to ("Move to " & thisName)
				set notes of moveFade to my noteForOutputIndex(thisIdx)
				
				moveFade setLevel row 0 column thisIdx db userLevel
				moveFade setLevel row 0 column prevIdx db CONST_MIN_VOLUME
				repeat with c from 1 to outputCount
					if (c is not thisIdx) and (c is not prevIdx) then
						moveFade setLevel row 0 column c db CONST_MIN_VOLUME
					end if
				end repeat
				
				if AUTO_SEQUENCE then
					set pre wait of moveFade to FOLLOW_WAIT
					set continue mode of moveFade to auto_follow
				else
					set pre wait of moveFade to 0
					set continue mode of moveFade to do_not_continue
				end if
				
				set mvID to uniqueID of moveFade
				set srcContainer to parent of moveFade
				set dstContainer to parentGroup
				tell srcContainer to move (cue id mvID) to end of dstContainer
			end repeat
		end if
		
		-- 4) STOP (sem follow)
		set lastIdx to item 1 of item (count of validOutputs) of validOutputs
		make type "Fade"
		set stopFade to last item of (selected as list)
		set cue target of stopFade to baseCue
		set duration of stopFade to crossDur
		set q name of stopFade to CONST_STOP_NAME
		set notes of stopFade to ("Stop " & (q name of baseCue))
		set stop target when done of stopFade to true
		stopFade setLevel row 0 column lastIdx db CONST_MIN_VOLUME
		repeat with c from 1 to outputCount
			if c is not lastIdx then stopFade setLevel row 0 column c db CONST_MIN_VOLUME
		end repeat
		set continue mode of stopFade to do_not_continue
		set stopID to uniqueID of stopFade
		set srcContainer to parent of stopFade
		set dstContainer to parentGroup
		tell srcContainer to move (cue id stopID) to end of dstContainer
	end tell
end buildAudioSequence

--------------------------------------------------------------------------------
-- 🚀 MAIN
--------------------------------------------------------------------------------
-- 1) Seleção
set selectedBaseCueID to missing value
tell application id "com.figure53.Qlab.5" to tell QS_WORKSPACE
	set selList to (selected as list)
	if selList is not {} then set selectedBaseCueID to uniqueID of (last item of selList)
end tell

-- ✅ AUDIO: aceita cue selecionado OU o target dele; alerta auto-fecha se não for válido
if SOUNDCHECK_MODE is "audio" then
	set isOK to false
	set resolvedID to missing value
	tell application id "com.figure53.Qlab.5" to tell QS_WORKSPACE
		if selectedBaseCueID is not missing value then
			try
				set selCue to (first cue whose uniqueID is selectedBaseCueID)
				set qt to q type of selCue
				if (qt is "Audio" or qt is "Video") then
					set resolvedID to selectedBaseCueID
					set isOK to true
				else
					try
						set tgt to cue target of selCue
						if tgt is not missing value then
							set tgtType to q type of tgt
							if (tgtType is "Audio" or tgtType is "Video") then
								set resolvedID to uniqueID of tgt
								set isOK to true
							end if
						end if
					end try
				end if
			end try
		end if
	end tell
	if not isOK then
		QS_LIBRARY's uiLineAudioRequired()
		return
	else
		set selectedBaseCueID to resolvedID
	end if
end if

-- 2) Workspace data
set userLevel to 0
set subLevel to 0
set channelList to {}
set outputCount to 0
set qlabPathPOSIX to ""
set saveLocation to ""
set subBasePOSIX to ""

tell application id "com.figure53.Qlab.5" to tell QS_WORKSPACE
	if TARGET_LIST_NAME is "" then
		set mainCueList to current cue list
	else
		set mainCueList to (first cue list whose q name is TARGET_LIST_NAME)
		set current cue list to mainCueList
	end if
	
	set userChannelsString to notes of (first cue of (first cue list whose q name is variableCueListName) whose q name is "Output channel names")
	(*
	set userLevel to (notes of (first cue of (first cue list whose q name is variableCueListName) whose q name is "Line checks: output level")) as number
	set subLevel to (notes of (first cue of (first cue list whose q name is variableCueListName) whose q name is "Line checks: sub level")) as number
	*)
	
	repeat with cName in (utils's splitString(userChannelsString, ","))
		copy my trimString(cName as string) to end of channelList
	end repeat
	set outputCount to (count of channelList)
	if outputCount < 1 then return
end tell

-- 3) Apenas speech precisa gravar arquivos ao lado do workspace.
if SOUNDCHECK_MODE is "speech" then
	tell application id "com.figure53.Qlab.5" to tell QS_WORKSPACE to set qlabPathPOSIX to its path
	if qlabPathPOSIX is missing value or qlabPathPOSIX is "" then
		error "Save the QLab workspace before creating a line check in speech mode."
	end if
	set qlabParentPOSIX to do shell script "dirname " & quoted form of (qlabPathPOSIX as text)
	set saveLocation to qlabParentPOSIX & "/" & saveFolderRelative
	do shell script "mkdir -p " & quoted form of saveLocation
	set subBasePOSIX to qlabParentPOSIX & "/audio/" & subFileName
end if

-- 4) Playhead antes do marcador
tell application id "com.figure53.Qlab.5" to tell QS_WORKSPACE
	if rigCheckTitleCue is not "" then
		try
			set titleCue to (first cue of mainCueList whose q name is rigCheckTitleCue)
			set playback position of mainCueList to titleCue
		end try
	end if
end tell

-- 5) Limpa e cria grupo pai
my deleteExistingLineCheck(groupCueName, mainCueList)
using terms from application "QLab"
	tell application id "com.figure53.Qlab.5" to tell QS_WORKSPACE
		make type "Group"
		set parentGroup to last item of (selected as list)
		set q name of parentGroup to groupCueName
		-- grupo principal = start first child and go to next cue
		set mode of parentGroup to start_first
	end tell
end using terms from

-- 6) Parâmetros
set AUTO_SEQUENCE to false
set fadeInAtStart to defaultFadeInBool

if LINE_CHECK_POPUP then
	set {AUTO_SEQUENCE, FOLLOW_WAIT} to my askAdvanceModeAndTime(FOLLOW_WAIT)
	if SOUNDCHECK_MODE is "audio" then
		set FADE_DURATION to my askCrossfadeDuration(FADE_DURATION)
		set fadeInAtStart to my askFadeInStart(defaultFadeInBool)
	else
		set FADE_DURATION to 0
		set fadeInAtStart to false
	end if
else
	if FOLLOW_WAIT is "" then
		set AUTO_SEQUENCE to false
	else
		set AUTO_SEQUENCE to true
	end if
	
	if SOUNDCHECK_MODE is "speech" then
		set FADE_DURATION to 0
		set fadeInAtStart to false
	end if
end if

-- 7) Construção
if SOUNDCHECK_MODE is "speech" then
	my buildSpeechSequence(parentGroup, channelList, outputCount, saveLocation, subBasePOSIX, AUTO_SEQUENCE, FOLLOW_WAIT, userLevel, subLevel)
else
	my buildAudioSequence(parentGroup, channelList, outputCount, selectedBaseCueID, FADE_DURATION, fadeInAtStart, AUTO_SEQUENCE, FOLLOW_WAIT, userLevel)
end if

-- 8) Colapsar
tell application id "com.figure53.Qlab.5" to tell QS_WORKSPACE
	--delay 0.2
	collapse parentGroup
end tell

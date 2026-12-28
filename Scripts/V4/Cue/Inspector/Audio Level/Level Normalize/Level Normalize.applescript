--------------------------------------------------------------------------------
-- 📄 Script metadata
--------------------------------------------------------------------------------
property SCRIPT_VERSION : "2024.8.0"
property SCRIPT_DESCRIPTION : "Measures loudness and adjusts selected audio cues to a reference LUFS level."
property SEPARATE_PROCESS : false
property SCRIPT_AUTHOR : "Mic pool + Refatorado por Antonio"
property URL : "https://github.com/antoniondc/Qlab-Scripts"
property QLAB_COMPATIBILITY : "4.7+"
property REQUIRES_PERMISSIONS : "Automation (QLab)"
property DEPENDENCIES : "Applescript Utilities.scpt 1.16.0+, Set Level.scpt, r128x-cli, MediaTools.py, Python 3"

-- Calls r128x-cli to read LUFS, applies per-cue level correction, only for supported formats. Unsupported files can be auto-converted.
-- Previous macOS annotation: "10.15.7"

--------------------------------------------------------------------------------
-- 🔧 Globals configuráveis
--------------------------------------------------------------------------------
global AUTO_CONVERT_AUDIO, REFERENCE_LEVEL
--------------------------------------------------------------------------------
-- 🔔 Helpers (notificação e utilidades de string)
--------------------------------------------------------------------------------
global EDIT_ONLY, QS_CONTEXT, QS_WORKSPACE, QS_LIBRARY
set modeUtils to my loadQLabUtilities()
set QS_LIBRARY to modeUtils
set QS_CONTEXT to modeUtils's beginExecution(4, true, false)
if QS_CONTEXT is missing value then return
set QS_WORKSPACE to item 3 of QS_CONTEXT

on notify(msgText, subText)
	try
		tell current application
			QS_LIBRARY's uiNormalizeNotice(msgText, subText)
		end tell
	end try
end notify

on basenamePOSIX(p)
	set oldTIDs to AppleScript's text item delimiters
	set AppleScript's text item delimiters to "/"
	set fname to last text item of p
	set AppleScript's text item delimiters to oldTIDs
	return fname
end basenamePOSIX

--------------------------------------------------------------------------------
-- 🛠 Loader, Utility Init, and Globals Injection
--------------------------------------------------------------------------------
set utils to missing value
try
	set utils to modeUtils
	modeUtils's initAudioConfig()
	modeUtils's initLevelConfig()
on error errMsg number errNum
	QS_LIBRARY's uiLibraryError(errMsg)
	return
end try

-- Level utility (Set Level.scpt)
set levelUtil to missing value
try
	set levelUtil to QS_LIBRARY's getScriptFromLibrary("Cue:Inspector:Audio Level:Set Level.scpt")
on error errMsg number errNum
	QS_LIBRARY's uiLevelLibraryError(errMsg)
	return
end try

-- 🚀 Main Logic
--------------------------------------------------------------------------------
set currentTIDs to AppleScript's text item delimiters
set skippedFiles to {}
set processedCues to 0
set supportedExts to {"wav", "aiff", "aif", "flac", "ogg", "oga"}

tell application id "com.figure53.Qlab.4" to tell QS_WORKSPACE
	-- aviso inicial
	QS_LIBRARY's uiNormalizeWarning(REFERENCE_LEVEL)
	if the button returned of the result is not "OK" then return
	
	set theselected to the selected as list
	if (count of items of theselected) = 0 then
		QS_LIBRARY's uiNormalizeSelection()
		return
	end if
	
	try
		-- coleta infos dos cues selecionados
		set cueFileInfos to {}
		repeat with eachcue in theselected
			if (q type of eachcue is "audio") then
				try
					set origPath to POSIX path of (file target of eachcue as alias)
					
					-- pega extensão via current application (fora do escopo do QLab)
					set ext to ""
					tell current application
						set ext to do shell script "echo " & quoted form of origPath & " | awk -F. '{print tolower($NF)}'"
					end tell
					
					copy {eachcue, origPath, ext} to end of cueFileInfos
				on error errMsg number errNum
					try
						set cueNum to q number of eachcue as string
					on error
						set cueNum to "<unknown>"
					end try
					set end of skippedFiles to ("Cue " & cueNum & " (no target) ")
				end try
			end if
		end repeat
		
		-- processa cada cue coletado
		repeat with cueInfo in cueFileInfos
			set eachcue to item 1 of cueInfo
			set origPath to item 2 of cueInfo
			set ext to item 3 of cueInfo
			
			-- flag para seguir na normalização
			set processThis to true
			
			-- se extensão não é suportada, decidir se converte
			if ext is not in supportedExts then
				set fname to my basenamePOSIX(origPath)
				
				if AUTO_CONVERT_AUDIO then
					try
						set origPath to QS_LIBRARY's mediaOperation({"analysis", origPath, QS_LIBRARY's mediaFolderRoot(path of QS_WORKSPACE)})
						set ext to "wav"
					on error why number errNum
						if errNum is -128 then error number -128
						set end of skippedFiles to fname & " (" & why & ")"
						set processThis to false
					end try
				else
					my notify("Unsupported format: " & ext, fname & " — skipping")
					set AppleScript's text item delimiters to "/"
					set end of skippedFiles to (fname & "  (unsupported)")
					set AppleScript's text item delimiters to currentTIDs
					set processThis to false
				end if
			end if
			
			-- se pode processar e já é suportado (originalmente ou após converter)
			if processThis and (ext is in supportedExts) then
				set currentFileTarget to quoted form of origPath
				
				-- executa medição LUFS via r128x-cli
				set theLUFSRaw to ""
				tell current application
					set theLUFSRaw to do shell script "/usr/local/bin/r128x-cli " & currentFileTarget
				end tell
				
				if theLUFSRaw contains "nan" then
					log "LUFS unavailable"
					my notify("LUFS not found (nan)", my basenamePOSIX(origPath))
				else
					-- extrai LUFS da última linha do output
					set AppleScript's text item delimiters to return
					set lufsLines to every text item of theLUFSRaw
					set AppleScript's text item delimiters to currentTIDs
					set lastLine to item -1 of lufsLines
					
					set AppleScript's text item delimiters to space
					set fields to text items of lastLine
					set AppleScript's text item delimiters to currentTIDs
					
					set theLUFS to missing value
					repeat with f in fields
						if f starts with "-" then
							try
								set theLUFS to f as real
								exit repeat
							end try
						end if
					end repeat
					
					-- calcula correção e aplica via levelUtil
					if theLUFS is missing value then error "No valid loudness result."
					set theadjustment to (REFERENCE_LEVEL - theLUFS) as real
					set measuredLine to "LUFS:: " & (theLUFS as text) & " / Adjust:: " & (theadjustment as text)
					set oldNotes to notes of eachcue
					if oldNotes is missing value then set oldNotes to ""
					set preserved to ""
					repeat with ln in paragraphs of oldNotes
						if not ((ln starts with "LUFS:: " or ln starts with "LUFS: ") and ln contains " / Adjust:") then set preserved to preserved & (contents of ln) & return
					end repeat
					set notes of eachcue to preserved & measuredLine
					
					try
						tell levelUtil to set LEVEL_DB to theadjustment
						tell levelUtil to setLevelsForCue(eachcue)
						set processedCues to processedCues + 1
					on error errMsg number errNum
						QS_LIBRARY's uiNormalizeError(errMsg)
					end try
				end if
			end if
		end repeat
		
		-- feedback final
		if (processedCues > 0) then
			if (count of skippedFiles) > 0 then
				set skippedMsg to "The following files were SKIPPED:" & return & return
				repeat with fname in skippedFiles
					set skippedMsg to skippedMsg & "• " & fname & return
				end repeat
				QS_LIBRARY's uiNormalizeSkipped(skippedMsg)
			else
				QS_LIBRARY's uiNormalizeDone()
			end if
		else
			(*
			if (count of skippedFiles) > 0 then
				set skippedMsg to "No files were processed. The following files could not be normalized:" & return & return
				repeat with fname in skippedFiles
					set skippedMsg to skippedMsg & "• " & fname & return
				end repeat
				QS_LIBRARY's uiSkippedWarning(skippedMsg)
				
			else
			
			QS_LIBRARY's uiNoAudio()
		end if
		*)
		end if
	on error why number n
		set AppleScript's text item delimiters to currentTIDs
		error why number n
	end try
end tell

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

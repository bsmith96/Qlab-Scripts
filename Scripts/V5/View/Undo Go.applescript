--------------------------------------------------------------------------------
-- 📄 Script metadata
--------------------------------------------------------------------------------
property SCRIPT_VERSION : "5.10.4"
property SCRIPT_DESCRIPTION : "Stops the previous GO sequence and cancels active pre-waits."
property SEPARATE_PROCESS : false
property SCRIPT_AUTHOR : "Antonio Nunes"
property URL : "https://github.com/antoniondc/Qlab-Scripts"
property QLAB_COMPATIBILITY : "5"
property REQUIRES_PERMISSIONS : "Automation (QLab)"
property DEPENDENCIES : "Applescript Utilities.scpt 1.20.0+"

-- Previous macOS annotation: "10.14.6+"
-- Previous QLab annotation: "4.7+"

--------------------------------------------------------------------------------
-- ⚙️ Configurações
--------------------------------------------------------------------------------

--------------------------------------------------------------------------------
-- 🛠️ Loader and Globals
--------------------------------------------------------------------------------
global utils
global EDIT_ONLY, QS_CONTEXT, QS_WORKSPACE, QS_LIBRARY
set modeUtils to my loadQLabUtilities()
set QS_LIBRARY to modeUtils
set QS_CONTEXT to modeUtils's beginExecution(5, true, false)
if QS_CONTEXT is missing value then return
set QS_WORKSPACE to item 3 of QS_CONTEXT
global SHOW_NOTIFICATION, LOG_DETAILS
QS_LIBRARY's initUndoGoConfig()

set utils to modeUtils


global stopCount
global panicCount
global skippedCount
global processedIDs
global startingCue

--------------------------------------------------------------------------------
-- 🔁 Panic or Stop Forward Through Continue Chain (including group children)
--------------------------------------------------------------------------------
on panicForwardFrom(startCue)
	tell application id "com.figure53.Qlab.5"
		tell QS_WORKSPACE
			set currentList to parent list of startCue
			try
				set cueList to cues of currentList
			on error
				set cueList to {}
			end try
			
			set startIndex to my findCueIndex(startCue, cueList)
			if startIndex < 1 then return
			
			repeat with i from startIndex to (count of cueList)
				set thisCue to item i of cueList
				my processCueDirectly(thisCue)
				try
					if continue mode of thisCue is do_not_continue then exit repeat
				end try
			end repeat
			
			if startingCue is not missing value then
				try
					set selected to {startingCue}
					set playback position of currentList to startingCue
				on error errMsg
					error "Could not move playhead: " & errMsg
				end try
			end if
			
			if SHOW_NOTIFICATION is true then
				QS_LIBRARY's uiReverseSummary(panicCount, stopCount, skippedCount)
			end if
		end tell
	end tell
end panicForwardFrom

--------------------------------------------------------------------------------
-- 🧠 Helpers: wait checks
--------------------------------------------------------------------------------
on hasConfiguredWait(pw, postw)
	if (pw > 0) or (postw > 0) then return true
	return false
end hasConfiguredWait

on hasActiveWait(pwe, postwe)
	if (pwe > 0) or (postwe > 0) then return true
	return false
end hasActiveWait

--------------------------------------------------------------------------------
-- 🔧 Process Cue
--------------------------------------------------------------------------------
on processCueDirectly(thisCue)
	tell application id "com.figure53.Qlab.5"
		tell QS_WORKSPACE
			try
				-- Captura propriedades locais para reduzir chamadas
				set {cueType, pw, pwe, postw, postwe, armState, runState, pauseState, uID, brokenState} to {q type, pre wait, pre wait elapsed, post wait, post wait elapsed, armed, running, paused, uniqueID, broken} of thisCue
				
				if brokenState is true then return -- ignora cues quebrados
				
				-- 🛑 Se for grupo, parar waits antes de processar filhos
				if cueType is "Group" then
					if my hasConfiguredWait(pw, postw) or my hasActiveWait(pwe, postwe) then
						stop thisCue
						set stopCount to stopCount + 1
						if LOG_DETAILS then log "[STOP] Group cue with wait: " & uID
					end if
					repeat with subCue in (cues of thisCue)
						my processCueDirectly(subCue)
					end repeat
					return
				end if
				
				-- 🛑 Se for Start cue com pre/post wait → parar sempre
				if cueType is "Start" then
					if my hasConfiguredWait(pw, postw) or my hasActiveWait(pwe, postwe) then
						stop thisCue
						set stopCount to stopCount + 1
						if LOG_DETAILS then log "[STOP] Start cue with wait: " & uID
					end if
				end if
				
				-- Determina alvo real
				set cueToKill to missing value
				if cueType is in {"Start", "Stop", "Pause"} then
					try
						set cueToKill to cue target of thisCue
					end try
				else if cueType is in {"Fade", "Audio", "Video", "Mic", "Camera", "Text", "Network", "MIDI", "MIDI File", "Light", "Timecode", "Devamp", "Load", "Target", "Script"} then
					set cueToKill to thisCue
				end if
				
				-- Se não tem alvo tocável
				if cueToKill is missing value then
					if my hasConfiguredWait(pw, postw) or my hasActiveWait(pwe, postwe) then
						stop thisCue
						set stopCount to stopCount + 1
						if LOG_DETAILS then log "[STOP] Non-playable cue with wait: " & uID
					else
						if armState is false then set skippedCount to skippedCount + 1
					end if
					return
				end if
				
				-- Deduplicação apenas para tocáveis
				set targetID to uniqueID of cueToKill
				if processedIDs contains targetID then return
				set end of processedIDs to targetID
				
				-- Captura propriedades do target para minimizar chamadas
				set {tpw, tpwe, tpostw, tpostwe, tArmState, tRunState, tPauseState, tBrokenState} to {pre wait, pre wait elapsed, post wait, post wait elapsed, armed, running, paused, broken} of cueToKill
				
				if tBrokenState is true then return
				
				-- Skip se desarmado e sem waits
				set skipDisarmed to true
				if my hasConfiguredWait(tpw, tpostw) or my hasActiveWait(tpwe, tpostwe) then set skipDisarmed to false
				if tArmState is true then set skipDisarmed to false
				if skipDisarmed is true then
					set skippedCount to skippedCount + 1
					return
				end if
				
				-- Decide STOP vs PANIC
				-- Stop the Fade itself, including one triggered by a Start cue.
				set shouldStop to ((q type of cueToKill) is "Fade" and (tRunState or tPauseState))
				if my hasConfiguredWait(tpw, tpostw) or my hasActiveWait(tpwe, tpostwe) then set shouldStop to true
				
				if shouldStop is true then
					stop cueToKill
					set stopCount to stopCount + 1
					if LOG_DETAILS then log "[STOP] Target cue: " & targetID
				else
					if tRunState is true or tPauseState is true then
						panic cueToKill
						set panicCount to panicCount + 1
						if LOG_DETAILS then log "[PANIC] Target cue: " & targetID
					end if
				end if
				
			on error errMsg number errNum
				log "processCueDirectly error: " & errNum & " - " & errMsg
			end try
		end tell
	end tell
end processCueDirectly

--------------------------------------------------------------------------------
-- 🔀 Entry Point
--------------------------------------------------------------------------------
on panicCueChain()
	set stopCount to 0
	set panicCount to 0
	set skippedCount to 0
	set processedIDs to {} -- reset seguro a cada execução
	
	tell application id "com.figure53.Qlab.5"
		tell QS_WORKSPACE
			try
				set startCue to my movePlayheadUpToArmedCue()
				set startingCue to startCue
				if startCue is not missing value then
					my panicForwardFrom(startCue)
				end if
			on error errMsg number errNum
				if errNum is -128 then error number -128
				QS_LIBRARY's uiPanicError(errMsg)
			end try
		end tell
	end tell
end panicCueChain

--------------------------------------------------------------------------------
-- 🔍 Index Finder
--------------------------------------------------------------------------------
on findCueIndex(targetCue, cueList)
	tell application id "com.figure53.Qlab.5"
		tell QS_WORKSPACE
			set targetID to uniqueID of targetCue
			repeat with i from 1 to (count of cueList)
				set thisCue to item i of cueList
				try
					if uniqueID of thisCue is equal to targetID then return i
				end try
			end repeat
		end tell
	end tell
	return -1
end findCueIndex

--------------------------------------------------------------------------------
-- 📦 Library Loader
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

--------------------------------------------------------------------------------
-- ▶️ Playhead Up Until Armed Cue
--------------------------------------------------------------------------------
on movePlayheadUpToArmedCue()
	tell application id "com.figure53.Qlab.5"
		set activeList to current cue list of QS_WORKSPACE
		set seenCues to {}
		set initialCue to playback position of activeList
		if initialCue is not missing value then set end of seenCues to uniqueID of initialCue
		repeat
			tell activeList to movePlayheadUpASequence
			set theCue to playback position of activeList
			if theCue is missing value then exit repeat
			set cueID to uniqueID of theCue
			if seenCues contains cueID then exit repeat
			if armed of theCue then return theCue
			set end of seenCues to cueID
		end repeat
		if initialCue is not missing value then set playback position of activeList to initialCue
	end tell
	if SHOW_NOTIFICATION then QS_LIBRARY's uiNothingArmed()
	return missing value
end movePlayheadUpToArmedCue

--------------------------------------------------------------------------------
-- ▶️ Execute
--------------------------------------------------------------------------------
panicCueChain()

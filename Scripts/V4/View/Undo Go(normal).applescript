--------------------------------------------------------------------------------
-- 📄 Script metadata
--------------------------------------------------------------------------------
property SCRIPT_VERSION : "4.0.2"
property SCRIPT_DESCRIPTION : "Stops the previous GO sequence using the configured stop or panic action."
property SEPARATE_PROCESS : false
property SCRIPT_AUTHOR : "Antonio Nunes"
property URL : "https://github.com/antoniondc/Qlab-Scripts"
property QLAB_COMPATIBILITY : "4"
property REQUIRES_PERMISSIONS : "Automation (QLab)"
property DEPENDENCIES : "Applescript Utilities.scpt 1.11.0+"

-- Previous macOS annotation: "10.14.6+"
-- Previous QLab annotation: "4.7+"

--------------------------------------------------------------------------------
-- 🔧 Loader and Globals
--------------------------------------------------------------------------------
global utils
global EDIT_ONLY, QS_CONTEXT, QS_WORKSPACE, QS_LIBRARY
set modeUtils to my loadQLabUtilities()
set QS_LIBRARY to modeUtils
set QS_CONTEXT to modeUtils's beginExecution(4, true, false)
if QS_CONTEXT is missing value then return
set QS_WORKSPACE to item 3 of QS_CONTEXT

set utils to modeUtils

global stopCount
global panicCount
set stopCount to 0
set panicCount to 0

--------------------------------------------------------------------------------
-- 🔁 Panic or Stop Forward Through Continue Chain (including group children)
--------------------------------------------------------------------------------
on panicForwardFrom(startCue)
	tell application id "com.figure53.QLab.4"
		tell QS_WORKSPACE
			set currentList to parent list of startCue
			try
				set cueList to cues of currentList
			on error
				set cueList to {}
			end try
			set startIndex to my findCueIndex(startCue, cueList)
			if startIndex < 1 then return
			if startIndex < 1 then
				my processCueDirectly(startCue)
				return
			end if
			
			repeat with i from startIndex to count of cueList
				set thisCue to item i of cueList
				my processCueDirectly(thisCue)
				try
					set contMode to continue mode of thisCue
					if contMode is do_not_continue then exit repeat
				on error
					-- skip
				end try
			end repeat
			QS_LIBRARY's uiReversePanic(panicCount, stopCount)
		end tell
	end tell
end panicForwardFrom

--------------------------------------------------------------------------------
-- 🔧 Process Cue (panic/stop or recurse into group)
--------------------------------------------------------------------------------
on processCueDirectly(thisCue)
	tell application id "com.figure53.QLab.4"
		tell QS_WORKSPACE
			try
				set cueType to q type of thisCue
				if cueType is "Group" then
					set subCues to cues of thisCue
					repeat with eachSubCue in subCues
						my processCueDirectly(eachSubCue)
					end repeat
					return
				end if
				
				set cueToKill to missing value
				if cueType is in {"Start", "Stop", "Pause"} then
					set cueToKill to cue target of thisCue
				else if cueType is in {"Fade", "Audio", "Video", "Mic", "Camera", "Text"} then
					set cueToKill to thisCue
				end if
				
				if cueToKill is not missing value then
					-- Stop the Fade immediately, leaving its target alone.
					set shouldStop to ((q type of cueToKill) is "Fade")
					try
						if (pre wait of cueToKill > 0) or (post wait of cueToKill > 0) then
							set shouldStop to true
						end if
					on error
						-- ignore
					end try
					
					if running of cueToKill is true or paused of cueToKill is true then
						if shouldStop is true then
							stop cueToKill
							set stopCount to stopCount + 1
						else
							panic cueToKill
							set panicCount to panicCount + 1
						end if
					end if
				end if
				
				-- If cue is disarmed and has no wait, skip it
				try
					if armed of thisCue is false then
						if ((pre wait of thisCue) = 0 and (post wait of thisCue) = 0) then return
					end if
				on error
					-- ignore
				end try
				
			on error
				-- continue
			end try
		end tell
	end tell
end processCueDirectly

--------------------------------------------------------------------------------
-- 🔄 Entry Point
--------------------------------------------------------------------------------
on panicCueChain()
	tell application id "com.figure53.QLab.4"
		tell QS_WORKSPACE
			try
				-- Always move playhead first to previous GO chain
				movePlayheadUpASequence
				delay 0.1
				set selectedCues to selected as list
				if selectedCues is {} then return
				set startCue to first item of selectedCues
				
				my panicForwardFrom(startCue)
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
	tell application id "com.figure53.QLab.4"
		tell QS_WORKSPACE
			set targetID to uniqueID of targetCue
			repeat with i from 1 to count of cueList
				set thisCue to item i of cueList
				try
					set thisID to uniqueID of thisCue
					if thisID is equal to targetID then return i
				on error
					-- skip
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
-- ▶️ Execute
--------------------------------------------------------------------------------
panicCueChain()

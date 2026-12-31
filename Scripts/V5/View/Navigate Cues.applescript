--------------------------------------------------------------------------------
-- 📄 Script metadata
--------------------------------------------------------------------------------
property SCRIPT_VERSION : "3.7.4"
property SCRIPT_DESCRIPTION : "Selects cues by state, color, output or shared target."
property SEPARATE_PROCESS : false
property SCRIPT_AUTHOR : "Antonio Nunes"
property URL : "https://github.com/antoniondc/Qlab-Scripts"
property QLAB_COMPATIBILITY : "5"
property REQUIRES_PERMISSIONS : "Automation (QLab)"
property DEPENDENCIES : "Applescript Utilities.scpt 1.20.0+"

-- Previous macOS annotation: "10.14.6+"
-- Previous QLab annotation: "4.7+"

--------------------------------------------------------------------------------
-- ⚙️ Globals expected from Utilities
--------------------------------------------------------------------------------
global NAVCUES_POPUP, USER_PRESELECT_CUE, USER_DIRECTION, USER_CUE_MODE
global USER_OUTPUT_COLUMN, USER_THRESH, USER_INCLUDE_INDIRECT_MEDIA

global EDIT_ONLY, QS_CONTEXT, QS_WORKSPACE, QS_LIBRARY
set modeUtils to my loadQLabUtilities()
set QS_LIBRARY to modeUtils
set QS_CONTEXT to modeUtils's beginExecution(5, true, false)
if QS_CONTEXT is missing value then return
set QS_WORKSPACE to item 3 of QS_CONTEXT

set utils to modeUtils
modeUtils's initNavigationConfig()
--------------------------------------------------------------------------------
-- 🧰 Helpers
--------------------------------------------------------------------------------
on alertUser(msgText)
	display dialog msgText buttons {"OK"} default button 1 with title "Navigate Cues"
end alertUser

on getMediaPathForCue(aCue)
	try
		tell application id "com.figure53.Qlab.5"
			tell QS_WORKSPACE
				set cueType to q type of aCue
				if cueType is "Audio" or cueType is "Video" then
					return (file target of aCue as text)
				else
					set t to cue target of aCue
					if t is not missing value then
						set cueType2 to q type of t
						if cueType2 is "Audio" or cueType2 is "Video" then
							return (file target of t as text)
						end if
					end if
				end if
			end tell
		end tell
	end try
	return ""
end getMediaPathForCue

--------------------------------------------------------------------------------
-- 🚀 Main Logic
--------------------------------------------------------------------------------
set threadCues to {}
set dialogTitle to "Navigate Cues"
set selectedCue to missing value
set refColor to ""

tell application id "com.figure53.Qlab.5"
	tell QS_WORKSPACE
		set selectedCues to selected as list
		if (count of selectedCues) = 0 then
			my alertUser("No cue is currently selected.")
			return
		end if
		
		set selectedCue to last item of selectedCues
		
		if NAVCUES_POPUP and USER_CUE_MODE is "OUTPUT" then
			set response to QS_LIBRARY's uiOutputFilter(USER_OUTPUT_COLUMN, USER_THRESH)
		set USER_OUTPUT_COLUMN to (QS_LIBRARY's numberFromDialog(response)) as integer
		end if
		
		--------------------------------------------------------------------------------
		-- 🧠 Build threadCues depending on USER_CUE_MODE
		--------------------------------------------------------------------------------
		if USER_CUE_MODE is "FADE" then
			set targetCue to selectedCue
			try
				set linkedCue to cue target of selectedCue
				if linkedCue is not missing value then
					set linkedID to uniqueID of linkedCue
					set targetCue to first cue whose uniqueID is linkedID
				end if
			end try
			set threadCues to every cue whose q type is "Fade" and cue target is targetCue
			set fadeTargetName to q display name of targetCue
			set dialogTitle to "Fades → " & fadeTargetName
			set noResultsMessage to "No Fade cues were found targeting “" & fadeTargetName & "”."
		else if USER_CUE_MODE is "LOADED" then
			set threadCues to cues whose loaded is true
			set dialogTitle to "Navigate " & (count of threadCues) & " Loaded Cues"
			set noResultsMessage to "No loaded cues were found."
			
		else if USER_CUE_MODE is "BROKEN" then
			set threadCues to cues whose broken is true
			set dialogTitle to "Navigate " & (count of threadCues) & " Broken Cues"
			set noResultsMessage to "No broken cues were found."
			
		else if USER_CUE_MODE is "PAUSED" then
			set threadCues to cues whose paused is true
			set dialogTitle to "Navigate " & (count of threadCues) & " Paused Cues"
			set noResultsMessage to "No paused cues were found."
			
		else if USER_CUE_MODE is "RUNNING" then
			set threadCues to cues whose running is true
			set dialogTitle to "Navigate " & (count of threadCues) & " Running Cues"
			set noResultsMessage to "No running cues were found."
			
		else if USER_CUE_MODE is "AUDIO" then
			set threadCues to cues whose q type is "Audio"
			set dialogTitle to "Navigate " & (count of threadCues) & " Audio Cues"
			set noResultsMessage to "No Audio cues were found."
			
		else if USER_CUE_MODE is "VIDEO" then
			set threadCues to cues whose q type is "Video"
			set dialogTitle to "Navigate " & (count of threadCues) & " Video Cues"
			set noResultsMessage to "No Video cues were found."
			
		else if USER_CUE_MODE is "OUTPUT" then
			set threadCues to {}
			repeat with eachCue in (cues)
				try
					set cueType to q type of eachCue
					if cueType is in {"Audio", "Fade", "Mic"} then
						if (getLevel eachCue row 0 column USER_OUTPUT_COLUMN) > USER_THRESH then
							set end of threadCues to eachCue
						end if
					end if
				end try
			end repeat
			set dialogTitle to "Navigate " & (count of threadCues) & " Output Cues"
			set noResultsMessage to "No Audio, Fade or Mic cues were found above " & USER_THRESH & " dB on output " & USER_OUTPUT_COLUMN & "."
			
		else if USER_CUE_MODE is "COLOR" then
			set refColor to (q color of selectedCue as text)
			if refColor is "" then set refColor to "none"
			
			set threadCues to {}
			repeat with eachCue in (cues)
				try
					set thisColor to (q color of eachCue as text)
					if thisColor is "" then set thisColor to "none"
					if thisColor is equal to refColor then
						set end of threadCues to eachCue
					end if
				end try
			end repeat
			
			set dialogTitle to "Navigate " & (count of threadCues) & " cues by color: " & refColor
			set noResultsMessage to "No cues were found with color “" & refColor & "”."
			
		else
			-- default: shared / related cues
			set targetCue to cue target of selectedCue
			if targetCue is missing value then set targetCue to selectedCue
			
			set threadCues to {targetCue} & (cues whose cue target is targetCue)
			
			set seenIDs to {}
			repeat with q in threadCues
				set end of seenIDs to (uniqueID of q as text)
			end repeat
			
			if USER_INCLUDE_INDIRECT_MEDIA then
				set mediaPathRef to my getMediaPathForCue(targetCue)
				if mediaPathRef is not "" then
					repeat with c in (cues)
						set thisPath to my getMediaPathForCue(c)
						if thisPath is mediaPathRef then
							set thisID to (uniqueID of c as text)
							if seenIDs does not contain thisID then
								set end of threadCues to c
								set end of seenIDs to thisID
							end if
						end if
					end repeat
				end if
			end if
			
			set dialogTitle to "Navigate " & (count of threadCues) & " Related Cues"
			set noResultsMessage to "No related cues were found."
		end if
		
		if (count of threadCues) = 0 then
			my alertUser(noResultsMessage)
			return
		end if
		
		--------------------------------------------------------------------------------
		-- 🧾 Build clean popup list
		--------------------------------------------------------------------------------
		if NAVCUES_POPUP then
			set displayList to {}
			repeat with eachCue in threadCues
				set eachNumber to q number of eachCue
				set eachName to q list name of eachCue
				set displayLine to eachNumber & tab & eachName
				if USER_CUE_MODE is "FADE" then
					set modeText to "—"
					try
						set modeText to "Absolute"
						if audio fade mode of eachCue is relative then set modeText to "Relative"
					end try
					set gainText to "—"
					try
						set gainText to ((eachCue getLevel row 0 column 0) as text) & " dB"
					end try
					set displayLine to ((count displayList) + 1 as text) & " · " & displayLine & " | Master " & gainText & " | " & (duration of eachCue as text) & " s | " & modeText
					if stop target when done of eachCue then set displayLine to displayLine & " | Stop"
				end if
				set end of displayList to displayLine
			end repeat
		end if
		
		--------------------------------------------------------------------------------
		-- 🧭 Find current cue index reliably (uniqueID)
		--------------------------------------------------------------------------------
		set selectedID to (uniqueID of selectedCue as text)
		set selectedIndex to 1
		repeat with i from 1 to count of threadCues
			if (uniqueID of (item i of threadCues) as text) is selectedID then
				set selectedIndex to i
				exit repeat
			end if
		end repeat
		
		set preSelect to selectedIndex
		if USER_PRESELECT_CUE then
			if USER_DIRECTION is "forward" then
				set preSelect to (selectedIndex mod (count of threadCues)) + 1
			else if USER_DIRECTION is "previous" then
				set preSelect to selectedIndex - 1
				if preSelect < 1 then set preSelect to count of threadCues
			end if
		end if
		
	end tell
end tell

--------------------------------------------------------------------------------
-- 🪟 Popup or direct navigation
--------------------------------------------------------------------------------
if NAVCUES_POPUP then
	set defaultLine to item preSelect of displayList
	
	if USER_CUE_MODE is "FADE" then
		set picked to QS_LIBRARY's chooseItems(displayList, {uiTitle:"Navigate Fade", uiPrompt:dialogTitle, uiItems:{defaultLine}})
		if picked is false then return
		set chosenText to item 1 of picked
	else
		set chosenText to item 1 of (QS_LIBRARY's uiNavigationChoice(displayList, dialogTitle, defaultLine))
	end if
	set chosenIndex to 1
	repeat with i from 1 to count of displayList
		if (item i of displayList) is chosenText then
			set chosenIndex to i
			exit repeat
		end if
	end repeat
	
	tell application id "com.figure53.Qlab.5"
		tell QS_WORKSPACE
			set selected to item chosenIndex of threadCues
		end tell
	end tell
	
else
	tell application id "com.figure53.Qlab.5"
		tell QS_WORKSPACE
			set total to count of threadCues
			if total = 0 then return
			
			set currentIndex to selectedIndex
			
			if USER_DIRECTION is "forward" then
				set nextIndex to (currentIndex mod total) + 1
			else
				set nextIndex to currentIndex - 1
				if nextIndex < 1 then set nextIndex to total
			end if
			
			set selected to item nextIndex of threadCues
		end tell
	end tell
end if

--------------------------------------------------------------------------------
-- 📦 Utility loader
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

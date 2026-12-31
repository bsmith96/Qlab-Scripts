--------------------------------------------------------------------------------
-- 📄 Script metadata
--------------------------------------------------------------------------------
property SCRIPT_VERSION : "5.1.3"
property SCRIPT_DESCRIPTION : "Creates a cue using the configured type, target and cue list."
property SEPARATE_PROCESS : true
property SCRIPT_AUTHOR : "Antonio Nunes"
property URL : "https://github.com/antoniondc/Qlab-Scripts"
property QLAB_COMPATIBILITY : "4.7+"
property REQUIRES_PERMISSIONS : "Automation (QLab)"
property DEPENDENCIES : "Applescript Utilities.scpt 1.20.0+"

-- Adds integrated support for Fade cues via Add Fade logic. Fix: when CUE_TYPE = \"group\", create a single group containing the current selection.
-- Previous macOS annotation: "10.14.6+"

--------------------------------------------------------------------------------
-- 🦪 Global configuration and init
--------------------------------------------------------------------------------
global APPEND_TARGET_TO_NAME, USE_DIRECT_SELECTION_TARGET, TARGET_LIST_NAME
global CUE_TYPE, CREATE_LIST_IF_MISSING, ADD_CUE_POPUP, GROUP_POPUP

global FADE_DURATION, FADE_MODE, FADE_STOP_TARGET, FADE_POPUP

global LEVEL_DB, LEVEL_MATRIX_LIST

global SET_CUE_ARMED, SET_CUE_CONTINUE, SET_CUE_AUTOLOAD, SET_CUE_FLAGGED

global SHOW_NOTIFICATIONS, SKIP_IF_DISARMED, destinationID
global RESTORE_ORIGINAL_LIST, STORED_SELECTION, SKIP_IF_LIST_EXISTS
global EDIT_ONLY, QS_CONTEXT, QS_WORKSPACE, QS_LIBRARY
set modeUtils to my loadQLabUtilities()
set QS_LIBRARY to modeUtils
set QS_CONTEXT to modeUtils's beginExecution(4, true, false)
if QS_CONTEXT is missing value then
	log "[Add Cue] Execution blocked by mode or workspace policy."
	if CUE_TYPE is "Fade" then QS_LIBRARY's uiAddFadeMode()
	return
end if
set QS_WORKSPACE to item 3 of QS_CONTEXT


set utils to modeUtils
-- Keep unspecified Fade properties on the cue created by QLab.
try
	get CUE_TYPE
on error
	set CUE_TYPE to modeUtils's workspaceDefault("CUE_TYPE", "start")
end try
if CUE_TYPE is "Fade" then
	try
		get FADE_DURATION
	on error
		set FADE_DURATION to missing value
	end try
	try
		get FADE_MODE
	on error
		set FADE_MODE to missing value
	end try
	try
		get FADE_STOP_TARGET
	on error
		set FADE_STOP_TARGET to missing value
	end try
	try
		get LEVEL_DB
	on error
		set LEVEL_DB to missing value
	end try
	try
		get SET_CUE_ARMED
	on error
		set SET_CUE_ARMED to missing value
	end try
	try
		get SET_CUE_AUTOLOAD
	on error
		set SET_CUE_AUTOLOAD to missing value
	end try
	try
		get SET_CUE_FLAGGED
	on error
		set SET_CUE_FLAGGED to missing value
	end try
	try
		get SET_CUE_CONTINUE
	on error
		set SET_CUE_CONTINUE to missing value
	end try
	try
		get LEVEL_MATRIX_LIST
	on error
		set LEVEL_MATRIX_LIST to modeUtils's workspaceDefault("LEVEL_MATRIX_LIST", {{0, 0}})
	end try
end if
modeUtils's initCueConfig()
modeUtils's initFadeConfig()



--------------------------------------------------------------------------------
-- 🚀 Cue List Switcher
--------------------------------------------------------------------------------
global ORIGINAL_CUE_LIST_NAME, ORIGINAL_CUE_LIST_ID
set ORIGINAL_CUE_LIST_NAME to ""
set ORIGINAL_CUE_LIST_ID to ""
set STORED_SELECTION to {}

on captureSource()
	tell application id "com.figure53.Qlab.4" to tell QS_WORKSPACE
		set STORED_SELECTION to selected as list
		set ORIGINAL_CUE_LIST_ID to uniqueID of current cue list
		set ORIGINAL_CUE_LIST_NAME to q name of current cue list
	end tell
end captureSource

on placeInDestination(createdCue)
	if destinationID is "" then return
	tell application id "com.figure53.Qlab.4" to tell QS_WORKSPACE
		set createdID to uniqueID of createdCue
		if (uniqueID of my containingCueList(createdCue)) is not destinationID then
			set destinationList to first cue list whose uniqueID is destinationID
			move cue id createdID of parent of createdCue to end of destinationList
			if (uniqueID of my containingCueList(cue id createdID)) is not destinationID then error "Destination list was not confirmed."
		end if
	end tell
end placeInDestination

on exitCueList()
	if RESTORE_ORIGINAL_LIST is false then return
	tell application id "com.figure53.Qlab.4" to tell QS_WORKSPACE
		if ORIGINAL_CUE_LIST_ID is not "" then
			try
				set current cue list to first cue list whose uniqueID is ORIGINAL_CUE_LIST_ID
			on error errMsg number errNum
				log "[Add Cue] exitCueList failed: " & errMsg
			end try
		end if
	end tell
end exitCueList

--------------------------------------------------------------------------------
-- 🚀 Locate or Create Cue List
--------------------------------------------------------------------------------
on locateCueList(listName)
	tell application id "com.figure53.Qlab.4" to tell QS_WORKSPACE
		set hits to every cue list whose q name is listName
		if (count hits) > 1 then error "Duplicate cue list: " & listName
		if (count hits) is 1 then return item 1 of hits
		if not CREATE_LIST_IF_MISSING then return missing value
		set priorIDs to uniqueID of every cue list
		make type "Cue List"
		set fresh to {}
		repeat with candidate in every cue list
			if uniqueID of candidate is not in priorIDs then set end of fresh to contents of candidate
		end repeat
		if (count fresh) is not 1 then error "Cannot identify new list."
		set q name of item 1 of fresh to listName
		return item 1 of fresh
	end tell
end locateCueList

--------------------------------------------------------------------------------
-- 🚀 Cue Creator
--------------------------------------------------------------------------------
on createSpecificCue(cueType)
	tell application id "com.figure53.QLab.4" to tell QS_WORKSPACE
		
		-- Bloqueia tentativa de criar Cue List / Cue Cart sem nome
		if cueType is in {"Cue List", "Cue Cart"} and TARGET_LIST_NAME is "" then
			QS_LIBRARY's uiAddNameRequired(cueType)
			return
		end if
		
		-- Se estamos criando uma Cue List ou Cue Cart
		if cueType is in {"Cue List", "Cue Cart"} then
			try
				set allMatches to {}
				repeat with c in (every cue whose q name is TARGET_LIST_NAME)
					set cueClass to class of c as string
					if ((cueType is "Cue List" and cueClass is "cue list") or (cueType is "Cue Cart" and cueClass is "cue cart")) then
						set end of allMatches to c
					end if
				end repeat
				
				if (count of allMatches) > 0 then
					if SKIP_IF_LIST_EXISTS then return
				end if
			end try
			
			try
				make type cueType
				set createdListCue to last cue
				set q name of createdListCue to TARGET_LIST_NAME
			on error errMsg number errNum
				if errNum is -128 then error number -128
				QS_LIBRARY's uiAddCreationError(cueType, errMsg)
			end try
			
			return
		end if
		
		-- A partir daqui: criamos um cue "normal" (Audio, Fade, Video, Group, etc.)
		set selectedCues to STORED_SELECTION
		if (count of selectedCues) = 0 then
			log "[Add Cue] No cue selected. Cannot create cue."
			QS_LIBRARY's uiAddSelection()
			return
		end if
		
		--------------------------------------------------------------------------------
		-- 🎯 Caso especial: CUE_TYPE = "group" -> criar UM group contendo a seleção
		--------------------------------------------------------------------------------
		if cueType is "group" then
			try
				set firstCue to item 1 of selectedCues
				set askGroupName to (GROUP_POPUP is true)
				set groupNameText to ""
				if askGroupName then
					set groupNameText to text returned of (QS_LIBRARY's uiAddGroupName())
				end if

				-- Compare IDs, never coerce QLab references to a vector.
				set memberIDs to {}
				repeat with memberRef in selectedCues
					set end of memberIDs to uniqueID of (contents of memberRef)
				end repeat
				set firstID to first item of memberIDs
				set sourceContainer to parent of firstCue
				set existingIDs to uniqueID of every cue
				make type "group"
				set newGroup to last item of (selected as list)
				set newGroupID to uniqueID of newGroup
				if newGroupID is in existingIDs or (q type of newGroup) is not "Group" then error "QLab did not select a new group."
				if groupNameText is not "" then
					set q name of newGroup to groupNameText
					if (q name of newGroup) is not groupNameText then error "Group name was not saved."
				end if
				-- QLab can wrap the selection during make. The first cue then
				-- belongs to the new Group and is no longer a sibling anchor.
				set firstParentID to uniqueID of parent of cue id firstID
				if firstParentID is not newGroupID then
					if firstParentID is not (uniqueID of sourceContainer) then error "First cue changed parent during grouping."
					set groupContainer to parent of newGroup
					move (cue id newGroupID of groupContainer) to before (cue id firstID of sourceContainer)
					set newGroup to cue id newGroupID
				end if
				repeat with memberKey in memberIDs
					set memberID to contents of memberKey
					set memberContainer to parent of cue id memberID
					if (uniqueID of memberContainer) is not newGroupID then
						move (cue id memberID of memberContainer) to end of newGroup
					end if
					if (uniqueID of parent of cue id memberID) is not newGroupID then error "Could not group cue " & memberID
				end repeat

				-- Propriedades comuns aplicadas ao group recém-criado
				if SET_CUE_ARMED is not missing value then
					try
						set armed of newGroup to SET_CUE_ARMED
					on error errMsg
						log "[Add Cue] Failed to set 'armed' on group: " & errMsg
					end try
				end if
				
				if SET_CUE_AUTOLOAD is not missing value then
					try
						set autoload of newGroup to SET_CUE_AUTOLOAD
					on error errMsg
						log "[Add Cue] Failed to set 'autoload' on group: " & errMsg
					end try
				end if
				
				if SET_CUE_FLAGGED is not missing value then
					try
						set flagged of newGroup to SET_CUE_FLAGGED
					on error errMsg
						log "[Add Cue] Failed to set 'flagged' on group: " & errMsg
					end try
				end if
				
				if SET_CUE_CONTINUE is not missing value then
					try
						if class of SET_CUE_CONTINUE is string then
							ignoring case
								if SET_CUE_CONTINUE is in {"auto_follow", "follow"} then
									set continue mode of newGroup to auto_follow
								else if SET_CUE_CONTINUE is in {"auto_continue", "continue"} then
									set continue mode of newGroup to auto_continue
								else if SET_CUE_CONTINUE is in {"do_not_continue", "not_continue"} then
									set continue mode of newGroup to do_not_continue
								else
									log "[Add Cue] Unknown continue mode string for group: " & SET_CUE_CONTINUE
								end if
							end ignoring
						else
							set continue mode of newGroup to SET_CUE_CONTINUE
						end if
					on error errMsg
						log "[Add Cue] Failed to set 'continue mode' on group: " & errMsg
					end try
				end if
				
				-- Seleciona apenas o group e notifica
				my placeInDestination(newGroup)
				set selected to {newGroup}
				set RESOLVED_LIST_NAME to my resolveTargetListName(TARGET_LIST_NAME, firstCue)
				my notifyCueAction(cueType, RESOLVED_LIST_NAME, "created group from selection")
				
			on error errMsg number errNum
				if errNum is -128 then error number -128
				log "[Add Cue] Group-from-selection failed: " & errMsg & " (" & errNum & ")"
				QS_LIBRARY's uiAddGroupError(errMsg)
			end try
			
			return
		end if
		
		--------------------------------------------------------------------------------
		-- 🌡️ Demais tipos (Audio, Fade, Video, etc.)
		--------------------------------------------------------------------------------
		
		
		set originalIDs to {}
		if cueType is "Fade" then
			repeat with sourceCue in selectedCues
				set end of originalIDs to uniqueID of sourceCue
			end repeat
		end if
		repeat with originalCue in selectedCues
			
			-- Define o target
			if USE_DIRECT_SELECTION_TARGET then
				set targetCue to originalCue
			else
				try
					set targetCue to cue target of originalCue
					if targetCue is missing value then set targetCue to originalCue
				on error
					set targetCue to originalCue
				end try
			end if
			
			-- Cria o cue do tipo especificado
			if cueType is "Fade" then
				make type "Fade"
				set newCue to last item of (selected as list)
				if (q type of newCue) is not "Fade" then error "QLab did not select a new Fade."
				if (uniqueID of newCue) is in originalIDs then error "QLab kept the original selection."
				set cue target of newCue to targetCue
			else
				set priorCueIDs to uniqueID of every cue
				make type cueType
				set newCue to last item of (selected as list)
				if uniqueID of newCue is in priorCueIDs then error "QLab did not select a new cue."
				try
					set cue target of newCue to targetCue
				on error
					log "[Add Cue] Could not set target for new cue."
				end try
			end if

			-- Acrescenta o nome do target ao nome do novo cue (opcional)
			if cueType is "Fade" and LEVEL_DB is not missing value then
				set rawLabel to q name of targetCue as text
				if rawLabel is "" then set rawLabel to q default name of targetCue as text
				set stopFlagForName to FADE_STOP_TARGET
				if stopFlagForName is missing value then set stopFlagForName to stop target when done of newCue
				set q name of newCue to my fadeTitle(rawLabel, q number of targetCue as text, LEVEL_DB, stopFlagForName)
			else if APPEND_TARGET_TO_NAME then
				try
					set q name of newCue to (q name of newCue) & " → " & (q display name of targetCue)
				end try
			end if
			
			-- Configurações específicas se for Fade
			if cueType is "Fade" then
				if FADE_DURATION is not missing value then set duration of newCue to FADE_DURATION
				if FADE_MODE is "relative" then
					set fade mode of newCue to relative
				else if FADE_MODE is "absolute" then
					set fade mode of newCue to absolute
				end if
				if FADE_STOP_TARGET is not missing value then set stop target when done of newCue to FADE_STOP_TARGET
				if LEVEL_DB is not missing value then
					repeat with channelPair in LEVEL_MATRIX_LIST
						set {rr, cc} to contents of channelPair
						newCue setLevel row rr column cc db LEVEL_DB
					end repeat
				end if
			end if
			
			-- Propriedades comuns
			if SET_CUE_ARMED is not missing value then
				try
					set armed of newCue to SET_CUE_ARMED
				on error errMsg
					log "[Add Cue] Failed to set 'armed': " & errMsg
				end try
			end if
			
			if SET_CUE_AUTOLOAD is not missing value then
				try
					set autoload of newCue to SET_CUE_AUTOLOAD
				on error errMsg
					log "[Add Cue] Failed to set 'autoload': " & errMsg
				end try
			end if
			
			if SET_CUE_FLAGGED is not missing value then
				try
					set flagged of newCue to SET_CUE_FLAGGED
				on error errMsg
					log "[Add Cue] Failed to set 'flagged': " & errMsg
				end try
			end if
			
			if SET_CUE_CONTINUE is not missing value then
				try
					if class of SET_CUE_CONTINUE is string then
						ignoring case
							if SET_CUE_CONTINUE is in {"auto_follow", "follow"} then
								set continue mode of newCue to auto_follow
							else if SET_CUE_CONTINUE is in {"auto_continue", "continue"} then
								set continue mode of newCue to auto_continue
							else if SET_CUE_CONTINUE is in {"do_not_continue", "not_continue"} then
								set continue mode of newCue to do_not_continue
							else
								log "[Add Cue] Unknown continue mode string: " & SET_CUE_CONTINUE
							end if
						end ignoring
					else
						set continue mode of newCue to SET_CUE_CONTINUE
					end if
				on error errMsg
					log "[Add Cue] Failed to set 'continue mode': " & errMsg
				end try
			end if
			
			-- Notificação final
			my placeInDestination(newCue)
			set RESOLVED_LIST_NAME to my resolveTargetListName(TARGET_LIST_NAME, originalCue)
			my notifyCueAction(cueType, RESOLVED_LIST_NAME, "created cue")
			
		end repeat
	end tell
end createSpecificCue

on resolveTargetListName(targetName, refCue)
	tell application id "com.figure53.QLab.4" to tell QS_WORKSPACE
		if targetName is not missing value and targetName is not "" then return targetName
		try
			if refCue is not missing value then
				set selList to my containingCueList(refCue)
				return q name of selList
			end if
		end try
		try
			return q name of (current cue list)
		on error
			return "Unknown List"
		end try
	end tell
end resolveTargetListName

--------------------------------------------------------------------------------
-- 🚀 Main logic
--------------------------------------------------------------------------------
set destinationID to ""
my captureSource()
if ADD_CUE_POPUP then set TARGET_LIST_NAME to text returned of (display dialog "Destination cue list (blank = current)" default answer TARGET_LIST_NAME with title "Add Cue")
if CUE_TYPE is "Fade" then my configureFade()
if TARGET_LIST_NAME is not "" and CUE_TYPE is not in {"Cue List", "Cue Cart"} then
	if STORED_SELECTION is {} then return QS_LIBRARY's uiAddSelection()
	set targetList to my locateCueList(TARGET_LIST_NAME)
	if targetList is missing value then
		display alert "Cue list not found" message TARGET_LIST_NAME as warning
		return
	end if
	tell application id "com.figure53.Qlab.4" to set destinationID to uniqueID of targetList
end if
try
	if destinationID is not "" then
		tell application id "com.figure53.QLab.4" to tell QS_WORKSPACE
			set current cue list to first cue list whose uniqueID is ORIGINAL_CUE_LIST_ID
			set selected to STORED_SELECTION
		end tell
	end if
	if CUE_TYPE is not "" then my createWithFeedback(CUE_TYPE)
on error msg number n
	my exitCueList()
	error msg number n
end try
if destinationID is not "" then my exitCueList()

on notifyCueAction(cueType, listName, statusText)
	if SHOW_NOTIFICATIONS is false then return
	try
		QS_LIBRARY's uiCueAdded(cueType, listName)
	on error errMsg number errNum
		if errNum is -128 then error number -128
		log "[Add Cue][notifyCueAction] Failed to show notification: " & errMsg & " (" & errNum & ")"
	end try
end notifyCueAction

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

on createWithFeedback(kindName)
	try
		my createSpecificCue(kindName)
	on error msg number n
		if kindName is "Fade" and n is not -128 then
			log "[Add Fade] " & msg & " (" & n & ")"
			QS_LIBRARY's uiAddFadeError(msg, n)
			return
		end if
		error msg number n
	end try
end createWithFeedback


on fadeTitle(rawName, cueNumber, gainValue, stopFlag)
	set labelText to "FadeIn"
	if gainValue < 0 then set labelText to "FadeOut"
	if stopFlag then set labelText to labelText & " and Stop"
	set prefixText to ""
	set divider to " - "
	set pos to 0
	repeat with idx from 1 to (length of rawName) - 3
		if text idx thru (idx + 2) of rawName is divider then
			set pos to idx
			exit repeat
		end if
	end repeat
	if pos > 1 then
		set firstPart to text 1 thru (pos - 1) of rawName
		if firstPart is cueNumber or (firstPart starts with "Q" and (length of firstPart) > 1 and character 2 of firstPart is in "0123456789") then
			set prefixText to firstPart & divider
			set rawName to text (pos + 3) thru -1 of rawName
		end if
	end if
	if prefixText is "" and cueNumber is not "" then set prefixText to cueNumber & divider
	repeat with oldLabel in {"FadeOut and Stop", "FadeIn and Stop", "FadeOut", "FadeIn", "FadeStop"}
		set needle to (contents of oldLabel) & divider
		if rawName starts with needle and length of rawName > length of needle then set rawName to text ((length of needle) + 1) thru -1 of rawName
	end repeat
	if rawName is "" then return prefixText & labelText
	return prefixText & labelText & divider & rawName
end fadeTitle

on configureFade()
	if FADE_MODE is not missing value and FADE_MODE is not in {"absolute", "relative"} then error "Invalid FADE_MODE."
	if FADE_POPUP is false or FADE_POPUP is "off" then return
	if FADE_POPUP is not in {true, "simple", "advanced"} then error "Invalid FADE_POPUP"
	set FADE_DURATION to my optionalNumber("Fade duration (seconds)", FADE_DURATION)
	if FADE_DURATION is not missing value and FADE_DURATION < 0 then error "Invalid fade duration."
	if FADE_POPUP is not "advanced" then return
	set FADE_MODE to my fadeChoice({"Workspace default", "absolute", "relative"}, "Mode", FADE_MODE)
	if FADE_MODE is "Workspace default" then set FADE_MODE to missing value
	set stopChoice to my fadeChoice({"Workspace default", "true", "false"}, "Stop target when done", FADE_STOP_TARGET as text)
	set FADE_STOP_TARGET to missing value
	if stopChoice is not "Workspace default" then set FADE_STOP_TARGET to (stopChoice is "true")
	set LEVEL_DB to my optionalNumber("Level (dB)", LEVEL_DB)
	if LEVEL_DB is not missing value then
		set matrixText to ""
		repeat with channelPair in LEVEL_MATRIX_LIST
			if matrixText is not "" then set matrixText to matrixText & ","
			set matrixText to matrixText & (item 1 of channelPair) & ":" & (item 2 of channelPair)
		end repeat
		set matrixText to text returned of (display dialog "Matrix row:column pairs (example 0:0,1:0)" default answer matrixText)
		set matrixRows to {}
		repeat with pairText in my splitText(matrixText, ",")
			set parts to my splitText(contents of pairText, ":")
			if (count parts) is not 2 then error "Invalid matrix pair."
			set pairValues to {(item 1 of parts) as integer, (item 2 of parts) as integer}
			if item 1 of pairValues < 0 or item 2 of pairValues < 0 then error "Negative matrix index."
			set end of matrixRows to pairValues
		end repeat
		set LEVEL_MATRIX_LIST to matrixRows
	end if
end configureFade

on fadeChoice(valuesList, promptText, preset)
	if preset is not in valuesList then set preset to item 1 of valuesList
	set choiceResult to choose from list valuesList with prompt promptText default items {preset}
	if choiceResult is false then error number -128
	return item 1 of choiceResult
end fadeChoice

on splitText(inputText, delim)
	set prior to AppleScript's text item delimiters
	set AppleScript's text item delimiters to delim
	set parts to text items of inputText
	set AppleScript's text item delimiters to prior
	return parts
end splitText

on optionalNumber(promptText, initialValue)
	set seedText to ""
	if initialValue is not missing value then set seedText to initialValue as text
	set replyRecord to display dialog (promptText & return & "Leave blank to use the workspace default.") default answer seedText with title "Add Fade"
	if text returned of replyRecord is "" then return missing value
	return QS_LIBRARY's numberFromDialog(replyRecord)
end optionalNumber

-- QLab 4 dictionaries may lack the parent list property.
on containingCueList(sourceCue)
	tell application id "com.figure53.QLab.4"
		set containerCue to sourceCue
		repeat while (q type of containerCue) is not in {"Cue List", "Cart", "Cue Cart"}
			set containerCue to parent of containerCue
		end repeat
		return containerCue
	end tell
end containingCueList

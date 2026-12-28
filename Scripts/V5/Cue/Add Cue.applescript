use scripting additions

--------------------------------------------------------------------------------
-- 📄 Script metadata
--------------------------------------------------------------------------------
property SCRIPT_VERSION : "5.1.3"
property SCRIPT_DESCRIPTION : "Creates a cue using the configured type, target and cue list."
property SEPARATE_PROCESS : true
property SCRIPT_AUTHOR : "Antonio Nunes"
property URL : "https://github.com/antoniondc/Qlab-Scripts"
property QLAB_COMPATIBILITY : "5"
property REQUIRES_PERMISSIONS : "Automation (QLab), Accessibility for the Curve inspector"
property DEPENDENCIES : "Applescript Utilities.scpt 1.20.0+"

-- Adds integrated support for Fade cues via Add Fade logic. Fix: when CUE_TYPE = \"group\", create a single group containing the current selection.
-- Previous macOS annotation: "10.14.6+"

--------------------------------------------------------------------------------
-- 🦪 Global configuration and init
--------------------------------------------------------------------------------
global APPEND_TARGET_TO_NAME, USE_DIRECT_SELECTION_TARGET, TARGET_LIST_NAME
global CUE_TYPE, CREATE_LIST_IF_MISSING, ADD_CUE_POPUP, GROUP_POPUP

global FADE_CURVE, FADE_DOMAIN, FADE_INTENSITY
global FADE_DURATION, FADE_MODE, FADE_STOP_TARGET, FADE_POPUP

global LEVEL_DB, LEVEL_MATRIX_LIST

global SET_CUE_ARMED, SET_CUE_CONTINUE, SET_CUE_AUTOLOAD, SET_CUE_FLAGGED

global SHOW_NOTIFICATIONS, SKIP_IF_DISARMED, destinationID
global RESTORE_ORIGINAL_LIST, STORED_SELECTION, SKIP_IF_LIST_EXISTS
global EDIT_ONLY, QS_CONTEXT, QS_WORKSPACE, QS_LIBRARY
set modeUtils to my loadQLabUtilities()
set QS_LIBRARY to modeUtils
set QS_CONTEXT to modeUtils's beginExecution(5, true, false)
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
		get SKIP_IF_DISARMED
	on error
		set SKIP_IF_DISARMED to missing value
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
	tell application id "com.figure53.Qlab.5" to tell QS_WORKSPACE
		set STORED_SELECTION to selected as list
		-- QLab 5 uses uniqueID (ID  ) for cue lists and unique id (qWID) for workspaces.
		set sourceList to current cue list
		if sourceList is missing value then error "Select a cue list before running Add Cue."
		set ORIGINAL_CUE_LIST_ID to uniqueID of sourceList
		set ORIGINAL_CUE_LIST_NAME to q name of sourceList
	end tell
end captureSource

on placeInDestination(createdCue)
	if destinationID is "" then return
	tell application id "com.figure53.Qlab.5" to tell QS_WORKSPACE
		set createdID to uniqueID of createdCue
		if (uniqueID of parent list of createdCue) is not destinationID then
			set destinationList to first cue list whose uniqueID is destinationID
			move cue id createdID of parent of createdCue to end of destinationList
			if (uniqueID of parent list of cue id createdID) is not destinationID then error "Destination list was not confirmed."
		end if
	end tell
end placeInDestination

on exitCueList()
	if RESTORE_ORIGINAL_LIST is false then return
	tell application id "com.figure53.Qlab.5" to tell QS_WORKSPACE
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
	tell application id "com.figure53.Qlab.5" to tell QS_WORKSPACE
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
	tell application id "com.figure53.Qlab.5" to tell QS_WORKSPACE
		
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
				my notifyCueAction(cueType, TARGET_LIST_NAME, "created list")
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
				-- Congela a seleção em uma lista estática para evitar que QLab altere as referências
				set sourceCues to {}
				repeat with c in selectedCues
					set end of sourceCues to (contents of c)
				end repeat
				
				if (count of sourceCues) = 0 then error "No cue selected."
				
				-- Descobre o primeiro cue e o contêiner imediato dele
				set firstCue to item 1 of sourceCues
				set firstCueID to uniqueID of firstCue
				set parentContainer to parent of firstCue
				set parentContainerID to uniqueID of parentContainer
				
				-- Valida que todos os cues selecionados pertencem ao mesmo contêiner
				set sourceCueIDs to {}
				repeat with c in sourceCues
					set cueRef to contents of c
					if (uniqueID of (parent of cueRef)) is not parentContainerID then error "All selected cues must belong to the same parent container."
					set end of sourceCueIDs to (uniqueID of cueRef)
				end repeat
				
				set askGroupName to (GROUP_POPUP is true)
				set groupNameText to ""
				if askGroupName then
					set groupNameText to text returned of (QS_LIBRARY's uiAddGroupName())
				end if
				
				-- Mantém a lista e o nível de inserção definidos pelo primeiro cue.
				set selected to {firstCue}
				make type "group"
				set newGroup to last item of (selected as list)
				set newGroupID to uniqueID of newGroup
				if (newGroupID is in sourceCueIDs) or (q type of newGroup) is not "Group" then error "QLab did not select a new group."
				
				-- Se o QLab já agrupou o primeiro cue, ele já ocupa a posição correta.
				set firstWasGrouped to (firstCueID is in (uniqueID of every cue of newGroup))
				if not firstWasGrouped then
					move newGroup to before firstCue
					set newGroup to cue id newGroupID of parentContainer
				end if
				
				repeat with cueID in sourceCueIDs
					if not (firstWasGrouped and (contents of cueID) is firstCueID) then
						move cue id (contents of cueID) of parentContainer to end of newGroup
					end if
				end repeat
				
				if groupNameText is not "" then set q name of newGroup to groupNameText
				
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
				set skip if disarmed of newGroup to SKIP_IF_DISARMED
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
		set curveSpec to missing value
		if cueType is "Fade" then
			set curveSpec to my fadePlan()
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
			
			if curveSpec is not missing value then
				try
					my applyInspectorCurve(uniqueID of newCue, curveSpec)
				on error msg number n
					error "Fade created. Curve setup was incomplete." & return & msg number n
				end try
			end if
			
			-- Notificação final
			if SKIP_IF_DISARMED is not missing value then set skip if disarmed of newCue to SKIP_IF_DISARMED
			my placeInDestination(newCue)
			set RESOLVED_LIST_NAME to my resolveTargetListName(TARGET_LIST_NAME, originalCue)
			my notifyCueAction(cueType, RESOLVED_LIST_NAME, "created cue")
			
		end repeat
	end tell
end createSpecificCue

on resolveTargetListName(targetName, refCue)
	tell application id "com.figure53.Qlab.5" to tell QS_WORKSPACE
		if targetName is not missing value and targetName is not "" then return targetName
		try
			if refCue is not missing value then
				set selList to parent list of refCue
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
if ADD_CUE_POPUP then set TARGET_LIST_NAME to text returned of (QS_LIBRARY's askInput("Destination cue list (blank = current)", {uiTitle:"Add Cue", uiAnswer:TARGET_LIST_NAME}))
if CUE_TYPE is "Fade" then my configureFade()
if TARGET_LIST_NAME is not "" and CUE_TYPE is not in {"Cue List", "Cue Cart"} then
	if STORED_SELECTION is {} then return QS_LIBRARY's uiAddSelection()
	set targetList to my locateCueList(TARGET_LIST_NAME)
	if targetList is missing value then
		display alert "Cue list not found" message TARGET_LIST_NAME as warning
		return
	end if
	tell application id "com.figure53.Qlab.5" to set destinationID to uniqueID of targetList
end if
try
	if destinationID is not "" then
		tell application id "com.figure53.QLab.5" to tell QS_WORKSPACE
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
		my completionBanner("Add Cue", "✅ Added " & cueType & " → " & listName)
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

-- Resolve the entire batch before making the first cue.
on fadePlan()
	set choiceText to my fadeCurveChoice()
	if choiceText is "" then return missing value
	set shapeName to ""
	set domainName to ""
	repeat with labelRef in {"S-Curve", "Parametric Curve", "Linear Curve", "Custom Curve"}
		set labelText to contents of labelRef
		if choiceText is labelText then set shapeName to labelText
		repeat with domainRef in {"Slider", "Decibel", "Linear"}
			if choiceText is (labelText & " | " & (contents of domainRef)) then
				set shapeName to labelText
				set domainName to contents of domainRef
			end if
		end repeat
	end repeat
	if shapeName is "" then error "Unknown FADE_CURVE. Use S-Curve, Custom Curve, Parametric Curve, Linear Curve or normal. Folder presets are disabled."
	if FADE_DOMAIN is not missing value and FADE_DOMAIN is not "" then set domainName to FADE_DOMAIN as text
	if domainName is not in {"", "Slider", "Decibel", "Linear"} then error "FADE_DOMAIN must be Slider, Decibel or Linear."
	set intensityValue to missing value
	if shapeName is "Parametric Curve" and FADE_INTENSITY is not missing value and FADE_INTENSITY is not "" then
		try
			if class of FADE_INTENSITY is boolean then error number -1700
			set intensityValue to FADE_INTENSITY as number
		on error
			error "FADE_INTENSITY must be a number."
		end try
	end if
	return {shapeName, domainName, intensityValue}
end fadePlan

on checkFadeSelection(fadeID)
	if not (QS_LIBRARY's isWorkspaceFrontmost(QS_CONTEXT)) then error "QLab or the workspace lost focus."
	tell application id "com.figure53.QLab.5" to tell QS_WORKSPACE
		set currentSelection to selected as list
		if (count currentSelection) is not 1 then error "Select only the new Fade."
		if (uniqueID of item 1 of currentSelection) is not fadeID then error "The selected cue changed."
	end tell
end checkFadeSelection

-- Avoid walking the cue outline and media browser for every inspector action.
on findCurveControl(containerRef, acceptedNames, lookingForTab)
	tell application "System Events"
		set childList to UI elements of containerRef
		repeat with elementRef in childList
			set elementItem to contents of elementRef
			set roleName to role of elementItem
			if lookingForTab and roleName is in {"AXRadioButton", "AXButton", "AXTab", "AXCheckBox"} then
				if (name of elementItem) is in acceptedNames or (description of elementItem) is in acceptedNames then return elementItem
			else if not lookingForTab and roleName is "AXPopUpButton" then
				if (value of elementItem) is in acceptedNames or (name of elementItem) is in acceptedNames then return elementItem
			else if roleName is in {"AXGroup", "AXSplitGroup", "AXTabGroup", "AXScrollArea", "AXLayoutArea", "AXToolbar", "AXRadioGroup", "AXUnknown"} then
				set foundItem to my findCurveControl(elementItem, acceptedNames, lookingForTab)
				if foundItem is not missing value then return foundItem
			end if
		end repeat
	end tell
	return missing value
end findCurveControl

on selectCurveItem(fadeID, windowRef, acceptedNames, wantedName)
	repeat with waitSeconds in {0, 0.04, 0.1, 0.2}
		if (contents of waitSeconds) > 0 then delay (contents of waitSeconds)
		set popupRef to missing value
		try
			set popupRef to my findCurveControl(windowRef, acceptedNames, false)
		on error msg number n
			if n is not -1728 then error msg number n
		end try
		if popupRef is not missing value then exit repeat
	end repeat
	if popupRef is missing value then error "Cannot find the “" & wantedName & "” selector in the Curve tab."
	my checkFadeSelection(fadeID)
	tell application "System Events"
		if (value of popupRef) is wantedName or (name of popupRef) is wantedName then return
		set clickAttempted to false
		set clickFailure to ""
		click popupRef
		try
			repeat 15 times
				if exists menu item wantedName of menu 1 of popupRef then exit repeat
				delay 0.04
			end repeat
			if not (frontmost of (first application process whose bundle identifier is "com.figure53.QLab.5")) then error "QLab lost focus."
			-- QLab may destroy the menu reference while processing the click.
			set clickAttempted to true
			click menu item wantedName of menu 1 of popupRef
		on error msg number n
			try
				perform action "AXCancel" of menu 1 of popupRef
			end try
			if not clickAttempted or n is not -1728 then error msg number n
			set clickFailure to msg
		end try
	end tell
	-- Never rely on the pre-click AX reference after QLab rebuilds the tab.
	set lastLabel to missing value
	repeat with waitSeconds in {0, 0.06, 0.18, 0.36}
		if (contents of waitSeconds) > 0 then delay (contents of waitSeconds)
		try
			set freshPopup to my findCurveControl(windowRef, acceptedNames, false)
			if freshPopup is not missing value then
				tell application "System Events"
					set shownValue to value of freshPopup
					set shownName to name of freshPopup
				end tell
				if shownValue is wantedName or shownName is wantedName then return
				if shownValue is in acceptedNames then set lastLabel to shownValue
			end if
		end try
	end repeat
	if lastLabel is not missing value then error "QLab shows “" & lastLabel & "” instead of “" & wantedName & "”."
	if clickFailure is not "" then error clickFailure number -1728
	log "[Add Fade] Inspector did not expose a readable value for " & wantedName
end selectCurveItem

-- The Curve tab can recreate its controls after each change.
on findIntensityField(containerRef)
	tell application "System Events"
		set childrenList to UI elements of containerRef
		set nestedGroups to {}
		set localFields to {}
		set hasIntensityLabel to false
		repeat with childRef in childrenList
			set childControl to contents of childRef
			set roleName to role of childControl
			if roleName is "AXTextField" then
				set end of localFields to childControl
				try
					if (name of childControl as text) contains "Intensity" then return childControl
				end try
				try
					if (description of childControl as text) contains "Intensity" then return childControl
				end try
				try
					set labelRef to value of attribute "AXTitleUIElement" of childControl
					if (value of labelRef as text) contains "Intensity" then return childControl
				end try
			else if roleName is "AXStaticText" then
				try
					if (value of childControl as text) starts with "Intensity" then set hasIntensityLabel to true
				end try
			else if roleName is in {"AXGroup", "AXSplitGroup", "AXTabGroup", "AXScrollArea", "AXLayoutArea", "AXUnknown"} then
				set end of nestedGroups to childControl
			end if
		end repeat
		if hasIntensityLabel and (count localFields) is 1 then return item 1 of localFields
		repeat with groupRef in nestedGroups
			set foundField to my findIntensityField(contents of groupRef)
			if foundField is not missing value then return foundField
		end repeat
	end tell
	return missing value
end findIntensityField

on setFadeIntensity(fadeID, windowRef, intensityValue)
	set fieldRef to my findIntensityField(windowRef)
	if fieldRef is missing value then error "Cannot identify the Intensity field on the Curve tab."
	my checkFadeSelection(fadeID)
	tell application "System Events"
		set focused of fieldRef to true
		set value of fieldRef to (intensityValue as text)
		try
			perform action "AXConfirm" of fieldRef
		on error
			set focused of fieldRef to false
		end try
	end tell
	delay 0.15
	my checkFadeSelection(fadeID)
	set fieldRef to my findIntensityField(windowRef)
	if fieldRef is missing value then error "Cannot read the updated Intensity field."
	tell application "System Events" to set actualIntensity to value of fieldRef
	set intensityDelta to (actualIntensity as number) - intensityValue
	if intensityDelta > 5.1E-4 or intensityDelta < -5.1E-4 then error "QLab shows intensity " & actualIntensity & " instead of " & intensityValue & "."
end setFadeIntensity

on applyInspectorCurve(fadeID, curveSpec)
	my checkFadeSelection(fadeID)
	tell application id "com.figure53.QLab.5" to tell QS_WORKSPACE
		if not (inspector visibility) then
			set inspector visibility to true
			delay 0.15
		end if
	end tell
	tell application "System Events" to set windowRef to front window of (first application process whose bundle identifier is "com.figure53.QLab.5")
	repeat with waitSeconds in {0, 0.06, 0.12}
		if (contents of waitSeconds) > 0 then delay (contents of waitSeconds)
		set tabRef to my findCurveControl(windowRef, {"Curve"}, true)
		if tabRef is not missing value then exit repeat
	end repeat
	if tabRef is not missing value then
		set tabSelected to false
		try
			tell application "System Events" to set tabSelected to ((value of tabRef) as integer) is 1
		end try
		if not tabSelected then
			my checkFadeSelection(fadeID)
			tell application "System Events" to click tabRef
		end if
	end if
	my selectCurveItem(fadeID, windowRef, {"S-Curve", "Custom Curve", "Parametric Curve", "Linear Curve"}, item 1 of curveSpec)
	if item 2 of curveSpec is not "" then my selectCurveItem(fadeID, windowRef, {"Slider", "Decibel", "Linear"}, item 2 of curveSpec)
	if item 3 of curveSpec is not missing value then my setFadeIntensity(fadeID, windowRef, item 3 of curveSpec)
end applyInspectorCurve

on fadeCurveChoice()
	try
		set choiceText to FADE_CURVE
	on error
		return ""
	end try
	if choiceText is missing value or choiceText is false then return ""
	if choiceText is in {"", "normal"} then return ""
	return choiceText as text
end fadeCurveChoice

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
		set matrixText to text returned of (QS_LIBRARY's askInput("Matrix row:column pairs (example 0:0,1:0)", {uiTitle:"Add Fade", uiAnswer:matrixText}))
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
	set FADE_CURVE to my fadeChoice({"normal", "S-Curve", "Custom Curve", "Parametric Curve", "Linear Curve"}, "Curve", FADE_CURVE)
	if FADE_CURVE is not "normal" then set FADE_DOMAIN to my fadeChoice({"Slider", "Decibel", "Linear"}, "Domain", FADE_DOMAIN)
	if FADE_CURVE is "Parametric Curve" then
		if FADE_INTENSITY is missing value then set FADE_INTENSITY to 1
		set FADE_INTENSITY to QS_LIBRARY's numberFromDialog(QS_LIBRARY's askInput("Intensity", {uiTitle:"Add Fade", uiAnswer:(FADE_INTENSITY as text)}))
	end if
end configureFade

on fadeChoice(valuesList, promptText, preset)
	if preset is not in valuesList then set preset to item 1 of valuesList
	set choiceResult to QS_LIBRARY's chooseItems(valuesList, {uiTitle:"Add Fade", uiPrompt:promptText, uiItems:{preset}})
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

-- Send via osascript so the notification is independent of QLab's script host.
on completionBanner(heading, bodyText)
	if not SHOW_NOTIFICATIONS then return
	try
		set codeText to "on run args" & linefeed & "display notification (item 2 of args) with title (item 1 of args)" & linefeed & "end run"
		do shell script "/usr/bin/osascript -e " & quoted form of codeText & " " & quoted form of heading & " " & quoted form of bodyText
	on error
		display notification bodyText with title heading
	end try
end completionBanner

on optionalNumber(promptText, initialValue)
	set seedText to ""
	if initialValue is not missing value then set seedText to initialValue as text
	set replyRecord to QS_LIBRARY's askInput(promptText & return & "Leave blank to use the workspace default.", {uiTitle:"Add Fade", uiAnswer:seedText})
	if text returned of replyRecord is "" then return missing value
	return QS_LIBRARY's numberFromDialog(replyRecord)
end optionalNumber

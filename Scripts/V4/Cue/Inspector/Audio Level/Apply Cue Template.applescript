--------------------------------------------------------------------------------
-- 📄 Script metadata
--------------------------------------------------------------------------------
property SCRIPT_VERSION : "4.2.0"
property SCRIPT_DESCRIPTION : "Applies template routing to the selected cues."
property SEPARATE_PROCESS : false
property SCRIPT_AUTHOR : "Antonio Nunes"
property URL : "https://github.com/antoniondc/Qlab-Scripts"
property QLAB_COMPATIBILITY : "4"
property REQUIRES_PERMISSIONS : "Automation (QLab)"
property DEPENDENCIES : "Applescript Utilities.scpt 1.11.0+"

-- Previous macOS annotation: "10.14.6+"
-- Previous QLab annotation: "4.7+"

--------------------------------------------------------------------------------
-- 🎛 Apply cue template
--------------------------------------------------------------------------------

-- 🔧 Globais configuráveis (podem vir de initGlobals / Notes)
global ROUTING_MODE, AUTO_ADAPT_ROUTING, MONO_ROUTING_MODE, PRESERVE_INPUT_LEVELS, COPY_GANGS
global TARGET_LIST_NAME, TEMPLATE_GROUP_NAME, TEMPLATE_POPUP


--------------------------------------------------------------------------------
-- 🚀 Execução
--------------------------------------------------------------------------------
global EDIT_ONLY, QS_CONTEXT, QS_WORKSPACE, QS_LIBRARY
set modeUtils to my loadQLabUtilities()
set QS_LIBRARY to modeUtils
set QS_CONTEXT to modeUtils's beginExecution(4, true, false)
if QS_CONTEXT is missing value then return
set QS_WORKSPACE to item 3 of QS_CONTEXT
try
	get TARGET_LIST_NAME
on error
	set TARGET_LIST_NAME to modeUtils's workspaceDefault("TARGET_LIST_NAME", "Script Files")
end try
modeUtils's initTemplateConfig()

try
	tell application id "com.figure53.QLab.4" to tell QS_WORKSPACE
		set targets to {}
		repeat with c in (selected as list)
			if q type of c is in {"Audio", "Video", "Mic"} then set end of targets to contents of c
		end repeat
		if targets is {} then error "Select Audio, Video or Mic cues."
		set configList to my onlyOne((every cue list whose q name is TARGET_LIST_NAME), TARGET_LIST_NAME)
		set outputMemo to my onlyOne((every cue of configList whose q name is "Output channel count"), "Output channel count")
		set outputsN to (notes of outputMemo) as integer
		if outputsN < 1 then error "Invalid output channel count."
		set sourceGroup to my onlyOne((every cue of configList whose q name is TEMPLATE_GROUP_NAME), TEMPLATE_GROUP_NAME)
		if q type of sourceGroup is not "Group" then error "Expected a template group."
		set choices to {}
		set sources to {}
		my collectTemplates(sourceGroup, "", choices, sources)
		if choices is {} then error "No audio templates in this group."
		if TEMPLATE_POPUP then
			set chosenPath to item 1 of (QS_LIBRARY's uiTemplateChoice(choices))
		else
			set chosenPath to my onlyOne(choices, "silent mode requires exactly one template")
		end if
		set src to item (my templateIndex(choices, chosenPath)) of sources
		set chosenName to q name of src
		set inputN to audio input channels of src
		-- A stereo file can be used as a pre-balanced mono matrix.
		set monoPreset to (chosenName ends with " (Mono)")
		if monoPreset and inputN = 2 then
			repeat with outputIndex from 1 to outputsN
				set secondGain to getLevel src row 2 column outputIndex
				if secondGain is missing value or secondGain > -120 then error "The (Mono) template must have a silent second row."
			end repeat
			set inputN to 1
		end if
		if inputN < 1 then error "Template has no audio inputs."
	end tell

	set modes to {"all", "skip_master", "skip_outputs", "skip_inputs_master", "skip_crosspoints"}
	set chosenMode to ROUTING_MODE
	if chosenMode is "" then
		if TEMPLATE_POPUP then
			set chosenMode to item 1 of (QS_LIBRARY's uiRoutingChoice(modes))
		else
			error "Set ROUTING_MODE for silent operation."
		end if
	end if
	if chosenMode is not in modes then error "ROUTING_MODE is invalid."
	if MONO_ROUTING_MODE is not in {"dual_mono", "odd_even"} then error "MONO_ROUTING_MODE is invalid."

	-- Read and validate the entire batch before the first write.
	set batch to {}
	tell application id "com.figure53.QLab.4"
		repeat with dest in targets
			if uniqueID of dest is not uniqueID of src then
				set destN to audio input channels of dest
				if inputN is not destN then
					if not AUTO_ADAPT_ROUTING or inputN is not in {1, 2} or destN is not in {1, 2} then error "Incompatible channels for cue " & (uniqueID of dest) & " (" & inputN & " → " & destN & ")."
				end if
				set changes to {}
				repeat with i from 0 to destN
					repeat with j from 0 to outputsN
						if my includeCell(i, j, chosenMode, inputN is not destN) then
							set oldPair to my readCell(contents of dest, i, j)
							set newPair to my mappedCell(src, i, j, inputN, destN, oldPair)
							if i > 0 and j > 0 and inputN = 2 and destN = 1 then
								-- Compensate only when both sides of the output pair carry signal.
								set mate to j + 1
								if j mod 2 = 0 then set mate to j - 1
								if mate ≤ outputsN and item 1 of newPair > -120 then
									set otherSend to my mappedCell(src, i, mate, inputN, destN, oldPair)
									if item 1 of otherSend > -120 then set newPair to my compensated(newPair)
								end if
							end if
							if not COPY_GANGS then set item 2 of newPair to item 2 of oldPair
							if newPair is not oldPair then set end of changes to {i as integer, j as integer, oldPair, newPair}
						end if
					end repeat
				end repeat
				if changes is not {} then set end of batch to {contents of dest, changes}
			end if
		end repeat
	end tell
	set started to {}
	try
		repeat with job in batch
			if not (QS_LIBRARY's validateWorkspaceContext(QS_CONTEXT)) then error "Workspace closed."
			if not (QS_LIBRARY's isWorkspaceFrontmost(QS_CONTEXT)) then error "Workspace inactive."
			if not (item 1 of (QS_LIBRARY's evaluatePolicy(QS_CONTEXT, QS_LIBRARY's executionPolicy()))) then error "Execution mode changed."
			set end of started to contents of job
			my writeCells(contents of job, 4)
		end repeat
	on error why number failureNumber
		set failedRestore to false
		repeat with job in started
			try
				my writeCells(contents of job, 3)
			on error
				set failedRestore to true
			end try
		end repeat
		if failedRestore then error why & " Incomplete restore. Check the matrix."
		error why number failureNumber
	end try
	QS_LIBRARY's uiTemplateDone(chosenPath, (count batch))
on error why number n
	if n is -128 then error number -128
	if TEMPLATE_POPUP then
		QS_LIBRARY's uiTemplateError(why)
	else
		QS_LIBRARY's uiTemplateNotice(why)
	end if
end try

on onlyOne(matchesFound, labelText)
	if (count matchesFound) is not 1 then error "Missing or duplicated: " & labelText
	return item 1 of matchesFound
end onlyOne

on includeCell(i, j, routeMode, adapting)
	if i = 0 and j = 0 then return routeMode is not in {"skip_master", "skip_inputs_master"}
	if i = 0 then return routeMode is not "skip_outputs"
	if j = 0 then return not (adapting or PRESERVE_INPUT_LEVELS or routeMode is "skip_inputs_master")
	return routeMode is not "skip_crosspoints"
end includeCell

on readCell(c, i, j)
	tell application id "com.figure53.QLab.4"
		set gainDB to getLevel c row i column j
		set gangText to getGang c row i column j
	end tell
	if gainDB is missing value then error "Matrix level unavailable."
	if gangText is missing value then set gangText to ""
	return {gainDB, gangText}
end readCell

on compensated(levelPair)
	set adjustedDB to (item 1 of levelPair) - 6
	if adjustedDB < -120 then set adjustedDB to -120
	return {adjustedDB, item 2 of levelPair}
end compensated

on mappedCell(src, i, j, inputN, destN, oldPair)
	if i = 0 or inputN = destN then return my readCell(src, i, j)
	if inputN = 1 then
		if MONO_ROUTING_MODE is "odd_even" and (i mod 2) is not (j mod 2) then return {-120, ""}
		set monoSend to my readCell(src, 1, j)
		if MONO_ROUTING_MODE is "dual_mono" and item 1 of monoSend > -120 then return my compensated(monoSend)
		return monoSend
	end if
	set leftPair to my readCell(src, 1, j)
	set rightPair to my readCell(src, 2, j)
	if MONO_ROUTING_MODE is "odd_even" then
		if j mod 2 = 1 then return leftPair
		return rightPair
	end if
	if item 1 of leftPair > item 1 of rightPair then return leftPair
	if item 1 of rightPair > item 1 of leftPair then return rightPair
	if item 2 of leftPair is not item 2 of rightPair then return {item 1 of leftPair, item 2 of oldPair}
	return leftPair
end mappedCell

-- Detach only changed cells before setting levels, then restore or copy gangs.
on writeCells(job, pairIndex)
	set {dest, changes} to job
	tell application id "com.figure53.QLab.4"
		repeat with cellData in changes
			setGang dest row (item 1 of cellData) column (item 2 of cellData) gang ""
		end repeat
		repeat with cellData in changes
			set pairData to item pairIndex of cellData
			setLevel dest row (item 1 of cellData) column (item 2 of cellData) db (item 1 of pairData)
		end repeat
		repeat with cellData in changes
			set pairData to item pairIndex of cellData
			if item 2 of pairData is not "" then setGang dest row (item 1 of cellData) column (item 2 of cellData) gang (item 2 of pairData)
		end repeat
	end tell
end writeCells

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

on collectTemplates(parentGroup, prefixText, labels, sources)
	tell application id "com.figure53.QLab.4"
		repeat with childRef in (cues of parentGroup)
			set childCue to contents of childRef
			set kindText to q type of childCue
			if kindText is in {"Group", "Audio", "Video", "Mic"} then
				set leafText to q name of childCue as text
				if leafText is "" then set leafText to q display name of childCue as text
				set fullLabel to prefixText & leafText
				if kindText is "Group" then
					my collectTemplates(childCue, fullLabel & " / ", labels, sources)
				else
					if fullLabel is in labels then error "Duplicate template path: " & fullLabel
					set end of labels to fullLabel
					set end of sources to childCue
				end if
			end if
		end repeat
	end tell
end collectTemplates

on templateIndex(labels, chosenPath)
	repeat with i from 1 to count labels
		if item i of labels is chosenPath then return i
	end repeat
	error "Unknown template path."
end templateIndex

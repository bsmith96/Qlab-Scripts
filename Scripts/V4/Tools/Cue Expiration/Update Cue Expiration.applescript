global EXP_MOVE_PLAYHEAD
property SCRIPT_ID : "qlab.tools.update-cue-expiration"
property SCRIPT_VERSION : "1.4.0"
property SCRIPT_DESCRIPTION : "Indexes cues marked EXP:: TRUE and their targets in the EXP.CONFIG Memo."
property SEPARATE_PROCESS : true
property SCRIPT_AUTHOR : "Antonio Nunes"
property URL : "https://github.com/antoniondc/Qlab-Scripts"
property QLAB_COMPATIBILITY : "4.7+"
property REQUIRES_PERMISSIONS : "Automation (QLab)"
property DEPENDENCIES : "Applescript Utilities.scpt 1.11.0+"

global TARGET_LIST_NAME, EDIT_ONLY, QS_CONTEXT, QS_WORKSPACE, QS_LIBRARY
set EDIT_ONLY to true
try
	get TARGET_LIST_NAME
on error
	set TARGET_LIST_NAME to "Script Files"
end try
set modeUtils to my loadQLabUtilities()
set QS_LIBRARY to modeUtils
set QS_CONTEXT to modeUtils's beginExecution(4, true, false)
if QS_CONTEXT is missing value then return
set QS_WORKSPACE to item 3 of QS_CONTEXT
try
	set ws to QS_WORKSPACE
	set qsBoundID to item 2 of QS_CONTEXT
	tell application id "com.figure53.QLab.4"
		if (unique id of ws) is not qsBoundID then error "Workspace changed."
		if show mode of ws then error "Switch to Edit mode before updating EXP.CONFIG."
	end tell
	set rowsToSave to my readDependencies(ws)
	set payload to my encodeConfig(qsBoundID, rowsToSave)
	set enginePath to POSIX path of (modeUtils's libraryFile("Tools:exp-engine.pl"))
	set engineCmd to "/usr/bin/perl " & quoted form of enginePath
	set wsArg to " " & quoted form of qsBoundID
	my saveConfig(ws, payload)
	set engineMode to "move"
	try
		if EXP_MOVE_PLAYHEAD is false then set engineMode to "diagnostic"
	end try
	set engineStatus to do shell script (engineCmd & " restart" & wsArg & " " & engineMode)
	display notification engineStatus with title "Cue Expiration"
	return engineStatus
on error errMsg number errNum
	if errNum is not -128 then display alert "Update Cue Expiration" message errMsg
end try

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

on trimLine(v)
	set i to 1
	set j to length of v
	set blanks to {space, tab, character id 160}
	repeat while i ≤ j
		if character i of v is not in blanks then exit repeat
		set i to i + 1
	end repeat
	repeat while j ≥ i
		if character j of v is not in blanks then exit repeat
		set j to j - 1
	end repeat
	if i > j then return ""
	return text i thru j of v
end trimLine

on expirationEnabled(noteText)
	set explicitFlag to missing value
	ignoring case
		repeat with rawLine in paragraphs of noteText
			set ln to my trimLine(contents of rawLine)
			if ln starts with "EXP::" then
				if (length of ln) < 6 then error "Expected EXP:: TRUE or EXP:: FALSE."
				set flagText to my trimLine(text 6 thru -1 of ln)
				if flagText is not in {"TRUE", "FALSE"} then error "Expected EXP:: TRUE or EXP:: FALSE."
				set flagValue to (flagText is "TRUE")
				if explicitFlag is not missing value and explicitFlag is not flagValue then error "Conflicting EXP:: values."
				set explicitFlag to flagValue
			end if
		end repeat
	end ignoring
	if explicitFlag is not missing value then return explicitFlag
	return false
end expirationEnabled

on readDependencies(ws)
	set entries to {}
	tell application id "com.figure53.QLab.4"
		set noteValues to notes of every cue of ws
		set cueKeys to uniqueID of every cue of ws
		if (count noteValues) is not (count cueKeys) then error "Cue list changed. Run again."
		repeat with i from 1 to count noteValues
			set noteText to item i of noteValues
			if noteText is not missing value and noteText contains "EXP::" then
				set sourceID to item i of cueKeys
				set c to cue id sourceID of ws
				if (notes of c) is not noteText then error "Notes changed. Run again."
				if (q type of c) is not "Script" then
					try
						if my expirationEnabled(noteText) then
							set targetRef to cue target of c
							if targetRef is missing value then error "Missing cue target."
							set destID to uniqueID of targetRef
							if destID is missing value or destID is "" or destID is sourceID then error "Invalid target."
							set listID to uniqueID of (my containingCueList(c))
							set end of entries to {sourceID, destID, listID}
						end if
					on error why
						error (q type of c) & " " & (q number of c) & " " & (q name of c) & " (" & sourceID & "). " & why
					end try
				end if
			end if
		end repeat
	end tell
	return entries
end readDependencies

-- Only QLab identifiers are serialized. No user-entered cue names or notes.
on encodeConfig(wsID, entries)
	set jsonText to "{\"version\":\"1.0\",\"enabled\":true,\"workspaceID\":\"" & wsID & "\",\"dependencies\":["
	set delimiterText to ""
	repeat with entryRef in entries
		set {sourceID, destID, listID} to contents of entryRef
		set jsonText to jsonText & delimiterText & linefeed & "{\"cueID\":\"" & sourceID & "\",\"targetID\":\"" & destID & "\",\"cueListID\":\"" & listID & "\"}"
		set delimiterText to ","
	end repeat
	return jsonText & linefeed & "]}"
end encodeConfig

on saveConfig(ws, payload)
	tell application id "com.figure53.QLab.4"
		if show mode of ws then error "Switch to Edit mode before updating EXP.CONFIG."
		set matches to every cue of ws whose q number is "EXP.CONFIG" or q name is "EXP.CONFIG"
		if (count matches) > 1 then error "Multiple cues match EXP.CONFIG."
		if matches is {} then
			my createConfig(ws, payload)
		else
			set configCue to item 1 of matches
			if q type of configCue is not "Memo" then error "EXP.CONFIG already exists and is not a Memo."
			set oldText to notes of configCue
			if oldText is payload then return
			if oldText is not "" and oldText does not start with "{\"version\":\"1.0\",\"enabled\":true,\"workspaceID\":" then error "EXP.CONFIG contains unrecognized notes. Check the Memo before updating."
			set notes of configCue to payload
			if notes of configCue is not payload then
				set notes of configCue to oldText
				error "Could not verify EXP.CONFIG."
			end if
		end if
	end tell
end saveConfig

on createConfig(ws, payload)
	tell application id "com.figure53.QLab.4"
		set oldList to current cue list of ws
		set oldSelection to selected of ws as list
		set oldPosition to playhead of oldList
		set createdID to missing value
		try
			set listNameToFind to TARGET_LIST_NAME
			set destinations to every cue list of ws whose q name is listNameToFind
			if (count destinations) is not 1 then error "Expected exactly one cue list named " & listNameToFind & ". No Memo created."
			set sysList to item 1 of destinations
			set current cue list of ws to sysList
			set knownIDs to uniqueID of every cue of ws
			tell ws to make type "Memo"
			set newMemo to last item of (selected of ws as list)
			set candidateID to uniqueID of newMemo
			if candidateID is in knownIDs or q type of newMemo is not "Memo" then error "Cannot identify new Memo."
			set createdID to candidateID
			set containerRef to parent of newMemo
			move cue id createdID of containerRef to end of sysList
			set newMemo to cue id createdID of ws
			set q number of newMemo to "EXP.CONFIG"
			set q name of newMemo to "EXP.CONFIG"
			set notes of newMemo to payload
			if q number of newMemo is not "EXP.CONFIG" or notes of newMemo is not payload then error "Cannot verify new Memo."
		on error errMsg number errNum
			if createdID is not missing value then
				try
					set ownerRef to parent of cue id createdID of ws
					delete cue id createdID of ownerRef
				end try
			end if
			try
				my restoreState(ws, oldList, oldSelection, oldPosition)
			end try
			error errMsg number errNum
		end try
		my restoreState(ws, oldList, oldSelection, oldPosition)
	end tell
end createConfig

on restoreState(ws, oldList, oldSelection, oldPosition)
	tell application id "com.figure53.QLab.4"
		set current cue list of ws to oldList
		set selected of ws to oldSelection
		if oldPosition is not missing value then set playhead of oldList to oldPosition
	end tell
end restoreState

on containingCueList(sourceCue)
	tell application id "com.figure53.QLab.4"
		set containerCue to sourceCue
		repeat while (q type of containerCue) is not in {"Cue List", "Cart", "Cue Cart"}
			set containerCue to parent of containerCue
		end repeat
		return containerCue
	end tell
end containingCueList

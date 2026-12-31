property SCRIPT_ID : "qlab.action.marker-tools"
property SCRIPT_VERSION : "1.0.0"
property SCRIPT_DESCRIPTION : "Imports, exports and adjusts slice markers or builds a timeline."
property SEPARATE_PROCESS : false
property SCRIPT_AUTHOR : "Antonio Nunes"
property URL : "https://github.com/antoniondc/Qlab-Scripts/wiki/Marker-Tools"
property QLAB_COMPATIBILITY : "4.7+"
property REQUIRES_PERMISSIONS : "Automation (QLab)"
property DEPENDENCIES : "Applescript Utilities.scpt 1.18.0+, ShowControl.py, Python 3"


global EDIT_ONLY, SHOW_NOTIFICATIONS
set lib to my loadQLabUtilities()
set ctx to lib's beginExecution(4, true, false)
if ctx is missing value then return
set ws to item 3 of ctx
tell application id "com.figure53.QLab.4"
	set picked to selected of ws as list
	if (count picked) is not 1 then error "Select one Audio or Video cue."
	set c to item 1 of picked
	if q type of c is not in {"Audio", "Video"} then error "Select Audio or Video."
	set savedID to uniqueID of c
	set previousCuts to slice markers of c
	set lastTime to end time of c
	set firstTime to start time of c
	set sourceRate to rate of c
	set sourceLabel to q display name of c
end tell
set answerList to choose from list {"Export CSV", "Import CSV", "Offset", "Clear", "Beat Grid", "Markers to Memos"} with prompt (sourceLabel & " • " & (count previousCuts) & " markers")
if answerList is false then return
set op to item 1 of answerList
if op is "Beat Grid" then
	if not (lib's isWorkspaceFrontmost(ctx)) then return
	lib's runRecall("Tools:Devamp Beat Grid.scpt")
	return
end if
set proposed to {}

if op is "Export CSV" then
	set outFile to choose file name with prompt "Save new CSV" default name "Markers.csv"
	set csvText to "ms,playCount" & linefeed
	repeat with markRef in previousCuts
		tell application id "com.figure53.QLab.4" to set csvText to csvText & (round ((time of markRef) * 1000)) & "," & (playCount of markRef) & linefeed
	end repeat
	lib's showOperation({"export", POSIX path of outFile, csvText})
	return
else if op is "Import CSV" then
	set csvPath to POSIX path of (choose file with prompt "ms,playCount")
	set rowsText to lib's showOperation({"import", csvPath})
	repeat with rowText in paragraphs of rowsText
		set fields to words of (text 1 thru ((offset of tab in rowText) - 1) of rowText)
		set cutSeconds to (item 1 of fields as integer) / 1000
		set countText to text ((offset of tab in rowText) + 1) thru -1 of rowText
		using terms from application id "com.figure53.QLab.4"
			set end of proposed to {time:cutSeconds, playCount:(countText as integer)}
		end using terms from
	end repeat
else if op is "Offset" then
	set shiftSeconds to ((text returned of (display dialog "Offset (ms)" default answer "0")) as integer) / 1000
	repeat with markRef in previousCuts
		tell application id "com.figure53.QLab.4" to set end of proposed to {time:((time of markRef) + shiftSeconds), playCount:(playCount of markRef)}
	end repeat
else if op is "Markers to Memos" then
	if sourceRate is not 1 or previousCuts is {} then error "Requires markers and rate 1."
	set labelPrefix to text returned of (display dialog "Memo prefix" default answer "Mark")
	set proposed to previousCuts
end if
set priorTime to firstTime
repeat with markRef in proposed
	tell application id "com.figure53.QLab.4" to set markTime to time of markRef
	if markTime ≤ priorTime or markTime ≥ lastTime then error "Markers must be ordered inside the cue."
	set priorTime to markTime
end repeat
display dialog (op & " • " & sourceLabel & return & (count previousCuts) & " → " & (count proposed)) buttons {"Cancel", "Apply"} default button 1 cancel button 1
if not (lib's isWorkspaceFrontmost(ctx)) then error "Workspace changed."
tell application id "com.figure53.QLab.4" to tell ws
	if show mode or (count selected) is not 1 then error "Check Edit mode and selection."
	set c to item 1 of (selected as list)
	if uniqueID of c is not savedID or running of c or loaded of c then error "Stop and unload the original cue."
	if slice markers of c is not previousCuts or start time of c is not firstTime or end time of c is not lastTime or rate of c is not sourceRate then error "Cue changed."
	if op is "Markers to Memos" then
		set priorIDs to uniqueID of every cue
		set selected to {}
		if (count (selected as list)) is not 0 then error "Cannot clear selection before creating timeline."
		make type "Group"
		set g to last item of (selected as list)
		if uniqueID of g is in priorIDs or q type of g is not "Group" then error "Cannot identify group."
		set mode of g to timeline
		set q name of g to "Markers • " & sourceLabel
		set armed of g to false
		set end of priorIDs to uniqueID of g
		repeat with i from 1 to count proposed
			make type "Memo"
			set m to last item of (selected as list)
			if uniqueID of m is in priorIDs or q type of m is not "Memo" then error "Cannot identify Memo."
			set end of priorIDs to uniqueID of m
			set q name of m to labelPrefix & " " & i
			set pre wait of m to (time of item i of proposed) - firstTime
			if uniqueID of parent of m is not uniqueID of g then move cue id (uniqueID of m) of parent of m to end of g
		end repeat
	else
		try
			set slice markers of c to proposed
			set actualCuts to slice markers of c
			if (count actualCuts) is not (count proposed) then error "Marker count mismatch."
			repeat with i from 1 to count proposed
				set diff to (time of item i of actualCuts) - (time of item i of proposed)
				if diff > 0.001 or diff < -0.001 or playCount of item i of actualCuts is not playCount of item i of proposed then error "Marker mismatch."
			end repeat
		on error why
			set slice markers of c to previousCuts
			error why
		end try
	end if
end tell
lib's showNotification(op & " • " & sourceLabel, {uiTitle:"Marker Tools"})

on loadQLabUtilities()
	global QS_LINK_LIBRARY
	set linkedLib to missing value
	try
		set linkedLib to QS_LINK_LIBRARY
	end try
	if linkedLib is not missing value then
		linkedLib's requireLibraryVersion("1.18.0")
		return linkedLib
	end if
	set rel to "Script Libraries:Qlab:Applescript Utilities.scpt"
	try
		set p to ((path to library folder from user domain as text) & rel) as alias
	on error
		set p to ((path to library folder from local domain as text) & rel) as alias
	end try
	set lib to load script p
	if not (lib's requireLibraryVersion("1.18.0")) then error "Utilities 1.18.0 required"
	return lib
end loadQLabUtilities

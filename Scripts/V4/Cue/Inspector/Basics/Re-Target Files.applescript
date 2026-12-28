--------------------------------------------------------------------------------
-- 📄 Script metadata
--------------------------------------------------------------------------------
property SCRIPT_VERSION : "2.1.0"
property SCRIPT_DESCRIPTION : "Replaces or relinks media file targets, including indirect selections."
property SEPARATE_PROCESS : false
property SCRIPT_AUTHOR : "Antonio Nunes"
property URL : "https://github.com/antoniondc/Qlab-Scripts"
property QLAB_COMPATIBILITY : "4"
property REQUIRES_PERMISSIONS : "Automation (QLab)"
property DEPENDENCIES : "Applescript Utilities.scpt 1.16.0+, MediaTools.py, Python 3"

global EDIT_ONLY, QS_CONTEXT, QS_WORKSPACE, QS_LIBRARY
global RETARGET_MODE, RETARGET_SCOPE
set QS_LIBRARY to my loadQLabUtilities()
try
	get EDIT_ONLY
on error
	set EDIT_ONLY to true
end try
set QS_CONTEXT to QS_LIBRARY's beginExecution(4, true, false)
if QS_CONTEXT is missing value then return
set QS_WORKSPACE to item 3 of QS_CONTEXT

-- Defaults also support direct execution and earlier Recalls.
try
	get RETARGET_MODE
on error
	set RETARGET_MODE to "ASK"
end try
try
	get RETARGET_SCOPE
on error
	set RETARGET_SCOPE to "SELECTED"
end try

try
	my retargetMedia()
on error why number n
	if n is -128 then error number -128
	QS_LIBRARY's uiRetargetError(why & return & "Error " & n)
end try

-- Follow only explicit cue targets. Never expand groups or change control cues.
on mediaFor(sourceCue)
	set seenIDs to {}
	set currentCue to contents of sourceCue
	tell application id "com.figure53.QLab.4"
		repeat
			if currentCue is missing value then return missing value
			set cueID to uniqueID of currentCue
			if seenIDs contains cueID then return missing value
			set end of seenIDs to cueID
			if (q type of currentCue) is in {"Audio", "Video"} then return currentCue
			try
				set currentCue to cue target of currentCue
			on error why number n
				if n is -1728 then return missing value
				error why number n
			end try
		end repeat
	end tell
end mediaFor

on mediaPath(mediaCue)
	tell application id "com.figure53.QLab.4" to set mediaFile to file target of mediaCue
	if mediaFile is missing value then return ""
	return POSIX path of mediaFile
end mediaPath

-- Each row holds a stable cue ID, type and original full path.
on mediaRow(mediaCue)
	tell application id "com.figure53.QLab.4" to set {cueID, mediaKind} to {uniqueID, q type} of mediaCue
	return {cueID, mediaKind, my mediaPath(mediaCue)}
end mediaRow

on matchingSource(rowData, selectedRows)
	if item 3 of rowData is "" then return false
	considering case, diacriticals
		repeat with seed in selectedRows
			if item 2 of seed is item 2 of rowData and item 3 of seed is item 3 of rowData then return true
		end repeat
	end considering
	return false
end matchingSource

on retargetMedia()
	if RETARGET_SCOPE is not in {"SELECTED", "ALL_INSTANCES"} then error "Invalid RETARGET_SCOPE."
	if RETARGET_MODE is not in {"ASK", "REPLACE", "RELINK"} then error "Invalid RETARGET_MODE."
	tell application id "com.figure53.QLab.4" to set selectionSnapshot to selected of QS_WORKSPACE as list
	set rows to {}
	set selectedIDs to {}
	set ignoredCount to 0
	repeat with selectedCue in selectionSnapshot
		set resolvedCue to my mediaFor(selectedCue)
		if resolvedCue is missing value then
			set ignoredCount to ignoredCount + 1
		else
			set mediaInfo to my mediaRow(resolvedCue)
			if selectedIDs does not contain item 1 of mediaInfo then
				set end of rows to mediaInfo
				set end of selectedIDs to item 1 of mediaInfo
			end if
		end if
	end repeat
	if rows is {} then error "Select an Audio or Video cue, or a cue targeting one."
	set selectedCount to count rows
	set operationMode to RETARGET_MODE
	if operationMode is "ASK" then set operationMode to QS_LIBRARY's uiRetargetMode()
	if operationMode is "REPLACE" then
		set mediaKind to item 2 of first item of rows
		repeat with mediaInfo in rows
			if item 2 of mediaInfo is not mediaKind then error "Replace Audio and Video separately."
		end repeat
		set replacementPath to POSIX path of (QS_LIBRARY's uiRetargetSource(mediaKind))
		set locationText to replacementPath
	else
		set locationText to POSIX path of (QS_LIBRARY's uiRetargetSearchFolder())
	end if

	if RETARGET_SCOPE is "ALL_INSTANCES" then
		copy rows to seeds
		tell application id "com.figure53.QLab.4" to tell QS_WORKSPACE
			set mediaCues to (every cue whose q type is "Audio" or q type is "Video")
		end tell
		repeat with candidate in mediaCues
			set mediaInfo to my mediaRow(contents of candidate)
			if selectedIDs does not contain item 1 of mediaInfo and my matchingSource(mediaInfo, seeds) then
				set end of rows to mediaInfo
				set end of selectedIDs to item 1 of mediaInfo
			end if
		end repeat
	end if

	if operationMode is "RELINK" then
		set leafNames to {}
		repeat with mediaInfo in rows
			set oldPath to item 3 of mediaInfo
			set leafName to ""
			if oldPath is not "" then set leafName to last item of (my pathParts(oldPath))
			set end of leafNames to leafName
		end repeat
		set matchesFound to QS_LIBRARY's retargetIndex(locationText, leafNames, true)
	end if

	set jobs to {}
	set notFound to 0
	set ambiguous to 0
	set unchanged to 0
	repeat with i from 1 to count rows
		set mediaInfo to item i of rows
		if operationMode is "RELINK" then set replacementPath to item i of matchesFound
		considering case, diacriticals
			if replacementPath is missing value then
				set notFound to notFound + 1
			else if replacementPath is "" then
				set ambiguous to ambiguous + 1
			else if replacementPath is item 3 of mediaInfo then
				set unchanged to unchanged + 1
			else
				set end of jobs to mediaInfo & {replacementPath}
			end if
		end considering
	end repeat
	set details to "Media cues in selection: " & selectedCount & return & "Additional instances: " & ((count rows) - selectedCount) & return & "Already linked: " & unchanged & return & "Not found: " & notFound & return & "Ambiguous: " & ambiguous & return & "Ignored selections: " & ignoredCount
	if jobs is {} then return QS_LIBRARY's uiRetargetSummary("No changes." & return & details)
	QS_LIBRARY's uiRetargetReview(operationMode & " • " & RETARGET_SCOPE & return & locationText & return & details & return & "Update file targets: " & (count jobs) & "?")
	if operationMode is "REPLACE" then
		tell application id "com.figure53.QLab.4" to set wsPath to path of QS_WORKSPACE
		set rootPath to QS_LIBRARY's mediaFolderRoot(wsPath)
		set localCopy to QS_LIBRARY's mediaOperation({"copy", replacementPath, rootPath, mediaKind})
		repeat with taskRow in jobs
			set item 4 of taskRow to localCopy
		end repeat
	end if
	set updatedCount to 0
	try
		repeat with job in jobs
			my applyTarget(contents of job)
			set updatedCount to updatedCount + 1
		end repeat
	on error why number n
		if n is -128 then error number -128
		error "Stopped after " & updatedCount & " updates." & return & why number n
	end try
	QS_LIBRARY's uiRetargetSummary("✅ Updated: " & updatedCount & return & details)
end retargetMedia

on pathParts(oldPath)
	set originalDelimiters to AppleScript's text item delimiters
	try
		set AppleScript's text item delimiters to "/"
		set partsList to text items of oldPath
	on error why number n
		set AppleScript's text item delimiters to originalDelimiters
		error why number n
	end try
	set AppleScript's text item delimiters to originalDelimiters
	return partsList
end pathParts

on applyTarget(job)
	set {cueID, mediaKind, oldPath, newPath} to job
	set replacementFile to (POSIX file newPath) as alias
	if not (QS_LIBRARY's validateWorkspaceContext(QS_CONTEXT)) then error "Workspace closed."
	if not (QS_LIBRARY's isWorkspaceFrontmost(QS_CONTEXT)) then error "Workspace inactive."
	if not (item 1 of (QS_LIBRARY's evaluatePolicy(QS_CONTEXT, QS_LIBRARY's executionPolicy()))) then error "Execution mode changed."
	tell application id "com.figure53.QLab.4" to tell QS_WORKSPACE
		set mediaCue to cue id cueID
		considering case, diacriticals
			if q type of mediaCue is not mediaKind or my mediaPath(mediaCue) is not oldPath then error "Media target changed. Run again."
		end considering
		set file target of mediaCue to replacementFile
	end tell
end applyTarget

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

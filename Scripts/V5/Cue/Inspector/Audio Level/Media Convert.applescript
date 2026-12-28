--------------------------------------------------------------------------------
-- 📄 Script metadata
--------------------------------------------------------------------------------
property SCRIPT_VERSION : "3.0.1"
property SCRIPT_DESCRIPTION : "Converts media and extracts individual tracks into the workspace."
property SEPARATE_PROCESS : false
property SCRIPT_AUTHOR : "Antonio Nunes"
property URL : "https://github.com/antoniondc/Qlab-Scripts"
property QLAB_COMPATIBILITY : "5"
property REQUIRES_PERMISSIONS : "Automation (QLab), Automation (System Events), Read/write access to project files"
property DEPENDENCIES : "Applescript Utilities.scpt 1.16.0+, MediaTools.py, Python 3, afconvert, FFmpeg and FFprobe"

global TARGET_FORMAT, BIT_DEPTH, SAMPLE_RATE, PREFERRED_TOOL, MEDIA_MODE, MEDIA_POPUP
global EDIT_ONLY, QS_CONTEXT, QS_WORKSPACE, QS_LIBRARY
set QS_LIBRARY to my loadQLabUtilities()
set QS_CONTEXT to QS_LIBRARY's beginExecution(5, true, false)
if QS_CONTEXT is missing value then return
set QS_WORKSPACE to item 3 of QS_CONTEXT
QS_LIBRARY's initAudioConfig()
tell application id "com.figure53.QLab.5"
	set chosenCues to selected of QS_WORKSPACE as list
	set workspacePath to path of QS_WORKSPACE
end tell
set rootPath to QS_LIBRARY's mediaFolderRoot(workspacePath)
if chosenCues is {} then error "Select Audio or Video cues."
if MEDIA_POPUP then
	set MEDIA_MODE to my pick({"AUTO", "AUDIO", "VIDEO", "EXTRACT_AUDIO", "EXTRACT_VIDEO", "DEMUX", "EXTRACT_SUBTITLES"}, "Operation", MEDIA_MODE)
	if MEDIA_MODE is "AUDIO" then
		set PREFERRED_TOOL to my pick({"auto", "afconvert", "ffmpeg"}, "Audio engine", PREFERRED_TOOL)
	else if MEDIA_MODE is "AUTO" then
		set PREFERRED_TOOL to my pick({"auto", "ffmpeg"}, "Engine (auto prefers afconvert for audio)", PREFERRED_TOOL)
	else
		set PREFERRED_TOOL to "ffmpeg"
	end if
	if MEDIA_MODE is in {"VIDEO", "EXTRACT_VIDEO"} then
		set TARGET_FORMAT to my pick({"mov", "mp4", "mkv", "webm"}, "Video format", TARGET_FORMAT)
	else if MEDIA_MODE is in {"AUDIO", "EXTRACT_AUDIO", "AUTO"} then
		set TARGET_FORMAT to my pick({"auto", "wav", "aif", "flac", "alac", "m4a", "aac", "mp3", "ogg", "opus"}, "Audio format (AUTO video uses MOV)", TARGET_FORMAT)
	end if
	if MEDIA_MODE is in {"AUTO", "AUDIO", "EXTRACT_AUDIO", "DEMUX"} then
		set SAMPLE_RATE to my pick({"auto", "44100", "48000", "88200", "96000", "192000"}, "Sample rate", SAMPLE_RATE as text)
		set BIT_DEPTH to my pick({"auto", "16", "24", "32"}, "PCM bit depth", BIT_DEPTH as text)
	end if
end if
set jobs to {}
tell application id "com.figure53.QLab.5"
	repeat with candidate in chosenCues
		set kindName to q type of candidate
		if kindName is not in {"Audio", "Video"} then error "Select only Audio or Video cues."
		if MEDIA_MODE is in {"AUDIO", "VIDEO"} and MEDIA_MODE is not kindName then error "Use extraction for a different cue type."
		set end of jobs to {uniqueID of candidate, kindName, POSIX path of (file target of candidate as alias)}
	end repeat
end tell
repeat with job in jobs
	set {sourceID, kindName, sourceFile} to contents of job
	set fmt to TARGET_FORMAT
	if MEDIA_MODE is "AUTO" and kindName is "Video" and fmt is not in {"mov", "mp4", "mkv", "webm"} then set fmt to "mov"
	if MEDIA_MODE is "AUTO" and kindName is "Audio" and fmt is in {"mov", "mp4", "mkv", "webm"} then set fmt to "wav"
	set reportText to QS_LIBRARY's mediaOperation({"convert", sourceFile, rootPath, MEDIA_MODE, fmt, PREFERRED_TOOL, SAMPLE_RATE, BIT_DEPTH, kindName})
	repeat with rowText in paragraphs of reportText
		set k to offset of tab in rowText
		if k < 2 then error "Invalid media result."
		set outKind to text 1 thru (k - 1) of rowText
		set outFile to text (k + 1) thru -1 of rowText
		if not (QS_LIBRARY's isWorkspaceFrontmost(QS_CONTEXT)) then error "Workspace changed."
		tell application id "com.figure53.QLab.5" to tell QS_WORKSPACE
			set sourceCue to cue id sourceID
			if (POSIX path of (file target of sourceCue as alias)) is not sourceFile then error "Source changed."
			if MEDIA_MODE is in {"AUTO", "AUDIO", "VIDEO"} then
				set oldLabel to q name of sourceCue
				set file target of sourceCue to POSIX file outFile
				if kindName is "Audio" then
					set newLabel to my convertedLabel(oldLabel, sourceFile, outFile)
					if newLabel is not oldLabel then set q name of sourceCue to newLabel
				end if
			else
				set selected to {sourceCue}
				set wantedKind to outKind
				if outKind is "subtitle" then set wantedKind to "Memo"
				set priorIDs to uniqueID of every cue
				make type wantedKind
				set freshCue to last item of (selected as list)
				if uniqueID of freshCue is in priorIDs or q type of freshCue is not wantedKind then error "Cannot verify new cue."
				if outKind is "subtitle" then
					set notes of freshCue to outFile
					set q name of freshCue to "Subtitle • " & (do shell script "/usr/bin/basename " & quoted form of outFile)
				else
					set file target of freshCue to POSIX file outFile
				end if
			end if
		end tell
	end repeat
end repeat
QS_LIBRARY's showNotification("Media processing complete.", {uiTitle:"Media Convert"})

on pick(optionsList, caption, initial)
	if initial is not in optionsList then set initial to item 1 of optionsList
	return item 1 of (QS_LIBRARY's chooseItems(optionsList, {uiTitle:"Media Convert", uiPrompt:caption, uiItems:{initial}}))
end pick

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

on convertedLabel(oldLabel, sourceFile, outFile)
	if oldLabel is missing value or oldLabel is "" then return oldLabel
	set suffixes to {}
	repeat with filePath in {sourceFile, outFile}
		set pathText to contents of filePath
		repeat with i from (length of pathText) to 1 by -1
			if character i of pathText is "/" then return oldLabel
			if character i of pathText is "." then
				set end of suffixes to text i thru -1 of pathText
				exit repeat
			end if
		end repeat
	end repeat
	if (count suffixes) is not 2 then return oldLabel
	set oldSuffix to item 1 of suffixes
	if oldLabel does not end with oldSuffix or (length of oldLabel) ≤ (length of oldSuffix) then return oldLabel
	return (text 1 thru ((length of oldLabel) - (length of oldSuffix)) of oldLabel) & item 2 of suffixes
end convertedLabel

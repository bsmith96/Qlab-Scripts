--------------------------------------------------------------------------------
-- 📄 Script metadata
--------------------------------------------------------------------------------
property SCRIPT_VERSION : "1.10.1"
property SCRIPT_DESCRIPTION : "Trims selected audio and video cues using the first audio track with adaptive or manual thresholds."
property SEPARATE_PROCESS : false
property SCRIPT_AUTHOR : "Mic Pool (adapted by Antonio Nunes)"
property URL : "https://qlab.app/cookbook/top-and-tail/"
property QLAB_COMPATIBILITY : "5"
property REQUIRES_PERMISSIONS : "Automation (QLab)"
property DEPENDENCIES : "Applescript Utilities.scpt 1.16.0+, FFmpeg"

global EDIT_ONLY, QS_CONTEXT, QS_WORKSPACE, QS_LIBRARY
global AUTO_THRESHOLD, TRIM_START_ENABLED, TRIM_END_ENABLED, START_PAD_MS, END_PAD_MS, START_THRESHOLD_DB, END_THRESHOLD_DB
set modeUtils to my loadQLabUtilities()
set QS_LIBRARY to modeUtils
set QS_CONTEXT to modeUtils's beginExecution(5, true, false)
if QS_CONTEXT is missing value then return
set QS_WORKSPACE to item 3 of QS_CONTEXT

set {autoMode, trimHead, trimTail, leadPad, tailPad, startDB, endDB} to modeUtils's trimAudioDefaults()
try
	set autoMode to AUTO_THRESHOLD
end try
try
	set trimHead to TRIM_START_ENABLED
end try
try
	set trimTail to TRIM_END_ENABLED
end try
try
	set leadPad to START_PAD_MS
end try
try
	set tailPad to END_PAD_MS
end try
try
	set startDB to START_THRESHOLD_DB
end try
try
	set endDB to END_THRESHOLD_DB
end try
if class of autoMode is not boolean or class of trimHead is not boolean or class of trimTail is not boolean then error "Use true or false for trim options."
if not trimHead and not trimTail then return
repeat with val in {leadPad, tailPad, startDB, endDB}
	if class of (contents of val) is not in {integer, real} then error "Use numeric trim settings."
end repeat
if leadPad < 0 or tailPad < 0 then error "Margins must be non-negative."
if not autoMode and (startDB > 0 or endDB > 0 or startDB < -180 or endDB < -180) then error "Thresholds must be between -180 and 0 dBFS."
set ff to do shell script "PATH=/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin; command -v ffmpeg || { echo 'Trim Audio Silence requires FFmpeg.' >&2; exit 1; }"

tell application id "com.figure53.QLab.5" to tell QS_WORKSPACE
	set selectedCues to selected as list
	set mediaCount to 0
	repeat with pickedCue in selectedCues
		if q type of pickedCue is in {"Audio", "Video"} then set mediaCount to mediaCount + 1
	end repeat
	if mediaCount is 0 then return
	display dialog ("Analyze " & mediaCount & " audio/video cues? Lower the monitoring level first. Playback may be loud.") with title "Trim Audio Silence" buttons {"Cancel", "Analyse"} default button "Analyse" cancel button "Cancel" with icon caution
	if not (QS_LIBRARY's isWorkspaceFrontmost(QS_CONTEXT)) then return
end tell
set issues to {}
set completedCount to 0
set changedCount to 0
set ignoredCount to 0
repeat while (count selectedCues) > 0
	set pendingCues to {}
	set pendingNames to ""
	repeat with cueItem in selectedCues
		set c to contents of cueItem
		set cueLabel to "Unknown cue"
		try
			tell application id "com.figure53.QLab.5"
				set cueLabel to (q number of c as text) & " — " & (q display name of c as text)
			end tell
			set outcome to my trimCue(c, ff, autoMode, trimHead, trimTail, leadPad, tailPad, startDB, endDB)
			if outcome is "active" then
				set end of pendingCues to c
				set pendingNames to pendingNames & return & cueLabel
			else if outcome is "other" then
				set ignoredCount to ignoredCount + 1
			else
				set completedCount to completedCount + 1
				if outcome is "changed" then set changedCount to changedCount + 1
			end if
		on error msg number n
			if n is -128 then error number -128
			set end of issues to cueLabel & " — " & msg
		end try
	end repeat
	set summaryText to "Processed: " & completedCount & "   Updated: " & changedCount & "   Unchanged: " & (completedCount - changedCount)
	if ignoredCount > 0 then set summaryText to summaryText & return & "Other cue types skipped: " & ignoredCount
	repeat with issueText in issues
		set summaryText to summaryText & return & (issueText as text)
	end repeat
	if pendingCues is {} then
		if issues is not {} or ignoredCount > 0 then QS_LIBRARY's uiTrimSummary(summaryText)
		exit repeat
	end if
	set promptText to summaryText & return & return & "Running or paused (" & (count pendingCues) & "):" & pendingNames & return & return & "Playback was left untouched. Once these cues have stopped, retry only the pending cues."
	set choice to button returned of (QS_LIBRARY's uiTrimRetry(promptText))
	if choice is "Finish" then exit repeat
	set selectedCues to pendingCues
end repeat

on trimCue(c, ff, autoMode, trimHead, trimTail, leadPad, tailPad, startDB, endDB)
	tell application id "com.figure53.QLab.5"
		if q type of c is not in {"Audio", "Video"} then return "other"
		if running of c or paused of c then return "active"
		set isVideo to (q type of c is "Video")
		set src to get file target of c
		set origStart to start time of c
		set origEnd to end time of c
	end tell
	set filePath to POSIX path of src
	set {newStart, newEnd} to my trimBounds(filePath, ff, isVideo, autoMode, trimHead, trimTail, leadPad, tailPad, startDB, endDB, origStart, origEnd)
	tell application id "com.figure53.QLab.5"
		if running of c or paused of c then return "active"
		set currentFile to get file target of c
		if (POSIX path of currentFile) is not filePath or start time of c is not origStart or end time of c is not origEnd then error "Cue changed during analysis."
		if trimHead and newStart > origStart then set start time of c to newStart
		if trimTail and newEnd < origEnd then set end time of c to newEnd
	end tell
	if newStart > origStart or newEnd < origEnd then return "changed"
	return "unchanged"
end trimCue

on trimBounds(filePath, ff, isVideo, autoMode, trimHead, trimTail, leadPad, tailPad, startDB, endDB, origStart, origEnd)
	set filters to "aformat=sample_fmts=fltp:sample_rates=48000,asetnsamples=n=96:p=0,astats=metadata=1:reset=1:measure_perchannel=none:measure_overall=Peak_level+RMS_level,ametadata=mode=print:file=-"
	if isVideo then set filters to "aresample=first_pts=0," & filters
	set parser to "# 2 ms frames. Peak across channels, RMS distribution for the noise estimate.
function db(s) {return s==\"-inf\" ? -300 : s+0}
function min(a,b){return a<b?a:b}
function max(a,b){return a>b?a:b}
BEGIN {n=0;top=-300; loud=-300; first=-1; last=-1}
/Overall.Peak_level=/ {p=db($2); top=max(top,p); peak[n]=p}
/Overall.RMS_level=/ {r=db($2); loud=max(loud,r); hist[int(r+300)]++; n++}
END {
 if(!n || top<=-290){print \"silent\";exit}
 if(autoMode){
  for(k=0;k<=400;k++){acc+=hist[k];if(acc>=n*0.1)break}
  floorDB=k-300
  # Limit the influence of isolated peaks and of a loud lower decile.
  sustained=-300
  for(i=2;i<n;i++) sustained=max(sustained,min(peak[i],min(peak[i-1],peak[i-2])))
  ref=min(top,min(loud+12,sustained+6))
  noise=max(-300,min(floorDB+10,ref-37))
  startDB=max(ref-40,noise)
  endDB=max(ref-45,noise-5)
 }else{startDB/=1000;endDB/=1000}
 # Require 3 active windows within 10 ms. Locate the outermost active frame.
 for(i=0;i<n;i++){
  if(first<0 && peak[i]>=startDB){
   hits=0
   for(j=i;j<min(n,i+5);j++) if(peak[j]>=startDB)hits++
   if(hits>=3)first=i
  }
  if(peak[i]>=endDB){
   hits=0
   for(j=i;j>=max(0,i-4);j--) if(peak[j]>=endDB)hits++
   if(hits>=3)last=i
  }
 }
 if((headOn && first<0)||(tailOn && last<0)){print \"silent\";exit}
 printf \"%.0f %.0f\",max(0,first)*2,(last+1)*2
}
"
	set opts to " -v autoMode=" & (autoMode as integer) & " -v headOn=" & (trimHead as integer) & " -v tailOn=" & (trimTail as integer) & " -v startDB=" & (round (startDB * 1000)) & " -v endDB=" & (round (endDB * 1000))
	set cmd to "set -o pipefail; export LC_ALL=C; " & quoted form of ff & " -nostdin -v error -xerror -i " & quoted form of filePath & " -map 0:a:0 -af " & quoted form of filters & " -f null - | /usr/bin/awk -F= " & opts & " " & quoted form of parser
	set resultText to do shell script cmd
	if resultText is "silent" then error "No sustained signal detected in " & filePath
	set edges to my splitPair(resultText)
	set newStart to origStart
	set newEnd to origEnd
	if trimHead then
		set candidate to ((item 1 of edges as real) - leadPad) / 1000
		if candidate > origStart then set newStart to candidate
	end if
	if trimTail then
		set candidate to ((item 2 of edges as real) + tailPad) / 1000
		if candidate < origEnd then set newEnd to candidate
	end if
	if newStart ≥ newEnd then error "No usable audio inside the current trim."
	return {newStart, newEnd}
end trimBounds

on splitPair(t)
	set i to offset of space in t
	if i < 2 then error "Invalid audio analysis result."
	return {text 1 thru (i - 1) of t, text (i + 1) thru -1 of t}
end splitPair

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

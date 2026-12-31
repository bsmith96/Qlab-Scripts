property SCRIPT_ID : "qlab.tools.cue-expiration-control"
property SCRIPT_VERSION : "1.0.0"
property SCRIPT_DESCRIPTION : "Checks or stops the expiration monitor for the selected workspace."
property SEPARATE_PROCESS : true
property SCRIPT_AUTHOR : "Antonio Nunes"
property URL : "https://github.com/antoniondc/Qlab-Scripts/wiki/Cue-Expiration"
property QLAB_COMPATIBILITY : "4.7+"
property REQUIRES_PERMISSIONS : "Automation (QLab)"
property DEPENDENCIES : "Applescript Utilities.scpt 1.23.0+, exp-engine.pl"

global EXP_ACTION, EXP_RESULT, SHOW_NOTIFICATIONS, QS_LINK_LIBRARY
set op to EXP_ACTION
if op is not in {"status", "stop"} then error "Unknown Cue Expiration action."
set utils to QS_LINK_LIBRARY
set ctx to utils's beginAction(4, true, false, "Tools:Cue Expiration Control.scpt")
if ctx is missing value then return
set wsKey to item 2 of ctx
set enginePath to POSIX path of (utils's libraryFile("Tools:exp-engine.pl"))
tell application id "com.figure53.QLab.4"
	if (count workspaces) is not 1 then error "Open exactly one workspace."
	if (unique id of first workspace) is not wsKey then error "Workspace changed."
end tell
set msg to do shell script ("/usr/bin/perl " & quoted form of enginePath & " " & quoted form of op & " " & quoted form of wsKey)
set notifyUser to true
try
	set notifyUser to SHOW_NOTIFICATIONS
end try
if notifyUser then display notification msg with title "Cue Expiration"
set EXP_RESULT to msg
return msg

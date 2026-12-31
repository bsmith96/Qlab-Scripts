#!/bin/bash
# Exercise version binding without sending Apple events to a live workspace.
set -eu
cd "$(dirname "$0")/.."
{
cat <<'AS'
property autoDetect : true
property pendingWorkspaceID : ""
property workspaceAppID : ""
property availableApps : {"com.figure53.QLab.4"}
property syncProcess : true
on effectiveMajor()
 return "5"
end effectiveMajor
on workspaceRunning(appID)
 return appID is in availableApps
end workspaceRunning
AS
iconv -f UTF-16 -t UTF-8 "QLab Advanced Scripts Manager.applescript" | sed -n '/^on bindWorkspaceApp()/,/^end workspaceBackupName/p; /^on desiredProcess(/,/^end desiredProcess/p'
cat <<'AS'
my bindWorkspaceApp()
if workspaceAppID is not "com.figure53.QLab.4" or my workspaceBackupName() is not "/workspace-before.qlab4" then error "QLab 4"
if my desiredProcess("", "", true) is not missing value then error "Inspector"
set availableApps to {"com.figure53.QLab.4", "com.figure53.QLab.5"}
try
 my bindWorkspaceApp()
 error "Ambiguous selection"
on error msg
 if msg does not start with "Both QLab" then error msg
end try
set autoDetect to false
set pendingWorkspaceID to "original"
try
 my bindWorkspaceApp()
 error "Cross-version update"
on error msg
 if msg does not start with "QLab version changed" then error msg
end try
set pendingWorkspaceID to ""
my bindWorkspaceApp()
if workspaceAppID is not "com.figure53.QLab.5" or my workspaceBackupName() is not "/workspace-before.qlab5" then error "QLab 5"
return "Workspace binding OK"
AS
} | osascript -

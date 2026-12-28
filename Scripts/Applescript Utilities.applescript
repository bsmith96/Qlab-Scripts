use framework "Foundation"
use framework "AppKit"
use framework "CoreGraphics"
use scripting additions

--------------------------------------------------------------------------------
-- 📄 Script metadata
--------------------------------------------------------------------------------
property SCRIPT_VERSION : "1.23.0"
property SCRIPT_DESCRIPTION : "Provides shared configuration, QLab version detection, metadata parsing and cue utilities."
property SEPARATE_PROCESS : false
property SCRIPT_AUTHOR : "Ben Smith (improved by Antonio Nunes)"
property URL : "https://github.com/antoniondc/Qlab-Scripts"
property QLAB_COMPATIBILITY : "4, 5"
property REQUIRES_PERMISSIONS : "Automation (QLab)"
property DEPENDENCIES : ""

-- 1.9.4  Cover queued copies after dialogs, cancellation and long-running Recalls.
-- 1.9.3  Shared multi-workspace dispatch for Recall, direct and inline scripts.
-- 1.9.2  One Add Cue dispatch per keyboard event across open workspaces.
-- 1.9.0  Scoped execution and linked callers; use the matching V4 or V5 package.
-- 1.8.0  Workspace identity, origin validation and execution policies.
-- 1.7.0  Selective defaults, version checks, dependency lookup and metadata parsing.
-- 1.6.1  Safe text delimiters and batched cue notes.
-- 1.6.0  Edit-only guard.
-- 1.5.1  Show Selection defaults.

-- 🌐 QLab Global Variables (auto-initialized by handler)
--------------------------------------------------------------------------------
global APPEND_TARGET_TO_NAME, USE_DIRECT_SELECTION_TARGET, TARGET_LIST_NAME, CUE_TYPE, RESTORE_ORIGINAL_LIST, SKIP_IF_LIST_EXISTS

global CREATE_LIST_IF_MISSING, ADD_CUE_POPUP, SHOW_NOTIFICATIONS, SKIP_IF_DISARMED

global FADE_CURVE, FADE_DOMAIN, FADE_INTENSITY, FADE_TEMPLATE_GROUP
global FADE_DURATION, FADE_MODE, FADE_STOP_TARGET, FADE_POPUP

global FORBIDDEN_EXTENSIONS, NORMALIZE_TO_LOWER, REMOVE_DOUBLE_SPACES, REMOVE_LEADING_NUMBERS, ADD_PREFIX_SUFFIX, APPLY_TO

global LEVEL_SCOPE, PATCH_NAME
global GROUP_POPUP
global RETARGET_MODE, RETARGET_SCOPE
global SHOW_MODE_CHECK
global TARGET_CUE_NUMBER, AUTO_START, PLAY_COUNT, FORCE_INFINITE_LOOP
global GROUP_CUE_NUMBER, OVERLAP_SECONDS, SHUFFLE_ENABLED, AUTO_START_GROUP, AVOID_SAME_ORDER
global SHOW_NOTIFICATION, LOG_DETAILS
global LOOP_INFINITE, RATE_VALUE, PRESERVE_PITCH, USE_INTEGRATED_FADE, LOCK_FADE_TO_START_END
global REFERENCE_LEVEL

global LEVEL_MATRIX_LIST, LEVEL_DB, RELATIVE_MODE, LEVEL_POPUP

global USER_CUE_LIST_INDEX, PRESERVE_PLAYHEAD

global CUE_PROPERTY, MULTITOGGLE_POPUP, MULTITOGGLE_EXACT_MATCH, MULTITOGGLE_SCOPE_SELECTED_ONLY

global DEFAULT_INCREMENT, PREFIX_POPUP, SUFFIX_POPUP, INCREMENT_POPUP, USE_GROUP_SUFFIX

global STORED_SELECTION, ORIGINAL_CUE_LIST_NAME, SET_CUE_ARMED, SET_CUE_CONTINUE, SET_CUE_AUTOLOAD, SET_CUE_FLAGGED

global EXTENDED_COLORS, COLOR_NAME

global TARGET_FORMAT, BIT_DEPTH, SAMPLE_RATE, PREFERRED_TOOL, MEDIA_MODE, MEDIA_POPUP

global AUTO_CONVERT_AUDIO

global USER_APP, USER_MODE, ACTION_TO_PERFORM, FADE_TIME, FADE_TARGET_VOLUME, FADE_SOURCE_VOLUME, SPOTIFY_ARG, SEARCH_TERM, PLAYLIST_NAME, VOLUME_PERCENT, ENABLE_EQ, SHUFFLE_PLAYLIST, REPEAT_PLAYLIST, SET_VOLUME

global NAVCUES_POPUP, USER_PRESELECT_CUE, USER_DIRECTION, USER_CUE_MODE, USER_OUTPUT_COLUMN, USER_THRESH, USER_INCLUDE_INDIRECT_MEDIA

global SOUNDCHECK_MODE, LINE_CHECK_POPUP, FOLLOW_WAIT

global HEADING_POSITION, MEMO_AUTO_CONTINUE, SECTION_NAME

global ROUTING_MODE, AUTO_ADAPT_ROUTING, MONO_ROUTING_MODE, PRESERVE_INPUT_LEVELS, COPY_GANGS
global TEMPLATE_GROUP_NAME, TEMPLATE_POPUP
global STARTUP_MODE, STARTUP_QNUMBER, STARTUP_CONFIG_NUMBER, STARTUP_LIST_NAME, STARTUP_INTERVAL, STARTUP_SHOW_ERRORS
global FOCUS_DIALOGS
global SHOW_SEL_MODE, RUN_MODE_DEFAULT, SHOW_CUE_INPUT_MODE, SHOW_EXCLUDED_LISTS


--------------------------------------------------------------------------------
-- 🏁 Global auto-initializer
--------------------------------------------------------------------------------
global EDIT_ONLY

-- Preserve an explicit Recall override, including false.
-- Execution policy. The pending context is consumed once by a linked script.
global QS_LINK_LIBRARY, QS_CONTEXT, WORKSPACE_DEFAULTS, EXECUTION_POLICY, QS_PENDING, ORIGIN_WORKSPACE_ID, SCRIPT_LANG, ORIGINAL_CUE_LIST_ID

on initEditOnly()
	try
		get EDIT_ONLY
	on error
		set EDIT_ONLY to false
	end try
end initEditOnly

on executionPolicy()
	my initEditOnly()
	try
		set ruleName to EXECUTION_POLICY
	on error
		set ruleName to "INHERIT"
	end try
	if ruleName is "INHERIT" then
		if EDIT_ONLY then return "EDIT_ONLY"
		return "ALWAYS"
	end if
	if ruleName is not in {"EDIT_ONLY", "SHOW_ONLY", "ALWAYS"} then error "Invalid execution policy"
	return ruleName
end executionPolicy

-- Keep the origin fixed while linked actions load their dependencies.
property libraryMajor : missing value

on qlabIdentifier(majorVersion)
	if majorVersion is not missing value then return "com.figure53.QLab." & majorVersion
	set candidates to {"com.figure53.QLab.4", "com.figure53.QLab.5"}
	set activeIDs to {}
	repeat with candidate in candidates
		set appID to candidate as text
		try
			if application id appID is running then set end of activeIDs to appID
		end try
	end repeat
	if (count activeIDs) = 1 then return item 1 of activeIDs
	if activeIDs is {} then error "Open QLab 4 or 5 before running a Recall."
	-- A Script Cue can run in QLab itself or in a separate process.
	set hostPID to current application's NSProcessInfo's processInfo()'s processIdentifier() as integer
	repeat 8 times
		if hostPID < 2 then exit repeat
		set hostApp to current application's NSRunningApplication's runningApplicationWithProcessIdentifier:hostPID
		if hostApp is not missing value then
			set hostID to hostApp's bundleIdentifier()
			if hostID is not missing value and (hostID as text) is in activeIDs then return hostID as text
		end if
		try
			set hostPID to (do shell script "/bin/ps -o ppid= -p " & hostPID) as integer
		on error
			exit repeat
		end try
	end repeat
	error "Cannot determine the originating QLab version. Run the Recall in-process or close the other version."
end qlabIdentifier

on getWorkspaceByID(appID, wsID)
	if wsID is missing value or wsID is "" then error "Workspace ID required"
	using terms from application "QLab"
		tell application id appID
			set candidates to every workspace whose unique id is wsID
			if (count candidates) is not 1 then error "Workspace unavailable or ambiguous"
			return item 1 of candidates
		end tell
	end using terms from
end getWorkspaceByID

on validateExecutionOrigin(ctx, expectedID)
	if expectedID is missing value then return true
	return (item 2 of ctx) is expectedID
end validateExecutionOrigin

on getWorkspaceContext(majorVersion)
	set appID to my qlabIdentifier(majorVersion)
	using terms from application "QLab"
		tell application id appID to set wsID to unique id of front workspace
	end using terms from
	set ctx to {appID, wsID, my getWorkspaceByID(appID, wsID)}
	try
		set expectedID to ORIGIN_WORKSPACE_ID
	on error
		set expectedID to missing value
	end try
	if not my validateExecutionOrigin(ctx, expectedID) then error "Inactive workspace"
	return ctx
end getWorkspaceContext

on validateWorkspaceContext(ctx)
	try
		set appID to item 1 of ctx
		set wsRef to item 3 of ctx
		using terms from application "QLab"
			tell application id appID to set actualID to unique id of wsRef
		end using terms from
		return actualID is (item 2 of ctx)
	on error
		return false
	end try
end validateWorkspaceContext

on isWorkspaceFrontmost(ctx)
	set appID to item 1 of ctx
	using terms from application "QLab"
		tell application id appID
			if not frontmost then return false
			set actualID to unique id of front workspace
		end tell
	end using terms from
	return actualID is (item 2 of ctx)
end isWorkspaceFrontmost

on evaluatePolicy(ctx, ruleName)
	if ruleName is "ALWAYS" then return {true, ""}
	set appID to item 1 of ctx
	set wsRef to item 3 of ctx
	using terms from application "QLab"
		tell application id appID to set inShow to show mode of wsRef
	end using terms from
	if ruleName is "EDIT_ONLY" and inShow then return {false, "SHOW_MODE"}
	if ruleName is "SHOW_ONLY" and not inShow then return {false, "EDIT_MODE"}
	return {true, ""}
end evaluatePolicy

-- Keep the existing ABI for installed scripts, including legacy .scpt loaders.
on beginExecution(majorVersion, needsWorkspace, modeSwitch)
	return my beginAction(majorVersion, needsWorkspace, modeSwitch, "direct")
end beginExecution

on beginAction(majorVersion, needsWorkspace, modeSwitch, actionKey)
	set libraryMajor to majorVersion
	try
		set ctx to QS_PENDING
	on error
		set ctx to missing value
	end try
	set QS_PENDING to missing value
	set ruleName to my executionPolicy()
	if modeSwitch then set ruleName to "ALWAYS"
	if ctx is missing value then
		if not needsWorkspace and ruleName is "ALWAYS" then
			set appID to my qlabIdentifier(majorVersion)
			using terms from application "QLab"
				if not (application id appID is running) then return {missing value, missing value, missing value}
				tell application id appID to set openCount to count workspaces
			end using terms from
			if openCount < 2 then return {missing value, missing value, missing value}
		end if
		set ctx to my getWorkspaceContext(majorVersion)
		if not my acceptDispatch(ctx, actionKey) then return missing value
	else
		-- runRecall already claimed this event. Nested runLinked calls inherit it.
		if majorVersion is not missing value and (item 1 of ctx) is not my qlabIdentifier(majorVersion) then error "QLab version mismatch"
		if not my validateWorkspaceContext(ctx) then error "Workspace closed"
	end if
	if not (item 1 of my evaluatePolicy(ctx, ruleName)) then return missing value
	return ctx
end beginAction

on canRun()
	return my canRunForVersion(missing value)
end canRun

on canRunForVersion(majorVersion)
	try
		set ruleName to my executionPolicy()
		if ruleName is "ALWAYS" then return true
		return item 1 of my evaluatePolicy(my getWorkspaceContext(majorVersion), ruleName)
	on error
		return false
	end try
end canRunForVersion

-- Dependency lookup: user installation takes precedence.
on libraryFile(relativeSubPath)
	set v to libraryMajor
	if v is missing value then set v to last character of (my qlabIdentifier(missing value))
	return my versionedLibraryFile(relativeSubPath, v)
end libraryFile

on versionedLibraryFile(relativeSubPath, v)
	if relativeSubPath is "" or relativeSubPath starts with ":" or relativeSubPath contains "::" or relativeSubPath contains "/" then error "Invalid library path"
	if relativeSubPath starts with "V4:" or relativeSubPath starts with "V5:" then error "Use a version-neutral library path."
	set roots to {path to library folder from user domain, path to library folder from local domain}
	repeat with rootFolder in roots
		set basePath to (rootFolder as text) & "Script Libraries:Qlab:"
		if (v as text) is in {"4", "5"} then
			set fm to current application's NSFileManager's defaultManager()
			set posixBase to (POSIX path of (contents of rootFolder)) & "Script Libraries/Qlab/"
			if ((fm's fileExistsAtPath:(posixBase & "V4")) as boolean) or ((fm's fileExistsAtPath:(posixBase & "V5")) as boolean) then
				try
					return (basePath & "V" & v & ":" & relativeSubPath) as alias
				on error
					error "Missing QLab " & v & " script: " & relativeSubPath & ". Install this version in Manager."
				end try
			end if
		end if
	end repeat
	-- Flat installations remain usable until the first versioned install.
	repeat with rootFolder in roots
		try
			return ((rootFolder as text) & "Script Libraries:Qlab:" & relativeSubPath) as alias
		end try
	end repeat
	error "Missing library: " & relativeSubPath
end versionedLibraryFile

on getScriptFromLibrary(relativeSubPath)
	return load script (my libraryFile(relativeSubPath))
end getScriptFromLibrary

on validateDependencies(requiredPaths)
	set absent to {}
	repeat with rel in requiredPaths
		try
			my libraryFile(contents of rel)
		on error
			set end of absent to contents of rel
		end try
	end repeat
	return absent
end validateDependencies

on getLibraryVersion()
	return SCRIPT_VERSION
end getLibraryVersion

on compareVersions(leftVersion, rightVersion)
	set aa to my splitString(leftVersion, ".")
	set bb to my splitString(rightVersion, ".")
	repeat while (count aa) < (count bb)
		set end of aa to 0
	end repeat
	repeat while (count bb) < (count aa)
		set end of bb to 0
	end repeat
	repeat with idx from 1 to count aa
		set av to (item idx of aa) as integer
		set bv to (item idx of bb) as integer
		if av < bv then return -1
		if av > bv then return 1
	end repeat
	return 0
end compareVersions

on requireLibraryVersion(requiredVersion)
	if my compareVersions(SCRIPT_VERSION, requiredVersion) < 0 then error "Utilities " & requiredVersion & " required"
	return true
end requireLibraryVersion

on runLinked(targetScript, ctx)
	set previousContext to missing value
	set previousLibrary to missing value
	try
		set previousContext to QS_PENDING
	end try
	try
		set previousLibrary to QS_LINK_LIBRARY
	end try
	set QS_PENDING to ctx
	set QS_LINK_LIBRARY to me
	try
		run targetScript
	on error msg number n
		set QS_PENDING to previousContext
		set QS_LINK_LIBRARY to previousLibrary
		error msg number n
	end try
	set QS_PENDING to previousContext
	set QS_LINK_LIBRARY to previousLibrary
end runLinked

-- QLab can dispatch one hotkey to several open copies of the same Cart.
-- Separate QLab processes and in-process Script Cues must share one cache.
-- Only event counters are used. No key codes or typed text are collected.
on dispatchStamp()
	set keySerial to current application's CGEventSourceCounterForEventType(0, 10) as text
	set clickSerial to current application's CGEventSourceCounterForEventType(0, 1) as text
	return keySerial & "-" & clickSerial
end dispatchStamp

on dispatchFolder()
	return POSIX path of (path to library folder from user domain) & "Caches/QLabScripts.Dispatch/"
end dispatchFolder

-- Serialize the read/modify/write across processes. Keep one small record per
-- action. A changed input counter admits a new press immediately. A short
-- expiry permits non-keyboard calls when neither counter changes.
on dispatchRecord(actionKey, stamp, phaseName)
	set folderPath to my dispatchFolder()
	set fm to current application's NSFileManager's defaultManager()
	set {madeRoot, rootError} to fm's createDirectoryAtPath:folderPath withIntermediateDirectories:true attributes:(missing value) |error|:(reference)
	if not madeRoot then error "Dispatch cache unavailable"
	set keyText to current application's NSString's stringWithString:(actionKey as text)
	set suffixText to (keyText's stringByReplacingOccurrencesOfString:"/" withString:"_") as text
	set recordPath to folderPath & "action-" & suffixText
	set helper to "use strict;
use Fcntl qw(:DEFAULT :flock);
use Time::HiRes qw(time);
my ($path,$stamp,$phase) = @ARGV;
sysopen(my $fh,$path,O_RDWR|O_CREAT|O_NOFOLLOW,0600) or die $!;
flock($fh,LOCK_EX) or die $!;
my ($last,$at,$state) = split / /, (scalar(<$fh>) // '');
my $now = time();
my $window = (($state // '') eq 'running') ? 120 : 0.75;
if ($phase ne 'finish' && defined($at) && $last eq $stamp && abs($now-$at) < $window) {
    print 'duplicate';
    exit;
}
seek($fh,0,0) or die $!;
truncate($fh,0) or die $!;
print $fh $stamp,' ',$now,' ',$phase or die $!;
close($fh) or die $!;
print 'accepted';"
	set answerText to do shell script "/usr/bin/perl -e " & quoted form of helper & " -- " & quoted form of recordPath & " " & quoted form of (stamp as text) & " " & quoted form of phaseName
	return answerText is "accepted"
end dispatchRecord

on claimKeyPress(pressID, actionKey)
	return my dispatchRecord(actionKey, pressID, "begin")
end claimKeyPress

on multipleWorkspaces(ctx)
	set appID to item 1 of ctx
	using terms from application "QLab"
		tell application id appID to set wsIDs to get unique id of every workspace
	end using terms from
	return (count wsIDs) > 1
end multipleWorkspaces

on acceptDispatch(ctx, actionKey)
	if not my multipleWorkspaces(ctx) then return true
	if not my isWorkspaceFrontmost(ctx) then return false
	return my claimKeyPress(my dispatchStamp(), actionKey)
end acceptDispatch

-- A modal dialog may consume Return or a click before QLab runs the queued
-- copy. Record the final counters, even on cancellation, without masking errors.
on finishDispatch(actionKey)
	try
		my dispatchRecord(actionKey, my dispatchStamp(), "finish")
	on error why
		log why
	end try
end finishDispatch

-- A bound cue may belong to a background workspace. Never fall back on lookup failure.
on runRecallForWorkspace(relativeSubPath, majorVersion, wsID)
	if wsID is "" or wsID is missing value then return my runRecall(relativeSubPath)
	set appID to my qlabIdentifier(majorVersion)
	set wsRef to my getWorkspaceByID(appID, wsID)
	set ctx to {appID, wsID, wsRef}
	set libraryMajor to majorVersion
	set targetScript to my getScriptFromLibrary(relativeSubPath)
	if not my validateWorkspaceContext(ctx) then error "Workspace closed"
	return my runLinked(targetScript, ctx)
end runRecallForWorkspace

on runRecallForVersion(relativeSubPath, majorVersion, toolName)
	if my qlabIdentifier(missing value) is not my qlabIdentifier(majorVersion) then error toolName & " requires QLab " & majorVersion & "."
	return my runRecall(relativeSubPath)
end runRecallForVersion

on runRecallWithAlert(relativeSubPath, toolName)
	try
		return my runRecall(relativeSubPath)
	on error errMsg number errNum
		if errNum is not -128 then my showAlert(toolName & " - Recall", {uiDetail:errMsg})
	end try
end runRecallWithAlert

on runRecall(relativeSubPath)
	if relativeSubPath is "Cue:Inspector:Audio Level:Audio Convert.scpt" then set relativeSubPath to "Cue:Inspector:Audio Level:Media Convert.scpt"
	if relativeSubPath is "Cue:Inspector:Audio Level:Route cues to template.scpt" then set relativeSubPath to "Cue:Inspector:Audio Level:Apply Cue Template.scpt"
	set ctx to my getWorkspaceContext(missing value)
	set libraryMajor to last character of (item 1 of ctx)
	set guarded to my multipleWorkspaces(ctx)
	if guarded then
		if not my isWorkspaceFrontmost(ctx) then
			if relativeSubPath is not "Cue:Add Cue.scpt" then return
			-- A transient focus change must not redirect the action to another workspace.
			delay 0.08
			if not my isWorkspaceFrontmost(ctx) then
				log "[Add Cue] Inactive QLab or workspace changed."
				return
			end if
		end if
		if not my dispatchRecord(relativeSubPath, my dispatchStamp(), "running") then
			log "[Recall] Duplicate trigger ignored: " & relativeSubPath
			return
		end if
	end if
	try
		if relativeSubPath is "Cue:Add Cue.scpt" then log "[Add Cue] Loading for QLab " & libraryMajor
		set targetScript to my getScriptFromLibrary(relativeSubPath)
		if not my validateWorkspaceContext(ctx) then error "Workspace closed"
		if guarded and not my isWorkspaceFrontmost(ctx) then error number -128
		my runLinked(targetScript, ctx)
	on error msg number n
		if guarded then my finishDispatch(relativeSubPath)
		if n is -128 then return
		if relativeSubPath is "Cue:Add Cue.scpt" then log "[Add Cue] " & msg & " (" & n & ")"
		error msg number n
	end try
	if guarded then my finishDispatch(relativeSubPath)
end runRecall

-- Optional typed profile: {workspace ID, {{key, value}, ...}}.
-- Do not search all cues or interpret memo text as executable AppleScript.
on workspaceDefault(fieldName, fallbackValue)
	try
		set profileData to WORKSPACE_DEFAULTS
		if item 1 of profileData is not item 2 of QS_CONTEXT then return fallbackValue
	on error
		return fallbackValue
	end try
	set supplied to my valueForNoteKey(item 2 of profileData, fieldName)
	if supplied is missing value then return fallbackValue
	if class of supplied is class of fallbackValue then return supplied
	if (class of supplied is integer or class of supplied is real) and (class of fallbackValue is integer or class of fallbackValue is real) then return supplied
	if fieldName is "FADE_INTENSITY" and (class of supplied is integer or class of supplied is real) then return supplied
	if fieldName is "FOLLOW_WAIT" and supplied is "" then return supplied
	error "Invalid workspace default for " & fieldName
end workspaceDefault

-- Compatibility entry point for existing callers.
on initStartupConfig()
	try
		set STARTUP_MODE to STARTUP_MODE
	on error
		set STARTUP_MODE to my workspaceDefault("STARTUP_MODE", "RUN")
	end try
	try
		set STARTUP_QNUMBER to STARTUP_QNUMBER
	on error
		set STARTUP_QNUMBER to my workspaceDefault("STARTUP_QNUMBER", "Startup Scripts")
	end try
	try
		set STARTUP_CONFIG_NUMBER to STARTUP_CONFIG_NUMBER
	on error
		set STARTUP_CONFIG_NUMBER to my workspaceDefault("STARTUP_CONFIG_NUMBER", "Startup Scripts|Config")
	end try
	-- TARGET_LIST_NAME is the public Startup setting; keep the legacy name as a private effective value.
	-- Do not set TARGET_LIST_NAME here: initGlobals also serves other actions.
	try
		set STARTUP_LIST_NAME to TARGET_LIST_NAME
	on error
		try
			set STARTUP_LIST_NAME to STARTUP_LIST_NAME
		on error
			set STARTUP_LIST_NAME to my workspaceDefault("TARGET_LIST_NAME", my workspaceDefault("STARTUP_LIST_NAME", "Script Files"))
		end try
	end try
	try
		set STARTUP_INTERVAL to STARTUP_INTERVAL
	on error
		set STARTUP_INTERVAL to my workspaceDefault("STARTUP_INTERVAL", 0.2)
	end try
	try
		set STARTUP_SHOW_ERRORS to STARTUP_SHOW_ERRORS
	on error
		set STARTUP_SHOW_ERRORS to my workspaceDefault("STARTUP_SHOW_ERRORS", true)
	end try
end initStartupConfig

on initGlobals()
	my initStartupConfig()
	my initEditOnly()
	my initShowSelectionConfig()
	my initCueConfig()
	my initFadeConfig()
	my initNamingConfig()
	my initLevelConfig()
	my initCueListConfig()
	my initToggleConfig()
	my initRenumberConfig()
	my initColorConfig()
	my initAudioConfig()
	my initMediaConfig()
	my initNavigationConfig()
	my initLineCheckConfig()
	my initHeadingConfig()
	my initTemplateConfig()
end initGlobals

on initShowSelectionConfig()
	try
		set SHOW_SEL_MODE to SHOW_SEL_MODE
	on error
		set SHOW_SEL_MODE to my workspaceDefault("SHOW_SEL_MODE", "B")
	end try
	try
		set RUN_MODE_DEFAULT to RUN_MODE_DEFAULT
	on error
		set RUN_MODE_DEFAULT to my workspaceDefault("RUN_MODE_DEFAULT", "PROMPT")
	end try
	try
		get SHOW_CUE_INPUT_MODE
	on error
		set SHOW_CUE_INPUT_MODE to my workspaceDefault("SHOW_CUE_INPUT_MODE", "PROMPT")
	end try
	try
		get SHOW_EXCLUDED_LISTS
	on error
		set SHOW_EXCLUDED_LISTS to my workspaceDefault("SHOW_EXCLUDED_LISTS", {"Script Cart", "Script File", "Script Files", "Cut List"})
	end try
end initShowSelectionConfig

on initNotifications()
	try
		get SHOW_NOTIFICATIONS
	on error
		set SHOW_NOTIFICATIONS to my workspaceDefault("SHOW_NOTIFICATIONS", true)
	end try
end initNotifications

on initCueConfig()
	try
		get GROUP_POPUP
	on error
		set GROUP_POPUP to my workspaceDefault("GROUP_POPUP", false)
	end try
	my initNotifications()
	try
		get SKIP_IF_DISARMED
	on error
		set SKIP_IF_DISARMED to my workspaceDefault("SKIP_IF_DISARMED", false)
	end try
	try
		set APPEND_TARGET_TO_NAME to APPEND_TARGET_TO_NAME
	on error
		set APPEND_TARGET_TO_NAME to my workspaceDefault("APPEND_TARGET_TO_NAME", false)
	end try
	try
		set USE_DIRECT_SELECTION_TARGET to USE_DIRECT_SELECTION_TARGET
	on error
		set USE_DIRECT_SELECTION_TARGET to my workspaceDefault("USE_DIRECT_SELECTION_TARGET", false)
	end try
	try
		set TARGET_LIST_NAME to TARGET_LIST_NAME
	on error
		set TARGET_LIST_NAME to my workspaceDefault("TARGET_LIST_NAME", "Cue List")
	end try
	try
		set CUE_TYPE to CUE_TYPE
	on error
		set CUE_TYPE to my workspaceDefault("CUE_TYPE", "start")
	end try
	try
		set CREATE_LIST_IF_MISSING to CREATE_LIST_IF_MISSING
	on error
		set CREATE_LIST_IF_MISSING to my workspaceDefault("CREATE_LIST_IF_MISSING", true)
	end try
	try
		set ADD_CUE_POPUP to ADD_CUE_POPUP
	on error
		set ADD_CUE_POPUP to my workspaceDefault("ADD_CUE_POPUP", false)
	end try
	try
		set RESTORE_ORIGINAL_LIST to RESTORE_ORIGINAL_LIST
	on error
		set RESTORE_ORIGINAL_LIST to my workspaceDefault("RESTORE_ORIGINAL_LIST", true)
	end try
	try
		set SET_CUE_ARMED to SET_CUE_ARMED
	on error
		set SET_CUE_ARMED to my workspaceDefault("SET_CUE_ARMED", true)
	end try
	try
		set SET_CUE_AUTOLOAD to SET_CUE_AUTOLOAD
	on error
		set SET_CUE_AUTOLOAD to my workspaceDefault("SET_CUE_AUTOLOAD", false)
	end try
	try
		set SET_CUE_FLAGGED to SET_CUE_FLAGGED
	on error
		set SET_CUE_FLAGGED to my workspaceDefault("SET_CUE_FLAGGED", false)
	end try
	try
		set SET_CUE_CONTINUE to SET_CUE_CONTINUE
	on error
		set SET_CUE_CONTINUE to my workspaceDefault("SET_CUE_CONTINUE", "do_not_continue")
	end try
	try
		set STORED_SELECTION to STORED_SELECTION
	on error
		set STORED_SELECTION to ""
	end try
	try
		set SKIP_IF_LIST_EXISTS to SKIP_IF_LIST_EXISTS
	on error
		set SKIP_IF_LIST_EXISTS to my workspaceDefault("SKIP_IF_LIST_EXISTS", true)
	end try
end initCueConfig

on initFadeConfig()
	try
		set FADE_DURATION to FADE_DURATION
	on error
		set FADE_DURATION to my workspaceDefault("FADE_DURATION", 6)
	end try
	try
		set FADE_MODE to FADE_MODE
	on error
		set FADE_MODE to my workspaceDefault("FADE_MODE", "absolute")
	end try
	try
		set FADE_STOP_TARGET to FADE_STOP_TARGET
	on error
		set FADE_STOP_TARGET to my workspaceDefault("FADE_STOP_TARGET", false)
	end try
	try
		set FADE_POPUP to FADE_POPUP
	on error
		set FADE_POPUP to my workspaceDefault("FADE_POPUP", false)
	end try
	try
		set FADE_CURVE to FADE_CURVE
	on error
		set FADE_CURVE to my workspaceDefault("FADE_CURVE", "")
	end try
	try
		set FADE_TEMPLATE_GROUP to FADE_TEMPLATE_GROUP
	on error
		set FADE_TEMPLATE_GROUP to my workspaceDefault("FADE_TEMPLATE_GROUP", "Fade Curvas")
	end try
	try
		set FADE_DOMAIN to FADE_DOMAIN
	on error
		set FADE_DOMAIN to my workspaceDefault("FADE_DOMAIN", "")
	end try
	try
		set FADE_INTENSITY to FADE_INTENSITY
	on error
		set FADE_INTENSITY to my workspaceDefault("FADE_INTENSITY", missing value)
	end try
end initFadeConfig

on initNamingConfig()
	my initNamingFor("q number")
end initNamingConfig

on initNamingFor(defaultField)
	try
		set FORBIDDEN_EXTENSIONS to FORBIDDEN_EXTENSIONS
	on error
		set FORBIDDEN_EXTENSIONS to my workspaceDefault("FORBIDDEN_EXTENSIONS", {".aaf", ".mp3", ".wav", ".mp4", ".mov"})
	end try
	try
		set NORMALIZE_TO_LOWER to NORMALIZE_TO_LOWER
	on error
		set NORMALIZE_TO_LOWER to my workspaceDefault("NORMALIZE_TO_LOWER", true)
	end try
	try
		set REMOVE_DOUBLE_SPACES to REMOVE_DOUBLE_SPACES
	on error
		set REMOVE_DOUBLE_SPACES to my workspaceDefault("REMOVE_DOUBLE_SPACES", true)
	end try
	try
		set REMOVE_LEADING_NUMBERS to REMOVE_LEADING_NUMBERS
	on error
		set REMOVE_LEADING_NUMBERS to my workspaceDefault("REMOVE_LEADING_NUMBERS", true)
	end try
	try
		set ADD_PREFIX_SUFFIX to ADD_PREFIX_SUFFIX
	on error
		set ADD_PREFIX_SUFFIX to my workspaceDefault("ADD_PREFIX_SUFFIX", false)
	end try
	try
		set APPLY_TO to APPLY_TO
	on error
		set APPLY_TO to my workspaceDefault("APPLY_TO", defaultField)
	end try
end initNamingFor

on initRetargetConfig()
	try
		get RETARGET_MODE
	on error
		set RETARGET_MODE to my workspaceDefault("RETARGET_MODE", "ASK")
	end try
	try
		get RETARGET_SCOPE
	on error
		set RETARGET_SCOPE to my workspaceDefault("RETARGET_SCOPE", "SELECTED")
	end try
end initRetargetConfig

on initShowModeConfig()
	try
		get SHOW_MODE_CHECK
	on error
		set SHOW_MODE_CHECK to my workspaceDefault("SHOW_MODE_CHECK", true)
	end try
end initShowModeConfig

on initLoopConfig()
	try
		get TARGET_CUE_NUMBER
	on error
		set TARGET_CUE_NUMBER to my workspaceDefault("TARGET_CUE_NUMBER", "AMB006")
	end try
	try
		get AUTO_START
	on error
		set AUTO_START to my workspaceDefault("AUTO_START", true)
	end try
	try
		get PLAY_COUNT
	on error
		set PLAY_COUNT to my workspaceDefault("PLAY_COUNT", 1)
	end try
	try
		get FORCE_INFINITE_LOOP
	on error
		set FORCE_INFINITE_LOOP to my workspaceDefault("FORCE_INFINITE_LOOP", false)
	end try
end initLoopConfig

on initRandomRepeatConfig()
	try
		get TARGET_CUE_NUMBER
	on error
		set TARGET_CUE_NUMBER to my workspaceDefault("TARGET_CUE_NUMBER", "AMB999")
	end try
end initRandomRepeatConfig

on initShuffleConfig()
	try
		get GROUP_CUE_NUMBER
	on error
		set GROUP_CUE_NUMBER to my workspaceDefault("GROUP_CUE_NUMBER", "FOLD001")
	end try
	try
		get OVERLAP_SECONDS
	on error
		set OVERLAP_SECONDS to my workspaceDefault("OVERLAP_SECONDS", -1)
	end try
	try
		get SHUFFLE_ENABLED
	on error
		set SHUFFLE_ENABLED to my workspaceDefault("SHUFFLE_ENABLED", true)
	end try
	try
		get AUTO_START_GROUP
	on error
		set AUTO_START_GROUP to my workspaceDefault("AUTO_START_GROUP", true)
	end try
	try
		get AVOID_SAME_ORDER
	on error
		set AVOID_SAME_ORDER to my workspaceDefault("AVOID_SAME_ORDER", true)
	end try
end initShuffleConfig

on initUndoGoConfig()
	try
		get SHOW_NOTIFICATION
	on error
		set SHOW_NOTIFICATION to my workspaceDefault("SHOW_NOTIFICATION", false)
	end try
	try
		get LOG_DETAILS
	on error
		set LOG_DETAILS to my workspaceDefault("LOG_DETAILS", false)
	end try
end initUndoGoConfig

on initTimeLoopsConfig()
	try
		get LOOP_INFINITE
	on error
		set LOOP_INFINITE to my workspaceDefault("LOOP_INFINITE", true)
	end try
	try
		get PLAY_COUNT
	on error
		set PLAY_COUNT to my workspaceDefault("PLAY_COUNT", 1)
	end try
	try
		get RATE_VALUE
	on error
		set RATE_VALUE to my workspaceDefault("RATE_VALUE", 1.0)
	end try
	try
		get PRESERVE_PITCH
	on error
		set PRESERVE_PITCH to my workspaceDefault("PRESERVE_PITCH", true)
	end try
	try
		get USE_INTEGRATED_FADE
	on error
		set USE_INTEGRATED_FADE to my workspaceDefault("USE_INTEGRATED_FADE", false)
	end try
	try
		get LOCK_FADE_TO_START_END
	on error
		set LOCK_FADE_TO_START_END to my workspaceDefault("LOCK_FADE_TO_START_END", false)
	end try
end initTimeLoopsConfig

on initLevelConfig()
	try
		get LEVEL_SCOPE
	on error
		set LEVEL_SCOPE to my workspaceDefault("LEVEL_SCOPE", "cue")
	end try
	try
		get PATCH_NAME
	on error
		set PATCH_NAME to my workspaceDefault("PATCH_NAME", "")
	end try
	my initNotifications()
	try
		set REFERENCE_LEVEL to REFERENCE_LEVEL
	on error
		set REFERENCE_LEVEL to my workspaceDefault("REFERENCE_LEVEL", -24)
	end try
	try
		set LEVEL_MATRIX_LIST to LEVEL_MATRIX_LIST
	on error
		set LEVEL_MATRIX_LIST to my workspaceDefault("LEVEL_MATRIX_LIST", {{0, 0}})
	end try
	try
		set LEVEL_DB to LEVEL_DB
	on error
		set LEVEL_DB to my workspaceDefault("LEVEL_DB", 0)
	end try
	try
		set RELATIVE_MODE to RELATIVE_MODE
	on error
		set RELATIVE_MODE to my workspaceDefault("RELATIVE_MODE", false)
	end try
	try
		set LEVEL_POPUP to LEVEL_POPUP
	on error
		set LEVEL_POPUP to my workspaceDefault("LEVEL_POPUP", false)
	end try
	if class of LEVEL_MATRIX_LIST is not list then error "Invalid LEVEL_MATRIX_LIST"
	repeat with pairData in LEVEL_MATRIX_LIST
		if class of contents of pairData is not list or (count pairData) is not 2 then error "Invalid matrix pair"
		repeat with coord in contents of pairData
			if class of contents of coord is not integer or (contents of coord) < 0 then error "Invalid matrix index"
		end repeat
	end repeat
end initLevelConfig

on initCueListConfig()
	try
		set USER_CUE_LIST_INDEX to USER_CUE_LIST_INDEX
	on error
		set USER_CUE_LIST_INDEX to my workspaceDefault("USER_CUE_LIST_INDEX", 1)
	end try
	try
		set PRESERVE_PLAYHEAD to PRESERVE_PLAYHEAD
	on error
		set PRESERVE_PLAYHEAD to my workspaceDefault("PRESERVE_PLAYHEAD", false)
	end try
end initCueListConfig

on initToggleConfig()
	try
		set CUE_PROPERTY to CUE_PROPERTY
	on error
		set CUE_PROPERTY to my workspaceDefault("CUE_PROPERTY", "armed")
	end try
	try
		set MULTITOGGLE_POPUP to MULTITOGGLE_POPUP
	on error
		set MULTITOGGLE_POPUP to my workspaceDefault("MULTITOGGLE_POPUP", false)
	end try
	try
		set MULTITOGGLE_EXACT_MATCH to MULTITOGGLE_EXACT_MATCH
	on error
		set MULTITOGGLE_EXACT_MATCH to my workspaceDefault("MULTITOGGLE_EXACT_MATCH", false)
	end try
	try
		set MULTITOGGLE_SCOPE_SELECTED_ONLY to MULTITOGGLE_SCOPE_SELECTED_ONLY
	on error
		set MULTITOGGLE_SCOPE_SELECTED_ONLY to my workspaceDefault("MULTITOGGLE_SCOPE_SELECTED_ONLY", true)
	end try
end initToggleConfig

on initRenumberConfig()
	try
		set DEFAULT_INCREMENT to DEFAULT_INCREMENT
	on error
		set DEFAULT_INCREMENT to my workspaceDefault("DEFAULT_INCREMENT", 1)
	end try
	try
		set PREFIX_POPUP to PREFIX_POPUP
	on error
		set PREFIX_POPUP to my workspaceDefault("PREFIX_POPUP", true)
	end try
	try
		set SUFFIX_POPUP to SUFFIX_POPUP
	on error
		set SUFFIX_POPUP to my workspaceDefault("SUFFIX_POPUP", false)
	end try
	try
		set INCREMENT_POPUP to INCREMENT_POPUP
	on error
		set INCREMENT_POPUP to my workspaceDefault("INCREMENT_POPUP", false)
	end try
	try
		set USE_GROUP_SUFFIX to USE_GROUP_SUFFIX
	on error
		set USE_GROUP_SUFFIX to my workspaceDefault("USE_GROUP_SUFFIX", true)
	end try
end initRenumberConfig

on initColorConfig()
	try
		set EXTENDED_COLORS to EXTENDED_COLORS
	on error
		set EXTENDED_COLORS to my workspaceDefault("EXTENDED_COLORS", true)
	end try
	try
		set COLOR_NAME to COLOR_NAME
	on error
		set COLOR_NAME to my workspaceDefault("COLOR_NAME", "red")
	end try
end initColorConfig

-- Trim Audio Silence defaults, evaluated for each execution.
on trimAudioDefaults()
	set AUTO_THRESHOLD to my workspaceDefault("AUTO_THRESHOLD", true)
	set TRIM_START_ENABLED to my workspaceDefault("TRIM_START_ENABLED", true)
	set TRIM_END_ENABLED to my workspaceDefault("TRIM_END_ENABLED", true)
	set START_PAD_MS to my workspaceDefault("START_PAD_MS", 1)
	set END_PAD_MS to my workspaceDefault("END_PAD_MS", 50)
	set START_THRESHOLD_DB to my workspaceDefault("START_THRESHOLD_DB", -40)
	set END_THRESHOLD_DB to my workspaceDefault("END_THRESHOLD_DB", -45)
	return {AUTO_THRESHOLD, TRIM_START_ENABLED, TRIM_END_ENABLED, START_PAD_MS, END_PAD_MS, START_THRESHOLD_DB, END_THRESHOLD_DB}
end trimAudioDefaults

on initAudioConfig()
	try
		get MEDIA_MODE
	on error
		set MEDIA_MODE to my workspaceDefault("MEDIA_MODE", "AUTO")
	end try
	try
		get MEDIA_POPUP
	on error
		set MEDIA_POPUP to my workspaceDefault("MEDIA_POPUP", false)
	end try
	try
		set TARGET_FORMAT to TARGET_FORMAT
	on error
		set TARGET_FORMAT to my workspaceDefault("TARGET_FORMAT", "auto") -- "wav", "aif", "flac", "mp3"
	end try
	try
		set BIT_DEPTH to BIT_DEPTH
	on error
		set BIT_DEPTH to my workspaceDefault("BIT_DEPTH", "auto")
	end try
	try
		set SAMPLE_RATE to SAMPLE_RATE
	on error
		set SAMPLE_RATE to my workspaceDefault("SAMPLE_RATE", "auto")
	end try
	try
		set PREFERRED_TOOL to PREFERRED_TOOL
	on error
		set PREFERRED_TOOL to my workspaceDefault("PREFERRED_TOOL", "auto")
	end try
	try
		set AUTO_CONVERT_AUDIO to AUTO_CONVERT_AUDIO
	on error
		set AUTO_CONVERT_AUDIO to my workspaceDefault("AUTO_CONVERT_AUDIO", true)
	end try
end initAudioConfig

on initMediaConfig()
	try
		set USER_APP to USER_APP
	on error
		set USER_APP to my workspaceDefault("USER_APP", "None") -- "Spotify", "TIDAL", "VLC", "iTunes", "Music"
	end try
	try
		set USER_MODE to USER_MODE
	on error
		set USER_MODE to my workspaceDefault("USER_MODE", "complete") -- "simple" ou "complete"
	end try
	try
		set ACTION_TO_PERFORM to ACTION_TO_PERFORM
	on error
		set ACTION_TO_PERFORM to my workspaceDefault("ACTION_TO_PERFORM", "fadein") -- "play", "pause", "stop", "next", "previous", "shuffle", "repeat", "volumeup", "volumedown", "info", "fadein", "fadeout", "playuri", "playplaylist", "mute", "openfile", "openurl", "quit"
	end try
	try
		set FADE_TIME to FADE_TIME
	on error
		set FADE_TIME to my workspaceDefault("FADE_TIME", 3)
	end try
	try
		set FADE_TARGET_VOLUME to FADE_TARGET_VOLUME
	on error
		set FADE_TARGET_VOLUME to my workspaceDefault("FADE_TARGET_VOLUME", 256) -- VLC (0-512, 256=100%)
	end try
	try
		set FADE_SOURCE_VOLUME to FADE_SOURCE_VOLUME
	on error
		set FADE_SOURCE_VOLUME to my workspaceDefault("FADE_SOURCE_VOLUME", 0)
	end try
	try
		set SPOTIFY_ARG to SPOTIFY_ARG
	on error
		set SPOTIFY_ARG to my workspaceDefault("SPOTIFY_ARG", "") -- ou caminho/url para VLC em openfile/openurl
	end try
	try
		set SEARCH_TERM to SEARCH_TERM
	on error
		set SEARCH_TERM to my workspaceDefault("SEARCH_TERM", "")
	end try
	try
		set PLAYLIST_NAME to PLAYLIST_NAME
	on error
		set PLAYLIST_NAME to my workspaceDefault("PLAYLIST_NAME", "My Top Rated")
	end try
	try
		set VOLUME_PERCENT to VOLUME_PERCENT
	on error
		set VOLUME_PERCENT to my workspaceDefault("VOLUME_PERCENT", 80)
	end try
	try
		set ENABLE_EQ to ENABLE_EQ
	on error
		set ENABLE_EQ to my workspaceDefault("ENABLE_EQ", false)
	end try
	try
		set SHUFFLE_PLAYLIST to SHUFFLE_PLAYLIST
	on error
		set SHUFFLE_PLAYLIST to my workspaceDefault("SHUFFLE_PLAYLIST", true)
	end try
	try
		set REPEAT_PLAYLIST to REPEAT_PLAYLIST
	on error
		set REPEAT_PLAYLIST to my workspaceDefault("REPEAT_PLAYLIST", true)
	end try
	try
		set SET_VOLUME to SET_VOLUME
	on error
		set SET_VOLUME to my workspaceDefault("SET_VOLUME", 0)
	end try
	try
		set SCRIPT_LANG to SCRIPT_LANG
	on error
		set SCRIPT_LANG to my workspaceDefault("SCRIPT_LANG", "pt")
	end try
end initMediaConfig

on initNavigationConfig()
	try
		set NAVCUES_POPUP to NAVCUES_POPUP
	on error
		set NAVCUES_POPUP to my workspaceDefault("NAVCUES_POPUP", true) -- true = popup selection, false = direct navigation
	end try
	try
		set USER_PRESELECT_CUE to USER_PRESELECT_CUE
	on error
		set USER_PRESELECT_CUE to my workspaceDefault("USER_PRESELECT_CUE", true) -- true = preselect next/previous cue in list
	end try
	try
		set USER_INCLUDE_INDIRECT_MEDIA to USER_INCLUDE_INDIRECT_MEDIA
	on error
		set USER_INCLUDE_INDIRECT_MEDIA to my workspaceDefault("USER_INCLUDE_INDIRECT_MEDIA", false)
	end try
	try
		set USER_DIRECTION to USER_DIRECTION
	on error
		set USER_DIRECTION to my workspaceDefault("USER_DIRECTION", "forward") -- "forward" or "previous"
	end try
	try
		set USER_CUE_MODE to USER_CUE_MODE
	on error
		set USER_CUE_MODE to my workspaceDefault("USER_CUE_MODE", "SHARED") -- "SHARED", "BROKEN", "LOADED", "PAUSED", "RUNNING", "AUDIO", "VIDEO", "OUTPUT"
	end try
	try
		set USER_OUTPUT_COLUMN to USER_OUTPUT_COLUMN
	on error
		set USER_OUTPUT_COLUMN to my workspaceDefault("USER_OUTPUT_COLUMN", 1) -- For "OUTPUT" mode only
	end try
	try
		set USER_THRESH to USER_THRESH
	on error
		set USER_THRESH to my workspaceDefault("USER_THRESH", -100) -- Output level threshold (dB)
	end try
end initNavigationConfig

on initLineCheckConfig()
	try
		set LINE_CHECK_POPUP to LINE_CHECK_POPUP
	on error
		set LINE_CHECK_POPUP to my workspaceDefault("LINE_CHECK_POPUP", true)
	end try
	try
		set SOUNDCHECK_MODE to SOUNDCHECK_MODE
	on error
		set SOUNDCHECK_MODE to my workspaceDefault("SOUNDCHECK_MODE", "audio")
	end try
	try
		set FOLLOW_WAIT to FOLLOW_WAIT
	on error
		set FOLLOW_WAIT to my workspaceDefault("FOLLOW_WAIT", 1) -- segundos; "" para Manual
	end try
end initLineCheckConfig

on initHeadingConfig()
	try
		set HEADING_POSITION to HEADING_POSITION
	on error
		set headingDefault to "section"
		if (libraryMajor as text) is "4" then set headingDefault to "after"
		set HEADING_POSITION to my workspaceDefault("HEADING_POSITION", headingDefault)
	end try
	try
		set MEMO_AUTO_CONTINUE to MEMO_AUTO_CONTINUE
	on error
		set MEMO_AUTO_CONTINUE to my workspaceDefault("MEMO_AUTO_CONTINUE", false)
	end try
	try
		set SECTION_NAME to SECTION_NAME
	on error
		set SECTION_NAME to my workspaceDefault("SECTION_NAME", "==== New Section ====")
	end try
end initHeadingConfig

on initTemplateConfig()
	try
		get ROUTING_MODE
	on error
		set ROUTING_MODE to my workspaceDefault("ROUTING_MODE", "")
	end try
	try
		get AUTO_ADAPT_ROUTING
	on error
		set AUTO_ADAPT_ROUTING to my workspaceDefault("AUTO_ADAPT_ROUTING", true)
	end try
	try
		get MONO_ROUTING_MODE
	on error
		set MONO_ROUTING_MODE to my workspaceDefault("MONO_ROUTING_MODE", "dual_mono")
	end try
	try
		get PRESERVE_INPUT_LEVELS
	on error
		set PRESERVE_INPUT_LEVELS to my workspaceDefault("PRESERVE_INPUT_LEVELS", false)
	end try
	try
		get COPY_GANGS
	on error
		set COPY_GANGS to my workspaceDefault("COPY_GANGS", true)
	end try
	try
		set TEMPLATE_GROUP_NAME to TEMPLATE_GROUP_NAME
	on error
		set TEMPLATE_GROUP_NAME to my workspaceDefault("TEMPLATE_GROUP_NAME", "Routing templates")
	end try
	try
		set TEMPLATE_POPUP to TEMPLATE_POPUP
	on error
		set TEMPLATE_POPUP to my workspaceDefault("TEMPLATE_POPUP", true)
	end try
end initTemplateConfig

-- Notes. Only change the requested key. Keep the original line separators.
on noteRows(txt)
	set rows to {}
	set pos to 1
	set total to count characters of txt
	repeat while pos ≤ total
		set firstPos to pos
		repeat while pos ≤ total
			if character pos of txt is in {return, linefeed} then exit repeat
			set pos to pos + 1
		end repeat
		set ln to ""
		if pos > firstPos then set ln to text firstPos thru (pos - 1) of txt
		set sep to ""
		if pos ≤ total then
			set sep to character pos of txt
			set pos to pos + 1
			if sep is return and pos ≤ total then
				if character pos of txt is linefeed then
					set sep to return & linefeed
					set pos to pos + 1
				end if
			end if
		end if
		set end of rows to {ln, sep}
	end repeat
	return rows
end noteRows

on parseNoteVariables(txt)
	set pairs to {}
	repeat with rowData in my noteRows(txt)
		set ln to item 1 of rowData
		set k to offset of "::" in ln
		if k > 1 then
			set fieldName to my trimText(text 1 thru (k - 1) of ln)
			set fieldValue to ""
			if k + 1 < length of ln then set fieldValue to my trimText(text (k + 2) thru -1 of ln)
			set end of pairs to {fieldName, fieldValue}
		end if
	end repeat
	return pairs
end parseNoteVariables

on valueForNoteKey(pairs, fieldName)
	repeat with pairData in pairs
		if item 1 of pairData is fieldName then return item 2 of pairData
	end repeat
	return missing value
end valueForNoteKey

on updateNoteText(txt, updates, removals)
	set rows to my noteRows(txt)
	set newText to ""
	set doneKeys to {}
	set newlineText to return
	repeat with pairData in updates
		set fieldName to (item 1 of pairData) as text
		set fieldValue to (item 2 of pairData) as text
		if fieldName is "" or fieldName contains "::" or fieldName contains return or fieldName contains linefeed then error "Invalid note key"
		if fieldValue contains return or fieldValue contains linefeed then error "Multiline note value"
	end repeat
	repeat with rowData in rows
		set ln to item 1 of rowData
		set sep to item 2 of rowData
		if sep is not "" then set newlineText to sep
		set k to offset of "::" in ln
		set fieldName to ""
		if k > 1 then set fieldName to my trimText(text 1 thru (k - 1) of ln)
		if fieldName is "" or fieldName is not in removals then
			if fieldName is not "" and fieldName is not in doneKeys then
				set v to my valueForNoteKey(updates, fieldName)
				if v is not missing value then
					set ln to fieldName & ":: " & (v as text)
					set end of doneKeys to fieldName
				end if
			end if
			set newText to newText & ln & sep
		end if
	end repeat
	repeat with pairData in updates
		set fieldName to item 1 of pairData
		if fieldName is not in doneKeys then
			if newText is not "" and newText does not end with return and newText does not end with linefeed then set newText to newText & newlineText
			set newText to newText & fieldName & ":: " & (item 2 of pairData as text)
			set end of doneKeys to fieldName
		end if
	end repeat
	return newText
end updateNoteText

on noteOperation(aCue, varName, action, newValue, appID)
	using terms from application "QLab"
		tell application id appID to set txt to notes of aCue
	end using terms from
	if txt is missing value then set txt to ""
	if action is "getAll" then return my parseNoteVariables(txt)
	if action is "get" then return my valueForNoteKey(my parseNoteVariables(txt), varName)
	if action is "exists" then return my valueForNoteKey(my parseNoteVariables(txt), varName) is not missing value
	if action is "set" then
		set changedText to my updateNoteText(txt, {{varName, newValue}}, {})
	else if action is "setMultiple" then
		set changedText to my updateNoteText(txt, newValue, {})
	else if action is "remove" then
		if class of varName is not list then set varName to {varName}
		set changedText to my updateNoteText(txt, {}, varName)
	else
		error "Invalid note operation"
	end if
	considering case, diacriticals, punctuation and white space
		if changedText is not txt then
			using terms from application "QLab"
				tell application id appID to set notes of aCue to changedText
			end using terms from
		end if
	end considering
	return true
end noteOperation

on noteVariable(aCue, varName, action, newValue)
	return my noteOperation(aCue, varName, action, newValue, my qlabIdentifier(missing value))
end noteVariable

on extractGlobalNoteVariables(aCue)
	return my noteVariable(aCue, "", "getAll", "")
end extractGlobalNoteVariables

on getVariableFromCues(cueList, varName, utilRef)
	set results to {}
	repeat with c in cueList
		try
			set val to utilRef's noteVariable(c, varName, "get", "")
		on error
			set val to missing value
		end try
		set end of results to {cue:c, value:val}
	end repeat
	return results
end getVariableFromCues

-- Text utilities
on splitString(theString, theDelimiter)
	set prev to AppleScript's text item delimiters
	try
		set AppleScript's text item delimiters to theDelimiter
		set parts to text items of theString
	on error msg number n
		set AppleScript's text item delimiters to prev
		error msg number n
	end try
	set AppleScript's text item delimiters to prev
	return parts
end splitString

on findAndReplaceInText(theText, theSearchString, theReplacementString)
	if theSearchString is "" then return theText
	set parts to my splitString(theText, theSearchString)
	set prev to AppleScript's text item delimiters
	try
		set AppleScript's text item delimiters to theReplacementString
		set txt to parts as text
	on error msg number n
		set AppleScript's text item delimiters to prev
		error msg number n
	end try
	set AppleScript's text item delimiters to prev
	return txt
end findAndReplaceInText

on trimLine(theText, trimChars, trimIndicator)
	set x to length of trimChars
	if x is 0 then return theText
	if trimIndicator is in {0, 2} then
		repeat while theText begins with trimChars
			if length of theText ≤ x then return ""
			set theText to text (x + 1) thru -1 of theText
		end repeat
	end if
	if trimIndicator is in {1, 2} then
		repeat while theText ends with trimChars
			if length of theText ≤ x then return ""
			set theText to text 1 thru -(x + 1) of theText
		end repeat
	end if
	return theText
end trimLine

on trimText(t)
	set txt to t as text
	set idx to 1
	set lastIdx to length of txt
	repeat while idx ≤ lastIdx
		if character idx of txt is not in {space, tab, return, linefeed} then exit repeat
		set idx to idx + 1
	end repeat
	repeat while lastIdx ≥ idx
		if character lastIdx of txt is not in {space, tab, return, linefeed} then exit repeat
		set lastIdx to lastIdx - 1
	end repeat
	if idx > lastIdx then return ""
	return text idx thru lastIdx of txt
end trimText

on trimString(t)
	return my trimText(t)
end trimString

on normalizeSpaces(t)
	set txt to ""
	repeat with part in my splitString(t, {space, tab, return, linefeed})
		if (contents of part) is not "" then
			if txt is not "" then set txt to txt & space
			set txt to txt & part
		end if
	end repeat
	return txt
end normalizeSpaces

on toLower(txt)
	return do shell script "printf %s " & quoted form of txt & " | LC_CTYPE=en_US.UTF-8 /usr/bin/tr '[:upper:]' '[:lower:]'" without altering line endings
end toLower

-- Metadata for source and compiled scripts
on emptyMetadata()
	return {SCRIPT_VERSION:"", SCRIPT_DESCRIPTION:"", SEPARATE_PROCESS:"", SCRIPT_AUTHOR:"", URL:"", QLAB_COMPATIBILITY:"", REQUIRES_PERMISSIONS:"", DEPENDENCIES:""}
end emptyMetadata

on getStandardScriptMetadataFromFile(aScriptFile)
	set metaRec to my emptyMetadata()
	
	set ext to ""
	try
		set ext to name extension of (info for aScriptFile)
	end try
	
	if ext is "scpt" then
		try
			set s to load script file aScriptFile
			try
				set metaRec's SCRIPT_VERSION to (s's SCRIPT_VERSION) as text
			end try
			try
				set metaRec's SCRIPT_DESCRIPTION to (s's SCRIPT_DESCRIPTION) as text
			end try
			try
				set metaRec's SEPARATE_PROCESS to (s's SEPARATE_PROCESS) as text
			end try
			try
				set metaRec's SCRIPT_AUTHOR to (s's SCRIPT_AUTHOR) as text
			end try
			try
				set metaRec's URL to (s's URL) as text
			end try
			try
				set metaRec's QLAB_COMPATIBILITY to (s's QLAB_COMPATIBILITY) as text
			end try
			try
				set metaRec's REQUIRES_PERMISSIONS to (s's REQUIRES_PERMISSIONS) as text
			end try
			try
				set metaRec's DEPENDENCIES to (s's DEPENDENCIES) as text
			end try
		end try
	end if
	
	if ext is not "scpt" and my standardMetadataIsEmpty(metaRec) then
		set metaRec to my extractStandardScriptMetadataFromText(aScriptFile)
	end if
	
	return metaRec
end getStandardScriptMetadataFromFile

on extractStandardScriptMetadataFromText(aScriptFile)
	set metaRec to my emptyMetadata()
	
	set fileData to my readTextFileSmart(aScriptFile)
	if fileData is "" then return metaRec
	
	set fileData to my normalizeTextForParsing(fileData)
	
	repeat with ln in paragraphs of fileData
		set t to ln as text
		if t does not contain "property" then set t to ""
		if t is "" then
			-- skip
		else if my lineHasProperty(t, "SCRIPT_VERSION") then
			set metaRec's SCRIPT_VERSION to my extractPropertyValueFromLine(t)
		else if my lineHasProperty(t, "SCRIPT_DESCRIPTION") then
			set metaRec's SCRIPT_DESCRIPTION to my extractPropertyValueFromLine(t)
		else if my lineHasProperty(t, "SEPARATE_PROCESS") then
			set metaRec's SEPARATE_PROCESS to my extractPropertyValueFromLine(t)
		else if my lineHasProperty(t, "SCRIPT_AUTHOR") then
			set metaRec's SCRIPT_AUTHOR to my extractPropertyValueFromLine(t)
		else if my lineHasProperty(t, "URL") then
			set metaRec's URL to my extractPropertyValueFromLine(t)
		else if my lineHasProperty(t, "QLAB_COMPATIBILITY") then
			set metaRec's QLAB_COMPATIBILITY to my extractPropertyValueFromLine(t)
		else if my lineHasProperty(t, "REQUIRES_PERMISSIONS") then
			set metaRec's REQUIRES_PERMISSIONS to my extractPropertyValueFromLine(t)
		else if my lineHasProperty(t, "DEPENDENCIES") then
			set metaRec's DEPENDENCIES to my extractPropertyValueFromLine(t)
		end if
	end repeat
	
	return metaRec
end extractStandardScriptMetadataFromText

on formatStandardScriptMetadataNonEmpty(metaRec)
	set outText to ""
	
	set outText to outText & my fmtLineIfValue("SCRIPT_VERSION", metaRec's SCRIPT_VERSION)
	set outText to outText & my fmtLineIfValue("SCRIPT_DESCRIPTION", metaRec's SCRIPT_DESCRIPTION)
	set outText to outText & my fmtLineIfValue("SEPARATE_PROCESS", metaRec's SEPARATE_PROCESS)
	set outText to outText & my fmtLineIfValue("SCRIPT_AUTHOR", metaRec's SCRIPT_AUTHOR)
	set outText to outText & my fmtLineIfValue("URL", metaRec's URL)
	set outText to outText & my fmtLineIfValue("QLAB_COMPATIBILITY", metaRec's QLAB_COMPATIBILITY)
	set outText to outText & my fmtLineIfValue("REQUIRES_PERMISSIONS", metaRec's REQUIRES_PERMISSIONS)
	set outText to outText & my fmtLineIfValue("DEPENDENCIES", metaRec's DEPENDENCIES)
	
	if outText is "" then return "No metadata available."
	if outText ends with linefeed then set outText to text 1 thru -2 of outText
	return outText
end formatStandardScriptMetadataNonEmpty

on fmtLineIfValue(k, v)
	set vv to (v as text)
	set vv to my trimLine(vv, " ", 2)
	set vv to my trimLine(vv, tab, 2)
	if vv is "" then return ""
	return k & ": " & vv & linefeed
end fmtLineIfValue

on readTextFileSmart(aFile)
	try
		set bom to read aFile from 1 for 2 as data
		if bom is «data rdatFFFE» or bom is «data rdatFEFF» then return read aFile as Unicode text
	end try
	try
		return read aFile as «class utf8»
	end try
	
	try
		return read aFile as Unicode text
	end try
	
	try
		return read aFile as string
	end try
	
	return ""
end readTextFileSmart

on normalizeTextForParsing(theText)
	set t to theText as text
	
	set t to my removeNullCharacters(t)
	
	try
		if (count of characters of t) > 0 then
			if (character 1 of t) is (character id 65279) then
				set t to text 2 thru -1 of t
			end if
		end if
	end try
	
	return t
end normalizeTextForParsing

on removeNullCharacters(theText)
	return my findAndReplaceInText(theText, ASCII character 0, "")
end removeNullCharacters

on lineHasProperty(lineText, propName)
	set t to my trimText(lineText)
	if t does not start with "property " and t does not start with ("property" & tab) then return false
	set idx to offset of ":" in t
	if idx < 11 then return false
	return my trimText(text 9 thru (idx - 1) of t) is propName
end lineHasProperty

on extractPropertyValueFromLine(lineText)
	set idx to offset of ":" in lineText
	if idx = 0 or idx ≥ length of lineText then return ""
	set rawValue to my trimText(text (idx + 1) thru -1 of lineText)
	if rawValue starts with quote then
		set v to ""
		set escapedChar to false
		repeat with i from 2 to length of rawValue
			set ch to character i of rawValue
			if escapedChar then
				set v to v & ch
				set escapedChar to false
			else if ch is "\\" then
				set escapedChar to true
			else if ch is quote then
				return v
			else
				set v to v & ch
			end if
		end repeat
		return ""
	end if
	set idx to offset of "--" in rawValue
	if idx is 1 then return ""
	if idx > 1 then set rawValue to text 1 thru (idx - 1) of rawValue
	return my trimText(rawValue)
end extractPropertyValueFromLine

on standardMetadataIsEmpty(metaRec)
	if (metaRec's SCRIPT_VERSION) is not "" then return false
	if (metaRec's SCRIPT_DESCRIPTION) is not "" then return false
	if (metaRec's SEPARATE_PROCESS) is not "" then return false
	if (metaRec's SCRIPT_AUTHOR) is not "" then return false
	if (metaRec's URL) is not "" then return false
	if (metaRec's QLAB_COMPATIBILITY) is not "" then return false
	if (metaRec's REQUIRES_PERMISSIONS) is not "" then return false
	if (metaRec's DEPENDENCIES) is not "" then return false
	return true
end standardMetadataIsEmpty

--------------------------------------------------------------------------------
-- Shared interface. Keep native records and lists. Cancel always raises -128.
-- The catalog below owns shared wording and choices. Keep button values undecorated.
--------------------------------------------------------------------------------
on uiCaption(rawText, symbolText)
	set bodyText to rawText as text
	if bodyText is "" then return bodyText
	repeat with marker in {"⚠️", "⚠", "❌", "✅", "🎚", "🎛", "🔁", "ℹ", "💬", "📁", "🔊", "🎧", "🚫", "🎵", "🔍", "⏱", "📋", "✏", "💾"}
		if bodyText starts with (contents of marker) then return bodyText
	end repeat
	if bodyText starts with "Error" or bodyText starts with "Failed" or bodyText starts with "Could not" then set symbolText to "❌"
	if bodyText starts with "No cue" or bodyText starts with "No armed" or bodyText starts with "No audio" or bodyText starts with "No matching" or bodyText starts with "No SPOTIFY_ARG" or bodyText starts with "Playlist not found" or bodyText starts with "Invalid" or bodyText starts with "Select at least" or bodyText starts with "WARNING" then set symbolText to "⚠️"
	if bodyText starts with "Applied color" or bodyText starts with "Numbering applied" or bodyText starts with "Export complete" or bodyText starts with "Bundle & Organize complete" or bodyText starts with "Backup created" or bodyText starts with "Added " or bodyText starts with "Toggled " or bodyText ends with "cue(s) updated" then set symbolText to "✅"
	return symbolText & " " & bodyText
end uiCaption

on showNotification(bodyText, opts)
	my initNotifications()
	try
		if SHOW_NOTIFICATIONS is false and bodyText does not start with "Error" and bodyText does not start with "Failed" and bodyText does not start with "Warning" then return
	end try
	set cfg to opts & {uiTitle:"QLab Scripts", uiSubtitle:missing value}
	set heading to uiTitle of cfg
	set msg to my uiCaption(bodyText, "ℹ️")
	if (heading as text) starts with "⚠" then set msg to bodyText
	if uiSubtitle of cfg is missing value then return display notification msg with title heading
	return display notification msg with title heading subtitle (uiSubtitle of cfg)
end showNotification

on cancelButtonFor(btns, configuredButton)
	if configuredButton is not missing value then return configuredButton
	if class of btns is list then
		if btns contains "Cancel" then return "Cancel"
	end if
	return missing value
end cancelButtonFor

on showDialog(bodyText, opts)
	set cfg to opts & {uiTitle:"QLab Scripts", uiButtons:missing value, uiDefault:1, uiCancel:missing value, uiIcon:missing value, uiTimeout:missing value}
	set heading to uiTitle of cfg
	set btns to uiButtons of cfg
	set defBtn to uiDefault of cfg
	set cancelBtn to my cancelButtonFor(btns, uiCancel of cfg)
	set iconID to uiIcon of cfg
	set timeoutSec to uiTimeout of cfg
	set msg to my uiCaption(bodyText, "💬")
	if btns is missing value then
		set btns to {"Cancel", "OK"}
		set defBtn to "OK"
		set cancelBtn to "Cancel"
	end if
	if class of btns is text then set btns to {btns}
	if btns is {"OK"} and cancelBtn is missing value then
		set btns to {"OK", "Cancel"}
		set cancelBtn to "Cancel"
	end if
	my focusDialog(opts)
	if timeoutSec is not missing value then
		if iconID is missing value then
			if cancelBtn is missing value then return display dialog msg with title heading buttons btns default button defBtn giving up after timeoutSec
			return display dialog msg with title heading buttons btns default button defBtn cancel button cancelBtn giving up after timeoutSec
		end if
		if cancelBtn is missing value then return display dialog msg with title heading with icon iconID buttons btns default button defBtn giving up after timeoutSec
		return display dialog msg with title heading with icon iconID buttons btns default button defBtn cancel button cancelBtn giving up after timeoutSec
	end if
	if iconID is missing value then
		if cancelBtn is missing value then return display dialog msg with title heading buttons btns default button defBtn
		return display dialog msg with title heading buttons btns default button defBtn cancel button cancelBtn
	end if
	if cancelBtn is missing value then return display dialog msg with title heading with icon iconID buttons btns default button defBtn
	return display dialog msg with title heading with icon iconID buttons btns default button defBtn cancel button cancelBtn
end showDialog

on askInput(bodyText, opts)
	set cfg to opts & {uiTitle:"QLab Scripts", uiButtons:missing value, uiDefault:1, uiCancel:missing value, uiIcon:missing value}
	set heading to uiTitle of cfg
	set initialText to uiAnswer of cfg
	set btns to uiButtons of cfg
	set defBtn to uiDefault of cfg
	set cancelBtn to my cancelButtonFor(btns, uiCancel of cfg)
	set iconID to uiIcon of cfg
	set msg to my uiCaption(bodyText, "✏️")
	if heading is "Performance Schedule" then set msg to bodyText
	if btns is missing value then
		set btns to {"Cancel", "OK"}
		set defBtn to "OK"
		set cancelBtn to "Cancel"
	end if
	my focusDialog(opts)
	if iconID is missing value then
		if cancelBtn is missing value then return display dialog msg with title heading default answer initialText buttons btns default button defBtn
		return display dialog msg with title heading default answer initialText buttons btns default button defBtn cancel button cancelBtn
	end if
	if cancelBtn is missing value then return display dialog msg with title heading default answer initialText with icon iconID buttons btns default button defBtn
	return display dialog msg with title heading default answer initialText with icon iconID buttons btns default button defBtn cancel button cancelBtn
end askInput

on showAlert(bodyText, opts)
	my focusDialog(opts)
	set cfg to opts & {uiDetail:"", uiSeverity:"informational", uiButtons:{"OK"}, uiDefault:1, uiCancel:missing value, uiTimeout:missing value}
	set detailText to uiDetail of cfg
	set severityName to uiSeverity of cfg
	set btns to uiButtons of cfg
	set defBtn to uiDefault of cfg
	set cancelBtn to my cancelButtonFor(btns, uiCancel of cfg)
	if btns is {"OK"} and cancelBtn is missing value then
		set btns to {"OK", "Cancel"}
		set cancelBtn to "Cancel"
	end if
	set marker to "ℹ️"
	if severityName is "critical" then set marker to "❌"
	if severityName is "warning" then set marker to "⚠️"
	set heading to my uiCaption(bodyText, marker)
	if uiTimeout of cfg is not missing value then return display alert heading buttons {"Cancel", "OK"} default button "OK" cancel button "Cancel" giving up after (uiTimeout of cfg)
	if cancelBtn is missing value then
		if severityName is "critical" then return display alert heading message detailText as critical buttons btns default button defBtn
		if severityName is "warning" then return display alert heading message detailText as warning buttons btns default button defBtn
		return display alert heading message detailText as informational buttons btns default button defBtn
	end if
	if severityName is "critical" then return display alert heading message detailText as critical buttons btns default button defBtn cancel button cancelBtn
	if severityName is "warning" then return display alert heading message detailText as warning buttons btns default button defBtn cancel button cancelBtn
	return display alert heading message detailText as informational buttons btns default button defBtn cancel button cancelBtn
end showAlert

on checkedChoice(pickedItems)
	if pickedItems is false then error number -128
	return pickedItems
end checkedChoice

on numberFromDialog(replyRecord)
	set inputValue to text returned of replyRecord
	try
		if inputValue is not "" then return inputValue as number
	on error msg number n
		if n is not -1700 then error msg number n
	end try
	error "⚠️ Enter a valid number."
end numberFromDialog

on chooseItems(optionList, opts)
	set cfg to opts & {uiTitle:"QLab Scripts", uiItems:missing value}
	set heading to uiTitle of cfg
	set promptText to my uiCaption(uiPrompt of cfg, "📋")
	set initialItems to uiItems of cfg
	my focusDialog(opts)
	if initialItems is missing value then
		set pickedItems to choose from list optionList with title heading with prompt promptText without multiple selections allowed
	else
		if class of initialItems is not list then set initialItems to {initialItems}
		set pickedItems to choose from list optionList with title heading with prompt promptText default items initialItems without multiple selections allowed
	end if
	return my checkedChoice(pickedItems)
end chooseItems

on chooseFolder(promptText)
	return choose folder with prompt (my uiCaption(promptText, "📁"))
end chooseFolder

on chooseMediaFile(promptText, fileKind)
	return choose file of type fileKind with prompt (my uiCaption(promptText, "🎵")) without invisibles
end chooseMediaFile

--------------------------------------------------------------------------------
-- English UI messages shared by QLab 4 and 5. Inputs are values, not script source.
--------------------------------------------------------------------------------
on uiRecallError(argErrMsg)
	return my showAlert("Show Selection - Recall", {uiDetail:argErrMsg})
end uiRecallError

on uiPolaritySample(argPlaybackOptions)
	return my chooseItems(argPlaybackOptions, {uiTitle:"Sample Selection", uiPrompt:"Select the sample to play"})
end uiPolaritySample

on uiInvertSignal()
	return my showDialog("Invert signal?", {uiButtons:{"Cancel", "Yes", "No"}, uiDefault:"No", uiTitle:"Speaker Polarity Check"})
end uiInvertSignal

on uiLineAdvance(argDIALOG_TITLE, argFOLLOW_WAIT)
	return my askInput("Advance mode & time (seconds if Follow-on):", {uiTitle:argDIALOG_TITLE, uiAnswer:(argFOLLOW_WAIT as string), uiIcon:1, uiButtons:{"Cancel", "Manual", "Follow-on"}, uiDefault:"Follow-on", uiCancel:"Cancel"})
end uiLineAdvance

on uiLineCrossfade(argDIALOG_TITLE, argDefaultDur)
	return my askInput("Crossfade duration (seconds):", {uiTitle:argDIALOG_TITLE, uiAnswer:(argDefaultDur as string), uiIcon:1, uiButtons:{"Cancel", "OK"}, uiDefault:"OK", uiCancel:"Cancel"})
end uiLineCrossfade

on uiLineFadeIn(argDIALOG_TITLE, argBtns, argDefBtn)
	return my showDialog("Fade in the first output?", {uiTitle:argDIALOG_TITLE, uiIcon:1, uiButtons:argBtns, uiDefault:argDefBtn, uiCancel:"Cancel"})
end uiLineFadeIn

on uiLineAudioRequired()
	return my showAlert("Selected cue must be Audio or Video for AUDIO mode", {uiTimeout:2})
end uiLineAudioRequired

on pickShowCues(rowData, controlText)
	set helper to missing value
	repeat with libraryRoot in {path to library folder from user domain, path to library folder from local domain}
		try
			set helper to ((libraryRoot as text) & "Script Libraries:Qlab:ShowCuePicker") as alias
			exit repeat
		end try
	end repeat
	if helper is missing value then error "Install ShowCuePicker with Manager or choose Enter Manually."
	set tempName to do shell script "/usr/bin/mktemp /tmp/show-cues.XXXXXXXX"
	try
		-- Keep mktemp's private file and write UTF-8 directly by POSIX path.
		set payload to (current application's NSString's stringWithString:rowData)'s dataUsingEncoding:(current application's NSUTF8StringEncoding)
		set written to payload's writeToFile:tempName atomically:false
		if not (written as boolean) then error "Could not write the Show Selection cue list."
		-- Let Standard Additions finish dismissing its panel before the blocking picker call.
		if (current application's NSThread's isMainThread()) as boolean then
			set dismissalDeadline to current application's NSDate's dateWithTimeIntervalSinceNow:0.2
			current application's NSRunLoop's mainRunLoop()'s runUntilDate:dismissalDeadline
		end if
		set picked to do shell script (quoted form of POSIX path of helper & " " & quoted form of tempName & " " & quoted form of controlText)
	on error msg number n
		do shell script "/bin/rm -f " & quoted form of tempName
		error msg number n
	end try
	do shell script "/bin/rm -f " & quoted form of tempName
	return picked
end pickShowCues

-- Opt in at the action entry point or override on one dialog.
on initDialogFocus(defaultFocus)
	try
		get FOCUS_DIALOGS
	on error
		set FOCUS_DIALOGS to my workspaceDefault("FOCUS_DIALOGS", defaultFocus)
	end try
end initDialogFocus

on wantsDialogFocus(opts)
	set explicitFocus to missing value
	try
		set explicitFocus to uiFocus of opts
	end try
	if explicitFocus is not missing value then return explicitFocus is true
	try
		return FOCUS_DIALOGS is true
	on error
		return false
	end try
end wantsDialogFocus

on focusDialog(opts)
	if my wantsDialogFocus(opts) then
		set hostApp to current application's NSApplication's sharedApplication()
		if (current application's NSProcessInfo's processInfo()'s processName() as text) is "osascript" then hostApp's setActivationPolicy:1
		hostApp's activateIgnoringOtherApps:true
	end if
end focusDialog

on uiCastError(argErrMsg)
	return my showAlert("Show Day & Cast Selector", {uiDetail:argErrMsg})
end uiCastError

on uiCastChoice(argItemsList, argPromptText, argDefaultItem)
	return my chooseItems(argItemsList, {uiTitle:"Show Day & Cast Selector", uiPrompt:argPromptText, uiItems:{argDefaultItem}})
end uiCastChoice

on uiCastInput(argPromptText)
	return my askInput(argPromptText, {uiTitle:"Show Day & Cast Selector", uiAnswer:""})
end uiCastInput

on uiNameError(argErrMsg, argErrNum)
	return my showAlert("Error in Clean or Reset Cue Name", {uiDetail:(argErrMsg & " (" & argErrNum & ")")})
end uiNameError

on uiNoSelection()
	return my showAlert("No cues selected.", {uiDetail:"Select at least one cue and run again."})
end uiNoSelection

on uiCutList(argMsgText)
	return my showNotification(argMsgText, {uiTitle:"Move to Cut List"})
end uiCutList

on uiSequenceSelection()
	return my showAlert("No cue selected!", {uiDetail:"Select at least one cue before running the script."})
end uiSequenceSelection

on uiSequencePrefix()
	return my askInput("Prefix (optional):", {uiAnswer:"", uiButtons:{"Cancel", "Continue"}, uiDefault:"Continue", uiCancel:"Cancel", uiTitle:"Renumber Selected Cues"})
end uiSequencePrefix

on uiSequenceSuffix()
	return my askInput("Suffix (optional):", {uiAnswer:"", uiButtons:{"Cancel", "Continue"}, uiDefault:"Continue", uiCancel:"Cancel", uiTitle:"Renumber Selected Cues"})
end uiSequenceSuffix

on uiSequenceStart()
	return my askInput("Starting letters (A, B, AA…) or number (e.g. 001, -2):", {uiAnswer:"1", uiButtons:{"Cancel", "Continue"}, uiDefault:"Continue", uiCancel:"Cancel", uiTitle:"Renumber Selected Cues"})
end uiSequenceStart

on uiSequenceStep(argDEFAULT_INCREMENT)
	return my askInput("Increment:", {uiAnswer:(argDEFAULT_INCREMENT as string), uiButtons:{"Cancel", "Continue"}, uiDefault:"Continue", uiCancel:"Cancel", uiTitle:"Renumber Selected Cues"})
end uiSequenceStep

on uiSequenceInvalid(argErrMsg)
	return my showAlert("Invalid input", {uiDetail:argErrMsg})
end uiSequenceInvalid

on uiSequenceComplete()
	return my showNotification("Numbering applied!", {uiTitle:"QLab Sequence"})
end uiSequenceComplete

on uiRenameWarning()
	return my showAlert("Some cues could not be renamed, but no critical errors occurred.", {uiSeverity:"informational"})
end uiRenameWarning

on uiHeadingSelection(argHEADING_POSITION)
	return my showAlert(("Select at least one cue to add a heading (" & argHEADING_POSITION & ")"), {uiSeverity:"warning"})
end uiHeadingSelection

on uiHeadingName(argSECTION_NAME)
	return my askInput("Section heading name:", {uiAnswer:argSECTION_NAME, uiTitle:"Add Section Heading"})
end uiHeadingName

on uiAddFadeMode()
	return my showNotification("Check Edit mode and the active workspace.", {uiTitle:"⚠️ Add Fade"})
end uiAddFadeMode

on uiAddMissingList(argListName)
	return my showNotification("Cue list '" & argListName & "' does not exist.", {uiTitle:"Add Cue"})
end uiAddMissingList

on uiListCreationFailed()
	return my showDialog("❌ Cue List creation failed: no new cue appeared.", {uiTitle:"Locate Cue List", uiButtons:{"OK"}, uiDefault:1})
end uiListCreationFailed

on uiListCreationError(argErrMsg)
	return my showDialog("❌ Could not create Cue List: " & argErrMsg, {uiTitle:"Locate Cue List", uiButtons:{"OK"}, uiDefault:1})
end uiListCreationError

on uiAddNameRequired(argCueType)
	return my showDialog("❌ Cannot create " & argCueType & " without a name.", {uiTitle:"Add Cue", uiButtons:{"OK"}, uiDefault:"OK"})
end uiAddNameRequired

on uiAddCreationError(argCueType, argErrMsg)
	return my showDialog("❌ Failed to create " & argCueType & ": " & argErrMsg, {uiTitle:"Add Cue", uiButtons:{"OK"}, uiDefault:1})
end uiAddCreationError

on uiAddSelection()
	return my showNotification("No cue selected. Cannot create cue.", {uiTitle:"Add Cue"})
end uiAddSelection

on uiAddGroupName()
	return my askInput("Group name", {uiAnswer:"", uiTitle:"Add Cue", uiButtons:{"Cancel", "Create"}, uiDefault:"Create", uiCancel:"Cancel"})
end uiAddGroupName

on uiAddGroupError(argErrMsg)
	return my showDialog("❌ Failed to create Group from selection: " & argErrMsg, {uiTitle:"Add Cue", uiButtons:{"OK"}, uiDefault:1})
end uiAddGroupError

on uiFadeDuration(argFADE_DURATION)
	return my askInput("Fade duration (seconds):", {uiAnswer:(argFADE_DURATION as string), uiButtons:{"Cancel", "OK"}, uiDefault:"OK", uiTitle:"Add Cue"})
end uiFadeDuration

on uiAddListBlocked(argTARGET_LIST_NAME)
	return my showNotification("Cue list '" & argTARGET_LIST_NAME & "' does not exist and creation is not allowed.", {uiTitle:"Add Cue"})
end uiAddListBlocked

on uiCueAdded(argCueType, argListName)
	return my showNotification("Added \"" & argCueType & "\" to list \"" & argListName & "\"", {uiTitle:"Add Cue"})
end uiCueAdded

on uiAddFadeError(argMsg, argN)
	return my showDialog("⚠️ " & argMsg & return & "Error " & argN, {uiTitle:"Add Fade", uiButtons:{"OK"}, uiDefault:1})
end uiAddFadeError

on uiTargetMissing(argTARGET_CUE_NUMBER)
	return my showDialog("❌ Cue '" & argTARGET_CUE_NUMBER & "' not found.", {uiButtons:{"OK"}, uiDefault:"OK", uiTitle:"Cue Target"})
end uiTargetMissing

on uiRepeatError(argErrNum, argErrMsg)
	return my showAlert("Error in Random Repeat Cue", {uiDetail:("(" & argErrNum & ") " & argErrMsg)})
end uiRepeatError

on uiLoopError(argErrNum, argErrMsg)
	return my showAlert("Error in Loop Cue", {uiDetail:("(" & argErrNum & ") " & argErrMsg)})
end uiLoopError

on uiShuffleError(argErrNum, argErrMsg)
	return my showAlert("Error in Shuffle Group Playback", {uiDetail:("(" & argErrNum & ") " & argErrMsg)})
end uiShuffleError

on uiListNotFound(argTARGET_LIST_NAME)
	return my showDialog("Cue list with name \"" & argTARGET_LIST_NAME & "\" not found.", {uiButtons:{"OK"}, uiDefault:"OK", uiTitle:"Switch List Cue"})
end uiListNotFound

on uiListIndex(argUSER_CUE_LIST_INDEX)
	return my showDialog("Invalid cue list index: " & argUSER_CUE_LIST_INDEX, {uiButtons:{"OK"}, uiDefault:"OK", uiTitle:"Switch List Cue"})
end uiListIndex

on uiActiveList(argListLabel)
	return my showNotification("Switched to: " & argListLabel, {uiTitle:"Cue List Active"})
end uiActiveList

on uiReversePanic(argPanicCount, argStopCount)
	return my showNotification(((argPanicCount as string) & " panic / " & (argStopCount as string) & " stop"), {uiTitle:"Reverse Panic"})
end uiReversePanic

on uiPanicError(argErrMsg)
	return my showAlert("🔁 Panic Chain Error", {uiDetail:argErrMsg})
end uiPanicError

on uiReverseSummary(argPanicCount, argStopCount, argSkippedCount)
	return my showNotification(((argPanicCount as string) & " panic / " & (argStopCount as string) & " stop / " & (argSkippedCount as string) & " skipped"), {uiTitle:"Reverse Panic"})
end uiReverseSummary

on uiNothingArmed()
	return my showNotification("No armed cue found above.", {uiTitle:"Reverse Panic"})
end uiNothingArmed

on uiNavigationAlert(argMsgText)
	return my showAlert(argMsgText, {uiButtons:{"OK"}, uiDefault:"OK"})
end uiNavigationAlert

on uiOutputFilter(argUSER_OUTPUT_COLUMN, argUSER_THRESH)
	return my askInput("Enter output column number to filter (current: " & (argUSER_OUTPUT_COLUMN as string) & ")" & return &  "Only cues above threshold " & argUSER_THRESH &  " dBFS will be listed.", {uiAnswer:(argUSER_OUTPUT_COLUMN as string), uiButtons:{"Cancel", "OK"}, uiDefault:"OK", uiTitle:"Navigate Cues"})
end uiOutputFilter

on uiNavigationChoice(argDisplayList, argDialogTitle, argDefaultLine)
	return my chooseItems(argDisplayList, {uiPrompt:argDialogTitle, uiItems:argDefaultLine, uiTitle:argDialogTitle})
end uiNavigationChoice

on uiWaitSelection()
	return my showNotification("No cue selected!", {uiTitle:"Run Cue Wait Logic"})
end uiWaitSelection

on uiWaitError(argErrMsg)
	return my showAlert("Error in Run Cue Wait Logic", {uiDetail:argErrMsg, uiSeverity:"warning"})
end uiWaitError

on uiAutomatorError(argErrMsg)
	return my showDialog("Error launching Automator app:" & return & argErrMsg, {uiButtons:{"OK"}, uiDefault:"OK", uiTitle:"Launch Automator App"})
end uiAutomatorError

on uiExportFormat(argDialogTitle)
	return my showDialog("Choose export format:", {uiButtons:{"Cancel", "CSV (comma)", "TSV (tab)"}, uiDefault:"CSV (comma)", uiTitle:argDialogTitle})
end uiExportFormat

on uiExportNoApp(argDialogTitle)
	return my showDialog("QLab is not running.", {uiTitle:argDialogTitle, uiButtons:{"OK"}, uiDefault:"OK"})
end uiExportNoApp

on uiExportFolder()
	return my chooseFolder("Select export folder:")
end uiExportFolder

on uiExportComplete(argFullPath, argDialogTitle)
	return my showDialog("Export complete! Saved to: " & argFullPath, {uiTitle:argDialogTitle, uiButtons:{"OK"}, uiDefault:"OK"})
end uiExportComplete

on uiExportError(argErrMsg, argDialogTitle)
	return my showDialog("Failed to save: " & argErrMsg, {uiTitle:argDialogTitle, uiButtons:{"OK"}, uiDefault:"OK"})
end uiExportError

on uiBundleError(argErrNum, argErrMsg)
	return my showAlert("Error in Bundle & Organize Media", {uiDetail:("QLab/AppleScript error " & argErrNum & ": " & argErrMsg)})
end uiBundleError

on uiBundleComplete()
	return my showNotification("Bundle & Organize complete!", {uiTitle:"QLab"})
end uiBundleComplete

on uiNextVersion(argNextVersionChoices, argNextMinor, argProjectName, argOriginalVersion)
	return my chooseItems(argNextVersionChoices, {uiPrompt:"How do you want to increment the version number?", uiItems:{"Minor (" & argNextMinor & ")"}, uiTitle:(argProjectName & " v" & argOriginalVersion)})
end uiNextVersion

on uiVersionNote()
	return my askInput("Would you like to set a note for this version?", {uiTitle:"Version Note", uiAnswer:""})
end uiVersionNote

on uiLabelColor(argTheColors, argDefaultColor)
	return my chooseItems(argTheColors, {uiTitle:"Which color?", uiPrompt:"Label files with this color:", uiItems:{argDefaultColor}})
end uiLabelColor

on uiAutoSaveStopped()
	return my showDialog("AutoSave_DEMO has been stopped.", {uiButtons:{"OK"}, uiDefault:"OK", uiTimeout:5, uiTitle:"QLab AutoSave"})
end uiAutoSaveStopped

on uiBackupCreated(argBackupFileName)
	return my showNotification("Backup created: " & argBackupFileName & " (Old backups pruned if necessary)", {uiTitle:"QLab Auto Backup"})
end uiBackupCreated

on uiPlayerInfo(argInfoStr)
	return my showDialog(argInfoStr, {uiButtons:{"OK"}, uiDefault:1, uiTitle:"Media Player Control"})
end uiPlayerInfo

on uiPlaylistMissing(argPLAYLIST_NAME)
	return my showDialog("Playlist not found: " & argPLAYLIST_NAME, {uiButtons:{"OK"}, uiDefault:1, uiTitle:"Media Player Control"})
end uiPlaylistMissing

on uiSpotifyInfo(argPlayerMessage)
	return my showDialog(argPlayerMessage, {uiTitle:"Spotify", uiButtons:{"OK"}, uiDefault:1})
end uiSpotifyInfo

on uiPlayerMessage(argMsg)
	return my showDialog(argMsg, {uiButtons:{"OK"}, uiDefault:1, uiTitle:"Media Player Control"})
end uiPlayerMessage

on uiTidalError(argTheAction)
	return my showDialog("Unknown action in TIDAL simple mode: " & argTheAction, {uiButtons:{"OK"}, uiDefault:"OK", uiTitle:"Media Player Control"})
end uiTidalError

on uiAdjustInput(argThePrompt, argDialogTitle, argDefaultAnswer)
	return my askInput(argThePrompt, {uiTitle:argDialogTitle, uiAnswer:argDefaultAnswer, uiButtons:{"Cancel", "OK"}, uiDefault:"OK", uiCancel:"Cancel"})
end uiAdjustInput

on uiAdjustCustomInput(argThePrompt, argDialogTitle, argDefaultAnswer, argCustomButton, argDefaultButton)
	return my askInput(argThePrompt, {uiTitle:argDialogTitle, uiAnswer:argDefaultAnswer, uiButtons:(argCustomButton as list) & {"Cancel", "OK"}, uiDefault:argDefaultButton, uiCancel:"Cancel"})
end uiAdjustCustomInput

on uiAdjustExtraInput(argThePrompt, argDialogTitle, argDefaultAnswer, argCustomButton)
	return my askInput(argThePrompt, {uiTitle:argDialogTitle, uiAnswer:argDefaultAnswer, uiButtons:(argCustomButton as list) & {"Cancel", "OK"}, uiDefault:"OK", uiCancel:"Cancel"})
end uiAdjustExtraInput

on uiAdjustChoice(argTheChoice, argThePrompt, argDialogTitle)
	return my chooseItems(argTheChoice, {uiPrompt:argThePrompt, uiTitle:argDialogTitle, uiItems:item 1 of argTheChoice})
end uiAdjustChoice

on uiAdjustWait(argDialogTitle)
	return my showDialog("Please wait…", {uiTitle:argDialogTitle, uiIcon:1, uiButtons:{"OK"}, uiDefault:"OK", uiTimeout:1})
end uiAdjustWait

on uiAdjustProgress(argTimeString, argThisStep, argTotalSteps, argWhichCuesString, argDialogTitle)
	return my showDialog("Time elapsed: " & argTimeString & " – " & argThisStep & " of " & argTotalSteps & " " & argWhichCuesString &  " done…", {uiTitle:argDialogTitle, uiIcon:1, uiButtons:{"Cancel", "OK"}, uiDefault:"OK", uiCancel:"Cancel", uiTimeout:1})
end uiAdjustProgress

on uiAdjustAbort(argDialogTitle)
	return my showDialog("Process aborted due to errors!", {uiTitle:argDialogTitle, uiIcon:0, uiButtons:{"OK"}, uiDefault:"OK", uiTimeout:120})
end uiAdjustAbort

on uiAdjustDone(argOhDearString, argTimeString, argDialogTitle, argOhDearIcon)
	return my showDialog("Done." & argOhDearString & return & return & "(That took " & argTimeString & ".)", {uiTitle:argDialogTitle, uiIcon:argOhDearIcon, uiButtons:{"OK"}, uiDefault:"OK", uiTimeout:60})
end uiAdjustDone

on uiAdjustInvalid(argLevelsString, argDialogTitle)
	return my showDialog("\"" & argLevelsString & "\" is not a valid entry! Try again.", {uiTitle:argDialogTitle, uiIcon:0, uiButtons:{"OK"}, uiDefault:"OK", uiTimeout:5})
end uiAdjustInvalid

on uiAdjustLevels(argWhichCuesString, argPleaseConfirm, argDialogTitle)
	return my showDialog("Please confirm you wish to adjust levels thus for the " & argWhichCuesString & ":" &  return & return & argPleaseConfirm, {uiTitle:argDialogTitle, uiIcon:0, uiButtons:{"Cancel", "No, no! Stop! That's not right! Go back!", "OK"}, uiDefault:"OK", uiCancel:"Cancel"})
end uiAdjustLevels

on uiAdjustFile(argPromptHeader, argWhichCuesString)
	return my chooseMediaFile(argPromptHeader & return & return &  "Please select the File Target to set for the " & argWhichCuesString & ":", "public.audio")
end uiAdjustFile

on uiAdjustNames(argWhichCuesString, argPleaseConfirm, argDialogTitle)
	return my showDialog("Please confirm you wish to set the names as a series of this ilk for the " & argWhichCuesString &  ":" & return & return & argPleaseConfirm, {uiTitle:argDialogTitle, uiIcon:0, uiButtons:{"Cancel", "No, no! Stop! That's not right! Go back!", "OK"}, uiDefault:"OK", uiCancel:"Cancel"})
end uiAdjustNames

on uiAdjustNumbers(argWhichCuesString, argPleaseConfirm, argDialogTitle)
	return my showDialog("Please confirm you wish to set the Cue Numbers as a series of this ilk for the " & argWhichCuesString & ":" & return & return &  argPleaseConfirm, {uiTitle:argDialogTitle, uiIcon:0, uiButtons:{"Cancel", "No, no! Stop! That's not right! Go back!", "OK"}, uiDefault:"OK", uiCancel:"Cancel"})
end uiAdjustNumbers

on uiRevealSelection()
	return my showDialog("No cue selected! Please select a cue.", {uiButtons:{"OK"}, uiDefault:1, uiTitle:"Reveal target audio file in finder"})
end uiRevealSelection

on uiRevealTarget()
	return my showDialog("Selected cue does not have a file-based target (directly or via a single target).", {uiButtons:{"OK"}, uiDefault:1, uiTitle:"Reveal target audio file in finder"})
end uiRevealTarget

on uiRevealMissing()
	return my showDialog("File could not be revealed in Finder. It may have been moved or deleted.", {uiButtons:{"OK"}, uiDefault:1, uiTitle:"Reveal target audio file in finder"})
end uiRevealMissing

on uiRetargetMode()
	set replyRecord to my showDialog("🎧 Choose how to update media targets.", {uiTitle:"Re-Target Files", uiButtons:{"Cancel", "Replace File", "Relink Folder"}, uiDefault:"Replace File"})
	if button returned of replyRecord is "Replace File" then return "REPLACE"
	return "RELINK"
end uiRetargetMode

on uiRetargetSource(mediaKind)
	if mediaKind is "Audio" then return my chooseMediaFile("Choose the replacement audio file.", {"public.audio"})
	return my chooseMediaFile("Choose the replacement video file.", {"public.movie"})
end uiRetargetSource

on uiRetargetSearchFolder()
	return my chooseFolder("Select the folder to search for matching media files.")
end uiRetargetSearchFolder

on uiRetargetReview(details)
	my showDialog("🔎 " & details, {uiTitle:"Re-Target Files", uiButtons:{"Cancel", "Apply"}, uiDefault:"Apply", uiCancel:"Cancel"})
end uiRetargetReview

on uiRetargetSummary(details)
	my showAlert("🎧 Re-Target Files", {uiDetail:details})
end uiRetargetSummary

-- Index only requested names. An ambiguous match must never win by enumeration order.
on retargetIndex(folderPath, wantedNames, recursiveSearch)
	set fm to current application's NSFileManager's defaultManager()
	set rootURL to current application's NSURL's fileURLWithPath:folderPath
	set flags to 6 -- Skip packages and hidden files
	if not recursiveSearch then set flags to 7
	set entries to fm's enumeratorAtURL:rootURL includingPropertiesForKeys:{current application's NSURLIsRegularFileKey} options:flags errorHandler:(missing value)
	if entries is missing value then error "Cannot read the selected folder."
	set wanted to current application's NSSet's setWithArray:wantedNames
	set matchesByName to current application's NSMutableDictionary's dictionary()
	repeat
		set entryURL to entries's nextObject()
		if entryURL is missing value then exit repeat
		set leafName to entryURL's lastPathComponent()
		if (wanted's containsObject:leafName) as boolean then
			set attrs to entryURL's resourceValuesForKeys:{current application's NSURLIsRegularFileKey} |error|:(missing value)
			if attrs is missing value then error "Cannot inspect a matching file."
			if (attrs's objectForKey:(current application's NSURLIsRegularFileKey)) as boolean then
				if (matchesByName's objectForKey:leafName) is missing value then
					matchesByName's setObject:(entryURL's |path|()) forKey:leafName
				else
					matchesByName's setObject:"" forKey:leafName
				end if
			end if
		end if
	end repeat
	set candidates to {}
	repeat with leafName in wantedNames
		set matchPath to matchesByName's objectForKey:(contents of leafName)
		if matchPath is not missing value then set matchPath to matchPath as text
		set end of candidates to matchPath
	end repeat
	return candidates
end retargetIndex

on uiRetargetSelection()
	return my showDialog("No cues selected!", {uiButtons:{"Cancel"}, uiDefault:"Cancel", uiTitle:"Re-Target Files"})
end uiRetargetSelection

on uiRetargetConfirm(argMsg)
	return my showDialog(argMsg, {uiButtons:{"Cancel", "No", "Yes"}, uiDefault:"Yes", uiTitle:"Re-Target Files"})
end uiRetargetConfirm

on uiRetargetFolder()
	return my chooseFolder("Select folder to search missing files:")
end uiRetargetFolder

on uiRetargetComplete()
	return my showNotification("Re-targeting process completed.", {uiTitle:"QLab Retarget Media"})
end uiRetargetComplete

on uiRetargetError(argErrMsg)
	return my showAlert("Error in Retarget Script", {uiDetail:argErrMsg, uiSeverity:"warning"})
end uiRetargetError

on uiColorChoice(argColorList)
	return my chooseItems(argColorList, {uiTitle:"QLab Color Picker", uiPrompt:"Choose a color to apply to all selected cues/lists:", uiItems:{item 1 of argColorList}})
end uiColorChoice

on uiColorApplied(argSelectedColor, argCueCount)
	return my showNotification("Applied color '" & argSelectedColor & "' to " & argCueCount & " item(s).", {uiTitle:"QLab Color Picker"})
end uiColorApplied

on uiToggleInput(argMatchDesc, argSearchText)
	return my askInput("Enter exact cue numbers separated by commas, or a name that " & argMatchDesc & ":", {uiAnswer:argSearchText, uiButtons:{"OK"}, uiDefault:"OK", uiIcon:1, uiTitle:"QLab Multi Toggle"})
end uiToggleInput

on uiToggleEmpty()
	return my showDialog("Search string is empty.", {uiButtons:{"OK"}, uiDefault:"OK", uiTitle:"QLab Multi Toggle"})
end uiToggleEmpty

on uiToggleSelection()
	return my showDialog("No cue selected.", {uiButtons:{"OK"}, uiDefault:"OK", uiTitle:"QLab Multi Toggle"})
end uiToggleSelection

on uiToggleNoMatches(argSearchText)
	return my showDialog("No cues found matching \"" & argSearchText & "\".", {uiButtons:{"OK"}, uiDefault:"OK", uiTitle:"QLab Multi Toggle"})
end uiToggleNoMatches

on uiToggleDone(argCUE_PROPERTY, argAffectedCount)
	return my showNotification("Toggled \"" & argCUE_PROPERTY & "\" on " & argAffectedCount & " cue(s).", {uiTitle:"QLab Multi Toggle"})
end uiToggleDone

on uiToggleError(argPropName, argErrMsg, argErrNum)
	return my showAlert("Error in QLab Multi Toggle", {uiDetail:("Failed to set " & argPropName & ": " & argErrMsg & " (" & argErrNum & ")")})
end uiToggleError

on uiTrimWarning()
	return my showDialog("Trim Audio Silence." & return & return & "⚠️ Cues will briefly play at full volume." & return & "⚠️ Do not interact with QLab until the script finishes.", {uiTitle:"Trim Audio Silence"})
end uiTrimWarning

on uiTimeToggleDone(argCUE_PROPERTY, argCueCount)
	return my showNotification("Changed '" & argCUE_PROPERTY & "' on " & argCueCount & " cue(s).", {uiTitle:"QLab Time & Loops Multi Toggle"})
end uiTimeToggleDone

on uiTemplateChoice(argChoices)
	return my chooseItems(argChoices, {uiItems:{item 1 of argChoices}, uiPrompt:"🎛 Choose a template:", uiTitle:"Apply Cue Template"})
end uiTemplateChoice

on uiRoutingChoice(argModes)
	return my chooseItems(argModes, {uiItems:{item 1 of argModes}, uiPrompt:"🎚 Routing mode:", uiTitle:"Apply Cue Template"})
end uiRoutingChoice

on uiTemplateDone(argChosenName, argCueCount)
	return my showNotification((argChosenName & " · " & argCueCount & " cue(s) updated"), {uiTitle:"Apply Cue Template"})
end uiTemplateDone

on uiTemplateError(argWhy)
	return my showAlert("⚠️ Apply Cue Template", {uiDetail:argWhy})
end uiTemplateError

on uiTemplateNotice(argWhy)
	return my showNotification(argWhy, {uiTitle:"Apply Cue Template"})
end uiTemplateNotice

on uiLevelInput(argLEVEL_DB)
	return my askInput("Set level (delta or absolute):", {uiAnswer:(argLEVEL_DB as string), uiButtons:{"Cancel", "OK"}, uiDefault:"OK", uiTitle:"Set Level"})
end uiLevelInput

on uiLibraryError(argErrMsg)
	return my showAlert("Error Loading Applescript Utility", {uiDetail:("Could not load 'Applescript Utilities.scpt'. " & argErrMsg), uiSeverity:"critical"})
end uiLibraryError

on uiConversionSummary(argSummary)
	return my showNotification(argSummary, {uiTitle:"Audio Convert"})
end uiConversionSummary

on uiNormalizeNotice(argMsgText, argSubText)
	return my showNotification(argMsgText, {uiTitle:"Level Normalize", uiSubtitle:argSubText})
end uiNormalizeNotice

on uiLevelLibraryError(argErrMsg)
	return my showAlert("Error Loading Level Utility", {uiDetail:("Could not load 'Set Level.scpt'. " & argErrMsg), uiSeverity:"critical"})
end uiLevelLibraryError

on uiNormalizeWarning(argREFERENCE_LEVEL)
	return my showDialog("WARNING: This will change the main levels of all selected cues." & return & return & "Supported formats: wav, aiff, aif, flac, ogg, oga." & return & return & "Reference (LUFS): " & (argREFERENCE_LEVEL as string) & return & return & "PROCEED?", {uiButtons:{"Cancel", "OK"}, uiDefault:"OK", uiTitle:"Level Normalize"})
end uiNormalizeWarning

on uiNormalizeSelection()
	return my showAlert("No cue selected! Select at least one cue to normalize.", {uiSeverity:"warning"})
end uiNormalizeSelection

on uiNormalizeError(argErrMsg)
	return my showAlert("Error applying level", {uiDetail:("setLevelsForCue failed: " & argErrMsg), uiSeverity:"warning"})
end uiNormalizeError

on uiNormalizeSkipped(argSkippedMsg)
	return my showDialog(("✅ Level setting complete!" & return & return & argSkippedMsg), {uiButtons:"OK", uiDefault:"OK", uiTitle:"Level Normalize"})
end uiNormalizeSkipped

on uiNormalizeDone()
	return my showDialog("✅ Level setting complete!", {uiButtons:"OK", uiDefault:"OK", uiTitle:"Level Normalize"})
end uiNormalizeDone

on uiSkippedWarning(argSkippedMsg)
	return my showAlert(argSkippedMsg, {uiSeverity:"warning"})
end uiSkippedWarning

on uiNoAudio()
	return my showAlert("No audio cue selected to process!", {uiSeverity:"warning"})
end uiNoAudio

on uiSectionSelection()
	return my showAlert("Select at least one cue to add a section.", {uiSeverity:"warning"})
end uiSectionSelection

on uiShowModeError(argErrMsg)
	return my showAlert("Error in Toggle Show Mode", {uiDetail:argErrMsg})
end uiShowModeError

on uiTrimSummary(argSummaryText)
	return my showDialog(argSummaryText, {uiTitle:"Trim Audio Silence", uiButtons:{"OK"}, uiDefault:"OK"})
end uiTrimSummary

on uiTrimRetry(argPromptText)
	return my showDialog(argPromptText, {uiTitle:"Trim Audio Silence", uiButtons:{"Cancel", "Finish", "Retry Pending"}, uiDefault:"Finish"})
end uiTrimRetry

on uiNormalizeConfirm(argREFERENCE_LEVEL)
	return my showDialog(("⚠️ This will adjust the selected cues’ levels and update their LUFS notes." & return & return & "🎚 Reference: " & argREFERENCE_LEVEL & " LUFS" & return & return & "Proceed?"), {uiTitle:"Level Normalize", uiButtons:{"Cancel", "OK"}, uiDefault:"OK", uiCancel:"Cancel"})
end uiNormalizeConfirm

on uiNormalizeSummary(argResultTitle, argProcessedCues, argReportLines)
	return my showDialog((argResultTitle & return & "Cues normalized: " & argProcessedCues & argReportLines), {uiTitle:"Level Normalize", uiButtons:{"OK"}, uiDefault:"OK"})
end uiNormalizeSummary

on uiAccessibilityError()
	return my showAlert("UI scripting failed", {uiDetail:"Allow QLab to control your Mac in Accessibility settings.", uiSeverity:"critical", uiButtons:{"Cancel", "OK"}, uiDefault:2, uiCancel:1})
end uiAccessibilityError


on uiFadePreset(presetLabels)
	return my chooseItems(presetLabels, {uiTitle:"Add Fade", uiPrompt:"🎛 Choose a custom Fade preset:"})
end uiFadePreset


-- Compatibility with UUID-bound scripts
on checkedWorkspaceID(candidateIDs, requestedID)
	if requestedID is missing value or requestedID is "" then
		if (count candidateIDs) is not 1 then error "Open one QLab workspace or configure QS_TARGET_ID."
		set requestedID to item 1 of candidateIDs
	end if
	if requestedID is missing value or requestedID is "" then error "Missing workspace ID."
	set matchesFound to 0
	repeat with candidate in candidateIDs
		if (contents of candidate) is requestedID then set matchesFound to matchesFound + 1
	end repeat
	if matchesFound is not 1 then error "Workspace closed or ambiguous."
	return requestedID
end checkedWorkspaceID


-- Compatibility with UUID-bound scripts
on bindWorkspace(majorVersion, requestedID, allowPicker)
	my initEditOnly()
	try
		if majorVersion is 0 then
			set appID to id of application "QLab"
			if appID is not in {"com.figure53.QLab.4", "com.figure53.QLab.5"} then error "QLab 4 or 5 required."
			set majorVersion to last character of appID
		else
			set appID to "com.figure53.QLab." & majorVersion
		end if
		set callerID to id of current application
		if callerID is in {"com.figure53.QLab.4", "com.figure53.QLab.5"} and callerID is not appID then error "Wrong QLab library version."
		if requestedID is "" and not allowPicker then
			set otherID to "com.figure53.QLab.4"
			if majorVersion as text is "4" then set otherID to "com.figure53.QLab.5"
			set otherRunning to false
			try
				set otherRunning to application id otherID is running
			end try
			if otherRunning and callerID is not appID then error "Two QLab versions running. Configure QS_TARGET_ID."
		end if
		using terms from application "QLab"
			if not (application id appID is running) then error "Required QLab version is not running."
			tell application id appID
				set knownIDs to unique id of every workspace
				if allowPicker and requestedID is "" and (count knownIDs) > 0 then
					set choices to {}
					repeat with k in knownIDs
						set targetKey to contents of k
						set projectLabel to q number of (first workspace whose unique id is targetKey)
						set end of choices to (projectLabel & " — " & targetKey)
					end repeat
					set picked to choose from list choices with prompt "Choose QLab workspace to export:"
					if picked is false then return missing value
					repeat with i from 1 to count choices
						if item i of choices is item 1 of picked then set requestedID to item i of knownIDs
					end repeat
				end if
				set targetKey to my checkedWorkspaceID(knownIDs, requestedID)
				set hits to every workspace whose unique id is targetKey
				if (count hits) is not 1 then error "Workspace unavailable."
				if unique id of item 1 of hits is not targetKey then error "Workspace changed."
				if EDIT_ONLY then
					if show mode of item 1 of hits is not false then return missing value
				end if
				return targetKey
			end tell
		end using terms from
	on error why
		display notification why with title "QLab Scripts"
		return missing value
	end try
end bindWorkspace


on mediaFolderRoot(wsPath)
	if wsPath is missing value or wsPath is "" then error "Save the workspace before processing media."
	set wsText to wsPath as text
	if wsText does not start with "/" then set wsText to POSIX path of (wsPath as alias)
	set rootPath to ((current application's NSString's stringWithString:wsText)'s stringByDeletingLastPathComponent()) as text
	if rootPath is "" or rootPath is "/" then error "Invalid workspace folder."
	return rootPath
end mediaFolderRoot

on mediaOperation(parameters)
	set helper to missing value
	repeat with libraryRoot in {path to library folder from user domain, path to library folder from local domain}
		try
			set helper to ((libraryRoot as text) & "Script Libraries:Qlab:MediaTools.py") as alias
			exit repeat
		end try
	end repeat
	if helper is missing value then error "Install MediaTools.py with Manager."
	set cmd to "export PATH=/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin; python3 -I " & quoted form of POSIX path of helper
	repeat with arg in parameters
		set cmd to cmd & " " & quoted form of (arg as text)
	end repeat
	return do shell script cmd
end mediaOperation

on showOperation(parameters)
	set helper to missing value
	repeat with libraryRoot in {path to library folder from user domain, path to library folder from local domain}
		try
			set helper to ((libraryRoot as text) & "Script Libraries:Qlab:ShowControl.py") as alias
			exit repeat
		end try
	end repeat
	if helper is missing value then error "Install ShowControl.py with Manager."
	set cmd to "export PATH=/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin; python3 -I " & quoted form of POSIX path of helper
	repeat with arg in parameters
		set cmd to cmd & " " & quoted form of (arg as text)
	end repeat
	return do shell script cmd
end showOperation

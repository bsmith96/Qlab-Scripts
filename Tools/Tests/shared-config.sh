#!/bin/bash
# Pure option resolution. No workspace, OSC or cues.
set -eu
cd "$(dirname "$0")/../.."
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
osacompile -o "$tmp/lib.scpt" "Scripts/Applescript Utilities.applescript"
for version in 4 5; do
osascript - "$tmp/lib.scpt" "$version" <<'AS'
global LEVEL_SCOPE, PATCH_NAME, LEVEL_POPUP, GROUP_POPUP, FADE_POPUP, FADE_INTENSITY
global HEADING_POSITION, MEMO_AUTO_CONTINUE, FORBIDDEN_EXTENSIONS, APPLY_TO
global QS_CONTEXT, WORKSPACE_DEFAULTS, TARGET_CUE_NUMBER, AUTO_START, GROUP_CUE_NUMBER
global RETARGET_MODE, RETARGET_SCOPE, SHOW_MODE_CHECK, SHOW_NOTIFICATION, LOG_DETAILS
global PLAY_COUNT, LOOP_INFINITE, RATE_VALUE, PRESERVE_PITCH, USE_INTEGRATED_FADE, LOCK_FADE_TO_START_END
on run argv
 set u to load script POSIX file (item 1 of argv)
 set v to (item 2 of argv) as integer
 set u's libraryMajor to v
 set QS_CONTEXT to {"app","test"}
 set WORKSPACE_DEFAULTS to {"test", {{"PATCH_NAME","test patch"},{"LEVEL_SCOPE","cue"},{"LEVEL_POPUP",true},{"FADE_INTENSITY",0.75},{"PLAY_COUNT",3}}}
 set LEVEL_SCOPE to "main"
 set LEVEL_POPUP to false
 u's initLevelConfig()
 if LEVEL_SCOPE is not "main" or LEVEL_POPUP or PATCH_NAME is not "test patch" then error "Level precedence"
 u's initFadeConfig()
 u's initCueConfig()
 if FADE_POPUP or GROUP_POPUP or FADE_INTENSITY is not 0.75 then error "Fade settings"
 u's initHeadingConfig()
 if MEMO_AUTO_CONTINUE then error "Heading continue"
 if HEADING_POSITION is not "section" then error "Default heading position"
 repeat with placement in {"after", "before", "section"}
  set HEADING_POSITION to contents of placement
  u's initHeadingConfig()
  if HEADING_POSITION is not (contents of placement) then error "Explicit heading position"
 end repeat
 u's initNamingFor("q name")
 if APPLY_TO is not "q name" or FORBIDDEN_EXTENSIONS is not {".aaf",".mp3",".wav",".mp4",".mov"} then error "Naming"
 u's initTimeLoopsConfig()
 if PLAY_COUNT is not 3 or not LOOP_INFINITE or RATE_VALUE is not 1.0 or not PRESERVE_PITCH or USE_INTEGRATED_FADE or LOCK_FADE_TO_START_END then error "Time and loops"
 u's initUndoGoConfig()
 if SHOW_NOTIFICATION or LOG_DETAILS then error "Undo"
 u's initShowModeConfig()
 u's initRetargetConfig()
 if not SHOW_MODE_CHECK or RETARGET_MODE is not "ASK" or RETARGET_SCOPE is not "SELECTED" then error "Show and retarget"
 u's initShuffleConfig()
 if GROUP_CUE_NUMBER is not "FOLD001" then error "Shuffle"
 set WORKSPACE_DEFAULTS to {"different", {{"TARGET_CUE_NUMBER","wrong"}}}
 if v is 4 then
  u's initLoopConfig()
  if TARGET_CUE_NUMBER is not "AMB006" or not AUTO_START then error "Loop"
 else
  u's initRandomRepeatConfig()
  if TARGET_CUE_NUMBER is not "AMB999" then error "Random repeat"
 end if
 return "Settings OK for " & v
end run
AS
done

#!/bin/bash
# Native macOS file operations for AppleScriptObjC.
set -euo pipefail
export PATH=/usr/bin:/bin:/usr/sbin:/sbin
umask 077
action=$1; state=$2; root=$3; shift 3
# Structured mode is requested only by the Manager. Plain CLI output remains the
# same format used by tests and existing integrations.
case "$action" in
 refs) log_category=Git ;;
 download) if [[ "${1:-}" == github ]]; then log_category=Git; else log_category=Installation; fi ;;
 prepare) log_category=Compilation ;;
 apply|uninstall|uninstall-preview|rollback) log_category=Installation ;;
 workspace-sources) log_category=Workspace ;;
 *) log_category=System ;;
esac
emit(){
 local level=$1 category=$2; shift 2
 if [[ "${QLAB_MANAGER_STRUCTURED_LOG:-0}" == 1 ]]; then
  printf '@@QLAB\t%s\t%s\t%s\n' "$level" "$category" "$*"
 else printf '%s\n' "$*"; fi
}
emit_stream(){
 local level=$1 category=$2 line
 if [[ "${QLAB_MANAGER_STRUCTURED_LOG:-0}" != 1 ]]; then cat; return; fi
 while IFS= read -r line || [[ -n "$line" ]]; do emit "$level" "$category" "$line"; done
}
resources="$(cd "$(dirname "$0")" && pwd)"
. "$resources/Runtime.sh"
. "$resources/Github.sh"
manifest=.qlab-manager-manifest.tsv
[[ "$state" = /* && "$root" = /* && "$root" != / && "$root" != "$HOME" && "$root" != "$state" ]] || exit 2
mkdir -p "$state"
mkdir "$state/.lock" 2>/dev/null || { emit ERROR System "Manager busy; another operation is running." >&2; exit 3; }
trap 'rmdir "$state/.lock"' EXIT
die(){ emit ERROR "$log_category" "$*" >&2; exit 1; }
sha(){ shasum -a 256 < "$1" | cut -d' ' -f1; }
no_links(){ [[ ! -L "$1" ]] || die "Symbolic link not supported: $1"; if [[ -d "$1" ]]; then [[ -z "$(find "$1" -type l -print -quit)" ]] || die "Symbolic links found: $1"; fi; }
valid(){ [[ "$1" != *$'\n'* && "$1" != *$'\r'* && "$1" != *$'\t'* ]] || die "Unsupported filename: $1"; }
safe(){ valid "$1"; [[ -n "$1" && "$1" != /* && "$1" != .. && "$1" != ../* && "$1" != */../* && "$1" != */.. && "$1" != "$manifest" ]] || die "Unsafe path: $1"; }
hash(){
 if [[ ! -e "$1" ]]; then echo '-'
 elif [[ -f "$1" ]]; then sha "$1"
 elif [[ -d "$1" ]]; then
  (cd "$1"; find . -print | LC_ALL=C sort | while IFS= read -r f; do valid "$f"; if [[ -f "$f" ]]; then printf 'F\t%s\t%s\t%s\n' "$f" "$(stat -f '%Lp' "$f")" "$(sha "$f")"; elif [[ -d "$f" ]]; then printf 'D\t%s\n' "$f"; else die "Unsupported item: $f"; fi; done) | shasum -a 256 | cut -d' ' -f1
 else die "Unsupported item: $1"; fi
}
idle(){
 if [[ "${QLAB_MANAGER_TEST_ONLY:-0}" == 1 && ( "$root" == /tmp/* || "$root" == /private/tmp/* ) ]]; then return; fi
 if pgrep -x QLab >/dev/null || pgrep -x 'QLab 5' >/dev/null || pgrep -x 'QLab 4' >/dev/null || pgrep -x 'QLab 3' >/dev/null; then die "Quit QLab before modifying the shared library."; fi
}
lookup(){ awk -F '\t' -v k="$1" '$1==k{print;exit}' "$2"; }
templates="$HOME/Library/Application Support/QLab/Templates"
if [[ "${QLAB_MANAGER_TEST_ONLY:-0}" == 1 ]]; then
 [[ "$root" == /tmp/* || "$root" == /private/tmp/* ]] || die "Test root must be temporary."
 templates="$state/test-templates"
fi
# Old releases logged installation but did not own arbitrary user documents.
legacy_installed(){
 local name=$1 digest=$2
 grep -Fqx -- $'@@QLAB\tSUCCESS\tInstallation\tInstalled template resource: '"$name" "$state"/operation.* 2>/dev/null &&
 grep -Fqx -- $'NEW\t'"$name"$'\t'"$digest" "$state"/plan.*/templates.tsv 2>/dev/null
}
valid_workspace5(){
 [[ "$(plutil -extract '$archiver' raw "$1" 2>/dev/null)" == NSKeyedArchiver ]] &&
 LC_ALL=C grep -aq QLabShortVersionString "$1" && LC_ALL=C grep -aq cueLists "$1"
}
prepare_templates(){
 local f name rel h status dest before legacy oldhash marker ext=".qlab$major"
 [[ "$major" != 5 ]] || ext=.qlab5template
 : > "$plan/templates.tsv"
 mkdir "$plan/templates"
 for f in "$source/../Templates/"*".qlab$major"; do
  [[ -f "$f" && ! -L "$f" ]] || continue
  name="${f##*/}"; safe "$name"
  [[ "$name" != *_dev.qlab[345] ]] || continue
  if [[ "$major" == 5 ]]; then
   if ! valid_workspace5 "$f"; then emit WARNING Installation "Skipped invalid QLab 5 workspace: $name"; continue; fi
   name="${name}template"
  fi
  ditto "$f" "$plan/templates/$name"
  cmp -s "$f" "$plan/templates/$name" || die "Template copy failed: $name"
 done
 for f in "$plan/templates/"*"$ext"; do
  [[ -f "$f" ]] || continue
  rel="${f#"$plan/templates/"}"; safe "$rel"; h="$(sha "$f")"
  dest="$templates/$rel"; status=NEW; before=-; oldhash=-
  marker="$state/template-ownership/$rel.sha"
  if [[ -e "$dest" || -L "$dest" ]]; then
   status=PRESERVE
   if [[ "$rel" == *.qlab5template && -f "$dest" && ! -L "$dest" ]]; then
    before="$(sha "$dest")"
    if [[ "$before" == "$h" ]]; then status=UNCHANGED
    elif [[ -f "$marker" && ! -L "$marker" && "$(cat "$marker")" == "$before" ]]; then status=UPDATE
    fi
   fi
  fi
  if [[ "$rel" == *.qlab5template && "$status" != PRESERVE ]]; then
   legacy="${rel%template}"
   if [[ -f "$templates/$legacy" && ! -L "$templates/$legacy" ]]; then
    oldhash="$(sha "$templates/$legacy")"
    if ! legacy_installed "$legacy" "$oldhash"; then oldhash=-; fi
   fi
  fi
  printf '%s\t%s\t%s\t%s\t%s\n' "$status" "$rel" "$h" "$before" "$oldhash" >> "$plan/templates.tsv"
 done
}
apply_templates(){
 local status rel h dest tmp before oldhash legacy marker backup
 [[ -f "$plan/templates.tsv" ]] || return 0
 while IFS=$'\t' read -r status rel h before oldhash; do
  case "$status" in NEW|UPDATE|UNCHANGED) ;; *) continue;; esac
  safe "$rel"
  case "$rel" in */*) die "Unexpected template path.";; *.qlab[34]|*.qlab5template) ;; *) die "Unexpected template format. Prepare again.";; esac
  dest="$templates/$rel"
  [[ ! -L "$templates" && ! -L "$(dirname "$dest")" ]] || die "Linked template directory refused."
  [[ -f "$plan/templates/$rel" && ! -L "$plan/templates/$rel" && "$(sha "$plan/templates/$rel")" == "$h" ]] || die "Staged template changed. Prepare again."
  marker="$state/template-ownership/$rel.sha"
  if [[ "$status" == NEW ]]; then
   if [[ -e "$dest" || -L "$dest" ]]; then emit WARNING Installation "Preserved existing template: $rel"; continue; fi
  elif [[ ! -f "$dest" || -L "$dest" || "$(sha "$dest")" != "$before" ]]; then
   emit WARNING Installation "Preserved changed template: $rel"; continue
  fi
  if [[ "$status" != UNCHANGED ]]; then
   mkdir -p "$(dirname "$dest")"
   tmp="$(mktemp "$(dirname "$dest")/.qlab-template.XXXXXX")"
   cp "$plan/templates/$rel" "$tmp"
   [[ "$(sha "$tmp")" == "$h" ]] || die "Invalid template copy: $rel"
   if [[ "$status" == UPDATE ]]; then
    [[ "$rel" == *.qlab5template && -f "$marker" && ! -L "$marker" && "$(cat "$marker")" == "$before" ]] || die "Template ownership changed."
    backup="$(mktemp -d "$state/template-backup.XXXXXX")"
    ditto "$dest" "$backup/$rel"
    [[ "$(sha "$backup/$rel")" == "$before" && "$(sha "$dest")" == "$before" ]] || die "Template changed during backup."
    mv -f "$tmp" "$dest"
    emit INFO Installation "Previous template: $backup/$rel"
   else
    mv -n "$tmp" "$dest"
    if [[ -e "$tmp" ]]; then rm -f "$tmp"; emit WARNING Installation "Preserved existing template: $rel"; continue; fi
   fi
   if [[ "$rel" == *.qlab5template ]]; then
    mkdir -p "$state/template-ownership"
    tmp="$(mktemp "$state/template-ownership/.hash.XXXXXX")"
    echo "$h" > "$tmp"; mv "$tmp" "$marker"
   fi
   emit SUCCESS Installation "Installed template resource: $rel"
  fi
  if [[ "$rel" == *.qlab5template && "$oldhash" != - && -n "$oldhash" ]]; then
   legacy="${rel%template}"
   if [[ -f "$templates/$legacy" && ! -L "$templates/$legacy" && "$(sha "$templates/$legacy")" == "$oldhash" && "$(sha "$dest")" == "$h" ]] && legacy_installed "$legacy" "$oldhash"; then
    backup="$(mktemp -d "$state/template-backup.XXXXXX")"
    mv "$templates/$legacy" "$backup/$legacy"
    emit SUCCESS Installation "Archived legacy workspace: $backup/$legacy"
   fi
  fi
 done < "$plan/templates.tsv"
}
stage_folder(){
 local base=$1 kind=$2 plan=$3 f rel dest h old p oldsource oldhash sourceRel rc compilerLog
 while IFS= read -r -d '' f; do
  rel="${f#"$base"/}"; safe "$rel"
  case "/$rel" in */QLabExchange/*|*"/QLab Advanced Scripts Manager"*|*/Templates/*|*/.git/*|*"/Download and compile script.applescript"|*"/Download and compile script.scpt"|*"/Import scripts as cues or linked.applescript"|*"/Import scripts as cues or linked.scpt") continue;; esac
  # Keep the runtime paths shared by embedded Recalls and the Perl worker.
  if [[ "$kind" == version && "$major" =~ ^[45]$ ]]; then
   case "$rel" in
    "Tools/Cue Expiration/Cue Expiration Control.applescript"|"Tools/Cue Expiration/Update Cue Expiration.applescript"|"Tools/Cue Expiration/Cue Expiration Monitor.applescript"|"Tools/Cue Expiration/exp-engine.pl"|"Tools/Cue Expiration/exp-monitor.pl") rel="Tools/${rel##*/}" ;;
   esac
  fi
  if [[ "$kind" == recall && "$f" != *.applescript && "$f" != *.scpt ]]; then continue; fi
  if [[ "$kind" == recall ]]; then dest="Recall Script/$rel"
  elif [[ "$f" == *.applescript ]]; then dest="${rel%.applescript}.scpt"
  elif [[ "$kind" == common && "$rel" == ShowCuePicker.swift ]]; then dest=ShowCuePicker
  elif [[ "$kind" == common && ( "$rel" == MediaTools.py || "$rel" == ShowControl.py ) ]]; then dest="$rel"
  elif [[ "$f" == *.scpt || "$f" == *.app || ( "$f" == */r128x-cli && "$source" != "$plan/input/Scripts" ) ]]; then dest="$rel"
  elif [[ "$kind" == version && "$major" =~ ^[45]$ && ( "$rel" == Tools/exp-engine.pl || "$rel" == Tools/exp-monitor.pl ) ]]; then dest="$rel"
  else continue; fi
  if [[ "$kind" == version && "$major" =~ ^[45]$ ]]; then dest="V$major/$dest"; fi
  safe "$dest"
  sourceRel="${f#"$source"/}"; valid "$sourceRel"
  [[ -z "$(lookup "$dest" "$plan/seen.tsv")" ]] || die "Destination collision: $dest"
  printf '%s\t%s\n' "$dest" "$sourceRel" >> "$plan/seen.tsv"
  mkdir -p "$(dirname "$plan/tree/$dest")"
  h="$(hash "$f")"
  if [[ "$dest" == ShowCuePicker ]]; then h="$(sha "$resources/Native/ShowCuePicker")"; fi
  old="$(lookup "$dest" "$plan/old.tsv")"
  if [[ -n "$old" ]]; then IFS=$'\t' read -r p oldsource oldhash <<< "$old"; else oldsource=-; oldhash=-; fi
  if [[ "$h" == "$oldsource" && -e "$root/$dest" && "$(hash "$root/$dest")" == "$oldhash" ]]; then
   ditto "$root/$dest" "$plan/tree/$dest"
   printf '%s\tREUSED\n' "$dest" >> "$plan/results.tsv"
  elif [[ "$kind" == common && "$rel" == ShowCuePicker.swift ]]; then
   install -m 700 "$resources/Native/ShowCuePicker" "$plan/tree/$dest"
   printf '%s\tCOPIED\n' "$dest" >> "$plan/results.tsv"
  elif [[ "$kind" != recall && "$f" == *.applescript ]]; then
   printf 'Compiling: %s\n' "$sourceRel" | tee -a "$plan/build.log" | emit_stream INFO Compilation
   compilerLog="$(mktemp "$plan/compiler.XXXXXX")"
   if osacompile -o "$plan/tree/$dest" "$f" > "$compilerLog" 2>&1; then
    tee -a "$plan/build.log" < "$compilerLog" | emit_stream WARNING Compilation
    [[ -f "$plan/tree/$dest" ]] || die "Compiler reported success without an output: $sourceRel"
    printf '%s\tCOMPILED\n' "$dest" >> "$plan/results.tsv"
    if [[ "${QLAB_MANAGER_STRUCTURED_LOG:-0}" == 1 ]]; then emit SUCCESS Compilation "Compiled: $sourceRel"; fi
   else
    rc=$?
    if [[ "${QLAB_MANAGER_STRUCTURED_LOG:-0}" == 1 ]]; then emit ERROR Compilation "Compilation failed: $sourceRel (exit $rc)"; fi
    tee -a "$plan/build.log" < "$compilerLog" | emit_stream ERROR Compilation
    printf '%s\t%s\t%s\n' "$dest" "$sourceRel" "$rc" >> "$plan/failed.tsv"
    printf '%s\tFAILED\n' "$dest" >> "$plan/results.tsv"
    {
     printf '\n%s (compiler exit %s)\n' "$sourceRel" "$rc"
     if [[ -e "$root/$dest" ]]; then
      printf '  Previous installed file will be preserved.\n'
     else
      printf '  Not installed.\n'
     fi
     cat "$compilerLog"
    } >> "$plan/compile-errors.log"
    # Never stage a partial .scpt or change the previous manifest entry.
    rm -rf "$plan/tree/$dest"
    rm -f "$compilerLog"
    continue
   fi
   rm -f "$compilerLog"
  else
   ditto "$f" "$plan/tree/$dest"
   printf '%s\tCOPIED\n' "$dest" >> "$plan/results.tsv"
  fi
  printf '%s\t%s\t%s\n' "$dest" "$h" "$(hash "$plan/tree/$dest")" >> "$plan/new.tsv"
 done < <(if [[ "$kind" == recall ]]; then find "$base" -type d -name '*.app' -prune -o -type f ! -name '.DS_Store' -print0
 elif [[ "$kind" == common ]]; then find "$base" \( -type d \( -name 'V[0-9]*' -o -name 'Recall Script' -o -name 'Recall Scripts' \) \) -prune -o \( -type d -name '*.app' -print0 -prune \) -o -type f -print0
 else find "$base" \( -type d -name '*.app' -print0 -prune \) -o -type f -print0; fi)
}
# Runtime source is an explicit allowlist; never copy recordings or developer tests.
logger_files=(session_notes.py control.py timing.py logger.py event_writer.py recovery.py wire.py report.html midi.swift project.py marker.c OpenProject.applescript exports.json)
logger_rel="V5/Tools/Show Logger Runtime"
snapshot_logger(){
 local src=$1 target=$2 f dir
 [[ -d "$src" && ! -L "$src" ]] || die "Show Logger runtime source missing; choose the complete repository."
 mkdir -p "$target"
 for f in "${logger_files[@]}"; do
  dir="$src"
  if [[ -d "$src/Engine" ]]; then
   case "$f" in
    *.swift|*.c|*.applescript) dir="$src/Native";;
    *.html) dir="$src/Web";;
    *) dir="$src/Engine";;
   esac
  fi
  [[ -d "$dir" && ! -L "$dir" && -f "$dir/$f" && ! -L "$dir/$f" ]] || die "Show Logger runtime dependency missing: $f"
  ditto "$dir/$f" "$target/$f"
 done
}
stage_logger(){
 local src="$source/../Show Logger Runtime Source" stage="$plan/tree/$logger_rel" h old p oldsource oldhash f app log
 [[ "$major" =~ ^[45]$ && -f "$source/V$major/Tools/Show Logger.applescript" ]] || return 0
 [[ -d "$src" ]] || die "Show Logger missing from this snapshot. Check Tools/QLabLogger in the repository, then choose Install / Update again."
 [[ -f "$plan/tree/V$major/Tools/Show Logger.scpt" ]] || die "Show Logger action could not compile; runtime update not prepared."
 grep -Fq 'resolveLoggerRuntime' "$source/V$major/Tools/Show Logger.applescript" || die "This Show Logger source predates managed runtime support. Choose a compatible source."
 no_links "$src"
 h="$( { hash "$src"; sha "$resources/Native/marker-send"; sha "$resources/Native/midi"; } | shasum -a 256 | cut -d' ' -f1)"
 printf '%s\t%s\n' "$logger_rel" 'Tools/QLabLogger' >> "$plan/seen.tsv"
 old="$(lookup "$logger_rel" "$plan/old.tsv")"
 if [[ -n "$old" ]]; then IFS=$'\t' read -r p oldsource oldhash <<< "$old"; else oldsource=-; oldhash=-; fi
 mkdir -p "$(dirname "$stage")"
 if [[ "$h" == "$oldsource" && -d "$root/$logger_rel" && "$(hash "$root/$logger_rel")" == "$oldhash" ]]; then
  ditto "$root/$logger_rel" "$stage"
  printf '%s\tREUSED\n' "$logger_rel" >> "$plan/results.tsv"
 else
  mkdir "$stage"
  for f in "${logger_files[@]}"; do
   case "$f" in marker.c|OpenProject.applescript) continue;; esac
   install -m 600 "$src/$f" "$stage/$f"
  done
  log="$plan/show-logger-build.log"
  install -m 700 "$resources/Native/marker-send" "$resources/Native/midi" "$stage/"
  if ! /usr/bin/osacompile -o "$stage/Show Logger Launcher.app" "$src/OpenProject.applescript" >>"$log" 2>&1; then
   cat "$log" >&2; die "Show Logger runtime build failed. Existing installation preserved."
  fi
  chmod 700 "$stage/marker-send"
  app="$stage/Show Logger Launcher.app"
  /usr/bin/plutil -replace CFBundleIdentifier -string com.antoniondc.showlogger.launcher "$app/Contents/Info.plist"
  /usr/bin/plutil -replace CFBundleURLTypes -json '[{"CFBundleURLName":"Show Logger","CFBundleURLSchemes":["qlabshowlogger"]}]' "$app/Contents/Info.plist"
  /usr/bin/codesign --force --sign - "$app" >>"$log" 2>&1
  "$runtime/bin/python3" -B "$stage/control.py" --help >>"$log" 2>&1 || die "Show Logger runtime validation failed."
  printf '%s\tCOPIED\n' "$logger_rel" >> "$plan/results.tsv"
 fi
 printf '%s\t%s\t%s\n' "$logger_rel" "$h" "$(hash "$stage")" >> "$plan/new.tsv"
}
register_logger(){
 [[ "${QLAB_MANAGER_TEST_ONLY:-0}" != 1 ]] || return 0
 local app="$root/$logger_rel/Show Logger Launcher.app"
 if [[ -d "$app" ]]; then
  /System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister -f "$app" || emit WARNING Installation "Register Show Logger Launcher manually."
 fi
}

transaction(){
 local tx parent
 parent="$(dirname "$root")"; mkdir -p "$parent"; no_links "$root"
 tx="$(mktemp -d "$parent/.qlab-manager-transaction.XXXXXX")"; mkdir "$tx/candidate"
 if [[ -d "$root" ]]; then ditto "$root" "$tx/candidate"; fi
 echo "$tx"
}
commit(){
 local tx=$1 expected=$2
 [[ "$(hash "$root")" == "$expected" ]] || die "Library changed during review; prepare again."
 if [[ "$action" != apply ]]; then idle; fi
 echo "$root" > "$tx/root"; hash "$tx/candidate" > "$tx/after.sha"
 if [[ -e "$root" ]]; then mv "$root" "$tx/previous"; else touch "$tx/previous-missing"; fi
 if ! mv "$tx/candidate" "$root"; then [[ ! -e "$tx/previous" ]] || mv "$tx/previous" "$root"; die "Activation failed. Backup: $tx"; fi
 echo "$tx" > "$state/last-transaction.tmp"; mv "$state/last-transaction.tmp" "$state/last-transaction"
 if [[ "$action" == apply ]]; then echo "$tx" > "$plan/activated"; else rm -f "$state/plan-current"; fi
 printf '\n'; emit SUCCESS Installation "Backup: $tx"
}
# Limit cleanup to confirmed retirements, never arbitrary missing source files.
archive_allowed(){
 local replacement
 case "$1" in
  V5/Files/AutoSave.app|V5/Files/AutoSave.scpt) return 0 ;;
  "Recall Script/Audio convertion.applescript") replacement="Recall Script/Media Convert.applescript" ;;
  "V5/Cue/Inspector/Audio Level/Route cues to template.scpt") replacement="V5/Cue/Inspector/Audio Level/Apply Cue Template.scpt" ;;
  *) return 1 ;;
 esac
 case "$(lookup "$replacement" "$plan/new.tsv")" in "") return 1 ;; esac
 awk -F '\t' -v k="$replacement" '$2==k && $1 ~ /^(NEW|UNCHANGED|UPDATE|ADOPT)$/ {ok=1} END {exit !ok}' "$plan/plan.tsv"
}
report_plan(){
  failedCount="$(wc -l < "$plan/failed.tsv" | tr -d ' ')"
  if [[ "$failedCount" != 0 ]]; then
   emit WARNING Compilation "QLab $major — preparation completed with compilation errors"; printf '\n' 
  else
   emit SUCCESS Compilation "QLab $major — staged compilation completed"; printf '\n' 
  fi
  awk -F '\t' '{n[$2]++} END {printf "Compiled successfully: %d\nCompilation failed: %d\nReused unchanged: %d\nCopied without compilation: %d\n",n["COMPILED"],n["FAILED"],n["REUSED"],n["COPIED"]}' "$plan/results.tsv"
  if [[ "$failedCount" != 0 ]]; then
   printf '\nFAILED SCRIPTS (%s)\n' "$failedCount"
   emit_stream ERROR Compilation < "$plan/compile-errors.log"
   printf '\n'; emit WARNING Installation "Failed scripts are excluded from the update; existing copies are preserved."
   emit WARNING Dependencies "Review dependencies before applying a partial update."
  fi
  printf '\nTEMPLATES — QLab %s (custom documents preserved)\n' "$major"
  awk -F '\t' '{printf "%-16s %s\n",$1,$2} $1=="NEW" && $2 ~ /^audio\//{a++;next} $5!="-" {printf "ARCHIVE          %s\n",substr($2,1,length($2)-8)} $1=="NEW" || $1=="UPDATE" || $5!="-" {n++} END{printf "Templates: %d\nResources: %d\n",n,a}' "$plan/templates.tsv"
  printf '\nUPDATE PLAN\n'
  awk -F '\t' '{n[$1]++} END {for(s in n) printf "%s: %d\n",s,n[s]}' "$plan/plan.tsv" | sort
  printf '\n'
  while IFS=$'\t' read -r itemStatus itemPath; do
   [[ "$itemStatus" != UNCHANGED ]] || continue
   line="$(printf '%-16s %s' "$itemStatus" "$itemPath")"
   case "$itemStatus" in
    COMPILE_FAILED) emit ERROR Compilation "$line" ;;
    LEGACY|CONFLICT|RETIRED) emit WARNING Installation "$line" ;;
    *) emit INFO Installation "$line" ;;
   esac
  done < "$plan/plan.tsv"
  printf '\nLEGACY: unmanaged, explicit adoption required.\nCONFLICT / RETIRED / EXCLUDED / COMPILE_FAILED: preserved.\nFull compiler log: %s\nPrepared plan: %s\n' "$plan/build.log" "$plan"
}
valid_repo(){ [[ "$1" =~ ^https://github\.com/[A-Za-z0-9_.-]+/[A-Za-z0-9_.-]+(\.git)?$ ]] || die "Use an HTTPS GitHub repository URL."; }
case "$action" in
 refs)
  origin=$1; valid_repo "$origin"
  repo=${origin#https://github.com/}; repo=${repo%.git}
  github_refs | LC_ALL=C sort -u
  ;;
 download)
  method=$1; ref=$2; origin=$3; tmp="$(mktemp -d "$state/source.XXXXXX")"
  trap 'rm -rf "$tmp"; rmdir "$state/.lock"' EXIT
  if [[ "$method" == github ]]; then
   valid_repo "$origin"
   [[ -n "$ref" && "$ref" != -* ]] || die "Invalid branch or tag."
   repo=${origin#https://github.com/}; repo=${repo%.git}
   github_snapshot
  elif [[ "$method" == local ]]; then
   origin="${origin%/}"
   if [[ -d "$origin/Scripts" ]]; then src="$origin/Scripts"
   elif [[ "${origin##*/}" == Scripts ]]; then src="$origin"
   else die "Choose the repository containing Scripts or its Scripts folder. Refusing to scan the repository root."; fi
   revision="Local snapshot $(date '+%F %T')"
  else die "Invalid source method"; fi
  [[ -d "$src" ]] || die "Scripts not found."; [[ ! -L "$src" ]] || die "Scripts must not be a link."
  mkdir "$tmp/Scripts"
  /usr/bin/rsync -a --exclude='QLabExchange/' --exclude='QLab Advanced Scripts Manager*' --exclude='Templates/' --exclude='.git/' --exclude='Download and compile script.*' --exclude='Import scripts as cues or linked.*' "$src/" "$tmp/Scripts/"
  no_links "$tmp/Scripts"
  shared="$(dirname "$src")/Tools/Shared"
  if [[ -d "$shared" ]]; then
   [[ ! -L "$shared" && ! -L "$(dirname "$shared")" ]] || die "Shared dependency folders must not be links."
   if [[ -f "$shared/ShowCuePicker.swift" && ! -L "$shared/ShowCuePicker.swift" ]]; then
    cp "$shared/ShowCuePicker.swift" "$tmp/Scripts/ShowCuePicker.swift"
   elif grep -qs 'pickShowCues(' "$src/Applescript Utilities.applescript"; then
    die "Missing Tools/Shared/ShowCuePicker.swift. Choose the complete repository."
   fi
   for helper in MediaTools.py ShowControl.py; do
    [[ -f "$shared/$helper" && ! -L "$shared/$helper" ]] || die "Missing or invalid Tools/Shared/$helper"
    cp "$shared/$helper" "$tmp/Scripts/$helper"
   done
  fi
  if [[ -f "$src/V5/Tools/Show Logger.applescript" || -f "$src/V4/Tools/Show Logger.applescript" ]]; then
   toolsDir="$(dirname "$src")/Tools"
   loggerSource="$toolsDir/QLabLogger"
   if [[ ! -e "$loggerSource" && ! -L "$loggerSource" ]]; then loggerSource="$toolsDir/Show Logger"; fi
   [[ ! -L "$toolsDir" && ! -L "$loggerSource" ]] || die "Show Logger source folders must not be links."
   if [[ -d "$loggerSource" && ! -L "$loggerSource" ]]; then snapshot_logger "$loggerSource" "$tmp/Show Logger Runtime Source"
   else emit WARNING Dependencies "Missing Tools/QLabLogger (formerly Tools/Show Logger). Choose the full repository for Show Logger."; fi
  fi
  templateSource="$(dirname "$src")/Templates"
  if [[ -d "$templateSource" && ! -L "$templateSource" ]]; then
   mkdir "$tmp/Templates"
   for f in "$templateSource/"*.qlab[345]; do
    [[ -f "$f" && ! -L "$f" ]] || continue
    valid "$f"; ditto "$f" "$tmp/Templates/${f##*/}"
   done
  fi
  if [[ "$method" == github ]]; then rm -rf "$tmp/repo"; fi
  echo "$revision" > "$tmp/revision"; echo "$tmp" > "$state/source-current.tmp"; mv "$state/source-current.tmp" "$state/source-current"
  trap 'rmdir "$state/.lock"' EXIT
  rm -f "$state/plan-current"
  emit SUCCESS "$log_category" "Source ready: $origin"
  emit INFO "$log_category" "Revision: $revision"
  emit INFO "$log_category" "No installed files changed."
  ;;
 prepare)
  # A failed preparation must never leave an earlier plan available.
  rm -f "$state/plan-current"
  major=$1; recall=${2:-yes}; [[ "$recall" == yes || "$recall" == no ]] || die "Invalid Recall Script option."; [[ "$major" =~ ^[345]$ ]] || die "Unsupported QLab version."
  [[ -f "$state/source-current" ]] || die "Download a source first."
  source="$(cat "$state/source-current")/Scripts"; [[ -d "$source/V$major" ]] || die "No V$major folder. No version fallback."
  no_links "$source"; no_links "$root"
  plan="$(mktemp -d "$state/plan.XXXXXX")"; mkdir "$plan/tree"
  : > "$plan/old.tsv"; [[ ! -f "$root/$manifest" ]] || cp "$root/$manifest" "$plan/old.tsv"
  : > "$plan/new.tsv"; : > "$plan/plan.tsv"; : > "$plan/build.log"
  : > "$plan/seen.tsv"; : > "$plan/results.tsv"; : > "$plan/failed.tsv"; : > "$plan/compile-errors.log"
  hash "$root" > "$plan/library.sha"
  prepare_templates
  if [[ -f "$source/ShowCuePicker.swift" || -d "$source/../Show Logger Runtime Source" || -f "$source/Applescript Utilities.applescript" ]]; then
   if [[ -f "$source/ShowCuePicker.swift" && ! -x "$resources/Native/ShowCuePicker" ]]; then
    die "Missing native helpers. Use the packaged Manager or run BuildNative.sh Native in Source."
   fi
   ensure_runtime
   mkdir "$plan/input"
   ditto "$source" "$plan/input/Scripts"
   if [[ -d "$source/../Show Logger Runtime Source" ]]; then
    no_links "$source/../Show Logger Runtime Source"
    ditto "$source/../Show Logger Runtime Source" "$plan/input/Show Logger Runtime Source"
   fi
   source="$plan/input/Scripts"
   "$runtime/bin/python3" -IB "$resources/BindRuntime.py" "$plan/input" "$runtime"
  fi
  printf '%s\n' "$major" > "$plan/isolated-layout"
  stage_folder "$source" common "$plan"; stage_folder "$source/V$major" version "$plan"
  if [[ "$major" =~ ^[45]$ && ( -f "$source/V$major/Tools/Update Cue Expiration.applescript" || -f "$source/V$major/Tools/Cue Expiration/Update Cue Expiration.applescript" ) ]]; then
   helpers=(exp-engine.pl)
   if [[ "$major" == 5 ]]; then helpers+=(exp-monitor.pl)
   else
    [[ -f "$plan/tree/V4/Tools/Cue Expiration Monitor.scpt" ]] || die "QLab 4 expiration monitor missing."
   fi
   for helper in "${helpers[@]}"; do
    [[ -f "$plan/tree/V$major/Tools/$helper" ]] || die "Cue Expiration dependency missing: $helper"
    /usr/bin/perl -c "$plan/tree/V$major/Tools/$helper" || die "Invalid Cue Expiration dependency: $helper"
   done
  fi
  logger_rel="V$major/Tools/Show Logger Runtime"
  stage_logger
  if [[ "$major" =~ ^[45]$ && -f "$source/Applescript Utilities.applescript" ]]; then
   util="$plan/tree/Applescript Utilities.scpt"
   [[ -f "$util" ]] || die "Could not compile Applescript Utilities.applescript. No files were installed. See $plan/build.log"
   /usr/bin/osadecompile "$util" | grep 'on versionedLibraryFile(' >/dev/null || die "Choose a source with version-aware Utilities 1.10.0 or newer."
   touch "$plan/isolated-utilities"
  fi
  if [[ "$recall" == yes ]]; then
   if [[ -d "$source/Recall Script" ]]; then stage_folder "$source/Recall Script" recall "$plan"; elif [[ -d "$source/Recall Scripts" ]]; then stage_folder "$source/Recall Scripts" recall "$plan"; fi
  else emit INFO Compilation "Recall Scripts excluded; previously installed copies preserved."; fi
  if [[ "$source" == "$plan/input/Scripts" ]]; then rm -rf "$plan/input"; fi
  while IFS=$'\t' read -r rel sourcehash newhash; do
   old="$(lookup "$rel" "$plan/old.tsv")"; actual="$(hash "$root/$rel")"
   if [[ "$actual" == - ]]; then status=NEW
   elif [[ -z "$old" ]]; then if [[ "$actual" == "$newhash" ]]; then status=ADOPT; else status=LEGACY; fi
   else IFS=$'\t' read -r p oldsource oldhash <<< "$old"
    if [[ "$actual" != "$oldhash" ]]; then status=CONFLICT
    elif [[ "$actual" == "$newhash" && "$sourcehash" == "$oldsource" ]]; then status=UNCHANGED
    else status=UPDATE; fi
   fi
   printf '%s\t%s\n' "$status" "$rel" >> "$plan/plan.tsv"
  done < "$plan/new.tsv"
  while IFS=$'\t' read -r rel sourceRel rc; do
   printf 'COMPILE_FAILED\t%s\n' "$rel" >> "$plan/plan.tsv"
  done < "$plan/failed.tsv"
  while IFS=$'\t' read -r rel a b; do
   # A compile failure is not a retired script; keep its original manifest entry.
   if [[ -z "$(lookup "$rel" "$plan/seen.tsv")" ]]; then
    safe "$rel"
    status=RETIRED
    if [[ ( "$rel" =~ ^V[45]/ && "$rel" != "V$major/"* ) || ( "$recall" == no && "$rel" == 'Recall Script/'* ) ]]; then
     status=EXCLUDED
    elif archive_allowed "$rel"; then
     actual="$(hash "$root/$rel")"
     if [[ "$actual" == - || "$actual" == "$b" ]]; then status=ARCHIVE; else status=CONFLICT; fi
    fi
    printf '%s\t%s\n' "$status" "$rel" >> "$plan/plan.tsv"
   fi
  done < "$plan/old.tsv"
  echo "$plan" > "$state/plan-current.tmp"; mv "$state/plan-current.tmp" "$state/plan-current"
  report_plan
  ;;
 apply)
  adopt=${1:-no}; [[ -f "$state/plan-current" ]] || die "Prepare first."
  plan="$(cat "$state/plan-current")"; [[ -z "${2:-}" || "$plan" == "$2" ]] || die "Reviewed plan was replaced. Prepare and review again."; expected="$(cat "$plan/library.sha")"; no_links "$root"
  if [[ -f "$plan/isolated-layout" && "$(cat "$plan/isolated-layout")" == 4 ]]; then logger_rel="V4/Tools/Show Logger Runtime"; fi
  if [[ -f "$plan/activated" ]]; then
   tx="$(cat "$plan/activated")"
   [[ "$tx" == "$(cat "$state/last-transaction")" && "$(hash "$root")" == "$(cat "$tx/after.sha")" ]] || die "Library changed after activation."
   register_logger
   apply_templates
   rm -f "$state/plan-current"
   echo "Completed remaining installation steps."
   exit 0
  fi
  [[ "$(hash "$root")" == "$expected" ]] || die "Library changed; discard and prepare again."
  [[ -f "$plan/isolated-layout" ]] || die "Prepare again with this Manager before applying."
  if [[ -f "$plan/isolated-utilities" ]]; then
   utilStatus="$(awk -F '\t' '$2=="Applescript Utilities.scpt"{print $1}' "$plan/plan.tsv")"
   case "$utilStatus" in
    ADOPT|UPDATE|NEW|UNCHANGED) ;;
    LEGACY) [[ "$adopt" == yes ]] || die "Review and adopt the shared Utilities before installing versioned scripts." ;;
    CONFLICT)
     utilName="Applescript Utilities.scpt"
     reason="Installation blocked. $utilName differs from the last managed installation."
     if cmp -s "$root/$utilName" "$plan/tree/$utilName"; then
      die "$reason It matches the selected build. To reinstall, back up the file outside the library, move the original out and prepare a new plan."
     fi
     revision="$(cat "$(cat "$state/source-current")/revision" 2>/dev/null || true)"
     case "$revision" in
      "Local snapshot "*) hint="Check the Local path and compare the installed file with the Local Folder build." ;;
      ?*) hint="This plan uses GitHub. For unpublished changes, select Local Folder and set Local path to your repository." ;;
      *) hint="Check the selected source and compare it with the installed file." ;;
     esac
     die "$reason $hint Preserve local edits before reinstalling. No files were changed." ;;
    COMPILE_FAILED) die "Could not compile Applescript Utilities.applescript. No files were installed. See $plan/build.log" ;;
    *) die "Applescript Utilities.scpt is missing from the update plan or has an unsupported status. Check the source and prepare a new plan." ;;
   esac
  fi
  for dependency in "$logger_rel" V5/Tools/exp-engine.pl V5/Tools/exp-monitor.pl V4/Tools/exp-engine.pl "V4/Tools/Cue Expiration Monitor.scpt"; do
   dependencyStatus="$(awk -F '\t' -v p="$dependency" '$2==p{print $1}' "$plan/plan.tsv")"
   case "$dependencyStatus" in
    CONFLICT) die "Resolve dependency conflict before applying: $dependency" ;;
    LEGACY) [[ "$adopt" == yes ]] || die "Review and adopt the existing dependency before applying: $dependency" ;;
   esac
 
  done
  failedCount="$(awk -F '\t' '$1=="COMPILE_FAILED"{n++} END {print n+0}' "$plan/plan.tsv")"
  eligibleCount="$(awk -F '\t' -v adopt="$adopt" '$1=="NEW" || $1=="ADOPT" || $1=="UPDATE" || $1=="ARCHIVE" || ($1=="LEGACY" && adopt=="yes"){n++} END {print n+0}' "$plan/plan.tsv")"
  if [[ "$eligibleCount" == 0 ]]; then
   apply_templates
  rm -f "$state/plan-current"
   emit INFO Installation "No eligible changes; conflicts, legacy files and compile failures preserved."
   echo "Skipped compilation failures: $failedCount"
   if [[ "$failedCount" != 0 ]]; then printf '\n'; emit_stream ERROR Compilation < "$plan/compile-errors.log"; printf '\nFull compiler log: %s\n' "$plan/build.log"; fi
   exit 0
  fi
  tx="$(transaction)"; cp "$plan/old.tsv" "$tx/manifest.tmp"; total=0
  while IFS=$'\t' read -r status rel; do
   safe "$rel"
   if [[ "$status" == ARCHIVE ]]; then
    archive_allowed "$rel" || die "Unexpected archive request: $rel"
    prior="$(lookup "$rel" "$root/$manifest")"
    [[ -n "$prior" && -z "$(lookup "$rel" "$plan/seen.tsv")" ]] || die "Not retired: $rel"
    if [[ -e "$tx/candidate/$rel" ]]; then
     [[ "$(hash "$tx/candidate/$rel")" == "${prior##*$'\t'}" ]] || die "Modified file: $rel"
     mkdir -p "$tx/retired/$(dirname "$rel")"
     mv "$tx/candidate/$rel" "$tx/retired/$rel"
    fi
    awk -F '\t' -v k="$rel" '$1!=k' "$tx/manifest.tmp" > "$tx/manifest.next"
    mv "$tx/manifest.next" "$tx/manifest.tmp"
    total=$((total+1))
    continue
   fi
   case "$status" in COMPILE_FAILED|CONFLICT|RETIRED|EXCLUDED|UNCHANGED) continue;; LEGACY) [[ "$adopt" == yes ]] || continue;; NEW|ADOPT|UPDATE) ;; *) die "Unknown plan status: $status";; esac
   line="$(lookup "$rel" "$plan/new.tsv")"; IFS=$'\t' read -r p stagedSource stagedHash <<< "$line"; [[ "$(hash "$plan/tree/$rel")" == "$stagedHash" ]] || die "Staged file changed: $rel"; mkdir -p "$(dirname "$tx/candidate/$rel")"; rm -rf "$tx/candidate/$rel"; ditto "$plan/tree/$rel" "$tx/candidate/$rel"
   awk -F '\t' -v k="$rel" '$1!=k' "$tx/manifest.tmp" > "$tx/manifest.next"; printf '%s\n' "$line" >> "$tx/manifest.next"; mv "$tx/manifest.next" "$tx/manifest.tmp"; total=$((total+1))
  done < "$plan/plan.tsv"
  [[ "$total" == "$eligibleCount" ]] || die "Eligible plan count changed."
  cp "$tx/manifest.tmp" "$tx/candidate/$manifest"; commit "$tx" "$expected"
  register_logger
  apply_templates
  rm -f "$state/plan-current"
  emit SUCCESS Installation "$total items applied; unknown files preserved."
  echo "Skipped compilation failures: $failedCount"
  if [[ "$failedCount" != 0 ]]; then printf '\n'; emit_stream ERROR Compilation < "$plan/compile-errors.log"; printf '\nFull compiler log: %s\n' "$plan/build.log"; fi
  ;;
 discard)
  if [[ -f "$state/plan-current" ]]; then
   [[ "$(cat "$state/plan-current")" == "${1:-}" ]] || die "Different plan active. Refresh status."
   rm -f "$state/plan-current"
  fi
  echo "Plan discarded. No installed files changed."
  ;;
 uninstall-preview)
  no_links "$root"; [[ -f "$root/$manifest" ]] || die "No managed manifest. Legacy files will not be removed."
  hash "$root" > "$state/uninstall-reviewed.sha"
  while IFS=$'\t' read -r rel a b; do safe "$rel"; if [[ "$(hash "$root/$rel")" == "$b" ]]; then emit INFO Installation "REMOVE    $rel"; else emit WARNING Installation "PRESERVE  $rel (modified or missing)"; fi; done < "$root/$manifest"
  ;;
 uninstall)
  idle; no_links "$root"; [[ -f "$root/$manifest" ]] || die "No managed manifest."
  expected="$(hash "$root")"; [[ -f "$state/uninstall-reviewed.sha" && "$(cat "$state/uninstall-reviewed.sha")" == "$expected" ]] || die "Preview uninstall again before applying."
  tx="$(transaction)"; : > "$tx/manifest.tmp"; total=0
  while IFS=$'\t' read -r rel a b; do safe "$rel"; if [[ "$(hash "$root/$rel")" == "$b" ]]; then rm -rf "$tx/candidate/$rel"; total=$((total+1)); else printf '%s\t%s\t%s\n' "$rel" "$a" "$b" >> "$tx/manifest.tmp"; fi; done < "$root/$manifest"
  [[ "$total" != 0 ]] || { echo "No unchanged managed files to remove."; exit 0; }
  cp "$tx/manifest.tmp" "$tx/candidate/$manifest"; commit "$tx" "$expected"; rm -f "$state/uninstall-reviewed.sha"; emit SUCCESS Installation "$total managed items removed; custom files preserved."
  ;;
 rollback)
  idle; [[ -f "$state/last-transaction" ]] || die "No transaction backup."
  tx="$(cat "$state/last-transaction")"; [[ "$tx" == "$(dirname "$root")"/.qlab-manager-transaction.* && "$(cat "$tx/root")" == "$root" ]] || die "Invalid backup."
  no_links "$root"; [[ "$(hash "$root")" == "$(cat "$tx/after.sha")" ]] || die "Library changed after last transaction. Automatic rollback refused. Backup: $tx"
  [[ -d "$tx/previous" || -f "$tx/previous-missing" ]] || die "Backup unavailable."
  undo="$(mktemp -d "$(dirname "$root")/.qlab-manager-rollback.XXXXXX")"; mv "$root" "$undo/replaced"
  if [[ -d "$tx/previous" ]]; then
   if ! ditto "$tx/previous" "$undo/restored" || ! mv "$undo/restored" "$root"; then mv "$undo/replaced" "$root"; die "Rollback failed; current library restored."; fi
  fi
  register_logger
  rm -f "$state/plan-current" "$state/last-transaction"; emit SUCCESS Installation "Rollback complete. Replaced version saved at $undo/replaced"
  ;;
 workspace-sources)
  no_links "$root"; [[ -f "$root/$manifest" && -f "$state/last-transaction" ]] || die "No managed library update and backup."
  tx="$(cat "$state/last-transaction")"; [[ "$tx" == "$(dirname "$root")"/.qlab-manager-transaction.* && "$(cat "$tx/root")" == "$root" ]] || die "Invalid backup."
  no_links "$tx/previous"
  while IFS=$'\t' read -r rel a b; do
    safe "$rel"
    if [[ "$rel" == 'Recall Script/'*.applescript && -f "$tx/previous/$rel" && -f "$root/$rel" && "$(hash "$root/$rel")" == "$b" && "$(hash "$tx/previous/$rel")" != "$b" ]]; then printf '%s\n' "$rel"; fi
  done < "$root/$manifest"
  ;;
 status)
  printf 'Install root: %s\n' "$root"
  if [[ -d "$root" ]]; then
   printf 'Installed scripts: %s\n' "$(find "$root" -type d -name '*.app' -prune -o -type f \( -name '*.scpt' -o -name '*.applescript' \) -print | wc -l | tr -d ' ')"
  else echo 'Installed scripts: 0'; fi
  if [[ -f "$root/$manifest" ]]; then printf 'Managed items: %s\n' "$(wc -l < "$root/$manifest" | tr -d ' ')"; else echo 'Managed items: 0 (legacy installation not adopted)'; fi
  [[ ! -f "$state/source-current" ]] || printf 'Source: %s\n' "$(cat "$(cat "$state/source-current")/revision")"
  if [[ -f "$state/plan-current" ]]; then
   plan="$(cat "$state/plan-current")"
   if [[ "$plan" == "$state"/plan.* && -f "$plan/isolated-layout" && -f "$plan/plan.tsv" ]]; then
    major="$(cat "$plan/isolated-layout")"
    echo "Saved review:"
    if [[ -f "$plan/activated" ]]; then echo "Library already activated. Retry remaining steps only."; fi
    report_plan
   fi
  fi
  [[ ! -f "$state/last-transaction" ]] || printf 'Latest backup: %s\n' "$(cat "$state/last-transaction")"
  ;;
 *) die "Unknown action: $action";;
esac

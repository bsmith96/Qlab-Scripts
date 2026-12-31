[Home](Home)  ›  [Guide index](Contents)

# 📐 Library defaults

Shared fallback values from Utilities. Check the script page for the settings it actually uses. See [precedence](Configuration).

| Key | Fallback | Purpose |
|---|---|---|
| `SHOW_SEL_MODE` | `"B"` | Show selection mode |
| `RUN_MODE_DEFAULT` | `"PROMPT"` | Initial prompt or run behavior |
| `APPEND_TARGET_TO_NAME` | `false` | Include the resolved target’s display name |
| `USE_DIRECT_SELECTION_TARGET` | `false` | Target the selection even when it already points to another cue |
| `TARGET_LIST_NAME` | `""` | An empty name uses the current list in Add Cue and Create Line Check Cues and the index in Switch List Cue. |
| `CUE_TYPE` | `"start"` | New cue type, for example audio, start, fade or group |
| `CREATE_LIST_IF_MISSING` | `true` | Create an absent destination |
| `ADD_CUE_POPUP` | `false` | Ask for a list |
| `SHOW_NOTIFICATIONS` | `true` | Show completion notices |
| `SKIP_IF_DISARMED` | `false` | Skip disarmed cues in QLab 5 |
| `SET_CUE_ARMED` | `true` | Arm new cues |
| `SET_CUE_AUTOLOAD` | `false` | Enable automatic loading |
| `SET_CUE_FLAGGED` | `false` | Flag new cues |
| `SET_CUE_CONTINUE` | `"do_not_continue"` | Use do_not_continue, auto_continue or auto_follow |
| `FADE_DURATION` | Workspace template (plain Fade) | Fade length in seconds |
| `FADE_MODE` | Workspace template | Absolute destination or relative change |
| `FADE_STOP_TARGET` | Workspace template | Enable stopping the target at the end |
| `FADE_POPUP` | `"simple"` in Fade Recalls | Off, simple or advanced |
| `FORBIDDEN_EXTENSIONS` | `{".aaf", ".mp4", ".mov"}` | Filename suffixes to strip |
| `NORMALIZE_TO_LOWER` | `true` | Convert names to lowercase |
| `REMOVE_DOUBLE_SPACES` | `true` | Collapse repeated spaces |
| `REMOVE_LEADING_NUMBERS` | `true` | Strip numeric prefixes |
| `ADD_PREFIX_SUFFIX` | `false` | Apply additional naming text |
| `APPLY_TO` | `"q number"` | Cue field to modify |
| `REFERENCE_LEVEL` | `-24` | Loudness target in LUFS |
| `LEVEL_MATRIX_LIST` | `{{0, 0}}` | Matrix positions. {{0, 0}} addresses the master |
| `LEVEL_DB` | `0` | Gain or delta in dB |
| `RELATIVE_MODE` | `false` | Apply a change relative to existing values |
| `LEVEL_POPUP` | `false` | Ask for a level when supported |
| `USER_CUE_LIST_INDEX` | `1` | One-based list position |
| `PRESERVE_PLAYHEAD` | `false` | Retain the playback position when switching |
| `CUE_PROPERTY` | `"armed"` | Select armed, flagged or autoload |
| `MULTITOGGLE_POPUP` | `false` | Ask for a search string |
| `MULTITOGGLE_EXACT_MATCH` | `false` | Require a full match instead of a substring |
| `MULTITOGGLE_SCOPE_SELECTED_ONLY` | `true` | Restrict changes to selected cues |
| `DEFAULT_INCREMENT` | `1` | Distance between successive numbers |
| `PREFIX_POPUP` | `true` | Ask for leading text |
| `SUFFIX_POPUP` | `false` | Ask for trailing text |
| `INCREMENT_POPUP` | `false` | Ask for the numbering interval |
| `USE_GROUP_SUFFIX` | `true` | Apply group suffix rules |
| `EXTENDED_COLORS` | `true` | Include the extended palette |
| `COLOR_NAME` | `"red"` | Named cue color |
| `AUTO_THRESHOLD` | `true` | Estimate silence boundaries automatically |
| `TRIM_START_ENABLED` | `true` | Trim the leading edge |
| `TRIM_END_ENABLED` | `true` | Trim the trailing edge |
| `START_PAD_MS` | `1` | Keep this many milliseconds before detected audio |
| `END_PAD_MS` | `50` | Keep this many milliseconds after detected audio |
| `START_THRESHOLD_DB` | `-40` | Manual start detection level in dB |
| `END_THRESHOLD_DB` | `-45` | Manual end detection level in dB |
| `TARGET_FORMAT` | `"auto"` | Output format such as wav, aif, flac or mp3 |
| `BIT_DEPTH` | `"auto"` | Output sample precision in bits |
| `SAMPLE_RATE` | `"auto"` | Samples per second |
| `PREFERRED_TOOL` | `"auto"` | Requested conversion tool, subject to format support |
| `AUTO_CONVERT_AUDIO` | `true` | Permit conversion of unsupported media |
| `USER_APP` | `"None"` | Player to control |
| `USER_MODE` | `"complete"` | Simple or complete control interface |
| `ACTION_TO_PERFORM` | `"fadein"` | Player command such as play, pause or fadein |
| `FADE_TIME` | `3` | Player fade duration |
| `FADE_TARGET_VOLUME` | `256` | End volume in player-specific units |
| `FADE_SOURCE_VOLUME` | `0` | Initial volume in player-specific units |
| `SPOTIFY_ARG` | `""` | Media URI, file or URL for the selected action |
| `SEARCH_TERM` | `""` | Player search query |
| `PLAYLIST_NAME` | `"My Top Rated"` | Playlist to open |
| `VOLUME_PERCENT` | `80` | Volume expressed as a percentage |
| `ENABLE_EQ` | `false` | Enable player equalization where available |
| `SHUFFLE_PLAYLIST` | `true` | Request shuffled playback |
| `REPEAT_PLAYLIST` | `true` | Request playlist repeat |
| `SET_VOLUME` | `0` | Player volume value |
| `SCRIPT_LANG` | `"pt"` | Language for supported script prompts |
| `NAVCUES_POPUP` | `true` | Show navigation choices |
| `USER_PRESELECT_CUE` | `true` | Preselect the next or previous match |
| `USER_INCLUDE_INDIRECT_MEDIA` | `false` | Include media reached through a target |
| `USER_DIRECTION` | `"forward"` | Search forward or previous |
| `USER_CUE_MODE` | `"SHARED"` | Filter by target, status, media type or output |
| `USER_OUTPUT_COLUMN` | `1` | Output column to inspect |
| `USER_THRESH` | `-100` | Output search threshold in dB |
| `LINE_CHECK_POPUP` | `true` | Show line check options |
| `SOUNDCHECK_MODE` | `"audio"` | Line check source mode |
| `FOLLOW_WAIT` | `1` | Delay in seconds. Empty text requests manual operation |
| `HEADING_POSITION` | `"section"` | Heading placement |
| `MEMO_AUTO_CONTINUE` | `false` | Continue from the inserted Memo |
| `SECTION_NAME` | `"==== New Section ===="` | Suggested heading text |
| `TEMPLATE_GROUP_NAME` | `"Routing templates"` | Group containing routing presets |
| `TEMPLATE_POPUP` | `true` | Ask which template to use |

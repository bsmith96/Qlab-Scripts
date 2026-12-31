# Qlab Scripts

[![GitHub license](https://img.shields.io/github/license/bsmith96/Qlab-Scripts.svg)](https://github.com/bsmith96/Qlab-Scripts/blob/master/LICENSE)
[![GitHub release](https://img.shields.io/github/release/bsmith96/Qlab-Scripts.svg)](https://GitHub.com/bsmith96/Qlab-Scripts/releases/)

[![ko-fi](https://ko-fi.com/img/githubbutton_sm.svg)](https://ko-fi.com/F1F120U9I)

## Local source map

[Inventory and migration review](Inventario.md) · [Bundle Manager](Tools/Bundle%20QLab/LEIA-ME.md) · [QLab Remote](Tools/QLab%20Remote/Leia-me.md)

Open [Manager 0.1.26](Tools/QLab%20Advanced%20Scripts%20Manager%20/QLab%20Advanced%20Scripts%20Manager%200.1.26.app) or [build from source](Tools/QLab%20Advanced%20Scripts%20Manager%20/Source). First setup downloads verified private copies of Python, FFmpeg and FFprobe. See the [pre-validation log](Docs/Registro-de-testes.md) for reported issues.

## Introduction

This is a collection of scripts for Figure 53's **Qlab** show control software. I started out working with scripts which have been shared freely online, and evolved into editing these scripts, and more recently creating brand new scripts to automate parts of my workflow.

In all scripts that I have adapted from publically available versions, I have credited the original author in the `@source` tag, in the header of the file.

Some scripts are meant for regular use while programming (such as level bumps, creating fades for cues, and creating mixing desk recall midi cues). Some scripts are intended for one-off use (such as creating line-check cues). A few scripts are very specifically designed for my workflow ("choose desk to program" and "speaker polarity check" specifically), so unless you recreate my qlab template directly, these may not be as useful. However, they could still be useful if you would like to adapt them!

## Utilities 1.16.0 — integration copy

Use matching versions of the library, installed scripts and embedded Recall sources. A copy of this directory does not change the installed Script Libraries. Test in a separate environment before deploying to a show machine. User-domain scripts take priority over local-domain scripts. A stale user copy may shadow a newer system installation.

### Execution

The default policy allows both modes. Uncomment `set EDIT_ONLY to true` in a Recall to require Edit mode. Callers can declare `global EXECUTION_POLICY` and set it to `"EDIT_ONLY"`, `"SHOW_ONLY"`, `"ALWAYS"` or `"INHERIT"`. INHERIT uses EDIT_ONLY. Show Mode itself bypasses this restriction to permit a return to Edit mode.

Utilities captures the front workspace ID at entry and passes the context through runLinked. When an originating ID is known, declare `global ORIGIN_WORKSPACE_ID` and provide that ID before dispatch. Without it, the front workspace is the only known origin. Never hard-code a workspace ID in a reusable template. CSV export uses the captured workspace. AutoSave stops if it cannot obtain a project path.

### Configuration

Explicit caller values take precedence, including false, zero and empty text. Typed workspace defaults can be passed as `global WORKSPACE_DEFAULTS` with the value `{wsID, {{"LEVEL_POPUP", false}, {"SCRIPT_LANG", "pt"}}}`. The ID must match the execution context. No Memo scan runs on GO. Use initGlobals() for older callers or the relevant init…Config() handlers for new integrations. SCRIPT_LANG defaults to Portuguese.

### Rehearsal checks before deployment

Use disposable workspaces. Test two open projects, switching focus and closing the origin, Edit/Show restrictions, cancellation, duplicated list names, note round trips, relative and absolute levels, and Restore from Cut List. Confirm the target application and output levels before testing playback. Spotify terminology is resolved only when Spotify is selected. QLab 4 requires separate validation on a machine with QLab 4 installed.

## Installation and Recalls

Open Manager and select the repository root in Settings. Choose the QLab major version and include Recall sources. In Overview, prepare the installation, inspect the plan and apply the selected package. The shared library and Recalls live under `~/Library/Script Libraries/Qlab/`. Compiled actions live in V4 or V5.

In QLab 5, open a saved rehearsal copy in Edit mode and select a cue list. Choose **Workspace → Review Recalls**. Use **Import preset** for a single addition or **Replace + Update** to replace an existing source. **Ignore** skips the item until the next review. **Protect** excludes it across workspaces. Check custom settings before replacing code. Save in QLab after reviewing the result.

In QLab 4, copy the matching Recall source into a Script Cue and compile it. AutoSave targets QLab 4. Playhead and Devamp Beat Grid target QLab 5.

## Configure a Recall

Uncomment the relevant assignment in the Script Cue and set its value before the Utilities call. For Add Section Heading in QLab 5, `set HEADING_POSITION to "before"` places one Memo above the first selected cue. Use `"after"` below the last cue or `"section"` for both.

## Add Cue 5.0.0 — Fade curves

Add Cue 5.0.0 creates a new Fade for each selected target. In **Add Cue - Fade**, **Fade In** or **Fade Out**, put these settings before the Utilities call. If your Recall predates these options, declare the variables once with the other globals.

```applescript
global FADE_CURVE, FADE_DOMAIN, FADE_INTENSITY
set FADE_CURVE to "Custom Curve"
set FADE_DOMAIN to "Slider"
```

| Setting | Effect |
|---|---|
| `FADE_CURVE` | Choose `S-Curve`, `Custom Curve`, `Parametric Curve` or `Linear Curve`. Blank or `normal` leaves the new Fade at its workspace defaults. |
| `FADE_DOMAIN` | Choose `Slider`, `Decibel` or `Linear` for audio levels. Leave blank to keep the default. |
| `FADE_INTENSITY` | For `Parametric Curve` only, use a number such as `1.5`. Omit it to keep the default. |

**Custom Curve** selects the native shape in the Curve inspector. Edit its points there. Add Cue leaves the clipboard untouched and skips all preset folders and reserves. Existing groups can stay in the workspace.

**Updating older Recalls** — Replace preset names such as `50% @ 1/5 | Slider` and `template:` references with a supported shape. Unknown names stop creation. A combined value such as `Custom Curve | Slider` still works. An explicit domain overrides the combined value. Remove obsolete `FADE_TEMPLATE_GROUP` settings.

Use Utilities 1.16.0 or later with the current Recalls. Keep QLab 5 in front with Accessibility enabled for Inspector automation. If the inspector reports an error after creation, inspect the existing Fade before retrying. QLab 4 creates a standard Fade and ignores the three QLab 5 inspector settings.

## Apply Cue Template

Use Utilities 1.9.7 or later. Route cues to template is deprecated. Existing Recalls use the same dispatch key as Apply Cue Template. The V4 alias forwards direct calls. Only Apply Cue Template is offered for new Recalls.

TARGET_LIST_NAME identifies the settings list with the Output channel count memo. TEMPLATE_LIST_NAME identifies the list containing TEMPLATE_GROUP_NAME. Both lists default to Script Files. Input counts come from each cue. Confirm that the output count matches the actual patch.

Set TEMPLATE_NAME and ROUTING_MODE for unattended use with TEMPLATE_POPUP false. Modes are all, skip_master, skip_outputs, skip_inputs_master and skip_crosspoints. Each exclusion covers both gain and gang. PRESERVE_INPUT_LEVELS protects the input faders. COPY_GANGS false restores the original gangs on changed cells.

AUTO_ADAPT_ROUTING defaults to true. Set it to false for strict matching. Stereo templates applied to mono use the higher send per output in dual_mono mode, subtracting 6 dB on each active side of a populated odd/even pair. Single sends are preserved. A native mono template or a stereo template named with the suffix " (Mono)" and a silent second row keeps its own levels on mono targets. When expanding mono to stereo, dual_mono subtracts 6 dB per duplicated input. odd_even splits the sends by parity. Other channel mismatches stop the batch. Inputs are preserved during adaptation.

## Tags

- `@description` Name of the script
- `@author` Most recent author of the script
- `@link` Link to the author's website
- `@source` Where scripts are taken from another source, or adapted from one, that author is listed here
- `@version` Version of the script
- `@testedmacos` The most recent version of MacOS that the script has been tested on
- `@testedqlab` The most recent version of Qlab that the script has been tested on
- `@about` A description of the script
- `@separateprocess` TRUE or FALSE, whether the script needs to run in a separate process within Qlab
- `@changelog` Changes for this version of the script

## Managed Show Logger and Cue Expiration dependencies

The Manager stages the two Perl helpers and the Show Logger runtime in the reviewed library plan for QLab 5. Manager 0.1.26 includes native helpers, provisions Python and builds the URL launcher with osacompile. Choose the complete repository containing Scripts and Tools. Missing or invalid dependencies stop preparation; existing installations remain unchanged. QLab may stay open during installation. Stop Show Logger recording and avoid running scripts while applying changes. The runtime lives at `V5/Tools/Show Logger Runtime` and is included in the same manifest, upgrade, uninstall and rollback. Existing Show Logger recordings, Sessions and customized exports.json in Application Support are not replaced or removed. Defaults apply if no exports.json exists. The standalone installation remains supported as fallback. Workspace-specific OSC configuration is still manual. The URL launcher is registered after apply/rollback.

Startup Scripts 1.0.2: use TARGET_LIST_NAME to create the configuration Memo (default Script Files). STARTUP_LIST_NAME is accepted for legacy Recalls; the canonical name wins if both are explicitly supplied.

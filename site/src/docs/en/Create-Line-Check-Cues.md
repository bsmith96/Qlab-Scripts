[Home](Home)  ›  [Scripts](Scripts)

# 🛠️ Create Line Check Cues

Builds a line check group in the target cue list.

`QLab 4` `QLab 5` · `v4.3.3` · [Unclassified](Compatibility)

| Before you run | Setup |
|---|---|
| 🎯 Scope | Audio outputs and destination list |
| ▶️ Entry | [Create Line Check Cues](Recalls) · Edit only |
| ⚙️ Separate Process (Recall) | false |
| 📦 Requires | See the implementation table below for each QLab version. |

## 🚀 Quick start

1. Verify the patch, test file and intended output count with amplifiers muted.
2. Build the group and inspect channel routing before testing one output at a time.

> ⚠️ Check the test level and stop action before unmuting. Never assume the patch matches the venue.


<details>
<summary><strong>🔗 Recall settings · 1</strong></summary>

| Source | Policy | Explicit values |
|---|---|---|
| [Create Line Check Cues](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Create%20Line%20Check%20Cues.applescript) | Edit only | `FADE_DURATION=1, FOLLOW_WAIT=2` |

</details>

<details>
<summary><strong>⚙️ Configuration</strong></summary>

[Library defaults](Configuration) for shared keys. A script or Recall can override them. Check the preset above before editing.

| Key | Library value | Purpose |
|---|---|---|
| `TARGET_LIST_NAME` | `""` | An empty name keeps the current list. |
| `FADE_DURATION` | `6` | Fade length in seconds |
| `LINE_CHECK_POPUP` | `true` | Show line check options |
| `SOUNDCHECK_MODE` | `"audio"` | Line check source mode |
| `FOLLOW_WAIT` | `1` | Delay in seconds. Empty text requests manual operation |

</details>

<details>
<summary><strong>🛠️ Implementation and requirements</strong></summary>

| Source | Version | Separate | Permissions | Dependencies |
|---|---|---|---|---|
| [QLab 4](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V4/Tools/Create%20Line%20Check%20Cues.applescript) | 4.3.3 | true | Automation (QLab) | Applescript Utilities.scpt 1.11.0+ |
| [QLab 5](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V5/Tools/Create%20Line%20Check%20Cues.applescript) | 4.3.3 | true | Automation (QLab) | Applescript Utilities.scpt 1.11.0+ |

Author credits · Antonio Nunes / Based on Ben Smith & Rich Walsh

Installed file · `Tools/Create Line Check Cues.scpt`

Initializers · `initCueConfig()`, `initFadeConfig()`, `initLineCheckConfig()`

</details>

## 🔗 Related

[Add Section Heading](Add-Section-Heading) · [Clean or Reset Cue Name](Clean-or-Reset-Cue-Name) · [Move to Cut List](Move-to-Cut-List) · [Renumber select cues](Renumber-select-cues) · [SET COLOR BY TYPE](SET-COLOR-BY-TYPE) · [Sanitize Q Name](Sanitize-Q-Name) · [Show Selection](Show-Selection) · [Speaker Polarity Check](Speaker-Polarity-Check)

[Running scripts](Running-Scripts) · [Configuration](Configuration) · [Troubleshooting](Troubleshooting) · [Contribute](Contributing)

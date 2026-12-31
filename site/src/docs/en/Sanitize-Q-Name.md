[Home](Home)  ›  [Scripts](Scripts)

# 🛠️ Sanitize Q Name

Removes unwanted file extensions from cue names and optionally renumbers cues.

`QLab 4` `QLab 5` · `v2.4.1` · [Unclassified](Compatibility)

| Before you run | Setup |
|---|---|
| 🎯 Scope | File-derived cue names |
| ▶️ Entry | [Sanitize Q Name](Recalls) · Edit only |
| ⚙️ Separate Process | true |
| 📦 Requires | See the implementation table below for each QLab version. |

## 🚀 Quick start

1. Select a sample such as `01_Rain.wav`. Check the extension list and normalization switches.
2. Run the cleanup and compare spacing, case and numbering with the original.

> ⚠️ Leave optional renumbering off when another system depends on cue numbers.


<details>
<summary><strong>🔗 Recall settings · 1</strong></summary>

| Source | Policy | Explicit values |
|---|---|---|
| [Sanitize Q Name](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Sanitize%20Q%20Name.applescript) | Edit only | Library or script defaults |

</details>

<details>
<summary><strong>⚙️ Configuration</strong></summary>

[Library defaults](Configuration) for shared keys. A script or Recall can override them. Check the preset above before editing.

| Key | Library value | Purpose |
|---|---|---|
| `FORBIDDEN_EXTENSIONS` | `{".aaf", ".mp4", ".mov"}` | Filename suffixes to strip |
| `NORMALIZE_TO_LOWER` | `true` | Convert names to lowercase |
| `REMOVE_DOUBLE_SPACES` | `true` | Collapse repeated spaces |
| `REMOVE_LEADING_NUMBERS` | `true` | Strip numeric prefixes |
| `ADD_PREFIX_SUFFIX` | `false` | Apply additional naming text |
| `APPLY_TO` | `"q number"` | Cue field to modify |

</details>

<details>
<summary><strong>🛠️ Implementation and requirements</strong></summary>

| Source | Version | Separate | Permissions | Dependencies |
|---|---|---|---|---|
| [QLab 4](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V4/Tools/Sanitize%20Q%20Name.applescript) | 2.4.1 | true | Automation (QLab) | Applescript Utilities.scpt 1.11.0+, Renumber select cues.scpt (optional) |
| [QLab 5](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V5/Tools/Sanitize%20Q%20Name.applescript) | 2.4.1 | true | Automation (QLab) | Applescript Utilities.scpt 1.11.0+, Renumber select cues.scpt (optional) |

Author credits · Antonio Nunes / Based on Sam Schloegel's work

Installed file · `Tools/Sanitize Q Name.scpt`

</details>

## 🔗 Related

[Add Section Heading](Add-Section-Heading) · [Clean or Reset Cue Name](Clean-or-Reset-Cue-Name) · [Create Line Check Cues](Create-Line-Check-Cues) · [Move to Cut List](Move-to-Cut-List) · [Renumber select cues](Renumber-select-cues) · [SET COLOR BY TYPE](SET-COLOR-BY-TYPE) · [Show Selection](Show-Selection) · [Speaker Polarity Check](Speaker-Polarity-Check)

[Running scripts](Running-Scripts) · [Configuration](Configuration) · [Troubleshooting](Troubleshooting) · [Contribute](Contributing)

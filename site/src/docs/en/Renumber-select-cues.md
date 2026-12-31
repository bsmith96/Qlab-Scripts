[Home](Home)  ›  [Scripts](Scripts)

# 🛠️ Renumber select cues

Renumbers selected cues with configurable padding, prefixes and suffixes.

`QLab 4` `QLab 5` · `v4.5.1` · [Unclassified](Compatibility)

| Before you run | Setup |
|---|---|
| 🎯 Scope | Ordered selection |
| ▶️ Entry | [Renumber Select Cues](Recalls) · Edit only |
| ⚙️ Separate Process | false |
| 📦 Requires | See the implementation table below for each QLab version. |

## 🚀 Quick start

1. Select cues in the intended sequence. Choose an increment, prefix and suffix.
2. Inspect the first and last numbers and check for collisions.

> ⚠️ Update external OSC commands and scripts that refer to literal cue numbers.


<details>
<summary><strong>🔗 Recall settings · 1</strong></summary>

| Source | Policy | Explicit values |
|---|---|---|
| [Renumber Select Cues](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Renumber%20Select%20Cues.applescript) | Edit only | Library or script defaults |

</details>

<details>
<summary><strong>⚙️ Configuration</strong></summary>

[Library defaults](Configuration) for shared keys. A script or Recall can override them. Check the preset above before editing.

| Key | Library value | Purpose |
|---|---|---|
| `APPLY_TO` | `"q number"` | Cue field to modify |
| `DEFAULT_INCREMENT` | `1` | Distance between successive numbers |
| `PREFIX_POPUP` | `true` | Ask for leading text |
| `SUFFIX_POPUP` | `false` | Ask for trailing text |
| `INCREMENT_POPUP` | `false` | Ask for the numbering interval |
| `USE_GROUP_SUFFIX` | `true` | Apply group suffix rules |

</details>

<details>
<summary><strong>🛠️ Implementation and requirements</strong></summary>

| Source | Version | Separate | Permissions | Dependencies |
|---|---|---|---|---|
| [QLab 4](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V4/Tools/Renumber%20select%20cues.applescript) | 4.5.1 | false | Automation (QLab) | Applescript Utilities.scpt 1.11.0+ |
| [QLab 5](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V5/Tools/Renumber%20select%20cues.applescript) | 4.5.1 | false | Automation (QLab) | Applescript Utilities.scpt 1.11.0+ |

Author credits · Antonio Nunes

Installed file · `Tools/Renumber select cues.scpt`

Initializers · `initNamingConfig()`, `initRenumberConfig()`

</details>

## 🔗 Related

[Add Section Heading](Add-Section-Heading) · [Clean or Reset Cue Name](Clean-or-Reset-Cue-Name) · [Create Line Check Cues](Create-Line-Check-Cues) · [Move to Cut List](Move-to-Cut-List) · [SET COLOR BY TYPE](SET-COLOR-BY-TYPE) · [Sanitize Q Name](Sanitize-Q-Name) · [Show Selection](Show-Selection) · [Speaker Polarity Check](Speaker-Polarity-Check)

[Running scripts](Running-Scripts) · [Configuration](Configuration) · [Troubleshooting](Troubleshooting) · [Contribute](Contributing)

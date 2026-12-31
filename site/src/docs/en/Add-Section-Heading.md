[Home](Home)  ›  [Scripts](Scripts)

# 🛠️ Add Section Heading

Adds a Memo before, after or at both ends of the selection.

`QLab 4` `QLab 5` · `v2.3.1` `v2.4.2` · [Unclassified](Compatibility)

| Before you run | Setup |
|---|---|
| 🎯 Scope | Contiguous selection |
| ▶️ Entry | [Add Section Heading](Recalls) |
| ⚙️ Separate Process | false |
| 📦 Requires | See the implementation table below for each QLab version. |

## 🚀 Quick start

1. Select the first through last cue of a section.
2. Enter the heading when prompted. Check that the Memo positions match your Recall.

> ⚠️ Check continue modes at both boundaries before using GO.


<details>
<summary><strong>🔗 Recall settings · 1</strong></summary>

| Source | Policy | Explicit values |
|---|---|---|
| [Add Section Heading](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Add%20Section%20Heading.applescript) | Inherited | — |

</details>

<details>
<summary><strong>⚙️ Configuration</strong></summary>

[Library defaults](Configuration) for shared keys. A script or Recall can override them. Check the preset above before editing.

| Key | Library value | Purpose |
|---|---|---|
| `HEADING_POSITION` | `"section"` | Heading placement |
| `MEMO_AUTO_CONTINUE` | `false` | Continue from the inserted Memo |
| `SECTION_NAME` | `"==== New Section ===="` | Suggested heading text |

</details>

<details>
<summary><strong>🛠️ Implementation and requirements</strong></summary>

| Source | Version | Separate | Permissions | Dependencies |
|---|---|---|---|---|
| [QLab 4](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V4/Tools/Add%20Section%20Heading.applescript) | 2.3.1 | false | Automation (QLab) | Applescript Utilities.scpt 1.11.0+ |
| [QLab 5](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V5/Tools/Add%20Section%20Heading.applescript) | 2.4.2 | false | Automation (QLab) | Applescript Utilities.scpt 1.11.0+ |

Author credits · Antonio Nunes

Installed file · `Tools/Add Section Heading.scpt`

</details>

## Placement in QLab 5

In the Recall, set `HEADING_POSITION` to `"before"` for one opening Memo, `"after"` for one closing Memo or `"section"` for both. Remove the leading `--` to activate the assignment. With no explicit position, V5 surrounds the selection. `SECTION_NAME` supplies the initial text and `MEMO_AUTO_CONTINUE` controls continuation.

## 🔗 Related

[Clean or Reset Cue Name](Clean-or-Reset-Cue-Name) · [Create Line Check Cues](Create-Line-Check-Cues) · [Move to Cut List](Move-to-Cut-List) · [Renumber select cues](Renumber-select-cues) · [SET COLOR BY TYPE](SET-COLOR-BY-TYPE) · [Sanitize Q Name](Sanitize-Q-Name) · [Show Selection](Show-Selection) · [Speaker Polarity Check](Speaker-Polarity-Check)

[Running scripts](Running-Scripts) · [Configuration](Configuration) · [Troubleshooting](Troubleshooting) · [Contribute](Contributing)

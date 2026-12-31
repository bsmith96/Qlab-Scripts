[Home](Home)  ›  [Scripts](Scripts)

# 🛠️ Show Selection

Selects show cue lists or cast members and updates control cue targets.

`QLab 4` `QLab 5` · `v1.2.1` · [Unclassified](Compatibility)

| Before you run | Setup |
|---|---|
| 🎯 Scope | Show and cast control groups |
| ▶️ Entry | [Show Selection](Recalls) |
| ⚙️ Separate Process | true |
| 📦 Requires | See the implementation table below for each QLab version. |

## 🚀 Quick start

1. Check `Script Files`, `Show Select`, `Character`, `Cast` and `Current Cast` against the configured names.
2. Choose a show or cast and inspect the updated control targets and status Memo.

> ⚠️ Check a representative character before proceeding. Preserve status Notes when editing the template.


<details>
<summary><strong>🔗 Recall settings · 1</strong></summary>

| Source | Policy | Explicit values |
|---|---|---|
| [Show Selection](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Show%20Selection.applescript) | Inherited | `SHOW_SEL_MODE="B", RUN_MODE_DEFAULT="AUTO"` |

</details>

<details>
<summary><strong>⚙️ Configuration</strong></summary>

[Library defaults](Configuration) for shared keys. A script or Recall can override them. Check the preset above before editing.

| Key | Library value | Purpose |
|---|---|---|
| `SHOW_SEL_MODE` | `"B"` | Show selection mode |
| `RUN_MODE_DEFAULT` | `"PROMPT"` | Initial prompt or run behavior |

</details>

<details>
<summary><strong>🛠️ Implementation and requirements</strong></summary>

| Source | Version | Separate | Permissions | Dependencies |
|---|---|---|---|---|
| [QLab 4](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V4/Tools/Show%20Selection.applescript) | 1.2.1 | true | Automation (QLab) | Applescript Utilities.scpt 1.11.0+ |
| [QLab 5](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V5/Tools/Show%20Selection.applescript) | 1.2.1 | true | Automation (QLab) | Applescript Utilities.scpt 1.11.0+ |

Author credits · Antonio Nunes

Installed file · `Tools/Show Selection.scpt`

Initializers · `initShowSelectionConfig()`

</details>

## 🔗 Related

[Add Section Heading](Add-Section-Heading) · [Clean or Reset Cue Name](Clean-or-Reset-Cue-Name) · [Create Line Check Cues](Create-Line-Check-Cues) · [Move to Cut List](Move-to-Cut-List) · [Renumber select cues](Renumber-select-cues) · [SET COLOR BY TYPE](SET-COLOR-BY-TYPE) · [Sanitize Q Name](Sanitize-Q-Name) · [Speaker Polarity Check](Speaker-Polarity-Check)

[Running scripts](Running-Scripts) · [Configuration](Configuration) · [Troubleshooting](Troubleshooting) · [Contribute](Contributing)

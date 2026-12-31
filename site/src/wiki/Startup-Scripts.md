---
title: "Startup Scripts"
type: script
category: Tools
status: in-review
tags: [qlab, script, tools]
---

[Home](/Qlab-Scripts/docs/Home/) › [Scripts](/Qlab-Scripts/docs/Scripts/) › [Tools](/Qlab-Scripts/docs/Scripts/#tools)

# 🛠️ Startup Scripts

Run a sequence of workspace cues or script files from a configuration Memo.

## 🚀 Quick start

**Selection** — A saved rehearsal workspace with one list named **Script Files**. No cue selection is required.

> [!WARNING]
> RUN can start cues or execute files. Review every active line before enabling automatic startup.

1. Use the CONFIG settings below in Edit Mode.
2. Run **Startup Scripts** to create or reveal the configuration Memo.
3. Add one harmless test entry and switch to RUN before testing.

**Expected result**

The test entry runs once. Confirm it works manually before assigning the Recall as the workspace open cue.

## How it works

The script reads the configuration Memo first and can fall back to the startup cue’s Notes. The interval separates start requests without waiting for completion. `STARTUP_LIST_NAME` remains a legacy alias.

## 🧪 Examples and configuration

### Start one rehearsal cue

In a rehearsal workspace, [duplicate the Recall](/Qlab-Scripts/docs/Recalls/#customize-a-preset) **Startup Scripts**. In the **Script** tab, edit these settings above the library call. Remove the leading `--` from commented assignments and compile the copy.

```applescript
set STARTUP_MODE to "CONFIG"
set TARGET_LIST_NAME to "Script Files"
set STARTUP_INTERVAL to 0.2
```

Open the Memo numbered `Startup Scripts|Config`. Enter `START:: 101` in Notes after confirming cue 101 is safe. Change `STARTUP_MODE` to `"RUN"`, compile and run. Prefix the line with `--` and verify it no longer runs. Use one `START::` cue number or `FILE::` script path per line.

## 🔗 Recall

**Execution mode** — Edit or Show Mode.

Recall source · [Startup Scripts](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Startup%20Scripts.applescript)

Preset settings

- `STARTUP_MODE` = `"RUN"`

## Troubleshooting

**The Memo does not appear.** Check Edit Mode, the destination list and the reserved number. An existing configuration must be a Memo.

## 🛠️ Source files and credits

<details>
<summary><strong>View source files, credits and installation paths</strong></summary>

| Source | Platform | Installed file |
|---|---|---|
| [Startup Scripts](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V4/Tools/Startup%20Scripts.applescript) | QLab 4 | `Tools/Startup Scripts.scpt` |
| [Startup Scripts](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V5/Tools/Startup%20Scripts.applescript) | QLab 5 | `Tools/Startup Scripts.scpt` |

Credits · Antonio Nunes

</details>

## Related scripts

[Cue Expiration](/Qlab-Scripts/docs/Cue-Expiration/) · [Show Selection](/Qlab-Scripts/docs/Show-Selection/)

---

[Script reference](/Qlab-Scripts/docs/Scripts/) · [Customize a preset](/Qlab-Scripts/docs/Recalls/#customize-a-preset) · [Troubleshooting](/Qlab-Scripts/docs/Recovery/) · [Compatibility](/Qlab-Scripts/docs/Compatibility/)

---
title: Jump to End
type: script
category: View
status: in-review
tags: [qlab, script, view]
---

[Home](/Qlab-Scripts/docs/Home/) › [Scripts](/Qlab-Scripts/docs/Scripts/) › [View](/Qlab-Scripts/docs/Scripts/#view)

# 👁️ Jump to End

Rehearse a transition by skipping most of a pre-wait or jumping near the end of a cue that has a post-wait.

## 🚀 Quick start

**Selection** — One or more timed cues, such as Audio or Video. The script attempts to load and start every selected cue.

> [!WARNING]
> This starts every selected cue. Check output levels and follow actions first. With both waits set to zero, playback starts at the beginning.

1. In a rehearsal workspace, select a 60-second Audio cue with no pre-wait and a positive post-wait.
2. Trigger **Jump to End**.
3. Watch the playback position and check the following action.

**Expected result**

QLab loads the cue at approximately 59.94 seconds and starts it. The post-wait determines which rule applies. Its length does not set the load position.

## How it works

The script evaluates each selected cue separately and uses the first matching rule.

| Cue timing | Load position |
|---|---|
| Positive pre-wait | 99.9% of the pre-wait |
| No pre-wait and a positive post-wait | 99.9% of the cue duration |
| Neither wait is positive | 0 seconds |

## 🧪 Examples and configuration

### Compare two ways to skip ahead

The Recall has no offset setting. Configure the timing on a duplicate Audio cue in QLab’s **Basics** tab. Use a 60-second cue and check output levels before each test.

1. Set **Pre-wait** to 20 seconds and **Post-wait** to 1 second. Trigger **Jump to End**. QLab loads about 19.98 seconds into the pre-wait, just before the audio begins.
2. Stop the cue. Set **Pre-wait** to zero and keep **Post-wait** at 1 second. Trigger the same Recall again. QLab now loads about 59.94 seconds into the audio.

The positive pre-wait takes priority in the first test. Changing the post-wait from 1 to 2 seconds in the second test leaves the load position unchanged.

## 🔗 Recall

[Jump to End](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Jump%20to%20End.applescript) uses the workspace execution policy. The same Recall handles all three timing cases. It uses the library or script defaults.

## Troubleshooting

- **The cue plays from the beginning.** Check whether both waits are zero.
- **Only the pre-wait was skipped.** A positive pre-wait takes priority. Use a rehearsal copy with zero pre-wait and a positive post-wait to test the ending.

## 🛠️ Source files and credits

<details>
<summary><strong>View source files, credits and installation path</strong></summary>

Source files · [QLab 4](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V4/View/Jump%20to%20End.applescript) · [QLab 5](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V5/View/Jump%20to%20End.applescript)

Author credits · Antonio Nunes

Installed file · `View/Jump to End.scpt`

</details>

## Related scripts

- [Navigate Cues](/Qlab-Scripts/docs/Navigate-Cues/) — Move through the cue list.
- [Show Mode](/Qlab-Scripts/docs/Show-Mode/) — Review execution settings before rehearsal.
- [Undo Go](/Qlab-Scripts/docs/Undo-Go/) — Review options after triggering a cue.

---

[Script reference](/Qlab-Scripts/docs/Scripts/) · [Customize a preset](/Qlab-Scripts/docs/Recalls/#customize-a-preset) · [Troubleshooting](/Qlab-Scripts/docs/Recovery/) · [Compatibility](/Qlab-Scripts/docs/Compatibility/)

---
title: "QLab Remote"
type: application
category: Applications
status: in-review
tags: [qlab, application, applications]
---

[Home](/Qlab-Scripts/docs/Home/) › [Applications](/Qlab-Scripts/docs/Home/#applications)

# 🖥️ QLab Remote

Follow the selected workspace from a browser or give an operator access to specific controls.

## 🚀 Quick start

**Selection** — A rehearsal workspace and a browser on the same Mac for the first test.

> [!WARNING]
> Use a trusted private network and set both passwords. HTTP traffic is unencrypted. Begin with Monitor access.

1. On macOS 13 or later, keep `QLab Remote.app` inside `Tools/QLabRemote` with `Engine`, `Web` and the adjacent `Tools/Shared` folder. The engine needs Python 3.9 or later.
2. Open the workspace in QLab. Launch the app and select the workspace in **Engine**. Check its UUID if two copies have similar names.
3. For a test on this Mac, select `127.0.0.1`. For another device on the same trusted network, use **Auto** or select the Mac’s private network address. Auto falls back to local access when it cannot find a suitable address.
4. In **Access**, configure the Control and Monitor passwords. These are separate from the QLab OSC passcode. Choose **Start / Open**. Use **Restart** after changing passwords or networks.
5. Sign in as **Monitor**. Check the workspace name and follow a cue change made by the operator. Use **Stop** when the session ends.

**Expected result**

The browser shows the chosen workspace. Monitor follows changes without sending a GO.

![QLab Remote in use](/Qlab-Scripts/wiki/Imagens/QLab%20GIFs/Gravacao-232606.gif)

## How it works

The engine connects to QLab and serves the browser interface. Browser access and the QLab OSC passcode are independent.

## 🧪 Examples and configuration

### Share one view with stage management

In **Access**, enable viewing only for the required tabs. Open a separate browser session as **Monitor**. Compare the visible tabs with the permissions you selected.

| Audience | Access | What to check |
|---|---|---|
| Stage management | Monitor | Only the allowed tabs should appear. Browsing should leave QLab selection and playhead unchanged. |
| Projection or sound operator | Single tab | Select Projection or Volume, choose View or Edit and use Copy link. Test the link in a separate browser. |
| Show operator | Control | Allows commands and cue edits. Check the active workspace and outputs before sending commands. |

**Treat an invitation as a credential.** A Show link with Control can trigger cues, Seek and Panic. An Edit link can change the output or mix without the Control password. The on-screen lock only prevents accidental input. Change the tab to View or Blocked to remove editing, or restart the engine to invalidate invitations and end sessions.

Use a trusted private network. HTTP traffic is unencrypted. If both passwords are blank, the login page offers a profile choice.

## Troubleshooting

- **Works only on the Mac.** Check the bound address in Engine. Restart after switching Wi-Fi or Ethernet and use the new address and port.
- **The dashboard opens but does not update.** Confirm the selected UUID, QLab OSC View access and the workspace passcode. Remote login and QLab permissions are independent.
- **Controls are disabled.** Check the login profile, tab permission and lock. Transport is restricted on the backup machine. Rehearse Backup B in simulation before testing any handover.

For a local status check, run `./remote status` in `Tools/QLabRemote`. See the [engine guide](https://github.com/antoniondc/Qlab-Scripts/blob/master/Tools/QLabRemote/README.md) and [A/B guide in Portuguese](https://github.com/antoniondc/Qlab-Scripts/blob/master/Tools/QLabRemote/Docs/Redundancia.md).

## 🛠️ Source files and credits

[Application source and documentation](https://github.com/antoniondc/Qlab-Scripts/tree/master/Tools/QLabRemote)

## Related scripts

[Show Logger](/Qlab-Scripts/docs/Show-Logger/) · [Playhead controls](/Qlab-Scripts/docs/Playhead/)

---

[Script reference](/Qlab-Scripts/docs/Scripts/) · [Customize a preset](/Qlab-Scripts/docs/Recalls/#customize-a-preset) · [Troubleshooting](/Qlab-Scripts/docs/Recovery/) · [Compatibility](/Qlab-Scripts/docs/Compatibility/)

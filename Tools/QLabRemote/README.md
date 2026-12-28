# QLab Remote

Keep **QLab Remote.app** in this directory. Open a workspace in QLab, select it in **Engine**, and choose **Start / Open**.

## Share a single tab

Under **Access**, choose **View** or **Edit** for Projection or Volume, then use **Copy link**. Anyone with the complete edit link can change the selected output or mix without a Control password. Share only on a trusted network. Choose **View** or **Blocked** to revoke editing. Restarting the engine also invalidates invitations. The on-screen lock prevents accidental changes.

## Files

- **Native** contains the macOS interface, audio meters, icon and waveform decoder.
- **Engine** contains the Python server, QLab bridge and optional iPad layout.
- **Web** contains the login and dashboard.
- **Tests** contains the isolated engine, keyboard and layout tests.
- **Docs** contains the original Portuguese guides.

Run `./Build.command` from this directory to rebuild the app. On macOS, run the following checks from here.

```sh
PYTHONPATH=Engine python3 -m unittest discover -s Tests -p 'test_*.py'
node Tests/test_keys.js
swift Tests/TestLayout.swift
```

## Network and login

With **Auto** selected, the engine checks for a private Ethernet or Wi-Fi IPv4 address at startup. Without a suitable address it uses 127.0.0.1 for local access only. Turn Auto off to select a specific address. After changing networks, use **Restart** to bind to the new address. **Start / Open** opens the browser.

When both profiles have no password, the login screen offers a profile choice. Use `/monitor` for direct viewing. Only use password-free access on a trusted network.

[Home](Home)  ›  [Guide index](Contents)

# 🛠️ Scripts Manager

**0.1.25 · Development preview** · Workspace integration is experimental and targets QLab 5 in `/Applications/QLab.app`.

[View annotated Settings](Installation)

[View the Workspace controls](Import)

```mermaid
flowchart LR
 S["Settings · source and QLab major"] --> O["Overview · review plan"]
 O --> L["Apply to library"]
 L --> W["Workspace · scan"]
 W --> I["Import missing"]
 W --> U["Review changed"]
 I --> Q["Inspect and save in QLab"]
 U --> Q
```

| Area | What to check |
|---|---|
| Overview | Installed count, selected source, detected major, latest backup and [update plan](Update-Plan) |
| Workspace | [Import](Import), compare code, [protect or update](Updates) |
| Settings | Source, branch, package version, Recall inclusion, optional Import Files button, protected paths and [recovery](Recovery) |
| Log | Enable **Show Log tab** to trace downloads, compilation failures and installation results |

**Refresh status** reads local state. **Install / Update** prepares a fresh comparison. Switch the source to [your fork](Contributing) to test another branch.


## Managed Show Logger and Cue Expiration dependencies

The Manager stages the two Perl helpers and the Show Logger runtime in the reviewed library plan for QLab 5. It builds the marker helper and URL launcher locally using macOS Command Line Tools; Python 3.9+, clang and Swift are required. Choose the complete repository containing Scripts and Tools. Missing or invalid dependencies stop preparation; existing installations remain unchanged. QLab may stay open during installation. Stop Show Logger recording and avoid running scripts while applying changes. The runtime lives at `V5/Tools/Show Logger Runtime` and is included in the same manifest, upgrade, uninstall and rollback. Existing Show Logger recordings, Sessions and customized exports.json in Application Support are not replaced or removed. Defaults apply if no exports.json exists. The standalone installation remains supported as fallback. Workspace-specific OSC configuration is still manual. The URL launcher is registered after apply/rollback.


## Pending plan

After a failed apply, review the error and retry **Apply Reviewed Update**. The staged plan survives Refresh status and reopening Manager. Settings changes take effect on the next plan. **Discard plan** clears the pending review without undoing applied changes. If the installed library or staged files changed, discard and prepare a fresh plan. Quit QLab for uninstall and rollback.

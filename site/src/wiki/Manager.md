---
title: "Manager"
type: "developer"
---

[Home](/Qlab-Scripts/docs/Home/) › [Contents](/Qlab-Scripts/docs/Contents/) › Development

# 🛠️ Scripts Manager

Manager prepares a library update on disk. Importing or updating a Recall changes a Script Cue in a workspace. Test these operations independently so you can tell which step failed.

For setup, see [Installation and update](/Qlab-Scripts/docs/Installation/). To build from source, follow [Building](/Qlab-Scripts/docs/Building/).

## Trace an update

| Source in the Manager Source folder | What to inspect |
|---|---|
| `QLab Advanced Scripts Manager.applescript` | AppKit controls, review dialogs and workspace edits |
| `ManagerBackend.sh` | Staging, plans, manifests, apply and recovery |
| `ImportNotes.applescript` | Metadata read through Utilities |
| `Build.sh` | Resources packaged with the app |

## Manager controls

[View annotated Settings](/Qlab-Scripts/docs/Installation/)

[View the Workspace controls](/Qlab-Scripts/docs/Installation/#embedded-recalls-in-qlab)

- **Settings · source and QLab major** → Overview · review plan
- **Overview · review plan** → Apply to library
- **Apply to library** → Workspace · scan
- **Workspace · scan** → Import missing
- **Workspace · scan** → Review changed
- **Import missing** → Inspect and save in QLab
- **Review changed** → Inspect and save in QLab

| Area | What to check |
|---|---|
| Overview | Installed count, selected source, detected major, latest backup and [update plan](/Qlab-Scripts/docs/Installation/#read-the-update-plan) |
| Workspace | [Import a Recall](/Qlab-Scripts/docs/Installation/#embedded-recalls-in-qlab), compare code, [protect or update](/Qlab-Scripts/docs/Installation/#update-a-show) |
| Settings | Source, branch, package version, Recall inclusion, optional Import Files button, protected paths and [recovery](/Qlab-Scripts/docs/Recovery/) |
| Log | Enable **Show Log tab** to trace downloads, compilation failures and installation results |

**Refresh status** reads local state. **Install / Update** prepares a fresh comparison. Switch the source to [your fork](/Qlab-Scripts/docs/Contributing/) to test another branch.


## Managed Show Logger and Cue Expiration dependencies

Use a checkout that includes both `Scripts` and `Tools`. Check the staged files for the selected major. For QLab 5, look for `V5/Tools/Show Logger Runtime`, `exp-engine.pl` and `exp-monitor.pl` under the versioned Tools directory.

- **Prepare** — Verify Python 3.9+, clang and Swift are available. Missing dependencies should stop preparation before the installed library changes.
- **Apply** — Stop recording and avoid running scripts during the update. Verify the URL launcher registration and configure OSC separately for each workspace.
- **Recover** — Check the runtime against the manifest. Preserve recordings, sessions and customized `exports.json` files in Application Support.

## Pending plan

After a failed apply, review the error and retry **Apply Reviewed Update**. The staged plan survives Refresh status and reopening Manager. Settings changes take effect on the next plan. **Discard plan** clears the pending review without undoing applied changes. If the installed library or staged files changed, discard and prepare a fresh plan. Quit QLab for uninstall and rollback.

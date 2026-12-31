[Home](Home)  ›  [Guide index](Contents)

# 📋 Read the update plan

| Status | Effect of Apply |
|---|---|
| NEW | Install the new item |
| UPDATE | Replace the unmodified managed copy |
| UNCHANGED | Reuse the existing item |
| ADOPT | Register an identical unmanaged copy |
| LEGACY | Preserve unless you explicitly choose **Adopt legacy…**, which permits replacement |
| CONFLICT | Keep the locally modified managed file |
| ARCHIVE | Remove a verified retired item from the active library on Apply. Keep its previous copy in the transaction backup. Clear stale records for missing items. |
| RETIRED | Preserve other managed files that are absent from the selected source. |
| EXCLUDED | Keep previously installed Recalls excluded this time |
| COMPILE_FAILED | Keep any previous copy. A new failed script remains absent |

Check **Compilation** and **Dependencies** before applying a partial result. A new caller may depend on a newer library than the retained copy. Fix missing tools, refresh the local snapshot and prepare again.

Choose **Keep staged** to review or **Discard plan** to start over. If the library changes after preparation, prepare again. See [Updates](Updates).

Automatic archival covers the V5 AutoSave app and script, the Audio convertion Recall and the V5 Route cues to template alias. The latter two require their replacements in the plan. Modified files are protected. A saved plan retains the decisions made during preparation. Discard and prepare again to refresh the classifications.

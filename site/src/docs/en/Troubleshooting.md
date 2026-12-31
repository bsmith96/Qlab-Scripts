[Home](Home)  ›  [Guide index](Contents)

# 🩺 Troubleshooting

| Symptom | Check first |
|---|---|
| Missing library | Verify the compiled file under `~/Library/Script Libraries/Qlab/`. An older user copy takes precedence over the local domain |
| Recall exists but fails to load | Check the [version matrix](Compatibility), actual `runRecall` path and [failed compilations](Update-Plan) |
| Script Cue is broken | Compile in the Inspector, check permissions, dependencies and Separate Process |
| Nothing happens | Confirm [execution mode](Execution-Modes), selected cue, foreground workspace and trigger |
| Import Files is missing | Enable the optional button in [Settings](Manager) |
| Wrong target | Inspect direct targeting, list names and playback position |
| Source changed after an update | Compare the embedded code with the [backup](Recovery) |
| Another Mac behaves differently | Compare scripts, Utilities versions, absolute links, media paths, permissions and patches |

Still reproducible? [Report the issue](Contributing) with the smallest workspace description that demonstrates it.

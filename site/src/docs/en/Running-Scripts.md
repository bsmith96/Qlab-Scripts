[Home](Home)  ›  [Guide index](Contents)

# ▶️ Choose an execution method

[See the Script Inspector](Customizing-Recalls)

| Method | Best for | What changes on library update |
|---|---|---|
| ⭐ Recall | A shortcut or repeatable preset | Main implementation and Utilities can change. Embedded settings stay local |
| Linked compiled file | Shared defaults | Next load uses the installed file |
| Embedded main source | A project-specific implementation | The copied source stays local. Dependencies can still change |
| Direct execution | Developer checks in Script Editor | Depends on the file opened and its dependencies |

A link inside the user installation resolves from the user Library. A file linked outside it uses an absolute path. Moving that file can break playback on another Mac.

A trigger starts the Script Cue. The selected media cue, a configured cue number or the playhead determines what a particular script acts on. Check **Scope** in [Scripts](Scripts). See [Import](Import) and [Execution modes](Execution-Modes).

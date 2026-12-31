[Home](Home) · [Scripts](Scripts) · [Compatibility](Compatibility)

# Apply Cue Template

QLab 4 and 5 · 4.2.0 · Edit only

## Locate the templates

Set the list and the top-level group in the Recall.

```applescript
set TARGET_LIST_NAME to "Script Files"
set TEMPLATE_GROUP_NAME to "Routing templates"
```

The list must contain a unique **Output channel count** Memo with a positive integer in its notes. Put the template group in the same list. Organize Audio, Video and Mic templates directly in the group or in nested groups.

```text
Script Files
├── Output channel count
└── Routing templates
    ├── PA
    │   └── Stereo
    └── Monitors
        └── Stereo
```

Select destination cues and run the Recall. Choose **PA / Stereo** or **Monitors / Stereo**, then choose the routing mode. Duplicate full paths stop the operation. Only the leaf name determines the ` (Mono)` convention.

For silent operation, use a group containing exactly one eligible cue across all subgroups. Set `TEMPLATE_POPUP` to false and specify `ROUTING_MODE`, for example `"skip_master"`. The script stops if the choice is ambiguous.

Strict matching disables automatic adaptation. Other modes include `all`, `skip_outputs`, `skip_inputs_master` and `skip_crosspoints`. Check `PRESERVE_INPUT_LEVELS` and `COPY_GANGS` before applying to a mixed selection.


See [Audio Matrix](Audio-Matrix).

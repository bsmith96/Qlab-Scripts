# QLab Remote mobile and tablet layout proposal

Draft for review. Applies to the web client only. Keep existing desktop preferences separate.

## Show · phone portrait

    ☰    ● Workspace                Control 🔒    ⚙
    Cue List ▾                    Follow QLab
    ─────────────────────────────────────────
    ◇  12    Opening                     0:32
    ▸  13    Scene change                  ↓
    ▶  14    Rain                        1:28
             0:12 elapsed
    ─────────────────────────────────────────
    NEXT GO   13 Scene change       Active 2 ↑
    Notes      Waveform      Seek
    ↑       ↓       Undo GO
    [   PANIC   ]  [           GO           ]

The sketch shows Control. Monitor hides transport, control lock and Seek. In Control the header displays the lock next to the profile, not a second lock in the toolbar. Keep permitted transport in fixed slots when locally locked. Never replace a disabled command with a different action in the same slot.

## Layout decisions

- Use available CSS width and height, including tablet split view. Initial ranges for testing are under 600 px, 600–1023 px and 1024 px or more. On a short landscape screen move transport to a right rail. Preserve desktop behavior for wide pointer-based windows.
- Header and transport stay in the safe area. Only content scrolls. The central list consumes remaining space. Compact reduces secondary text and spacing, preserving touch targets of at least 44 × 44 CSS px.
- Phone menu contains authorized tabs, text size and compact mode. Keep Settings, profile hold, clock when space permits and connection status accessible. Use the existing settings dialog and logout.
- Phone rows prioritize type, number, name, status, relevant time and continue. Show pre-wait, duration, post-wait and target in an expandable detail. Group disclosure has a separate hit area. Preserve flags, errors, disarmed patterns and playhead distinction.
- Keep NEXT GO separate from selected media and running cues. Active count opens a scrollable sheet. Notes and Waveform share a collapsible panel. Preserve pin, zoom, seek arming and Follow QLab behavior.
- Cart keeps QLab coordinates and gaps. Use horizontal scrolling when necessary. Do not compact by renumbering pads. Hide GO in direct-trigger carts. PANIC keeps its own position. Scrolling must never trigger a pad.
- Tablet portrait uses a retractable side panel if the cue name would be squeezed. Landscape keeps a persistent right panel and full timing columns where possible.
- Notes emphasizes current text and Wait. Timing prioritizes remaining time. Projection prioritizes canvas with retractable keypad. Volume keeps Main visible while channels scroll. A/B stacks status panels on narrow screens.

## Acceptance checks

Test 360×800, 390×844, 844×390, 768×1024 and 1024×768, tablet split view and desktop. Verify both themes, compact and normal, Control locked/unlocked, Monitor and scoped invitations. Simulate clock ticks, playhead changes, long names, multiple active cues, nested folders, cart gaps, rotation, text size changes and network loss. Check stable button rectangles, independent scrolling, no accidental command on pan, no overlapping labels, no clipped bottom controls and preservation of selection. Use simulated commands.

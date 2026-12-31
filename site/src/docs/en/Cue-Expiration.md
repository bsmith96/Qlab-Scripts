[Home](Home) · [Scripts](Scripts) · [Compatibility](Compatibility)

# Cue Expiration

QLab 5 · integration package 1.4.3

Manager 0.1.25 installs exp-engine.pl and exp-monitor.pl in V5/Tools along with the actions and Recalls. Use EXP:: TRUE/FALSE in notes, run Update Cue Expiration in Edit Mode; the configuration Memo is EXP.CONFIG. The worker monitors the current list position and target. Use Stop and Status Recalls; both require one workspace. Configure local OSC TCP 53000 with authorized control. Do not weaken remote access settings.

Validate Panic, Stop, Reset, sequences and reconnect in rehearsal. Advancement is not atomic and a near-end individual stop can resemble natural completion. Use diagnostic mode EXP_MOVE_PLAYHEAD false to observe without moving playhead.

## First rehearsal

In the Update Recall, replace the default `set EXP_MOVE_PLAYHEAD to true` with `set EXP_MOVE_PLAYHEAD to false`. Run Update in a duplicate workspace. Use Cue Expiration Status to check the monitor, then Cue Expiration Stop and verify the result with Status. Test real advancement separately.

The Update action declares 1.4.0 and the Monitor declares 0.2.1. Keep both Perl files alongside the V5 tools.

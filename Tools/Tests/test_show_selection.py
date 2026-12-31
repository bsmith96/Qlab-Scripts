"""Isolated handlers and a synthetic AppKit table. No QLab workspace commands."""
import subprocess
import tempfile
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]


class ShowSelection(unittest.TestCase):
    def test_picker_file_and_focus_policy(self):
        # Exercise the original file writer and command, replacing only picker discovery.
        with tempfile.TemporaryDirectory() as d:
            folder = Path(d)
            helper = folder / "Mock Picker"
            helper.write_text('#!/bin/sh\nprintf "%s\\n" "$1" > "$0.path"\ncat "$1"\n')
            helper.chmod(0o700)
            source = (ROOT / "Scripts/Applescript Utilities.applescript").read_text()
            start = source.index("set helper to missing value", source.index("on pickShowCues("))
            end = source.index("set tempName to do shell script", start)
            source = source[:start] + f'set helper to (POSIX file "{helper}") as alias\n' + source[end:]
            script = folder / "utilities.applescript"
            script.write_text(source)
            compiled = folder / "test.scpt"
            subprocess.run(["osacompile", "-o", compiled, script], check=True)
            checks = """use framework "AppKit"
use scripting additions
global FOCUS_DIALOGS
on run argv
 set libFile to (POSIX file (item 1 of argv)) as alias
 set u to load script libFile
 u's focusDialog({uiFocus:false})
 u's focusDialog({uiFocus:false})
 set editMenu to (current application's NSApplication's sharedApplication()'s mainMenu()'s itemWithTitle:"Edit")'s submenu()
 if ((editMenu's itemArray()'s valueForKey:"keyEquivalent") as list) is not {"z","Z","x","c","v","a"} then error "Edit shortcuts"
 if u's wantsDialogFocus({}) then error "Utilities must default to false"
 if u's wantsDialogFocus({uiTitle:"Show Day & Cast Selector"}) then error "title"
 if not (u's wantsDialogFocus({uiFocus:true})) then error "opt in"
 u's initDialogFocus(true)
 if not (u's wantsDialogFocus({uiTitle:"Another script"})) then error "default"
 if u's wantsDialogFocus({uiFocus:false}) then error "opt out"
 set FOCUS_DIALOGS to false
 u's initDialogFocus(true)
 if u's wantsDialogFocus({}) then error "override"
 if not (u's wantsDialogFocus({uiFocus:true})) then error "popup overrides false"
 if u's wantsDialogFocus({}) then error "popup override leaked"
 set payload to "Áudio" & tab & "MID.1" & linefeed & "MID.2"
 set resultText to u's pickShowCues(payload, "A,B")
 if paragraphs of resultText is not {"Áudio" & tab & "MID.1", "MID.2"} then error "Picker data"
end run
"""
            subprocess.run(["osascript", "-", compiled], input=checks, text=True, check=True)
            temp_name = Path(str(helper) + ".path").read_text().strip()
            self.assertFalse(Path(temp_name).exists())

    def test_dates_and_order(self):
        for version in ('V4','V5'):
            src=(ROOT/'Scripts'/version/'Tools/Show Selection.applescript').read_text()
            cases = src[src.index('on scheduleMatches('):src.index('on chooseItem(')]
            cases += src[src.index('on mappingSummary('):src.index('on addCharacter(')]
            cases += '''
set d to current date
set day of d to 1
set year of d to 2026
set month of d to January
set day of d to 2
set time of d to 14 * hours
if not my scheduleMatches("{sexta-domingo,14:00-18:00}", d) then error "start"
if not my scheduleMatches("{14:00-18:00}", d) then error "daily"
if my scheduleMatches("{sexta,20:00}", d) then error "legacy before"
set time of d to 18 * hours
if my scheduleMatches("{friday,14:00-18:00}", d) then error "exclusive end"
set time of d to 23 * hours
if not my scheduleMatches("{sexta,20:00}", d) then error "legacy after"
if not my scheduleMatches("{friday,22:00-02:00}", d) then error "evening"
set day of d to 3
set time of d to 3600
set a to my eligibleThreshold("{friday,22:00-02:00}", d)
if a is not -120 then error "overnight"
if my latestEligibleIndex({a}) is not 1 then error "negative threshold"
if my latestEligibleIndex({a, 0}) is not 2 then error "latest"
if my latestEligibleIndex({a, a}) is not 0 then error "tie"
set time of d to 7200
if my scheduleMatches("{friday,22:00-02:00}", d) then error "morning cutoff"
if not my scheduleMatches("{1-8}", d) then error "all days"
if my mappingSummary("001, 002", "A01, A01") does not contain "002  →  A01" then error "mapping"
repeat with bad in {"{friday,20:00-20:00}", "{friday,24:00}", "{domingo,20:61}", "{sexta,12:00-}"}
 set failed to false
 try
  my parseSchedule(contents of bad)
 on error
  set failed to true
 end try
 if not failed then error "accepted invalid schedule " & bad
end repeat
'''
            subprocess.run(['osascript','-'],input=cases,text=True,check=True)

    def test_picker(self):
        src=(ROOT/'Tools/Shared/ShowCuePicker.swift').read_text().split('if CommandLine.arguments.count')[0]
        src+=r'''
let app = NSApplication.shared
installEditingMenu(app)
assert(app.mainMenu?.item(withTitle:"Edit")?.submenu?.items.map { $0.keyEquivalent } == ["z","Z","x","c","v","a"])
let picker = Picker(rows:(0..<80).map { ["Q"+String($0),"Start","Name","List"] },targets:["001","002","003"])
assert(picker.panel.canBecomeMain && picker.panel.canBecomeKey)
picker.panel.contentView!.layoutSubtreeIfNeeded()
picker.table.scrollRowToVisible(0)
assert(picker.table.numberOfRows == 80)
assert(picker.table.visibleRect.width > 300 && picker.table.visibleRect.height > 100)
func event(_ type: NSEvent.EventType, _ row: Int) -> NSEvent {
    let rect = picker.table.rect(ofRow:row)
    let point = picker.table.convert(NSPoint(x:rect.midX,y:rect.midY),to:nil)
    return NSEvent.mouseEvent(with:type, location:point, modifierFlags:[],timestamp:0,
      windowNumber:picker.panel.windowNumber,context:nil,eventNumber:1,clickCount:1,pressure:1)!
}
func drag(_ start: Int, _ end: Int) {
    var events = [event(.leftMouseDragged,end),event(.leftMouseUp,end)]
    picker.table.track(event(.leftMouseDown,start)) { events.removeFirst() }
}
drag(1,4)
assert(picker.picks.order == [1,2,3,4])
drag(3,1)
assert(picker.picks.order == [4])
drag(4,4)
assert(picker.picks.order.isEmpty)
picker.table.paint!(4,true)
picker.table.paint!(2,true)
picker.table.paint!(1,false)
picker.table.paint!(2,false)
assert(picker.picks.order == [4,2,1] && picker.accept.isEnabled)
picker.table.paint!(2,true)
picker.table.paint!(1,false)
assert(picker.picks.order == [4])
picker.search.stringValue = "Q67"
picker.controlTextDidChange(Notification(name:NSText.didChangeNotification))
picker.table.paint!(0,true)
picker.repeatLast()
assert(picker.picks.order == [4,67,67])
picker.reset()
assert(!picker.accept.isEnabled)
'''
        with tempfile.TemporaryDirectory() as d:
            script=Path(d)/'main.swift'
            script.write_text(src)
            subprocess.run(['swift',str(script)],check=True,timeout=25)

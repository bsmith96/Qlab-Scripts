"""Exercise the Utilities dispatch wrappers without sending events to QLab."""
from pathlib import Path
import subprocess
import unittest

SCRIPTS = Path(__file__).resolve().parents[2] / "Scripts"


class RecallDispatch(unittest.TestCase):
    def test_logger_setup_anchor(self):
        for op in ("Start", "Stop", "Marker", "Status", "Report", "Create Marks"):
            src = (SCRIPTS / "Recall Script" / f"Show Logger - {op}.applescript").read_text()
            self.assertEqual(src.count('set loggerWorkspaceID to ""'), 1)
            self.assertIn('runRecallForWorkspace("Tools:Show Logger.scpt", 5, loggerWorkspaceID)', src)
            self.assertIn('set LOG_ACTION to "' + op.lower().replace(" ", "_") + '"', src)

    def test_dispatch(self):
        src = (SCRIPTS / "Applescript Utilities.applescript").read_text()
        wrappers = src[src.index("on runRecallForWorkspace("):src.index("on runRecall(relativeSubPath)")]
        checks = """
on qlabIdentifier(v)
    if v is missing value then return "app5"
    return "app" & v
end qlabIdentifier
on getWorkspaceByID(appID, wid)
    if wid is "absent" then error "Unavailable" number 801
    return "ref-" & wid
end getWorkspaceByID
on validateWorkspaceContext(ctx)
    return item 2 of ctx is not "closed"
end validateWorkspaceContext
on getScriptFromLibrary(rel)
    return (libraryMajor as text) & rel
end getScriptFromLibrary
on runLinked(targetScript, ctx)
    return {targetScript, ctx}
end runLinked
on runRecall(rel)
    if rel is "broken" then error "failed"
    if rel is "cancel" then error number -128
    return "default"
end runRecall
on showAlert(t, opts)
    if t is not "Startup Scripts - Recall" then error "wrong title"
    return t
end showAlert
if my runRecallForWorkspace("x", 5, "") is not "default" then error "generic"
if my runRecallForWorkspace("x", 5, missing value) is not "default" then error "missing"
if my runRecallForWorkspace("x", 5, "A") is not {"5x", {"app5", "A", "ref-A"}} then error "bound"
if my runRecallForWorkspace("x", 4, "B") is not {"4x", {"app4", "B", "ref-B"}} then error "version"
try
    my runRecallForWorkspace("x", 5, "absent")
    error "unexpected fallback"
on error number 801
end try
try
    my runRecallForWorkspace("x", 5, "closed")
    error "closed workspace accepted"
on error msg
    if msg is not "Workspace closed" then error msg
end try
try
    my runRecallForVersion("x", 4, "AutoSave")
    error "wrong version accepted"
on error msg
    if msg is not "AutoSave requires QLab 4." then error msg
end try
if my runRecallForVersion("x", 5, "Expiration") is not "default" then error "dispatch"
my runRecallWithAlert("broken", "Startup Scripts")
my runRecallWithAlert("cancel", "Show Selection")
"""
        subprocess.run(["osascript", "-"], input="property libraryMajor : missing value\n" + wrappers + checks, text=True, check=True)

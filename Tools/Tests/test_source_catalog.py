"""Check source relationships without opening QLab."""
from pathlib import Path
import re
import unittest

SCRIPTS = Path(__file__).resolve().parents[2] / "Scripts"


class SourceCatalog(unittest.TestCase):
    def test_recall_identity_and_targets(self):
        recalls = list((SCRIPTS / "Recall Script").glob("*.applescript"))
        self.assertTrue(recalls)
        ids = {}
        direct = {"Import scripts as cues or linked"}
        for path in recalls:
            with self.subTest(recall=path.name):
                text = path.read_text(encoding="utf-8")
                keys = re.findall(r'(?im)^\s*property\s+SCRIPT_ID\s*:\s*"([^"]+)"', text)
                self.assertEqual(len(keys), 1)
                self.assertNotIn(keys[0], ids, ids.get(keys[0]))
                ids[keys[0]] = path
                targets = re.findall(r'(?im)^[ \t]*(?!--)[^\n]*?runRecall(?:ForWorkspace|ForVersion|WithAlert)?\("([^"]+)"', text)
                if path.stem not in direct:
                    self.assertTrue(targets)
                for target in targets:
                    source = Path(*target.split(":")).with_suffix(".applescript")
                    if target == "Tools:Update Cue Expiration.scpt":
                        source = Path("Tools/Cue Expiration") / source.name
                    self.assertTrue(any((SCRIPTS / version / source).is_file()
                                        for version in ("V4", "V5")), target)

    def test_runtime_sources(self):
        for version in ("V4", "V5"):
            self.assertTrue(list((SCRIPTS / version).rglob("*.applescript")))
        for helper in ("exp-engine.pl", "exp-monitor.pl"):
            self.assertTrue((SCRIPTS / "V5" / "Tools" / "Cue Expiration" / helper).is_file())
        for path in SCRIPTS.rglob("*.applescript"):
            self.assertTrue(path.read_text(encoding="utf-8").strip(), path)

    def test_heading_positions(self):
        import subprocess
        code = (SCRIPTS / "V5/Tools/Add Section Heading.applescript").read_text()
        handler = code[code.index("on headingPlan("):code.index("end headingPlan")]
        checks = """
end headingPlan
if my headingPlan("before") is not {true, false} then error "before"
if my headingPlan("after") is not {false, true} then error "after"
if my headingPlan("") is not {false, true} then error "empty"
if my headingPlan("section") is not {true, true} then error "section"
if my headingPlan(missing value) is not {true, true} then error "missing"
"""
        subprocess.run(["osascript", "-"], input=handler + checks, text=True, check=True)


class RecallHelp(unittest.TestCase):
    def test_wiki_links_and_process_defaults(self):
        recalls = list((SCRIPTS / 'Recall Script').glob('*.applescript'))
        nudges = list((SCRIPTS.parent / 'Tools/Workspace Scripts/Locais').glob('Nudge*.applescript'))
        self.assertEqual(len(nudges), 4)
        pages = {'Trim Audio Silence': 'Trim-Audio-Silence', 'Media Convert': 'Media-Convert',
                 'Renumber Select Cues': 'Renumber-select-cues', 'Create Line Check Cues': 'Create-Line-Check-Cues',
                 'Move to Cut List': 'Move-to-Cut-List', 'Re-Target Files': 'Re-Target-Files'}
        for p in recalls + nudges:
            with self.subTest(script=p.stem):
                source = p.read_text()
                urls = re.findall(r'(?m)^property URL : "([^"]+)"', source)
                self.assertEqual(len(urls), 1)
                prefix = 'https://github.com/antoniondc/Qlab-Scripts/wiki/'
                self.assertRegex(urls[0], '^' + re.escape(prefix) + r'[a-zA-Z0-9-]+$')
                page = pages.get(p.stem)
                for family, slug in [('Add Cue', 'Add-Cue'), ('Set level', 'Set-Level'),
                                     ('Navigate', 'Navigate-Cues'), ('Nudge', 'Nudge')]:
                    if p.stem.startswith(family):
                        page = slug
                if page:
                    self.assertEqual(urls[0], prefix + page)
                    flag = p.stem in ('Set level delta', 'Set level +0 Absolute')
                    self.assertEqual(re.findall(r'(?m)^property SEPARATE_PROCESS : (true|false)$', source),
                                     [str(flag).lower()])

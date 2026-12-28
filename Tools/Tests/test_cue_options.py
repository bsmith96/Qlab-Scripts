"""Only isolated AppleScript handlers are executed here."""
from pathlib import Path
from subprocess import run
import unittest

SCRIPTS = Path(__file__).resolve().parents[2] / 'Scripts'


class CueOptions(unittest.TestCase):
    def check(self, action, handler, checks):
        for major in ('V4','V5'):
            src=next((SCRIPTS/major).rglob(action+'.applescript')).read_text()
            start=src.index('on '+handler+'(')
            end=src.index('end '+handler,start)+len('end '+handler)
            run(['osascript','-'], input=src[start:end]+'\n'+checks,text=True,check=True)

    def test_fades(self):
        self.check('Add Cue','fadeTitle','''
if my fadeTitle("Q001 - AÇÃO - *Deixa*", "001", -120, true) is not "Q001 - FadeOut and Stop - AÇÃO - *Deixa*" then error "fade out"
if my fadeTitle("Q001 - FadeOut and Stop - AÇÃO - *Deixa*", "001", 0, false) is not "Q001 - FadeIn - AÇÃO - *Deixa*" then error "fade in"
''')

    def test_placement(self):
        self.check('Move to Cut List','restorePlacement','''
if my restorePlacement({"A","B","C"}, "C", "A", "1") is not 3 then error "next"
if my restorePlacement({"B","A","C"}, "D", "A", "1") is not 3 then error "previous"
if my restorePlacement({"B","C"}, "D", "A", "2") is not 2 then error "index"
if my restorePlacement({}, missing value, missing value, missing value) is not 1 then error "empty"
''')

    def test_levels(self):
        self.check('Set Level','parseLevel','''
if my parseLevel("!-10",true) is not {-10,false} then error "absolute"
if my parseLevel("@-10",false) is not {-10,true} then error "relative"
if my parseLevel("-6",true) is not {-6,true} then error "default"
''')

    def test_numbers(self):
        self.check('QLab Multi Toggle','numberTokens','''
if my numberTokens("021, 022,Teste3,Q93,AMB_399") is not {"021","022","Teste3","Q93","AMB_399"} then error "numbers"
''')

    def test_add_cue_list_identifier_v5(self):
        source = (SCRIPTS / 'V5/Cue/Add Cue.applescript').read_text()
        self.assertIn('set ORIGINAL_CUE_LIST_ID to uniqueID of sourceList', source)
        self.assertNotIn('whose unique id is ORIGINAL_CUE_LIST_ID', source)
        self.assertNotIn('unique id of current cue list', source)

class V5Feedback(unittest.TestCase):
    def test_conversion_suffix(self):
        src=next((SCRIPTS/'V5').rglob('Media Convert.applescript')).read_text()
        handler=src[src.index('on convertedLabel('):]
        run(['osascript','-'],input=handler+'''
if my convertedLabel("Q1 - ação.v2.MP3", "/a/song.mp3", "/x/song.wav") is not "Q1 - ação.v2.wav" then error "suffix"
if my convertedLabel("Q1.mp3 - intro", "/a/song.mp3", "/x/song.wav") is not "Q1.mp3 - intro" then error "custom"
if my convertedLabel("", "/a/song.mp3", "/x/song.wav") is not "" then error "automatic"
if my convertedLabel("A.wav", "/a.b/song", "/x/song.wav") is not "A.wav" then error "no extension"
''',text=True,check=True)

    def test_feedback_defaults(self):
        for p in (SCRIPTS/'Recall Script').glob('*.applescript'):
            src=p.read_text()
            self.assertRegex(src, r'(?m)^global SHOW_NOTIFICATIONS, EDIT_ONLY\n(?:--)?set EDIT_ONLY to (?:true|false).*\n--set SHOW_NOTIFICATIONS to false$')
            self.assertNotIn('\nset SHOW_NOTIFICATIONS',src)
            self.assertLessEqual(sum(line.startswith('global ') for line in src.splitlines()),2)
            if p.stem.startswith('Add Cue'):
                self.assertIn('--set SET_CUE_FLAGGED to true\n--set SKIP_IF_DISARMED to false -- QLab 5',src)
            if p.stem.startswith('Add Cue - Fade'):
                self.assertIn('\nset FADE_POPUP to "simple"',p.read_text())
        toggle=next((SCRIPTS/'V5').rglob('QLab Multi Toggle.applescript')).read_text()
        self.assertIn('return (skip if disarmed of aCue)',toggle)
        self.assertIn('set skip if disarmed of aCue to newVal',toggle)
        trim=next((SCRIPTS/'V5').rglob('Trim Audio Silence.applescript')).read_text()
        self.assertIn('default button "Analyse" cancel button "Cancel"',trim)

    def test_single_level_banner(self):
        src=next((SCRIPTS/'V5').rglob('Set Level.applescript')).read_text()
        logic=src[src.index('function db('):src.index('function run(args)')]
        run(['osascript','-l','JavaScript','-'],input=logic+"""
const a=update(null,['A','Cue','-12','-11','true'])
const b=update(a,['A','Cue','-11','-9','true'])
if (b.text !== '-9 dB     Δ +3 dB') throw Error(b.text)
for (const prev of [null,b]) {
    const c=update(prev,['B','Cue','-9','-9,5','true'])
    if (c.text !== '-9.5 dB     Δ -0.5 dB') throw Error(c.text)
}
if (update(null,['A','Cue','-9','-8','true']).base !== -9) throw Error('expired')
if (update(b,['A','Cue','-9','-8','false']).base !== -9) throw Error('absolute')
if (update(b,['A','Cue','-10','-8','true']).base !== -10) throw Error('external')
""",text=True,check=True)

    def test_template_subgroups(self):
        for major in ('V4','V5'):
            src=next((SCRIPTS/major).rglob('Apply Cue Template.applescript')).read_text()
            self.assertNotIn('TEMPLATE_LIST_NAME',src)
            self.assertNotIn('TEMPLATE_NAME',src)
            start=src.index('on collectTemplates(')
            code=src[start:src.index('end templateIndex',start)+len('end templateIndex')]
            code=code.replace('tell application id "com.figure53.QLab.'+major[-1]+'"','tell me')
            code=code.replace('q type of childCue','item 1 of childCue').replace('q name of childCue','item 2 of childCue').replace('q display name of childCue','item 2 of childCue').replace('cues of parentGroup','item 3 of parentGroup')
            self.assertNotIn('tell application',code)
            run(['osascript','-'],input=code+'''
set a to {"Group","A",{{"Audio","Stereo"},{"Memo","Ignore"}}}
set b to {"Group","B",{{"Group","PA",{{"Mic","Stereo"}}}}}
set namesFound to {}
set refsFound to {}
my collectTemplates({"Group","Root",{a,b,{"Video","Top"}}}, "", namesFound, refsFound)
if namesFound is not {"A / Stereo","B / PA / Stereo","Top"} then error "tree"
set chosen to item (my templateIndex(namesFound,"B / PA / Stereo")) of refsFound
if item 1 of chosen is not "Mic" then error "source"
try
    my collectTemplates(a,"A / ",namesFound,refsFound)
    error "accepted duplicate" number 999
on error msg number n
    if n is 999 then error msg
end try
''',text=True,check=True)

    def test_fade_matrix_is_optional(self):
        for major in ('V4','V5'):
            src=(SCRIPTS/major/'Cue/Add Cue.applescript').read_text()
            self.assertNotIn('RELATIVE_MODE',src)
            self.assertNotIn('setLevelsForCue',src)
            self.assertIn('if LEVEL_DB is not missing value then',src)
            self.assertIn('newCue setLevel row rr column cc db LEVEL_DB',src)
            self.assertIn('if FADE_STOP_TARGET is not missing value then',src)
            self.assertIn('if FADE_DURATION is not missing value then',src)
            self.assertIn('else if FADE_MODE is "absolute" then',src)

import importlib.util
import shutil
import subprocess
import tempfile
import unittest
from pathlib import Path

source = Path(__file__).resolve().parents[1] / 'Shared/MediaTools.py'
spec = importlib.util.spec_from_file_location('media', source)
media = importlib.util.module_from_spec(spec)
spec.loader.exec_module(media)


class MediaTests(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.root = Path(tmp.name)

    def test_collisions(self):
        src = self.root/'ação 02.wav'
        folder = self.root/'audio'
        src.write_bytes(b'first')
        first = media.transfer(src, folder)
        self.assertEqual(first, media.transfer(src,folder))
        src.write_bytes(b'other')
        second = media.transfer(src, folder)
        self.assertEqual(second.name,'ação 02 (2).wav')
        self.assertEqual(second,media.transfer(src,folder))
        self.assertEqual(first.read_bytes(), b'first')

    @unittest.skipUnless(shutil.which('ffmpeg') and shutil.which('ffprobe'), 'FFmpeg missing')
    def test_formats(self):
        src = self.root / 'Cópia original.wav'
        media.run(['ffmpeg','-v','error','-f','lavfi','-i','anullsrc=r=44100:cl=stereo','-t','0.3','-c:a','pcm_s24le',src])
        original = src.read_bytes()
        for engine in ('auto','afconvert','ffmpeg'):
            _,dst=media.convert(src,self.root,'AUDIO','wav',engine,'auto','auto','Audio')[0]
            info=media.probe(dst)[0]
            self.assertEqual((info['sample_rate'],info['bits_per_sample']),('44100',24))
        self.assertEqual(src.read_bytes(),original)

    @unittest.skipUnless(shutil.which('ffmpeg') and shutil.which('ffprobe'), 'FFmpeg missing')
    def test_tracks(self):
        src=self.root/'scene.mkv'
        sub=self.root/'caption.srt'
        sub.write_text('1\n00:00:00,000 --> 00:00:00,200\nQLab\n')
        media.run(['ffmpeg','-v','error','-f','lavfi','-i','color=size=64x64:duration=0.3','-f','lavfi','-i','anullsrc=r=48000:cl=stereo','-i',sub,'-map','0:v','-map','1:a','-map','1:a','-map','2:s','-t','0.3','-c:v','mpeg4','-c:a','pcm_s16le','-c:s','srt',src])
        for mode,fmt,kinds in [('DEMUX','auto',['video','audio','audio','subtitle']),('EXTRACT_AUDIO','wav',['audio','audio']),('EXTRACT_VIDEO','mov',['video']),('EXTRACT_SUBTITLES','auto',['subtitle']),('VIDEO','mp4',['video']),('AUTO','mov',['video'])]:
            outputs=media.convert(src,self.root,mode,fmt,'auto','auto','auto','Video')
            self.assertEqual([x[0] for x in outputs],kinds)
            for kind,path in outputs:
                self.assertEqual(path.parent.name,'audio' if kind=='audio' else 'video')
                if mode=='EXTRACT_VIDEO':
                    self.assertEqual(len(media.probe(path)),1)

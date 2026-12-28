import tempfile,time,unittest
from pathlib import Path
from unittest.mock import patch
import monitor

class WaveCacheTests(unittest.TestCase):
    def test_reuse_and_invalidation(self):
        with tempfile.TemporaryDirectory() as tmp, patch.object(monitor,'wave_dir',Path(tmp)), patch.object(monitor,'disk_limit',2), patch.object(monitor,'decode',return_value=[.5]*1600) as decode, patch.object(monitor,'memory',monitor.OrderedDict()):
            path=Path(tmp)/'example.mov'
            path.write_bytes(b'video')
            media=dict(file=str(path),start=0,end=2)
            def fetch():
                for _ in range(200):
                    result=monitor.waveform(media)
                    if result['status']=='ready':return result
                    time.sleep(.005)
                self.fail('Waveform timeout')
            first=fetch()
            self.assertEqual(monitor.waveform(media),first)
            monitor.memory.clear()
            with patch.object(monitor,'decoding',monitor.threading.Lock()):
                with monitor.decoding:self.assertEqual(fetch(),first)
            self.assertEqual(decode.call_count,1)
            media['start']=1
            self.assertNotEqual(fetch()['clip'],first['clip'])
            path.write_bytes(b'new video')
            fetch()
            self.assertEqual(decode.call_count,3)
            with monitor.closing(monitor.sqlite3.connect(Path(tmp)/'waveforms-v1.sqlite')) as db:
                self.assertEqual(db.execute('SELECT count(*) FROM waves').fetchone()[0],2)
            monitor.memory.clear()
            with patch.object(monitor,'wave_dir',path):fetch()
            self.assertEqual(decode.call_count,4)

    @unittest.skipUnless(monitor.shutil.which('ffmpeg') and monitor.decoder.is_file(), 'Requires FFmpeg and native Waveform')
    def test_native_big_endian_mov(self):
        import subprocess,json
        with tempfile.TemporaryDirectory() as tmp:
            video=Path(tmp)/'big-endian.mov'
            subprocess.run(['ffmpeg','-v','error','-f','lavfi','-i','color=size=32x32:duration=1',
                            '-f','lavfi','-i','aevalsrc=0.25|-0.5:s=48000:d=1',
                            '-c:v','mpeg4','-c:a','pcm_s24be',str(video)],check=True)
            peaks=json.loads(subprocess.check_output([monitor.decoder,video,'0','1']))
            self.assertEqual(len(peaks),8000)
            self.assertAlmostEqual(max(peaks),.5,places=3)

    def test_loaded_position(self):
        cue=dict(id='V',type='Video',name='Clip',duration=100)
        def read(path):
            return 'demo.mov' if path.endswith('fileTarget') else 0
        with patch.object(monitor,'loaded',{('demo','V'):42}), patch.object(monitor,'waveform',return_value={}):
            def position(active):
                return monitor.enrich([cue],'V',active,read,dict(wave=True,scope='demo'))['wave']['elapsed']
            self.assertEqual(position([]),42)
            self.assertEqual(position([]),42)
            self.assertEqual(position([cue]),0)
            self.assertEqual(position([]),0)

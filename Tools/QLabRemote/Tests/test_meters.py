import json, socket, tempfile, time, unittest
from pathlib import Path
from meters import Peaks

class MeterTests(unittest.TestCase):
    def test_channels(self):
        with tempfile.TemporaryDirectory(dir='/tmp') as tmp:
            reader=Peaks()
            reader.listen(Path(tmp))
            try:
                with socket.socket(socket.AF_UNIX,socket.SOCK_DGRAM) as s:
                    frame=dict(first=3,values=[.5,0,1],patch='OUT',time=time.time())
                    s.sendto(json.dumps(frame).encode(),str(reader.path))
                    self.assertEqual(reader.read('OUT - Device',[4,5,3,1]),[0,1,.5,None])
                    self.assertEqual(reader.read('OTHER',[3]),[])
                    reader.last['time']-=1
                    self.assertEqual(reader.read('OUT',[3]),[])
            finally:
                reader.close()

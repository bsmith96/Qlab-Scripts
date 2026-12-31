import unittest
from monitor import audio_loop

class LoopTests(unittest.TestCase):
    def test_infinite_integer_flag(self):
        self.assertEqual(audio_loop({'/a/infiniteLoop':1}.__getitem__,'/a',12.023),
                         dict(loopPeriod=12.023,loopCount=None))

    def test_finite_trim_and_rate(self):
        data={'/infiniteLoop':False,'/playCount':3,'/startTime':4,'/endTime':14,'/rate':2}
        self.assertEqual(audio_loop(data.__getitem__,'',15),dict(loopPeriod=5,loopCount=3))
        data['/rate']=0
        self.assertEqual(audio_loop(data.__getitem__,'',15),{})

    def test_unavailable_or_single(self):
        for data in ({},{'/infiniteLoop':False,'/playCount':1}):
            self.assertEqual(audio_loop(data.__getitem__,'',12),{})

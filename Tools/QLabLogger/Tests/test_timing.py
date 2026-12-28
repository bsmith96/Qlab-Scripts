import csv,io,json,sqlite3,unittest
import datetime as dt
from timing import timing_csv,status_line

class TimingTests(unittest.TestCase):
    def setUp(self):
        self.db=sqlite3.connect(':memory:')
        self.addCleanup(self.db.close)
        self.db.execute('create table events(seq integer primary key,utc,elapsed_ms,source,event,number,name,details)')
        self.base=dt.datetime(2026,12,23,23,59,59,tzinfo=dt.timezone.utc)
        self.put(0,'logger','session_start')

    def put(self,ms,source,event,label=''):
        stamp=(self.base+dt.timedelta(milliseconds=ms)).isoformat()
        self.db.execute('insert into events values(NULL,?,?,?,?,?,?,?)',(stamp,ms,source,event,'','',json.dumps(label)))

    def test_splits(self):
        self.put(1000,'operator','marker','SHOW START')
        self.put(2000,'QLab','cue/start')
        self.put(3000,'operator','marker','Cena 01 START')
        self.put(5000,'QLab','panicAll')
        self.put(7500,'operator','marker','Cena 01 END')
        self.put(8600,'operator','marker','SHOW END')
        self.put(10500,'logger','session_end')
        f=io.StringIO()
        timing_csv(self.db,csv.writer(f),False)
        data=list(csv.reader(io.StringIO(f.getvalue())))
        self.assertEqual(data[5][3:],['00:00:06.500','00:00:02.500','00:00:04.500','00:00:04.500'])
        self.assertEqual(data[6][-1],'00:00:07.600')
        self.assertEqual(len(data),8)
        self.assertIn('07.600',status_line(self.db,True))

    def test_live(self):
        self.assertIn('MISSING',status_line(self.db,False,self.base))
        self.put(1,'logger','connected')
        self.assertIn('ON · Session 00:00:10.000',status_line(self.db,False,self.base+dt.timedelta(seconds=10)))
        self.assertIn('MISSING',status_line(self.db,False,self.base+dt.timedelta(seconds=30)))
        self.put(11000,'logger','gap')
        self.assertIn('MISSING',status_line(self.db,False,self.base+dt.timedelta(seconds=12)))

class MemoTests(unittest.TestCase):
    setUp=TimingTests.setUp
    put=TimingTests.put
    def test_compare(self):
        import tempfile
        from pathlib import Path
        from timing import memo_text
        with tempfile.TemporaryDirectory() as folder:
            self.put(1200,'operator','marker','SHOW START')
            self.put(1600,'operator','marker','A START')
            self.put(2300,'operator','marker','A END')
            self.put(2700,'operator','marker','Saída')
            self.put(3000,'operator','marker','SHOW END')
            self.put(5000,'logger','session_end')
            for n in ('a','b'):
                path=Path(folder)/(n+'.sqlite')
                self.db.commit()
                copy=sqlite3.connect(path)
                self.db.backup(copy)
                copy.close()
                self.db.execute('update events set elapsed_ms=2400 where elapsed_ms=2300')
            result=memo_text(path)
            self.assertRegex(result,r'^\d{2}/\d{2}/\d{2} - 00:00:02\n')
            self.assertIn('Cena A · 00:00:00.800 · Δ +00:00:00.100',result)
            self.assertIn('MARK Saída · 00:00:00.300 · Δ −00:00:00.100',result)

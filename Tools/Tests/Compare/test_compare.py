import io
from contextlib import redirect_stdout
from pathlib import Path
from tempfile import TemporaryDirectory
import unittest
from compare import compare


class Comparison(unittest.TestCase):
    def test_versions(self):
        with TemporaryDirectory() as tmp:
            root = Path(tmp)
            with self.assertRaises(ValueError):
                compare(root)
            for v, enc in (("4", "utf-16"), ("5", "utf-8-sig")):
                folder = root / ("V" + v)
                folder.mkdir()
                text = (f'-- V{v}\rproperty QLAB_COMPATIBILITY : "{v}"\r'
                        f'set QS_CONTEXT to utils\'s beginExecution({v}, true, false)\r'
                        f'tell application id "com.figure53.QLab.{v}" to activate')
                (folder / "match.applescript").write_bytes(text.encode(enc))
                (folder / "diff.applescript").write_text(f'return "🎚 {v}"', encoding="utf8")
                (folder / f"only{v}.applescript").touch()
            before = {p: p.read_bytes() for p in root.rglob("*.applescript")}
            output = io.StringIO()
            with redirect_stdout(output):
                self.assertEqual(compare(root, True), [Path("diff.applescript")])
            self.assertIn('+"', output.getvalue().replace('return ', ''))
            self.assertIn('2 sem par', output.getvalue())
            self.assertEqual(before, {p: p.read_bytes() for p in root.rglob("*.applescript")})


if __name__ == "__main__":
    unittest.main()

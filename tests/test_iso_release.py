import hashlib
import importlib.util
import json
from pathlib import Path
import tempfile
import unittest

MODULE = Path(__file__).resolve().parents[1] / 'tools' / 'iso_release.py'
spec = importlib.util.spec_from_file_location('iso_release', MODULE)
iso_release = importlib.util.module_from_spec(spec)
spec.loader.exec_module(iso_release)


class ReleaseTests(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory()
        self.root = Path(self.temp.name)
        self.data = bytes(range(256)) * 5
        self.iso = self.root / 'test.iso'
        self.iso.write_bytes(self.data)
        self.parts = self.root / 'parts'
        self.manifest = iso_release.split_iso(self.iso, self.parts, part_bytes=511)
        self.manifest_path = self.parts / 'release-manifest.json'

    def tearDown(self):
        self.temp.cleanup()

    def test_round_trip(self):
        output = iso_release.join_iso(self.manifest_path, self.root / 'output')
        self.assertEqual(output.read_bytes(), self.data)
        self.assertEqual(self.manifest['iso']['sha256'], hashlib.sha256(self.data).hexdigest())
        iso_release.verify_iso(output, self.manifest_path)

    def test_corrupt_part_does_not_leave_iso(self):
        part = self.parts / self.manifest['parts'][0]['name']
        data = bytearray(part.read_bytes())
        data[0] ^= 1
        part.write_bytes(data)
        output = self.root / 'output'
        with self.assertRaises(ValueError):
            iso_release.join_iso(self.manifest_path, output)
        self.assertFalse((output / 'test.iso').exists())
        self.assertFalse((output / 'test.iso.partial').exists())

    def test_missing_part(self):
        (self.parts / self.manifest['parts'][0]['name']).unlink()
        with self.assertRaises(ValueError):
            iso_release.join_iso(self.manifest_path, self.root / 'output')

    def test_existing_iso_not_overwritten(self):
        output = self.root / 'output'
        output.mkdir()
        (output / 'test.iso').write_bytes(b'keep')
        with self.assertRaises(FileExistsError):
            iso_release.join_iso(self.manifest_path, output)
        self.assertEqual((output / 'test.iso').read_bytes(), b'keep')

    def test_unsafe_manifest_rejected(self):
        self.manifest['parts'][0]['name'] = '../outside'
        self.manifest_path.write_text(json.dumps(self.manifest))
        with self.assertRaises(ValueError):
            iso_release.join_iso(self.manifest_path, self.root / 'output')

    def test_wrong_expected_hash_cleans_only_new_output(self):
        destination = self.root / 'wrong'
        with self.assertRaises(ValueError):
            iso_release.split_iso(self.iso, destination, 511, '0' * 64)
        self.assertFalse(destination.exists())
        self.assertTrue(self.iso.exists())

    def test_existing_split_directory_not_touched(self):
        marker = self.parts / 'keep.txt'
        marker.write_text('keep')
        with self.assertRaises(FileExistsError):
            iso_release.split_iso(self.iso, self.parts, 511)
        self.assertEqual(marker.read_text(), 'keep')

    def test_verification_rejects_wrong_iso(self):
        wrong = self.root / 'wrong.iso'
        wrong.write_bytes(b'wrong')
        with self.assertRaises(ValueError):
            iso_release.verify_iso(wrong, self.manifest_path)


if __name__ == '__main__':
    unittest.main()

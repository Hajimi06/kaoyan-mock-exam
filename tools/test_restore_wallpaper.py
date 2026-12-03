import unittest
from restore_wallpaper import Reader, lz4, package
from pathlib import Path
from tempfile import TemporaryDirectory
class DecoderTests(unittest.TestCase):
    def test_literals(self): self.assertEqual(lz4(b'\x30abc',3),b'abc')
    def test_overlapping_match(self): self.assertEqual(lz4(b'\x1fA\x01\x00\x05',25),b'A'*25)
    def test_invalid_reference(self):
        with self.assertRaises(ValueError): lz4(b'\x00\x01\x00',4)
    def test_truncated_reader(self):
        with self.assertRaises(ValueError): Reader(b'abc').take(4)
if __name__=='__main__': unittest.main()

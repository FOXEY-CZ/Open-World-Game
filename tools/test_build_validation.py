"""Synthetic format fixtures; these are not playable builds or signature tests."""
from pathlib import Path
import struct
import tempfile
import unittest
import zipfile

from build_validation import verify_apk_archive, verify_windows


class ValidationTests(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory()
        self.addCleanup(self.temp.cleanup)
        self.root = Path(self.temp.name)

    def pe(self, machine=0x8664, magic=0x20B, flags=0x0002, size=512, offset=128):
        data = bytearray(512)
        data[:2] = b"MZ"
        struct.pack_into("<I", data, 0x3C, offset)
        data[128:132] = b"PE\0\0"
        struct.pack_into("<HHIIIHH", data, 132, machine, 1, 0, 0, 0, 112, flags)
        struct.pack_into("<H", data, 152, magic)
        path = self.root / "game.exe"
        path.write_bytes(data[:size])
        return path

    def apk(self, entries):
        path = self.root / "game.apk"
        with zipfile.ZipFile(path, "w") as archive:
            for name, content in entries:
                archive.writestr(name, content)
        return path

    def test_windows_accepts_x64_pe32_plus(self):
        verify_windows(self.pe())

    def test_windows_rejects_x86(self):
        with self.assertRaises(RuntimeError):
            verify_windows(self.pe(machine=0x14C))

    def test_windows_rejects_pe32(self):
        with self.assertRaises(RuntimeError):
            verify_windows(self.pe(magic=0x10B))

    def test_windows_rejects_dll(self):
        with self.assertRaises(RuntimeError):
            verify_windows(self.pe(flags=0x2002))

    def test_windows_rejects_truncated_headers(self):
        for size in (1, 64, 140, 180, 300):
            with self.subTest(size=size), self.assertRaises(RuntimeError):
                verify_windows(self.pe(size=size))

    def test_windows_rejects_invalid_offset(self):
        with self.assertRaises(RuntimeError):
            verify_windows(self.pe(offset=500))

    def test_apk_accepts_arm64_structure(self):
        verify_apk_archive(self.apk([("AndroidManifest.xml", b"manifest"),
                                     ("lib/arm64-v8a/libgame.so", b"library")]))

    def test_apk_rejects_missing_manifest(self):
        with self.assertRaises(RuntimeError):
            verify_apk_archive(self.apk([("lib/arm64-v8a/libgame.so", b"library")]))

    def test_apk_rejects_missing_native_code(self):
        with self.assertRaises(RuntimeError):
            verify_apk_archive(self.apk([("AndroidManifest.xml", b"manifest")]))

    def test_apk_rejects_mixed_abi(self):
        with self.assertRaises(RuntimeError):
            verify_apk_archive(self.apk([("AndroidManifest.xml", b"manifest"),
                                         ("lib/arm64-v8a/libgame.so", b"library"),
                                         ("lib/x86_64/libgame.so", b"library")]))

    def test_apk_rejects_empty_native_library(self):
        with self.assertRaises(RuntimeError):
            verify_apk_archive(self.apk([("AndroidManifest.xml", b"manifest"),
                                         ("lib/arm64-v8a/libgame.so", b"")]))

    def test_apk_rejects_invalid_zip(self):
        path = self.root / "invalid.apk"
        path.write_bytes(b"not a zip")
        with self.assertRaises(zipfile.BadZipFile):
            verify_apk_archive(path)


if __name__ == "__main__":
    unittest.main()

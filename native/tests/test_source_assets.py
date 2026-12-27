"""Run with python -B -m unittest native.tests.test_source_assets."""
from contextlib import redirect_stderr
from hashlib import sha256
import io
from pathlib import Path
from tempfile import TemporaryDirectory
import unittest
from unittest.mock import patch
from zipfile import ZipFile

from native import source_assets


class SourceAssetsTest(unittest.TestCase):
    def setUp(self):
        tmp = TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.root = Path(tmp.name).resolve()
        self.archive = self.root / "media.zip"
        self.files = {"native/assets/atlas.png": b"image",
                      "native/assets/audio/fire.wav": b"sound",
                      "public/art/base.png": b"background"}
        for name in self.files:
            if name.startswith("native/"):
                target = self.root / (name + ".import")
                target.parent.mkdir(parents=True, exist_ok=True)
                target.touch()
        with ZipFile(self.archive, "w") as pack:
            for name, data in self.files.items():
                pack.writestr(name, data)
        self.lock = dict(tag="vtest", archive="media.zip", bytes=self.archive.stat().st_size,
                         sha256=source_assets.digest(self.archive),
                         files={k: sha256(v).hexdigest() for k, v in self.files.items()})

    @patch("native.source_assets.urlopen")
    def test_clean_checkout_then_offline(self, download):
        download.return_value = io.BytesIO(self.archive.read_bytes())
        source_assets.restore(self.root, self.lock)
        self.assertEqual({k: (self.root / k).read_bytes() for k in self.files}, self.files)
        source_assets.restore(self.root, self.lock)
        source_assets.restore(self.root, self.lock, check=True)
        download.assert_called_once()

    def test_repair_preserves_local_art(self):
        custom = self.root / "native/assets/atlas.png"
        custom.write_bytes(b"local")
        with redirect_stderr(io.StringIO()) as warnings:
            source_assets.restore(self.root, self.lock, self.archive)
            with self.assertRaises(ValueError):
                source_assets.restore(self.root, self.lock, check=True)
        self.assertIn("atlas.png", warnings.getvalue())
        self.assertEqual(custom.read_bytes(), b"local")
        self.assertEqual((self.root / "public/art/base.png").read_bytes(), b"background")

    def test_bad_file_digest_writes_nothing(self):
        self.lock["files"]["public/art/base.png"] = "0" * 64
        with self.assertRaisesRegex(ValueError, "base.png"):
            source_assets.restore(self.root, self.lock, self.archive)
        self.assertFalse(any((self.root / name).exists() for name in self.files))

    def test_tampered_zip_rejected(self):
        self.archive.write_bytes(b"X" * self.lock["bytes"])
        with self.assertRaisesRegex(ValueError, "SHA-256"):
            source_assets.restore(self.root, self.lock, self.archive)
        self.assertFalse(any((self.root / name).exists() for name in self.files))

    def test_unlisted_member_never_extracted(self):
        with ZipFile(self.archive, "a") as pack:
            pack.writestr("../unexpected", b"x")
        self.lock.update(bytes=self.archive.stat().st_size, sha256=source_assets.digest(self.archive))
        with self.assertRaisesRegex(ValueError, "file list"):
            source_assets.restore(self.root, self.lock, self.archive)
        self.assertFalse(any((self.root / name).exists() for name in self.files))

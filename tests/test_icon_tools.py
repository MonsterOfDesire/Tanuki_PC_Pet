from pathlib import Path
import tempfile
import unittest

from PyQt6.QtGui import QImage, QImageReader

from make_icon import process_image_to_icon
from tools.create_macos_iconset import ICON_OUTPUTS, build_iconset


ROOT = Path(__file__).resolve().parents[1]


class IconToolsTests(unittest.TestCase):
    def check_image(self, image, size):
        self.assertEqual((image.width(), image.height()), (size, size))
        self.assertEqual(image.pixelColor(0, 0).alpha(), 0)
        # The Windows artwork has a transparent gap near the center.
        visible = sum(
            image.pixelColor(x, y).alpha() > 0
            for x in range(0, size, max(1, size // 16))
            for y in range(0, size, max(1, size // 16))
        )
        self.assertGreater(visible, 25)

    def test_ico_frames(self):
        with tempfile.TemporaryDirectory() as directory:
            path = Path(directory) / "test.ico"
            process_image_to_icon(ROOT / "luna.png", path)
            reader = QImageReader(str(path))
            try:
                self.assertEqual(reader.imageCount(), 7)
                for i, size in enumerate((16, 24, 32, 48, 64, 128, 256)):
                    self.assertTrue(reader.jumpToImage(i))
                    self.check_image(reader.read(), size)
            finally:
                del reader

    def test_macos_png_frames(self):
        with tempfile.TemporaryDirectory() as directory:
            build_iconset(ROOT / "UI" / "side.png", directory)
            for name, size in ICON_OUTPUTS:
                self.check_image(QImage(str(Path(directory) / name)), size)

    def test_missing_source(self):
        with tempfile.TemporaryDirectory() as directory:
            source = Path(directory) / "missing.png"
            with self.assertRaises(ValueError):
                build_iconset(source, directory)
            with self.assertRaises(ValueError):
                process_image_to_icon(source, source.with_suffix(".ico"))

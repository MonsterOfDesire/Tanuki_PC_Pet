from pathlib import Path
import struct

from PyQt6.QtCore import QBuffer, QIODevice, Qt
from PyQt6.QtGui import QImage, QPainter


ICON_SIZES = (16, 24, 32, 48, 64, 128, 256)


def _prepare_head(source):
    image = source.convertToFormat(QImage.Format.Format_RGBA8888)
    pixels = image.bits()
    pixels.setsize(image.sizeInBytes())
    rgba = memoryview(pixels)
    left, top, right, bottom = image.width(), image.height(), -1, -1
    for y in range(image.height()):
        for x in range(image.width()):
            i = y * image.bytesPerLine() + x * 4
            if min(rgba[i:i + 3]) > 240:
                rgba[i + 3] = 0
            if rgba[i + 3]:
                left, top = min(left, x), min(top, y)
                right, bottom = max(right, x), max(bottom, y)
    if right < left:
        return image

    # Keep the top 70% of the visible area and center it on a square.
    width = right - left + 1
    height = max(1, int((bottom - top + 1) * 0.7))
    side = max(width, height)
    square = QImage(side, side, QImage.Format.Format_ARGB32)
    square.fill(Qt.GlobalColor.transparent)
    with QPainter(square) as painter:
        painter.drawImage((side - width) // 2, (side - height) // 2,
                          image.copy(left, top, width, height))
    return square


def process_image_to_icon(input_path, output_path):
    source = QImage(str(input_path))
    if source.isNull():
        raise ValueError(f"Cannot read icon source: {input_path}")
    head = _prepare_head(source)

    # Qt writes one ICO frame at a time. Combine its directory entries
    # and adjust their offsets to point into the multi-resolution file.
    header = struct.pack("<HHH", 0, 1, len(ICON_SIZES))
    entries = bytearray()
    frames = bytearray()
    for size in ICON_SIZES:
        image = head.scaled(size, size, Qt.AspectRatioMode.KeepAspectRatio,
                            Qt.TransformationMode.SmoothTransformation)
        buffer = QBuffer()
        buffer.open(QIODevice.OpenModeFlag.WriteOnly)
        if not image.save(buffer, "ICO"):
            raise OSError("Qt could not encode the ICO frame")
        raw = bytes(buffer.data())
        length, start = struct.unpack_from("<II", raw, 14)
        entries.extend(raw[6:18])
        entries.extend(struct.pack("<I", len(header) + 16 * len(ICON_SIZES) + len(frames)))
        frames.extend(raw[start:start + length])
    Path(output_path).write_bytes(header + entries + frames)


if __name__ == "__main__":
    process_image_to_icon("luna.png", "luna_head_transparent_v4.ico")

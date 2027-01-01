from __future__ import annotations

import argparse
from pathlib import Path

from PyQt6.QtCore import QRectF, Qt
from PyQt6.QtGui import QColor, QImage, QPainter, QPen


ICON_OUTPUTS = (
    ("icon_16x16.png", 16),
    ("icon_16x16@2x.png", 32),
    ("icon_32x32.png", 32),
    ("icon_32x32@2x.png", 64),
    ("icon_128x128.png", 128),
    ("icon_128x128@2x.png", 256),
    ("icon_256x256.png", 256),
    ("icon_256x256@2x.png", 512),
    ("icon_512x512.png", 512),
    ("icon_512x512@2x.png", 1024),
)


def build_iconset(source_path, output_directory):
    source_path = Path(source_path)
    output_directory = Path(output_directory)
    output_directory.mkdir(parents=True, exist_ok=True)
    source = QImage(str(source_path))
    if source.isNull():
        raise ValueError(f"Cannot read icon source: {source_path}")
    for file_name, size in ICON_OUTPUTS:
        canvas = QImage(size, size, QImage.Format.Format_ARGB32_Premultiplied)
        canvas.fill(Qt.GlobalColor.transparent)
        border = max(1, round(size * 0.018))
        inset = max(1, round(size * 0.04)) + border / 2
        radius = max(2, round(size * 0.22))
        limit = max(1, round(size * 0.82))
        image = source
        if max(source.width(), source.height()) > limit:
            image = source.scaled(limit, limit, Qt.AspectRatioMode.KeepAspectRatio,
                                  Qt.TransformationMode.SmoothTransformation)
        with QPainter(canvas) as painter:
            painter.setRenderHint(QPainter.RenderHint.Antialiasing)
            painter.setBrush(QColor(42, 36, 31))
            painter.setPen(QPen(QColor(204, 157, 68), border))
            bounds = QRectF(inset, inset, size - 2 * inset, size - 2 * inset)
            painter.drawRoundedRect(bounds, radius, radius)
            painter.drawImage((size - image.width()) // 2, (size - image.height()) // 2, image)
        path = output_directory / file_name
        if not canvas.save(str(path), "PNG"):
            raise OSError(f"Cannot write icon: {path}")
    return tuple(output_directory / name for name, _size in ICON_OUTPUTS)


def main(argv=None):
    parser = argparse.ArgumentParser(
        description="Create an Apple .iconset directory from TanukiPet's icon.",
    )
    parser.add_argument("source")
    parser.add_argument("output_directory")
    args = parser.parse_args(argv)
    outputs = build_iconset(args.source, args.output_directory)
    print(f"Generated {len(outputs)} icon files in {args.output_directory}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())

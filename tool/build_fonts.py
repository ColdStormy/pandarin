#!/usr/bin/env python3
"""Rebuilds the files in fonts/. Needs `pip install fonttools`.

The Chinese fonts are cut to GB2312 (6763 common Simplified hanzi) plus Latin,
pinyin and CJK punctuation; other characters fall back to the system font.
"""

import hashlib
import io
import pathlib
import urllib.request

from fontTools import subset
from fontTools.ttLib import TTFont

# (family, weight, SHA-256 of the file on Google Fonts)
FONTS = [
    ('Inter', 400,
     '15b294b67f2f8bbc04d990023ef4aec66502b87dc9040d84abe5f896ccb693de'),
    ('Inter', 500,
     '36a36ff7ac46dc2aeceac3a80a87a67e7b844b8fc936699259aac8fba9bcf734'),
    ('Inter', 600,
     '334bb2c51aeba5f566abac8d03a7e75ab3234d6926b52e92a85dc704129258b5'),
    ('Inter', 700,
     '76121a34a606cc8a0e1ef5a47d2b9ba9678c41f5c852d63eb28f62069373bfad'),
    ('NotoSansSC', 400,
     'a0ecca1c67a4da5a89857703b84a44eba9fce7d7b5941bf4285e8c0a8346cf60'),
    ('NotoSansSC', 500,
     'b85915277d672d101e3b4aa74e16e9f88d0f13e6552579e92a0d54a1291013cd'),
    ('NotoSansSC', 700,
     '2179d44af51b5fc3db254102bd9710fb50e1538754cd33349f1ae1056bf7f3c8'),
    ('NotoSerifSC', 600,
     '5c13c6beb90cb3e117ec46a9122c7009a52f6525fcafba849cbd7f8674ed94f1'),
]


def chinese_subset():
    chars = set()
    for high in range(0xA1, 0xF8):
        for low in range(0xA1, 0xFF):
            try:
                chars.add(ord(bytes([high, low]).decode('gb2312')))
            except UnicodeDecodeError:
                pass
    for first, last in [(0x20, 0x24F), (0x2000, 0x206F), (0x3000, 0x303F),
                        (0xFF00, 0xFFEF)]:
        chars.update(range(first, last + 1))
    return chars


def main():
    out = pathlib.Path(__file__).resolve().parent.parent / 'fonts'
    out.mkdir(exist_ok=True)
    for family, weight, sha in FONTS:
        url = f'https://fonts.gstatic.com/s/a/{sha}.ttf'
        data = urllib.request.urlopen(url).read()
        if hashlib.sha256(data).hexdigest() != sha:
            raise SystemExit(f'Wrong checksum: {url}')
        path = out / f'{family}-{weight}.ttf'
        if family == 'Inter':
            path.write_bytes(data)
            continue
        font = TTFont(io.BytesIO(data), recalcTimestamp=False)
        options = subset.Options(name_IDs=['*'], name_languages=['*'])
        subsetter = subset.Subsetter(options)
        subsetter.populate(unicodes=chinese_subset())
        subsetter.subset(font)
        font.save(path)


if __name__ == '__main__':
    main()

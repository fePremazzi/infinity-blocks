"""Monta assets/icons/icon.ico (16, 32, 48 e 256 px) com as PNGs exportadas do Aseprite.
O .ico guarda cada tamanho como PNG (aceito desde o Windows Vista). Só biblioteca padrão.

Uso: python -I tools/make_ico.py   (chamado por tools/export_art.ps1)
"""
import struct
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
ICONS = ROOT / "assets" / "icons"
# Tamanho no .ico -> PNG de origem (o de 256 é o ícone de 64 exportado em ×4).
SOURCES = {16: "icon_16.png", 32: "icon_32.png", 48: "icon_48.png", 256: "icon.png"}


def png_size(data: bytes) -> tuple:
    assert data[:8] == b"\x89PNG\r\n\x1a\n", "não é PNG"
    return struct.unpack(">II", data[16:24])


def main() -> None:
    images = []
    for size, name in SOURCES.items():
        data = (ICONS / name).read_bytes()
        w, h = png_size(data)
        assert (w, h) == (size, size), f"{name} tem {w}x{h}, esperado {size}x{size}"
        images.append((size, data))
    header = struct.pack("<HHH", 0, 1, len(images))
    offset = 6 + 16 * len(images)
    entries = b""
    body = b""
    for size, data in images:
        dim = 0 if size == 256 else size  # 0 significa 256 no formato .ico
        entries += struct.pack("<BBBBHHII", dim, dim, 0, 0, 1, 32, len(data), offset + len(body))
        body += data
    out = ICONS / "icon.ico"
    out.write_bytes(header + entries + body)
    print(f"{out.relative_to(ROOT)}: {', '.join(str(s) for s, _ in images)} px")


if __name__ == "__main__":
    main()

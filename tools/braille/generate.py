"""Build the offline Unicode text gallery from 960px Wikimedia thumbnails."""
import sys
from pathlib import Path
from PIL import Image, ImageFilter, ImageOps

# Source name, crop, maximum width. Coordinates refer to the Commons thumbnails.
subjects = {
    "maos": ("adam", (272, 155, 454, 231), 88),
    "venus": ("face", (102, 48, 731, 689), 56),
    "estudo": ("head", (98, 196, 893, 1089), 54),
    "lebre": ("hare", (83, 67, 861, 934), 54),
    "adao": ("hands", (55, 37, 923, 930), 56),
    "vitruvio": ("vit", (103, 287, 856, 1018), 58),
    "mona": ("mona", (259, 111, 683, 552), 56),
}
dots = ((1, 8), (2, 16), (4, 32), (64, 128))


def render(src, cols, line, hands):
    w = cols * 2
    h = 4 * round(cols * src.height / src.width / 2)
    gray = src.resize((w, h), Image.Resampling.LANCZOS)
    gray = ImageOps.autocontrast(gray, cutoff=2)
    blur = gray.filter(ImageFilter.GaussianBlur(1.4))
    pixels = [[0.] * (w + 2) for _ in range(h + 1)]
    bits = [[0] * cols for _ in range(h // 4)]
    for y in range(h):
        for x in range(w):
            shade = (255 - gray.getpixel((x, y))) / 255
            edge = (blur.getpixel((x, y)) - gray.getpixel((x, y))) / 255
            val = max(0, edge * 3 + shade * 0.18 - .11) if line else shade * .78 + edge * 1.35 - .09
            if hands:
                val = max(edge * 3 + shade * .26 - .11, val - .17)
            else:
                # Fade the corners into the terminal instead of drawing a box.
                r = ((2*x/w-1)**2 + (2*y/h-1)**2)**.5
                val *= min(1, max(0, (1.04-r)*5))
            val = min(1, max(0, val)) + pixels[y][x+1]
            on = val >= .5
            if on:
                bits[y//4][x//2] |= dots[y%4][x%2]
            error = (val - on) / 16
            pixels[y][x+2] += error * 7
            for dx, weight in enumerate((3, 5, 1)):
                pixels[y+1][x+dx] += error * weight
    return '\n'.join(''.join(chr(0x2800 + b) for b in row) for row in bits)


if __name__ == '__main__':
    for key, (file, box, width) in subjects.items():
        src = Image.open(Path(sys.argv[1]) / (file + '.jpg')).convert('L').crop(box)
        frames = [render(src, round(width * scale), style, key == 'maos')
                  for scale in (.55, .78, 1) for style in (False, True)]
        Path(__file__).with_name(key + '.txt').write_text('\n\n'.join(frames)+'\n', encoding='utf8')

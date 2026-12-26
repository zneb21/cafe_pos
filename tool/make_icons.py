"""Makes the app icons and splash pictures from the cafe's logo.

Run from the repository root; needs ffmpeg:  python tool/make_icons.py
"""
import pathlib
import struct
import subprocess

ROOT = pathlib.Path(__file__).resolve().parent.parent
LOGO = ROOT / 'packages/nahum_ui/assets/images/nahumlogo.webp'
RES = ROOT / 'apps/pos/android/app/src/main/res'
CREAM = '0xF8EBD3'
# The round emblem at the left of the logo, without the specks around it.
CROP = ("crop=338:338:0:0,geq=r='r(X,Y)':g='g(X,Y)':b='b(X,Y)':"
        "a='if(lte(hypot(X-169,Y-169),171),alpha(X,Y),0)'")


def run(filters, out, *inputs):
    out.parent.mkdir(parents=True, exist_ok=True)
    args = ['ffmpeg', '-v', 'error', '-y', '-i', str(LOGO)]
    for i in inputs:
        args += ['-f', 'lavfi', '-i', i]
    subprocess.run(
        args + ['-filter_complex', filters, '-frames:v', '1',
                '-pix_fmt', 'rgba', str(out)],
        check=True)


def clear(canvas, emblem, out, tint=None):
    """The emblem alone in the middle of an empty square."""
    colour = '' if tint is None else (
        ',lutrgb=r=%d:g=%d:b=%d' % tint)
    run(f'[0]format=rgba,{CROP}{colour},scale={emblem}:{emblem}:flags=lanczos,'
        f'pad={canvas}:{canvas}:(ow-iw)/2:(oh-ih)/2:color=black@0', out)


def tile(size, out, radius=0.0):
    """The emblem on a cream square, with round corners if asked."""
    emblem = round(size * 0.84)
    r = size * radius
    # Alpha is 0 outside a rounded square.
    mask = '255' if r == 0 else (
        f'255*clip({r}+0.5-hypot(max(max({r}-X-0.5,X+0.5-{size - r}),0),'
        f'max(max({r}-Y-0.5,Y+0.5-{size - r}),0)),0,1)')
    run(f"[0]format=rgba,{CROP},scale={emblem}:{emblem}:flags=lanczos[e];"
        f"[1]format=rgba[b];[b][e]overlay=(W-w)/2:(H-h)/2:format=rgb,format=rgba,"
        f"geq=r='r(X,Y)':g='g(X,Y)':b='b(X,Y)':a='{mask}'",
        out, f'color={CREAM}:s={size}x{size}')


for name, k in {'mdpi': 1, 'hdpi': 1.5, 'xhdpi': 2, 'xxhdpi': 3,
                'xxxhdpi': 4}.items():
    tile(int(48 * k), RES / f'mipmap-{name}/ic_launcher.png', 0.2)
    clear(int(108 * k), int(62 * k),
          RES / f'mipmap-{name}/ic_launcher_foreground.png')
    clear(int(192 * k), int(112 * k), RES / f'drawable-{name}/splash_emblem.png')
    clear(int(192 * k), int(112 * k),
          RES / f'drawable-night-{name}/splash_emblem.png', (224, 138, 60))

# Browsers and the iPad's Home Screen, which rounds the corners itself.
WEB = ROOT / 'apps/pos/web'
tile(64, WEB / 'favicon.png', 0.2)
tile(180, WEB / 'icons/apple-touch-icon.png')
for size in (192, 512):
    tile(size, WEB / f'icons/Icon-{size}.png', 0.2)
    tile(size, WEB / f'icons/Icon-maskable-{size}.png')
clear(384, 384, WEB / 'icons/splash.png')

# Windows: one .ico with every size it asks for.
tmp = ROOT / 'build_icons'
images = []
for size in (16, 24, 32, 48, 64, 128, 256):
    png = tmp / f'{size}.png'
    tile(size, png, 0.18)
    images.append((size, png.read_bytes()))
    png.unlink()
tmp.rmdir()
offset = 6 + 16 * len(images)
ico = struct.pack('<HHH', 0, 1, len(images))
for size, data in images:
    ico += struct.pack('<BBBBHHII', size % 256, size % 256, 0, 0, 1, 32,
                       len(data), offset)
    offset += len(data)
ico += b''.join(data for _, data in images)
(ROOT / 'apps/pos/windows/runner/resources/app_icon.ico').write_bytes(ico)

for size in (16, 32, 64, 128, 256, 512, 1024):
    tile(size, ROOT / 'apps/pos/macos/Runner/Assets.xcassets/AppIcon.appiconset'
         / f'app_icon_{size}.png', 0.2)
for png in (ROOT / 'apps/pos/ios/Runner/Assets.xcassets/AppIcon.appiconset').glob('*.png'):
    # Icon-App-20x20@2x.png is 40 pixels wide.
    points, scale = png.stem.replace('Icon-App-', '').split('@')
    tile(round(float(points.split('x')[0]) * int(scale[0])), png)

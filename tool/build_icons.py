"""Writes the launcher icons of the driver app: the arrow of the logo, on green.

    python tool/build_icons.py        (needs Pillow)
"""

import json
from pathlib import Path

from PIL import Image, ImageDraw

# The arrow of the logo, in a square of 88.
ARROW = [(58.5, 29.75), (42.25, 33), (45.5, 36.5), (30.25, 52), (36, 57.75), (51.5, 42.5), (55, 45.75)]
GREEN = '#0B5A54'
ANDROID_SIZES = {'mdpi': 48, 'hdpi': 72, 'xhdpi': 96, 'xxhdpi': 144, 'xxxhdpi': 192}
SMOOTH = 4


def arrow(size, share):
    """The points of an arrow that takes `share` of the icon, in its middle."""
    xs, ys = zip(*ARROW)
    scale = size * share / max(max(xs) - min(xs), max(ys) - min(ys))
    middle_x, middle_y = (max(xs) + min(xs)) / 2, (max(ys) + min(ys)) / 2
    return [(size / 2 + (x - middle_x) * scale, size / 2 + (y - middle_y) * scale) for x, y in ARROW]


def picture(size, color, share=0.5, corner=0.0):
    big = size * SMOOTH
    image = Image.new('RGBA', (big, big), (0, 0, 0, 0))
    draw = ImageDraw.Draw(image)
    draw.rounded_rectangle((0, 0, big - 1, big - 1), big * corner, fill=color)
    draw.polygon(arrow(big, share), fill='white')
    return image.resize((size, size), Image.LANCZOS)


def write(path, text):
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(text, encoding='utf-8', newline='\n')


def android(res, color):
    for name, size in ANDROID_SIZES.items():
        picture(size, color, corner=0.22).save(res / f'mipmap-{name}/ic_launcher.png')
    # The phone cuts its own shape out of the middle 72 of these 108.
    points = ' '.join(f'{x:.2f},{y:.2f}' for x, y in arrow(108, 0.34))
    write(res / 'drawable/ic_launcher_foreground.xml', f'''<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="108dp"
    android:height="108dp"
    android:viewportWidth="108"
    android:viewportHeight="108">
    <path android:fillColor="#FFFFFF" android:pathData="M{points}z" />
</vector>
''')
    write(res / 'values/ic_launcher_background.xml', f'''<?xml version="1.0" encoding="utf-8"?>
<resources>
    <color name="ic_launcher_background">{color}</color>
</resources>
''')
    write(res / 'mipmap-anydpi-v26/ic_launcher.xml', '''<?xml version="1.0" encoding="utf-8"?>
<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">
    <background android:drawable="@color/ic_launcher_background" />
    <foreground android:drawable="@drawable/ic_launcher_foreground" />
    <monochrome android:drawable="@drawable/ic_launcher_foreground" />
</adaptive-icon>
''')


def ios(folder, color):
    for image in json.loads((folder / 'Contents.json').read_text())['images']:
        size = round(float(image['size'].split('x')[0]) * int(image['scale'][0]))
        # Apple refuses icons with transparency and rounds the corners itself.
        picture(size, color).convert('RGB').save(folder / image['filename'])


android(Path('android/app/src/main/res'), GREEN)
ios(Path('ios/Runner/Assets.xcassets/AppIcon.appiconset'), GREEN)

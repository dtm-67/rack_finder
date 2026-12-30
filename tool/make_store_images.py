"""Draws the Google Play icon and banner into store/.

Run from the project root: python3 tool/make_store_images.py
The banner's text is set by Google Chrome.
"""
import subprocess
import tempfile
from pathlib import Path

from PIL import Image

CHROME = '/Applications/Google Chrome.app/Contents/MacOS/Google Chrome'

# Reuses the rack drawing without running make_icons.py, which writes files.
source = Path('tool/make_icons.py').read_text().split('def save(')[0]
icons = {}
exec(source, icons)

out = Path('store')
out.mkdir(exist_ok=True)

# Google Play rounds the corners itself, so this one is a full square.
icons['icon'](512, icons['AMBER'], 1.5).save(out / 'icon-512.png')

# The rack fills the right side: rows of boxes, a few of them amber.
FILLED = {(0, 1), (0, 4), (1, 2), (2, 0), (2, 3), (3, 5), (4, 1), (4, 2)}
cells = ''.join(
    f'<i class="{"on" if (r, c) in FILLED else ""}"></i>'
    for r in range(5) for c in range(6)
)
html = f'''<!DOCTYPE html><meta charset="utf-8"><style>
* {{ margin: 0; box-sizing: border-box }}
body {{ width: 1024px; height: 500px; overflow: hidden; background: #17191C;
  color: #ECEDEF; font-family: Roboto, "Helvetica Neue", Arial, sans-serif }}
main {{ position: absolute; left: 72px; top: 0; height: 500px; width: 470px;
  display: flex; flex-direction: column; justify-content: center }}
h1 {{ font-size: 76px; font-weight: 700; letter-spacing: -1.5px }}
p {{ font-size: 32px; line-height: 1.3; margin-top: 16px; color: #B9BEC5 }}
div {{ position: absolute; right: 72px; top: 80px; width: 380px; height: 340px;
  display: grid; grid-template-columns: repeat(6, 1fr); gap: 14px 10px }}
i {{ background: #2C3035; border-radius: 6px }}
.on {{ background: #F2B233 }}
</style><main><h1>Rack Finder</h1><p>Know which rack every spare part is on</p>
</main><div>{cells}</div>'''
with tempfile.TemporaryDirectory() as tmp:
    page, shot = Path(tmp, 'banner.html'), Path(tmp, 'banner.png')
    page.write_text(html)
    subprocess.run([
        CHROME, '--headless', '--disable-gpu', '--hide-scrollbars',
        f'--user-data-dir={tmp}/profile', '--force-device-scale-factor=1',
        '--window-size=1024,700', f'--screenshot={shot}', page.as_uri(),
    ], check=True, capture_output=True, timeout=60)
    Image.open(shot).convert('RGB').crop((0, 0, 1024, 500)).save(
        out / 'banner-1024x500.png')

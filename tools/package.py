"""Build the three release files from a clean allowlist, without git or host metadata."""
import hashlib
from pathlib import Path
import re
import sys
import zipfile

VERSION = 'v1.0.0'
ROOT = Path(__file__).resolve().parents[1]
FILES = ('LICENSE', 'CHANGELOG.md', 'README.md', 'install.sh', 'cityscapes.glsl',
         'kit/setup.py', 'kit/cityscapes', 'kit/cityscapes.ini',
         'kit/cityscapes.zsh', 'kit/cityscapes-sky.pl')


def package(tag):
    if tag != VERSION:
        raise SystemExit(f'Expected {VERSION}, got {tag!r}')
    prefix = 'cityscapes-ghostty-' + tag
    output = ROOT / 'dist'
    output.mkdir(exist_ok=True)
    archive = output / (prefix + '.zip')
    standalone = output / 'cityscapes.glsl'
    readme = (ROOT / 'README.md').read_text()
    images = sorted(set(re.findall(r'docs/images/[a-z0-9-]+\.(?:gif|png)', readme)))
    if len(images) < 2 or set(images) != {str(p.relative_to(ROOT)) for p in (ROOT/'docs/images').glob('*.*') if not p.name.startswith('.')}:
        raise SystemExit('Check gallery file names against README')
    with zipfile.ZipFile(archive, 'w') as bundle:
        for name in (*FILES, *images):
            path = ROOT / name
            if path.is_symlink() or not path.is_file():
                raise SystemExit(f'Missing or unsafe file: {name}')
            info = zipfile.ZipInfo(prefix + '/' + name)
            info.create_system = 3
            info.external_attr = (0o100755 if name in ('install.sh', 'kit/cityscapes') else 0o100644) << 16
            bundle.writestr(info, path.read_bytes())
    standalone.write_bytes((ROOT / standalone.name).read_bytes())
    checksums = ''.join(f'{hashlib.sha256(p.read_bytes()).hexdigest()}  {p.name}\n'
                        for p in (archive, standalone))
    (output / 'SHA256SUMS').write_text(checksums)
    print(checksums, end='')


if __name__ == '__main__':
    package(sys.argv[1] if len(sys.argv) == 2 else VERSION)

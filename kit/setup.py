"""Install the Cityscapes kit and manage two delimited config blocks."""
import argparse
from datetime import datetime
import fcntl
import json
import os
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile

HOME = Path.home()
SOURCE = Path(__file__).resolve().parent
ROOT = HOME / '.config/cityscapes'
STATE = ROOT / 'install.json'
BACKUPS = HOME / '.local/state/cityscapes/backups'
BEGIN = b'# >>> Cityscapes >>>'
END = b'# <<< Cityscapes <<<'
KIT = ('cityscapes', 'cityscapes.ini', 'cityscapes.zsh', 'cityscapes-sky.pl', 'setup.py')
GENERATED = ('cityscapes.glsl', 'cityscapes.ghostty', 'Cityscapes Night', 'cityscapes-time.conf')
MANAGED = (*KIT, *GENERATED, STATE.name)


def destinations():
    app = HOME / 'Library/Application Support/com.mitchellh.ghostty'
    xdg = Path(os.getenv('XDG_CONFIG_HOME') or HOME / '.config') / 'ghostty'
    ghost = next((directory / name for directory in (app, xdg)
                  for name in ('config.ghostty', 'config') if (directory / name).exists()),
                 app / 'config.ghostty')
    zsh = Path(os.getenv('ZDOTDIR') or HOME) / '.zshrc'
    return {'ghostty': ghost.absolute(), 'zsh': zsh.absolute()}


def content(key):
    if key == 'ghostty':
        return f'config-file = {ROOT}/cityscapes.ghostty'.encode()
    return b'[[ ! -r "$HOME/.config/cityscapes/cityscapes.zsh" ]] || source "$HOME/.config/cityscapes/cityscapes.zsh"'


def atomic_write(path, data, mode):
    if data is None:
        path.unlink(missing_ok=True)
        return
    path.parent.mkdir(mode=0o700, parents=True, exist_ok=True)
    with tempfile.NamedTemporaryFile(dir=path.parent, delete=False) as f:
        temp = Path(f.name)
        try:
            f.write(data)
            f.close()
            temp.chmod(mode)
            temp.replace(path)
        finally:
            temp.unlink(missing_ok=True)


def read(path):
    if path.is_symlink():
        raise ValueError(f'Cannot replace symlink {path}')
    if not path.exists():
        return None, 0o600
    if not path.is_file():
        raise ValueError(f'Expected a regular file at {path}')
    return path.read_bytes(), path.stat().st_mode & 0o777


def edit_block(key, before, info, remove):
    raw = before or b''
    body = BEGIN + b'\n' + content(key) + b'\n' + END + b'\n'
    if BEGIN in raw or END in raw:
        if raw.count(BEGIN) != 1 or raw.count(END) != 1 or raw.count(body) != 1:
            raise ValueError(f'Check the modified or duplicate Cityscapes block in {info["path"]}')
        if not remove:
            return raw
        left, right = raw.split(body)
        if info['separator'] and left.endswith(b'\n') and not right:
            left = left[:-1]
        result = left + right
        return result if result or info['existed'] else None
    if remove:
        return before
    info['separator'] = bool(raw and not raw.endswith(b'\n'))
    return raw + (b'\n' if info['separator'] else b'') + body


def stage(directory):
    for name in KIT:
        src = ROOT / name if name == 'cityscapes.ini' and (ROOT / name).is_file() else SOURCE / name
        shutil.copyfile(src, directory / name)
    shutil.copyfile(SOURCE.parent / 'cityscapes.glsl', directory / 'cityscapes.glsl')
    subprocess.run(['/bin/zsh', '-fn', str(directory / 'cityscapes.zsh')], check=True)
    subprocess.run(['/usr/bin/perl', '-c', str(directory / 'cityscapes-sky.pl')], check=True)
    # Keep Ghostty's CLI cache out of the user's home, even on dry runs.
    sandbox = dict(os.environ, HOME=str(directory), XDG_CACHE_HOME=str(directory / 'cache'))
    subprocess.run([sys.executable, str(directory / 'cityscapes'), 'apply'],
                   stdout=subprocess.DEVNULL, check=True, env=sandbox)


def install(remove, dry_run):
    if ROOT.is_symlink() or STATE.is_symlink():
        raise ValueError(f'Expected a Cityscapes directory at {ROOT}')
    if STATE.is_file():
        state = json.loads(STATE.read_text())
        if state.get('format') != 1:
            raise ValueError('Unknown Cityscapes installation format')
    else:
        if remove:
            print('Cityscapes is already uninstalled.')
            return
        if ROOT.exists() and any(ROOT.iterdir()):
            raise ValueError(f'Refusing to overwrite an unmanaged directory at {ROOT}')
        state = {'format': 1, 'files': {}}
        for key, path in destinations().items():
            if path.is_symlink() and not path.is_file():
                raise ValueError(f'Broken symlink at {path}')
            state['files'][key] = dict(path=str(path), existed=path.exists(), separator=False)
    if set(state['files']) != {'ghostty', 'zsh'}:
        raise ValueError('Invalid Cityscapes installation state')

    targets = {key: Path(info['path']).resolve() for key, info in state['files'].items()}
    paths = [ROOT / name for name in MANAGED] + list(targets.values())
    if len(set(paths)) != len(paths):
        raise ValueError('Conflicting config paths')
    old = {p: read(p) for p in paths}
    new = {}
    for key, path in targets.items():
        info = state['files'][key]
        new[path] = (edit_block(key, old[path][0], info, remove), old[path][1])
    if remove:
        new.update({ROOT / name: (None, 0o600) for name in MANAGED})
    else:
        with tempfile.TemporaryDirectory(prefix='cityscapes-') as tmp:
            stage(Path(tmp))
            for name in KIT + GENERATED:
                new[ROOT / name] = ((Path(tmp) / name).read_bytes(), 0o700 if name == 'cityscapes' else 0o600)
        new[STATE] = (json.dumps(state, indent=2).encode() + b'\n', 0o600)
    changes = [p for p in paths if new[p] != old[p] and (new[p][0] is not None or old[p][0] is not None)]
    if remove:
        changes.reverse()
    for path in changes:
        print('Remove' if new[path][0] is None else 'Update' if old[path][0] is not None else 'Create', path)
    if not changes:
        print('Cityscapes is up to date.')
        return
    if dry_run:
        print('Dry run. No installation files changed. Backup location:', BACKUPS)
        return

    BACKUPS.mkdir(mode=0o700, parents=True, exist_ok=True)
    backup = Path(tempfile.mkdtemp(dir=BACKUPS, prefix=datetime.now().strftime('%Y%m%d-%H%M%S-')))
    print('Backup:', backup)
    for path, (data, mode) in old.items():
        if data is not None:
            name = next((k + '.before' for k, p in targets.items() if p == path), path.name)
            (backup / name).write_bytes(data)

    written = []
    try:
        for path in changes:
            if read(path) != old[path]:
                raise ValueError(f'File changed during install: {path}')
            atomic_write(path, *new[path])
            written.append(path)
        if not remove:
            cli = shutil.which('ghostty') or '/Applications/Ghostty.app/Contents/MacOS/ghostty'
            subprocess.run([cli, '+validate-config', '--config-file=' + state['files']['ghostty']['path']], check=True)
    except BaseException:
        for path in reversed(written):
            atomic_write(path, *old[path])
        raise
    if remove:
        if ROOT.exists() and not any(ROOT.iterdir()):
            ROOT.rmdir()
        print('Cityscapes removed. Restart Ghostty to close existing helpers.')
    else:
        print('Cityscapes installed. Restart Ghostty and run cityscapes check in a new tab.')


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description='Install Cityscapes for Ghostty and zsh')
    parser.add_argument('--dry-run', action='store_true', help='validate and show planned changes')
    parser.add_argument('--uninstall', action='store_true', help='remove Cityscapes and its config blocks')
    args = parser.parse_args()
    try:
        if sys.platform != 'darwin':
            raise ValueError('The full Cityscapes kit requires macOS.')
        if '\n' in str(HOME) or '\r' in str(HOME):
            raise ValueError('Unsupported home directory name')
        os.umask(0o077)
        lock = os.open(HOME, os.O_RDONLY)
        fcntl.flock(lock, fcntl.LOCK_EX)
        install(args.uninstall, args.dry_run)
    except (OSError, ValueError, KeyError, subprocess.CalledProcessError) as error:
        sys.exit(f'Cityscapes setup stopped. {error}')

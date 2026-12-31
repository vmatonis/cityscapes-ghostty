"""Use temporary homes. No GUI launch or signals to the installed app."""
from importlib.machinery import SourceFileLoader
from importlib.util import module_from_spec, spec_from_loader
import os
from pathlib import Path
import re
import shutil
import subprocess
import sys
import tempfile
import unittest
from unittest.mock import patch

ROOT = Path(__file__).resolve().parents[1]


def cli(directory):
    loader = SourceFileLoader('cityscapes', str(directory / 'cityscapes'))
    mod = module_from_spec(spec_from_loader('cityscapes', loader))
    loader.exec_module(mod)
    return mod


class Settings(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.directory = Path(tmp.name)
        for path in (ROOT / 'kit').iterdir():
            if path.is_file():
                shutil.copyfile(path, self.directory / path.name)
        shutil.copyfile(ROOT / 'cityscapes.glsl', self.directory / 'cityscapes.glsl')
        self.c = cli(self.directory)
        self.original = self.c.INI.read_text()
        self.mode = patch.object(self.c, 'power_mode', return_value='balanced')
        self.power = self.mode.start()
        self.addCleanup(self.mode.stop)

    def test_standalone_matches_balanced(self):
        c = self.c
        live = c.read_settings()[c.PROGRAM]
        self.assertIn('const bool LIVE_DATA = true;', live)
        self.assertIn('const bool LIVE_DATA = false;', c.PROGRAM.read_text())
        def settings(shader):
            return dict(re.findall(r'^const \w+ (\w+) = (.*);$', shader, re.M))
        expected = settings(live)
        expected.update(LIVE_DATA='false')
        self.assertEqual(expected, settings(c.PROGRAM.read_text()))
        self.assertEqual([expected[k] for k in ('WATER_HEIGHT', 'TEXT_REFLECTION', 'SKY_REACH',
                                               'CHICAGO', 'ECO')], ['21.0', '0.3', '0.92', 'true', 'false'])

    def test_presets_and_validation(self):
        c = self.c
        themes = set()
        for preset in ('cityscapes', 'aurora', 'moonlight', 'ember'):
            c.INI.write_text(self.original.replace('active = cityscapes', 'active = ' + preset))
            themes.add(c.read_settings()[c.THEME])
        self.assertEqual(len(themes), 4)
        for name, value in [('sky_reach', '101%'), ('effect_seconds', '1'), ('longitude', '185'),
                            ('timezone', '../foo'), ('force_date', '2026-02-29'), ('spokes', '7')]:
            with self.subTest(name=name):
                c.INI.write_text(re.sub('^' + name + ' = .*', name + ' = ' + value, self.original, flags=re.M))
                with self.assertRaises(ValueError):
                    c.read_settings()

    def test_power_switch_ignores_unsaved_settings(self):
        c = self.c
        for path, data in c.read_settings().items():
            path.write_text(data)
        c.INI.write_text('unfinished')
        for mode, eco, seconds in [('eco', 'true', 60), ('balanced', 'false', 30)]:
            self.power.return_value = mode
            files = c.power_update()
            self.assertIn(f'const bool ECO = {eco};', files[c.PROGRAM])
            self.assertIn('custom-shader-animation = ' + str(eco == 'false').lower(), files[c.SETTINGS])
            self.assertIn(f'battery_seconds={seconds}', files[c.TIME])
            for path, data in files.items():
                path.write_text(data)
            self.assertEqual({}, c.power_update())

    def test_chicago_sky_and_midnight(self):
        c = self.c
        c.INI.write_text(self.original.replace('show_battery = true', 'show_battery = false')
                         .replace('force_date = auto', 'force_date = 2026-12-24')
                         .replace('force_time = auto', 'force_time = 12:00 24:00'))
        feed = c.read_settings()[c.TIME]
        self.assertIn('timezone=America/Chicago', feed)
        self.assertIn('latitude=41.8781', feed)
        self.assertIn('longitude=-87.6298', feed)
        c.TIME.write_text(feed)
        for elapsed, hour in [(0, 12), (119, 23), (120, 12)]:
            lines = subprocess.check_output(['perl', str(self.directory / 'cityscapes-sky.pl'),
                                             '--inspect', '1798128000', str(elapsed)], text=True).splitlines()
            values = [int(n) for n in lines[0].split()]
            self.assertEqual(14, len(values))
            self.assertEqual(hour, values[0])
            self.assertEqual(255 if hour == 12 else 0, values[7])
            self.assertLess(values[10], values[11])
            self.assertTrue(bytes.fromhex(lines[1]).startswith(b'\x1b]4;'))

    def test_all_manual_events(self):
        c = self.c
        events = [*c.CITY_EFFECTS[1:-1], *c.SPACE_EVENTS]
        self.assertEqual(len(set(events)), 13)
        with patch.dict(os.environ, {'HOME': str(self.directory), 'TERM_PROGRAM': 'ghostty'}, clear=True), \
                patch.object(c.sys.stdout, 'isatty', return_value=True), \
                patch.object(c.subprocess, 'Popen') as popen, patch('builtins.print'):
            for name in events + ['random', 'space', 'earth']:
                c.trigger_event(name)
                args = popen.call_args.args[0]
                self.assertEqual(args[2], '--event')
                self.assertIn(c.EVENTS[int(args[3])], events if name not in events else [name])
                self.assertTrue(0 < float(args[4]) <= 30)


@unittest.skipUnless(sys.platform == 'darwin', 'macOS and Ghostty required')
class Installation(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory(prefix='Cityscapes home ')
        self.addCleanup(tmp.cleanup)
        self.home = Path(tmp.name)
        self.env = {'PATH': os.environ['PATH'], 'HOME': str(self.home), 'EDITOR': '/usr/bin/true'}
        self.ghost = self.home / 'Library/Application Support/com.mitchellh.ghostty/config.ghostty'
        self.zsh = self.home / '.zshrc'
        self.kit = self.home / '.config/cityscapes'
        self.cmd = self.kit / 'cityscapes'
        self.setup = ROOT / 'install.sh'

    def call(self, *args, fail=False):
        proc = subprocess.run(args, env=self.env, capture_output=True, text=True)
        self.assertEqual(proc.returncode == 0, not fail, proc.stdout + proc.stderr)
        return proc.stdout

    def test_fresh_and_dry_run(self):
        self.call(self.setup, '--dry-run')
        self.assertFalse(list(self.home.iterdir()))
        self.call(self.setup)
        self.call('/bin/zsh', '-fn', self.zsh)
        self.call('/bin/zsh', '-fc', 'source "$HOME/.zshrc" && cityscapes check')
        self.call(self.cmd, 'edit')
        self.call(self.cmd, 'event', 'space', fail=True)
        self.call(self.cmd, 'uninstall')
        for path in (self.ghost, self.zsh, self.kit):
            self.assertFalse(path.exists())
        self.call(self.setup, '--uninstall')

    def test_reinstall_upgrade_and_removal(self):
        self.ghost.parent.mkdir(parents=True)
        self.ghost.write_bytes(b'font-size = 14')
        target = self.home / 'shell'
        target.write_bytes(b'# user settings\n')
        self.zsh.symlink_to(target)
        self.call(self.setup)
        self.assertIn('up to date', self.call(self.setup))
        ini = self.kit / 'cityscapes.ini'
        custom = ini.read_text().replace('active = cityscapes', 'active = ember')
        ini.write_text(custom)
        self.cmd.write_text('# previous version')
        self.call(self.setup)
        self.assertEqual(ini.read_text(), custom)
        self.assertEqual(self.cmd.read_bytes(), (ROOT / 'kit/cityscapes').read_bytes())
        self.assertEqual(self.ghost.read_text().count('>>> Cityscapes'), 1)
        self.assertEqual(self.zsh.read_text().count('>>> Cityscapes'), 1)
        self.assertTrue(self.zsh.is_symlink())
        backups = self.home / '.local/state/cityscapes/backups'
        self.assertIn(b'font-size = 14', [p.read_bytes() for p in backups.glob('*/ghostty.before')])
        self.zsh.write_bytes(self.zsh.read_bytes() + b'# later\n')
        self.call(self.cmd, 'uninstall')
        self.assertEqual(self.ghost.read_bytes(), b'font-size = 14')
        self.assertEqual(target.read_bytes(), b'# user settings\n# later\n')
        self.assertFalse(self.kit.exists())

    def test_failure_hook_in_interactive_zsh(self):
        import pty
        import select
        import time

        self.call(self.setup)
        # The real clock helper is unnecessary for PTY assertions. Suppress it
        # while still exercising interactive startup, both hooks and Perl.
        pid, master = pty.fork()
        if pid == 0:
            os.execve('/bin/zsh', ['zsh', '-f', '-i'],
                      dict(self.env, TERM_PROGRAM='ghostty', TERM='dumb', PS1='ready> '))

        def collect(seconds):
            end = time.monotonic() + seconds
            data = b''
            while select.select([master], [], [], max(0, end - time.monotonic()))[0]:
                data += os.read(master, 8192)
                if time.monotonic() >= end:
                    break
            return data

        def enter(command, seconds=0.35):
            os.write(master, command + b'\n')
            return collect(seconds)

        cue = b'\x1b]4;78;'
        clear = b'\x1b]104;78;79'
        try:
            collect(0.35)
            self.assertNotIn(cue, enter(b'export CITYSCAPES_SKY_TTY=$TTY; source ~/.zshrc; source ~/.zshrc'))
            self.assertNotIn(cue, enter(b'true'))
            failed = enter(b'(exit 42)', 2.65)
            self.assertIn(cue, failed)
            self.assertEqual(failed.count(clear), 1)
            self.assertNotIn(cue, enter(b''))
            self.assertIn(cue, enter(b'false'))
            self.assertIn(b'status=1', enter(b'print status=$?'))
            self.assertIn(cue, enter(b'false'))
            collect(2.25)
            feed = self.kit / 'cityscapes-time.conf'
            feed.write_text(feed.read_text().replace('failure_firework=1', 'failure_firework=0'))
            self.assertNotIn(cue, enter(b'false'))
        finally:
            os.close(master)
            os.waitpid(pid, 0)

    def test_bad_config_rolls_back(self):
        self.ghost.parent.mkdir(parents=True)
        self.ghost.write_bytes(b'unknown-setting = invalid\n')
        self.call(self.setup, fail=True)
        self.assertEqual(self.ghost.read_bytes(), b'unknown-setting = invalid\n')
        self.assertFalse(self.zsh.exists())
        self.assertFalse(self.cmd.exists())

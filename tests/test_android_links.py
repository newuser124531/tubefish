"""Exercise reversible browser routing against a controlled xdg-mime service."""
import importlib.util
from pathlib import Path
import subprocess
import tempfile
import unittest

ROOT = Path(__file__).resolve().parents[1]
spec = importlib.util.spec_from_file_location('android_links', ROOT/'tools/android-links.py')
links = importlib.util.module_from_spec(spec)
spec.loader.exec_module(links)


class Xdg:
    def __init__(self):
        self.defaults = {scheme: links.BROWSER for scheme in links.SCHEMES}
        self.writes = []
        self.fail_https_once = False

    def __call__(self, command, **kwargs):
        if command[1:3] == ['query', 'default']:
            return subprocess.CompletedProcess(command, 0, self.defaults[command[3]]+'\n')
        assert command[:2] == ['xdg-mime', 'default']
        desktop, scheme = command[2:]
        if self.fail_https_once and scheme.endswith('/https') and desktop == links.ROUTER:
            self.fail_https_once = False
            raise subprocess.CalledProcessError(1, command)
        self.defaults[scheme] = desktop
        self.writes.append((scheme, desktop))
        return subprocess.CompletedProcess(command, 0, '')


class AndroidLinkSetup(unittest.TestCase):
    def setUp(self):
        temporary = tempfile.TemporaryDirectory()
        self.addCleanup(temporary.cleanup)
        self.root = Path(temporary.name)
        self.xdg = Xdg()

    def test_enable_and_restore(self):
        self.assertTrue(links.enable(self.root, self.xdg)['enabled'])
        state = links.state_path(self.root)
        self.assertEqual(state.stat().st_mode & 0o777, 0o600)
        self.assertEqual(state.parent.stat().st_mode & 0o777, 0o700)
        self.assertFalse(links.disable(self.root, self.xdg)['enabled'])
        self.assertEqual(set(self.xdg.defaults.values()), {links.BROWSER})
        self.assertFalse(state.exists())

    def test_enable_is_idempotent_and_status_does_not_write(self):
        links.status(self.root, self.xdg)
        self.assertEqual(self.xdg.writes, [])
        links.enable(self.root, self.xdg)
        writes = list(self.xdg.writes)
        links.enable(self.root, self.xdg)
        self.assertEqual(self.xdg.writes, writes)

    def test_other_browser_is_retained(self):
        self.xdg.defaults[links.SCHEMES[1]] = 'other-browser.desktop'
        with self.assertRaises(ValueError): links.enable(self.root, self.xdg)
        self.assertEqual(self.xdg.writes, [])
        self.assertFalse(links.state_path(self.root).exists())

    def test_failed_activation_restores_both_defaults(self):
        self.xdg.fail_https_once = True
        with self.assertRaises(subprocess.CalledProcessError): links.enable(self.root, self.xdg)
        self.assertEqual(set(self.xdg.defaults.values()), {links.BROWSER})
        self.assertFalse(links.state_path(self.root).exists())

    def test_disable_preserves_a_newer_browser_choice(self):
        links.enable(self.root, self.xdg)
        self.xdg.defaults[links.SCHEMES[1]] = 'other-browser.desktop'
        links.disable(self.root, self.xdg)
        self.assertEqual(self.xdg.defaults[links.SCHEMES[0]], links.BROWSER)
        self.assertEqual(self.xdg.defaults[links.SCHEMES[1]], 'other-browser.desktop')

    def test_linked_or_invalid_restore_record_cannot_change_defaults(self):
        state = links.state_path(self.root)
        state.parent.mkdir()
        state.symlink_to(self.root/'elsewhere')
        with self.assertRaises(ValueError): links.enable(self.root, self.xdg)
        state.unlink(); state.write_text('{"schema":2}')
        with self.assertRaises(ValueError): links.disable(self.root, self.xdg)
        self.assertEqual(self.xdg.writes, [])


if __name__ == '__main__': unittest.main()

"""Verify that optional proxy diagnostics stay private and respect opt-in."""
import os
from pathlib import Path
import sys
import tempfile
import unittest
from unittest.mock import patch

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / 'python'))
import youfish


class DiagnosticStorage(unittest.TestCase):
    def test_disabled_diagnostics_do_not_create_files(self):
        with tempfile.TemporaryDirectory() as folder:
            with patch.object(youfish, '_DEBUG', False), patch.object(youfish, '_data_dir', return_value=folder):
                youfish._plog('synthetic event')
            self.assertEqual(list(Path(folder).iterdir()), [])

    def test_append_uses_private_application_storage(self):
        with tempfile.TemporaryDirectory() as folder:
            path = Path(folder) / 'proxy-debug.log'
            path.write_text('existing event\n')
            path.chmod(0o644)
            with patch.object(youfish, '_DEBUG', True), patch.object(youfish, '_data_dir', return_value=folder):
                youfish._plog('synthetic event')
            self.assertEqual(path.stat().st_mode & 0o777, 0o600)
            self.assertIn('existing event', path.read_text())
            self.assertIn('synthetic event', path.read_text())

    @unittest.skipUnless(hasattr(os, 'O_NOFOLLOW'), 'Requires no-follow file opens')
    def test_linked_log_does_not_modify_its_target(self):
        with tempfile.TemporaryDirectory() as folder:
            target = Path(folder) / 'unrelated.txt'
            target.write_text('retain this')
            (Path(folder) / 'proxy-debug.log').symlink_to(target)
            with patch.object(youfish, '_DEBUG', True), patch.object(youfish, '_data_dir', return_value=folder):
                youfish._plog('synthetic event')
            self.assertEqual(target.read_text(), 'retain this')


if __name__ == '__main__':
    unittest.main()

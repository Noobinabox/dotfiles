#!/usr/bin/env python3
"""Exercise real tmux paste keys against a raw pseudo-terminal receiver."""
import os
from pathlib import Path
import pty
import shlex
import subprocess
import sys
import tempfile
import time
import unittest
import uuid

ROOT = Path(__file__).resolve().parents[1]
CONFIG = Path(os.environ.get('TMUX_PASTE_CONFIG', ROOT / 'tmux/.config/tmux/tmux.conf'))
CAPTURE = '''import os, pathlib, sys, tty, time
tty.setraw(0)
if sys.argv[3] == 'bracketed':
    os.write(1, b'\\x1b[?2004h')
pathlib.Path(sys.argv[2]).touch()
with open(sys.argv[1], 'ab', buffering=0) as output:
    while True:
        for byte in os.read(0, 4096):
            output.write(bytes([byte]))
            time.sleep(0.01)
'''


class PasteTests(unittest.TestCase):
    def check_paste(self, keys, bracketed=False, editor=False):
        with tempfile.TemporaryDirectory(prefix='tmux-paste-') as temporary:
            directory = Path(temporary)
            socket = f'paste-test-{uuid.uuid4().hex}'
            environment = {**os.environ, 'TERM': 'xterm-256color', 'HOME': temporary}
            environment.pop('TMUX', None)
            environment.pop('TMUX_PANE', None)
            command = ['tmux', '-L', socket]
            capture = directory / 'capture.py'
            capture.write_text(CAPTURE)
            executable = directory / ('nvim' if editor else 'receiver')
            executable.symlink_to(sys.executable)
            output, ready = directory / 'received', directory / 'ready'
            receiver = shlex.join([str(executable), str(capture), str(output), str(ready),
                                   'bracketed' if bracketed else 'plain'])
            master = slave = None
            client = None

            def tmux(*arguments, **kwargs):
                return subprocess.run(command + list(arguments), env=environment,
                                      check=True, capture_output=True, **kwargs)

            def wait_for(predicate):
                deadline = time.monotonic() + 5
                while time.monotonic() < deadline:
                    if predicate():
                        return
                    time.sleep(0.02)
                self.fail('Timed out waiting for isolated tmux receiver')

            try:
                tmux('-f', str(CONFIG), 'new-session', '-d', '-s', 'paste', receiver)
                wait_for(ready.exists)
                wait_for(lambda: tmux('display-message', '-p', '#{pane_current_command}')
                         .stdout.strip() == executable.name.encode())
                tmux('load-buffer', '-', input=b'first\nsecond\n')
                master, slave = pty.openpty()
                client = subprocess.Popen(command + ['attach-session', '-t', 'paste'],
                                          stdin=slave, stdout=slave, stderr=slave,
                                          env=environment)
                wait_for(lambda: tmux('display-message', '-p', '#{session_attached}')
                         .stdout.strip() == b'1')
                os.write(master, keys)
                expected = b'\x16' if editor else b'first\nsecond\n'
                if bracketed and not editor:
                    expected = b'\x1b[200~' + expected + b'\x1b[201~'
                wait_for(lambda: output.exists() and output.stat().st_size >= len(expected))
                self.assertEqual(output.read_bytes(), expected)
            finally:
                subprocess.run(command + ['kill-server'], env=environment,
                               stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
                if client is not None:
                    client.wait(timeout=5)
                for descriptor in (master, slave):
                    if descriptor is not None:
                        os.close(descriptor)

    def test_control_v_preserves_newlines(self):
        self.check_paste(b'\x16')

    def test_prefix_paste_preserves_newlines(self):
        self.check_paste(b'\x01]')

    def test_control_v_preserves_bracketed_paste(self):
        self.check_paste(b'\x16', bracketed=True)

    def test_control_v_reaches_neovim(self):
        self.check_paste(b'\x16', editor=True)


if __name__ == '__main__':
    unittest.main()

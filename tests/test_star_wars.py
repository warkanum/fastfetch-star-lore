"""Check Star Wars rendering through a recording Fastfetch stand-in."""

import json
import os
from pathlib import Path
import re
import subprocess
import sys
import tempfile
import unittest


REPO = Path(__file__).resolve().parents[1]
SUBJECTS = [
    ("lightsaber", "LIGHTSABER", '"May the Force be with you."'),
    ("x-wing", "X-WING", '"Stay on target."'),
    ("tie-fighter", "TIE FIGHTER", '"I have you now."'),
]
ANSI = re.compile(r"\x1b\[[0-9;]*m")


class StarWarsTests(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory(prefix="star-wars-test-")
        self.addCleanup(self.temp.cleanup)
        self.root = Path(self.temp.name)
        self.log = self.root / "fastfetch.json"
        stub = self.root / "fastfetch"
        stub.write_text(
            f"#!{sys.executable}\n"
            "import json, os, sys\n"
            "args = sys.argv[1:]\n"
            "art = sys.stdin.read() if '--logo-type' in args else ''\n"
            "with open(os.environ['TEST_FASTFETCH_LOG'], 'w') as out:\n"
            "    json.dump({'args': args, 'art': art}, out)\n"
            "sys.exit(int(os.environ.get('TEST_FASTFETCH_EXIT', '0')))\n"
        )
        stub.chmod(0o755)
        self.env = dict(os.environ)
        self.env.update({
            "PATH": str(self.root) + os.pathsep + os.environ["PATH"],
            "TEST_FASTFETCH_LOG": str(self.log),
            "XDG_CONFIG_HOME": str(self.root / "config"),
            "STAR_LORE_RENDERER": "sprite",
            "TERM": "xterm-kitty",
        })

    def run_star_wars(self, changes=None, expected=0):
        env = {**self.env, **(changes or {})}
        result = subprocess.run(
            ["bash", str(REPO / "bin/fastfetch-star-lore"), "star-wars",
             "--config", str(self.root / "fastfetch config.jsonc")],
            env=env, capture_output=True, text=True,
        )
        self.assertEqual(result.returncode, expected, result.stderr)
        return result

    def test_all_sprites_and_quotes(self):
        for index, (subject, _, quote) in enumerate(SUBJECTS, 1):
            with self.subTest(subject=subject):
                result = self.run_star_wars({"STAR_WARS_SPRITE_INDEX": str(index)})
                recorded = json.loads(self.log.read_text())
                args = recorded["args"]
                image = Path(args[args.index("--kitty") + 1])
                self.assertEqual(image.name, subject + ".png")
                self.assertEqual(image.read_bytes()[:8], b"\x89PNG\r\n\x1a\n")
                self.assertEqual(args[:2], ["--config", str(self.root / "fastfetch config.jsonc")])
                self.assertEqual(result.stdout.strip(), quote)

    def test_all_ascii_drawings_and_quotes_in_both_fallback_modes(self):
        for terminal, renderer in [("xterm-256color", "sprite"), ("xterm-kitty", "raw")]:
            for index, (subject, label, quote) in enumerate(SUBJECTS):
                with self.subTest(subject=subject, terminal=terminal):
                    result = self.run_star_wars({
                        "TERM": terminal, "STAR_LORE_RENDERER": renderer,
                        "STAR_WARS_ART_INDEX": str(index),
                    })
                    recorded = json.loads(self.log.read_text())
                    args = recorded["args"]
                    self.assertIn("file-raw", args)
                    art = ANSI.sub("", recorded["art"])
                    self.assertTrue(art.isascii())
                    self.assertIn(label, art)
                    self.assertLessEqual(len(art.splitlines()), int(args[args.index("--logo-height") + 1]))
                    self.assertLessEqual(max(map(len, art.splitlines())), 28)
                    self.assertNotIn(quote, art)
                    self.assertEqual(ANSI.sub("", result.stdout).strip(), quote)

    def test_invalid_indices_fail_before_fastfetch(self):
        for value in ["-1", "4", "abc", "1+1"]:
            self.run_star_wars({"STAR_WARS_SPRITE_INDEX": value}, expected=2)
            self.assertFalse(self.log.exists())
        for value in ["-1", "3", "abc", "1+1"]:
            self.run_star_wars({"STAR_LORE_RENDERER": "raw", "STAR_WARS_ART_INDEX": value}, expected=2)
            self.assertFalse(self.log.exists())

    def test_fastfetch_errors_propagate_without_quote(self):
        for renderer in ["sprite", "raw"]:
            result = self.run_star_wars({"STAR_LORE_RENDERER": renderer, "TEST_FASTFETCH_EXIT": "7"}, expected=7)
            self.assertEqual(result.stdout, "")


if __name__ == "__main__":
    unittest.main()

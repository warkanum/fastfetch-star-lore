"""Exercise the installer with destination paths redirected into a temporary tree.

The fixture redirects HOME path references in a copy of the installer so tests
never modify the caller's HOME environment or real installation.
Run with: python3 -m unittest discover -s tests -v
"""

import os
from pathlib import Path
import shutil
import subprocess
import tempfile
import unittest


REPO = Path(__file__).resolve().parents[1]


class InstallTests(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory(prefix="star-lore-install-")
        self.addCleanup(self.temp.cleanup)
        self.root = Path(self.temp.name)
        self.checkout = self.root / "source checkout"
        self.checkout.mkdir()
        self.home = self.root / "test home"
        self.home.mkdir()
        self.env = dict(os.environ)
        self.env["XDG_DATA_HOME"] = str(self.root / "custom data")
        self.env["XDG_CONFIG_HOME"] = str(self.root / "custom config")
        self.prefix = Path(self.env["XDG_DATA_HOME"]) / "fastfetch-star-lore"
        self.config = Path(self.env["XDG_CONFIG_HOME"]) / "fastfetch-star-lore/config"
        self.command = self.home / ".local/bin/fastfetch-star-lore"
        self.zshrc = self.home / ".zshrc"
        self.zshrc.write_text("# Existing shell configuration\n")
        script = (REPO / "install.sh").read_text().replace("$HOME", str(self.home))
        self.installer = self.checkout / "install.sh"
        self.installer.write_text(script)
        shutil.copytree(REPO / "bin", self.checkout / "bin")
        shutil.copytree(REPO / "art", self.checkout / "art")

    def run_install(self, *args, expected=0, installer=None):
        result = subprocess.run(
            ["bash", str(installer or self.installer), *args],
            env=self.env, capture_output=True, text=True,
        )
        self.assertEqual(result.returncode, expected, result.stdout + result.stderr)
        return result

    def test_update_refreshes_assets_and_command_preserving_settings(self):
        self.run_install("--renderer", "raw", "--shell")
        settings = "# Keep this comment\nrenderer=raw\ncustom=value\n"
        self.config.write_text(settings)
        shell = self.zshrc.read_bytes()
        new_art = self.checkout / "art/stargate/images/new-sprite.png"
        shutil.copyfile(self.checkout / "art/stargate/images/replicator.png", new_art)
        installed_art = self.prefix / "art/stargate/images/replicator.png"
        installed_art.write_bytes(b"outdated")
        (self.prefix / "bin/fastfetch-star-lore").write_text("outdated command\n")

        self.run_install("--update")
        self.assertEqual(self.config.read_text(), settings)
        self.assertEqual(self.zshrc.read_bytes(), shell)
        self.assertEqual((self.prefix / "art/stargate/images/new-sprite.png").read_bytes(), new_art.read_bytes())
        self.assertEqual(installed_art.read_bytes(), new_art.read_bytes())
        self.assertEqual(self.command.read_bytes(), (REPO / "bin/fastfetch-star-lore").read_bytes())
        self.assertTrue(os.access(self.command, os.X_OK))

        self.run_install("--update", "--shell")
        self.assertEqual(self.config.read_text(), settings)
        self.assertEqual(self.zshrc.read_bytes(), shell)

    def test_update_requires_existing_installation(self):
        result = self.run_install("--update", expected=1)
        self.assertIn("No existing installation", result.stderr)
        self.assertFalse(self.prefix.exists())
        self.assertFalse(self.config.exists())

    def test_renderer_override(self):
        self.run_install("--renderer", "raw")
        self.run_install("--update", "--renderer", "sprite")
        self.assertEqual(self.config.read_text(), "renderer=sprite\n")

    def test_missing_settings_get_default(self):
        self.run_install("--renderer", "raw")
        self.config.unlink()
        self.run_install("--update")
        self.assertEqual(self.config.read_text(), "renderer=sprite\n")

    def test_invalid_renderer_does_not_change_install(self):
        self.run_install()
        original = self.config.read_bytes()
        for args in [("--renderer", ""), ("--renderer", "invalid"), ("--renderer",)]:
            self.run_install("--update", *args, expected=2)
            self.assertEqual(self.config.read_bytes(), original)

    def test_rejects_installing_from_destination(self):
        self.run_install()
        installer = self.prefix / "install.sh"
        shutil.copyfile(self.installer, installer)
        art = self.prefix / "art/stargate/images/replicator.png"
        original = art.read_bytes()
        result = self.run_install("--update", installer=installer, expected=1)
        self.assertIn("separate repository checkout", result.stderr)
        self.assertEqual(art.read_bytes(), original)


if __name__ == "__main__":
    unittest.main()

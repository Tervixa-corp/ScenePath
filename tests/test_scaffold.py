"""Static safeguards only; these do not replace compiling or running the editor."""
from pathlib import Path
import unittest

ROOT = Path(__file__).resolve().parents[1]

class ScaffoldChecks(unittest.TestCase):
    def read(self, path):
        return (ROOT / path).read_text(encoding="utf-8")

    def test_upstream_updater_disabled_at_desktop_start(self):
        # Legacy binary names compile the canonical implementation, not a divergent copy.
        desktop = self.read("apps/filmcraft/Cargo.toml")
        cli = self.read("apps/filmcraft-cli/Cargo.toml")
        self.assertIn('path = "../scenepath/src/main.rs"', desktop)
        self.assertIn('build = "../scenepath/build.rs"', desktop)
        self.assertIn('path = "../scenepath-cli/src/main.rs"', cli)
        self.assertFalse((ROOT / "apps/filmcraft/src/main.rs").exists())
        self.assertFalse((ROOT / "apps/filmcraft-cli/src/main.rs").exists())
        app = self.read("apps/scenepath/src/main.rs")
        self.assertNotIn("app.set_startup_update_check(", app)
        self.assertIn("app.disable_updates();", app)
        self.assertNotIn("craft_update::self_update::finish(", app)

    def test_data_directory_is_separate(self):
        source = self.read("crates/engine/src/autosave.rs")
        self.assertIn('h.join("Library/Application Support/Tervixa ScenePath")', source)
        self.assertIn('h.join("Tervixa").join("ScenePath")', source)
        self.assertIn('d.join("scenepath")', source)

    def test_restricted_brand_art_is_not_embedded(self):
        self.assertFalse((ROOT / "docs/brand").exists())
        self.assertNotIn("include_bytes!", self.read("crates/ui-egui/src/brand.rs"))
        self.assertIn("TERVIXA FORGE", self.read("crates/ui-egui/src/brand.rs"))

    def test_windows_packaging_does_not_mask_validation_failures(self):
        workflow = self.read(".github/workflows/windows-installer.yml")
        for check in ("layers", "assets"):
            self.assertIn(f"cargo run --locked -p xtask -- {check}\n          if ($LASTEXITCODE -ne 0) {{ exit $LASTEXITCODE }}", workflow)
        package = self.read("packaging/windows/package.ps1")
        self.assertIn("cargo build --locked --release -p scenepath -p scenepath-cli", package)

    def test_installer_is_manual_and_not_a_release(self):
        workflow = self.read(".github/workflows/windows-experimental.yml")
        self.assertIn("workflow_dispatch", workflow)
        self.assertIn("upload-artifact", workflow)
        self.assertNotIn("create-release", workflow)
        setup = self.read("packaging/windows/installer.nsi")
        self.assertIn("RequestExecutionLevel user", setup)
        self.assertIn("NOTICE", setup)
        self.assertIn('!ifndef APP_VERSION', setup)
        self.assertFalse((ROOT / "packaging/windows/scenepath.iss").exists())
        for path in (".github/workflows/native-ci.yml", ".github/workflows/windows-experimental.yml", ".github/workflows/windows-installer.yml"):
            self.assertIn("./packaging/windows/package.ps1 -Arch x64", self.read(path))
            self.assertNotIn("ISCC.exe", self.read(path))

if __name__ == "__main__":
    unittest.main()

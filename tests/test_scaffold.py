"""Static safeguards only; these do not replace compiling or running the editor."""
from pathlib import Path
import unittest

ROOT = Path(__file__).resolve().parents[1]

class ScaffoldChecks(unittest.TestCase):
    def read(self, path):
        return (ROOT / path).read_text(encoding="utf-8")

    def test_upstream_updater_disabled_at_desktop_start(self):
        main = self.read("apps/filmcraft/src/main.rs")
        self.assertIn("app.disable_updates();", main)
        self.assertNotIn("app.set_startup_update_check(", main)
        self.assertNotIn("craft_update::self_update::finish(", main)
        app = self.read("apps/scenepath/src/main.rs")
        self.assertIn("app.disable_updates();", app)
        self.assertNotIn("craft_update::self_update::finish(", app)

    def test_data_directory_is_separate(self):
        source = self.read("crates/engine/src/autosave.rs")
        self.assertIn('h.join("Library/Application Support/Tervixa ScenePath")', source)
        self.assertIn('h.join("Tervixa").join("ScenePath")', source)
        self.assertIn('d.join("scenepath")', source)

    def test_restricted_brand_art_is_not_embedded(self):
        self.assertFalse((ROOT / "docs/brand").exists())
        # The ScenePath mark and wordmark are drawn in code from our own shapes and text: no image
        # or font file is embedded, and no other product's logo is referenced.
        brand = self.read("crates/ui-egui/src/brand.rs")
        self.assertNotIn("include_bytes!", brand)
        self.assertIn('pub const FAMILY: &str = "Tervixa";', brand)
        self.assertIn('pub const WORDMARK: &str = "ScenePath";', brand)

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
        setup = self.read("packaging/windows/scenepath.iss")
        self.assertIn("PrivilegesRequired=lowest", setup)
        self.assertIn("NOTICE", setup)
        self.assertIn("#ifndef AppVersion", setup)
        for path in (".github/workflows/native-ci.yml", ".github/workflows/windows-experimental.yml"):
            self.assertIn("/DAppVersion=$version", self.read(path))

if __name__ == "__main__":
    unittest.main()

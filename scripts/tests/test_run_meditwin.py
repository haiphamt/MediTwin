"""Launcher regressions: fresh Flutter imports and backend startup failures."""
import importlib.util
from pathlib import Path
import subprocess
import tempfile
import unittest
from unittest.mock import Mock, patch

spec = importlib.util.spec_from_file_location("launcher", Path(__file__).resolve().parents[2] / "run_meditwin.py")
launcher = importlib.util.module_from_spec(spec)
spec.loader.exec_module(launcher)


class LauncherTests(unittest.TestCase):
    def test_chrome_uses_loader_that_survives_hot_restart(self):
        self.assertIn("--no-web-experimental-hot-reload", launcher.flutter_run_args(["-d", "chrome"]))

    def test_explicit_web_loader_option_is_preserved(self):
        arguments = launcher.flutter_run_args(["--device-id=edge", "--web-experimental-hot-reload"])
        self.assertNotIn("--no-web-experimental-hot-reload", arguments)

    def test_android_has_no_web_compiler_option(self):
        self.assertEqual(launcher.flutter_run_args(["-d", "emulator-5554"]), ["run", "--no-pub", "-d", "emulator-5554"])

    def test_bundled_sdk_wins_over_path(self):
        with tempfile.TemporaryDirectory() as directory:
            base = Path(directory)
            sdk = base / ".tools/flutter/bin" / ("flutter.bat" if launcher.sys.platform == "win32" else "flutter")
            sdk.parent.mkdir(parents=True)
            sdk.touch()
            with patch.object(launcher, "ROOT", base / "latest"), patch.object(launcher.shutil, "which", return_value="other-sdk"):
                self.assertEqual(launcher.find_flutter(), str(sdk))

    def test_refresh_discards_ddc_kernel_but_preserves_apk(self):
        with tempfile.TemporaryDirectory() as directory:
            ui = Path(directory)
            build = ui / "build"
            build.mkdir()
            kernel = build / "old.cache.dill.track.dill"
            apk = build / "app-debug.apk"
            kernel.write_bytes(b"stale kernel")
            apk.write_bytes(b"saved apk")
            with patch.object(launcher, "UI", ui), patch.object(launcher.subprocess, "run") as run:
                launcher.prepare_flutter("flutter")
            run.assert_called_once_with(["flutter", "pub", "get"], cwd=ui, check=True)
            self.assertFalse(kernel.exists())
            self.assertEqual(apk.read_bytes(), b"saved apk")

    def test_failed_dependency_resolution_stops_before_cache_cleanup(self):
        with patch.object(launcher.subprocess, "run", side_effect=subprocess.CalledProcessError(1, "flutter pub get")):
            with self.assertRaises(subprocess.CalledProcessError):
                launcher.prepare_flutter("flutter")

    def test_dead_backend_is_not_treated_as_ready(self):
        backend = Mock()
        backend.poll.return_value = 1
        with patch.object(launcher, "urlopen") as request:
            with self.assertRaisesRegex(RuntimeError, "Backend"):
                launcher.wait_for_backend(backend)
            request.assert_not_called()

    def test_missing_python_dependencies_do_not_launch_services(self):
        with patch.object(launcher, "find_flutter", return_value="flutter"), \
             patch.object(launcher.subprocess, "run", side_effect=subprocess.CalledProcessError(1, "import app.main")), \
             patch.object(launcher.subprocess, "Popen") as start:
            self.assertEqual(launcher.main(), 1)
            start.assert_not_called()


if __name__ == "__main__":
    unittest.main()

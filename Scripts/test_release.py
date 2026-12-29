"""Offline checks for direct distribution. No signing, network, or Xcode required."""

import base64
from pathlib import Path
import tempfile
import unittest
from unittest.mock import patch

import release


CASK = '''cask "chroma" do
  version "1.0.0"
  sha256 "CHECKSUM"
  url "https://github.com/billycychan/swift-chroma/releases/download/v#{version}/Chroma-#{version}.dmg"
  depends_on macos: :tahoe
  app "Chroma.app"
end
'''.replace("CHECKSUM", "a" * 64)


class ReleaseTests(unittest.TestCase):
    def test_version_order_and_invalid_tags(self):
        self.assertLess(release.version_key("1.9.0"), release.version_key("1.10.0"))
        for value in ["v1.0.1", "../1.0.1", "1.0.01", "1.0.0-beta", "1.0"]:
            with self.subTest(value=value), self.assertRaises(SystemExit):
                release.version_key(value)

    def test_cask_preserves_installation_and_never_downgrades(self):
        updated = release.cask_update(CASK, "1.0.1", "b" * 64)
        self.assertEqual(updated, CASK.replace("1.0.0", "1.0.1").replace("a" * 64, "b" * 64))
        self.assertEqual(release.cask_update(updated, "1.0.1", "b" * 64), updated)
        for version in ("1.0.0", "1.0.1"):
            with self.assertRaises(SystemExit):
                release.cask_update(updated, version, "c" * 64)
        with self.assertRaises(SystemExit):
            release.cask_update(CASK.replace("swift-chroma", "other"), "1.0.1", "b" * 64)

    @patch("release.run")
    @patch("release.output")
    @patch("release.api")
    def test_rejected_notarization_never_staples(self, api, output, run):
        output.side_effect = ['{"data":{"id":"submission"}}', '{"data":{"attributes":{"status":"Invalid"}}}']
        with self.assertRaisesRegex(SystemExit, "Invalid"):
            release.notarize(Path("Chroma.zip"), Path("Chroma.app"))
        run.assert_not_called()
        api.assert_not_called()

    @patch("release.run")
    @patch("release.output")
    @patch("release.api")
    @patch("release.check_new_release")
    @patch("release.check_source", return_value=("commit", "tree"))
    def test_bad_upload_stays_in_draft(self, source, check, api, output, run):
        output.return_value = '{"databaseId":1,"isDraft":true,"targetCommitish":"commit"}'
        api.return_value = {"assets": [{"name": "Chroma-1.0.1.dmg", "digest": "sha256:wrong"}]}
        with tempfile.TemporaryDirectory() as folder:
            image = Path(folder) / "Chroma-1.0.1.dmg"
            image.write_bytes(b"fixture")
            with self.assertRaisesRegex(SystemExit, "still a draft"):
                release.publish(image, "1.0.1", "commit")
        self.assertEqual(run.call_count, 1)
        self.assertIn("--draft", run.call_args.args)

    @patch("release.run")
    @patch("release.api")
    def test_dry_run_and_retry_do_not_write_the_tap(self, api, run):
        file = {"content": base64.b64encode(CASK.encode()).decode(), "sha": "old"}
        release.update_tap(file, "1.0.1", "b" * 64, dry_run=True)
        release.update_tap(file, "1.0.0", "a" * 64, dry_run=False)
        api.assert_not_called()


if __name__ == "__main__":
    unittest.main()

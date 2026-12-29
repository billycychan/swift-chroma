#!/usr/bin/env python3
"""Publish a signed Chroma DMG and update its Homebrew cask."""

import argparse
import base64
import hashlib
import json
import os
from pathlib import Path
import plistlib
import re
import shutil
import subprocess
import sys
import tempfile
import time

ROOT = Path(__file__).resolve().parents[1]
REPO = "billycychan/swift-chroma"
TAP = "billycychan/homebrew-tap"
CASK = f"repos/{TAP}/contents/Casks/chroma.rb"
TEAM = "RG2VZ3WQZW"
BUNDLE = "com.billycychan.chroma"


def require(condition, message):
    if not condition:
        raise SystemExit(message)


def run(*args, **kwargs):
    return subprocess.run(args, check=True, **kwargs)


def output(*args):
    return run(*args, stdout=subprocess.PIPE, text=True).stdout.strip()


def api(path, *args):
    return json.loads(output("gh", "api", path, *args))


def version_key(value):
    require(re.fullmatch(r"[1-9][0-9]{0,3}(?:\.(?:0|[1-9][0-9]?)){2}", value),
            f"Expected a stable version like 1.0.1, got {value!r}")
    return tuple(map(int, value.split(".")))


def signing_identity():
    identities = output("security", "find-identity", "-v", "-p", "codesigning")
    matches = re.findall(r'([A-F0-9]{40}) "Developer ID Application: [^"]+ \(' + TEAM + r'\)"', identities)
    selected = os.getenv("CHROMA_SIGNING_SHA1")
    if selected:
        require(selected in matches, f"CHROMA_SIGNING_SHA1 does not identify a Developer ID for {TEAM}.")
        return selected
    require(len(matches) == 1, f"Expected one Developer ID Application identity for {TEAM}. "
            "If you have several, set CHROMA_SIGNING_SHA1.")
    return matches[0]


def check_source():
    require(not output("git", "status", "--porcelain"), "Commit or set aside local changes first.")
    main = api(f"repos/{REPO}/commits/main")
    require(main["commit"]["tree"]["sha"] == output("git", "rev-parse", "HEAD^{tree}"),
            "The current checkout must match the files on GitHub main.")
    return main["sha"], main["commit"]["tree"]["sha"]


def check_new_release(version):
    tag = f"v{version}"
    require(not any(ref["ref"] == f"refs/tags/{tag}" for ref in
                    api(f"repos/{REPO}/git/matching-refs/tags/{tag}")), f"{tag} already exists.")
    releases = json.loads(output("gh", "api", "--paginate", "--slurp", f"repos/{REPO}/releases?per_page=100"))
    for page in releases:
        for release in page:
            name = release["tag_name"]
            require(name != tag, f"A release or draft for {tag} already exists.")
            if not release["draft"] and not release["prerelease"]:
                require(version_key(name.removeprefix("v")) < version_key(version),
                        f"Refusing to publish {tag} after {name}.")


def check_app(app, version):
    info = plistlib.loads((app / "Contents/Info.plist").read_bytes())
    require(info["CFBundleIdentifier"] == BUNDLE and info["CFBundleShortVersionString"] == version,
            "Unexpected app identifier or version.")
    for arch in ("arm64", "x86_64"):
        run("lipo", app / "Contents/MacOS/Chroma", "-verify_arch", arch)
    run("codesign", "--verify", "--deep", "--strict", "-R",
        f'=anchor apple generic and certificate leaf[subject.OU] = "{TEAM}"', app)
    signature = run("codesign", "-dvvv", app, stderr=subprocess.PIPE, text=True).stderr
    require("Authority=Developer ID Application:" in signature and "Timestamp=" in signature
            and "runtime" in signature, "Expected Developer ID, timestamp and hardened runtime.")


def export_app(work, version, identity, tree):
    source = work / "source"
    source.mkdir()
    archive = work / "source.tar"
    run("git", "archive", "--format=tar", "-o", archive, tree)
    run("tar", "-xf", archive, "-C", source)
    run("./Scripts/check.sh", "--build-only", cwd=source)
    run("./Scripts/build-design-package.sh", cwd=source)
    config = work / "Release.xcconfig"
    config.write_text(f"MARKETING_VERSION = {version}\nCURRENT_PROJECT_VERSION = {version}\n")
    run("./Scripts/archive.sh", cwd=source, env=dict(os.environ, CHROMA_TEAM=TEAM,
        CHROMA_BUNDLE_ID=BUNDLE, XCODE_XCCONFIG_FILE=str(config)))
    xcarchive, = (source / ".build/Archives").glob("*.xcarchive")
    options = work / "ExportOptions.plist"
    options.write_bytes(plistlib.dumps(dict(method="developer-id", signingStyle="manual",
                                            signingCertificate=identity, teamID=TEAM)))
    run("xcodebuild", "-exportArchive", "-archivePath", xcarchive, "-exportPath", work / "export",
        "-exportOptionsPlist", options)
    app = work / "export/Chroma.app"
    check_app(app, version)
    return app


def notarize(path, staple_target):
    submission = json.loads(output("asc", "notarization", "submit", "--file", path))["data"]["id"]
    print(f"Apple notarization for {path.name}: {submission}", flush=True)
    deadline = time.monotonic() + 3600
    while True:
        status = json.loads(output("asc", "notarization", "status", "--id", submission))
        state = status["data"]["attributes"]["status"]
        if state == "Accepted":
            break
        require(state == "In Progress" and time.monotonic() < deadline,
                f"Notarization {state}. Inspect with asc notarization log --id {submission}")
        time.sleep(15)
    run("xcrun", "stapler", "staple", staple_target)
    run("xcrun", "stapler", "validate", staple_target)


def build_image(work, version, identity, tree):
    app = export_app(work, version, identity, tree)
    zipped = work / "Chroma.zip"
    run("ditto", "-c", "-k", "--keepParent", app, zipped)
    notarize(zipped, app)
    image = work / f"Chroma-{version}.dmg"
    run("uvx", "--from", "dmgbuild==1.6.7", "dmgbuild", "-s", work / "source/Scripts/dmg-settings.py",
        "-D", f"app={app}", "Chroma", image)
    run("codesign", "--timestamp", "--sign", identity, "--identifier", BUNDLE + ".dmg", image)
    notarize(image, image)
    return image


def verify_image(image, version):
    run("hdiutil", "verify", image)
    run("codesign", "--verify", "--strict", "-R",
        f'=anchor apple generic and certificate leaf[subject.OU] = "{TEAM}"', image)
    run("xcrun", "stapler", "validate", image)
    run("spctl", "--assess", "--type", "open", "--context", "context:primary-signature", "-vv", image)
    with tempfile.TemporaryDirectory() as mount:
        run("hdiutil", "attach", "-readonly", "-nobrowse", "-mountpoint", mount, image)
        try:
            require(os.readlink(Path(mount) / "Applications") == "/Applications", "Missing Applications link.")
            app = Path(mount) / "Chroma.app"
            check_app(app, version)
            run("xcrun", "stapler", "validate", app)
            run("spctl", "--assess", "--type", "execute", "-vv", app)
            run("syspolicy_check", "distribution", app)
        finally:
            run("hdiutil", "detach", mount)


def digest(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def cask_update(content, version, checksum):
    url = f'https://github.com/{REPO}/releases/download/v#{{version}}/Chroma-#{{version}}.dmg'
    require(f'url "{url}"' in content and 'app "Chroma.app"' in content, "Unexpected cask layout.")
    versions = re.findall(r'^  version "([^"]+)"$', content, re.M)
    hashes = re.findall(r'^  sha256 "([0-9a-f]{64})"$', content, re.M)
    require(len(versions) == len(hashes) == 1, "Expected one version and checksum in the cask.")
    current = versions[0]
    require(version_key(current) <= version_key(version), f"Refusing to downgrade Chroma {current}.")
    if current == version:
        require(hashes[0] == checksum, f"Published checksum conflicts with the {version} cask.")
        return content
    return content.replace(f'version "{current}"', f'version "{version}"', 1).replace(hashes[0], checksum, 1)


def cask_text(file):
    return base64.b64decode(file["content"]).decode()


def update_tap(file, version, checksum, dry_run):
    content = cask_text(file)
    updated = cask_update(content, version, checksum)
    run("ruby", "-c", "-", text=True, input=updated)
    if updated == content:
        print("Homebrew is already up to date.")
    elif not dry_run:
        result = api(CASK, "--method", "PUT", "-f", f"sha={file['sha']}",
                     "-f", f"message=Update Chroma to {version}",
                     "-f", "content=" + base64.b64encode(updated.encode()).decode())
        require(cask_text(api(f"{CASK}?ref={result['commit']['sha']}")) == updated,
                "Could not verify the new Homebrew cask.")
        print(result["commit"]["html_url"])


def publish(image, version, commit):
    tag = f"v{version}"
    checksum = image.with_suffix(".dmg.sha256")
    checksum.write_text(f"{digest(image)}  {image.name}\n")
    notes = (f"Download **{image.name}**, open it, and drag Chroma to Applications.\n\n"
             f"Or [install with Homebrew](https://github.com/{TAP}).\n")
    require(check_source()[0] == commit, "GitHub main changed during the build.")
    check_new_release(version)
    run("gh", "release", "create", tag, image, checksum, "-R", REPO, "--draft",
        "--target", commit, "--title", f"Chroma {version}", "--notes", notes)
    draft = json.loads(output("gh", "release", "view", tag, "-R", REPO,
                              "--json", "databaseId,isDraft,targetCommitish"))
    require(draft["isDraft"] and draft["targetCommitish"] == commit, "Unexpected GitHub draft.")
    assets = api(f"repos/{REPO}/releases/{draft['databaseId']}")["assets"]
    require({item["name"]: item["digest"] for item in assets} ==
            {path.name: "sha256:" + digest(path) for path in (image, checksum)},
            "GitHub upload verification failed. The release is still a draft.")
    run("gh", "release", "edit", tag, "-R", REPO, "--target", commit, "--draft=false", "--latest")
    require(api(f"repos/{REPO}/git/ref/tags/{tag}")["object"]["sha"] == commit,
            "Published tag points to an unexpected commit.")


def verify_download(work, version):
    tag = f"v{version}"
    release = api(f"repos/{REPO}/releases/latest")
    require(release["tag_name"] == tag, f"{tag} is not the latest GitHub release.")
    image = work / f"Chroma-{version}.dmg"
    checksum = image.with_suffix(".dmg.sha256")
    run("gh", "release", "download", tag, "-R", REPO, "--dir", work,
        "--pattern", image.name, "--pattern", checksum.name)
    sha = digest(image)
    require(checksum.read_text() == f"{sha}  {image.name}\n", "Downloaded checksum mismatch.")
    verify_image(image, version)
    return sha


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("version", help="stable version, e.g. 1.0.1")
    parser.add_argument("--dry-run", action="store_true", help="check readiness without writing to Apple or GitHub")
    parser.add_argument("--resume", action="store_true", help="verify the latest public release and finish Homebrew")
    args = parser.parse_args()
    version = args.version
    version_key(version)
    os.chdir(ROOT)
    for repo in (REPO, TAP):
        require(api(f"repos/{repo}")["permissions"]["push"], f"GitHub write access required for {repo}.")
    tap = api(CASK)
    with tempfile.TemporaryDirectory(prefix="chroma-release-") as directory:
        work = Path(directory)
        if not args.resume:
            check_new_release(version)
            commit, tree = check_source()
            for tool in ("asc", "uvx", "xcodebuild", "ruby"):
                require(shutil.which(tool), f"Missing {tool}. See Documentation/Release.md.")
            identity = signing_identity()
            output("asc", "notarization", "list", "--limit", "1")
            update_tap(tap, version, "0" * 64, dry_run=True)
            print(f"Chroma {version} at {commit} for {TEAM}", flush=True)
            if args.dry_run:
                return
            image = build_image(work, version, identity, tree)
            verify_image(image, version)
            publish(image, version, commit)
        download = work / "download"
        download.mkdir()
        checksum = verify_download(download, version)
        if not args.resume:
            require(checksum == digest(image), "The download differs from the signed image.")
        update_tap(tap, version, checksum, args.dry_run)
        print(f"Verified Chroma {version} (SHA-256 {checksum})")


if __name__ == "__main__":
    try:
        main()
    except (OSError, subprocess.CalledProcessError, ValueError, KeyError) as error:
        sys.exit(f"Release stopped: {error}")

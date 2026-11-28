#!/usr/bin/env python3
"""Local development export independent of hosted CI. Python 3.9+."""
import argparse
import hashlib
import os
from pathlib import Path
import re
import shutil
import struct
import subprocess
import tempfile
import zipfile

ROOT = Path(__file__).resolve().parents[1]
ERROR = re.compile(r"SCRIPT ERROR|Parse Error|ERROR:")
PACKAGE = "com.foxeygames.roadsyetunknown.dev"

def require(condition, message):
    if not condition:
        raise RuntimeError(message)

def executable(value):
    resolved = shutil.which(str(value))
    path = Path(resolved or value).expanduser().resolve()
    require(path.is_file(), f"Executable not found: {path}")
    return str(path)

def run(command, log, timeout=900, reject_engine_errors=False):
    print("Running:", command[0], log.name, flush=True)
    with log.open("w", encoding="utf-8") as output:
        result = subprocess.run([str(x) for x in command], cwd=ROOT,
                                stdout=output, stderr=subprocess.STDOUT,
                                timeout=timeout, check=False)
    contents = log.read_text(encoding="utf-8", errors="replace")
    require(result.returncode == 0, f"Command failed; see {log}")
    if reject_engine_errors:
        require(not ERROR.search(contents), f"Engine error; see {log}")
    return contents

def setting(contents, name):
    match = re.search(r"^" + re.escape(name) + r'="?([^"\r\n]+)"?$', contents, re.M)
    require(match is not None, f"Missing setting: {name}")
    return match.group(1)

def verify_windows(path):
    with path.open("rb") as stream:
        require(stream.read(2) == b"MZ", "Missing Windows executable header")
        stream.seek(0x3C)
        offset, = struct.unpack("<I", stream.read(4))
        stream.seek(offset)
        require(stream.read(4) == b"PE\0\0", "Missing PE header")
        machine, = struct.unpack("<H", stream.read(2))
        require(machine == 0x8664, "Expected Windows x86-64")

def verify_android(path, sdk, java, version, code, directory):
    tools = sdk / "build-tools" / "34.0.0"
    jar = tools / "lib" / "apksigner.jar"
    aapt = tools / ("aapt.exe" if os.name == "nt" else "aapt")
    require(jar.is_file() and aapt.is_file(), "Install Android build-tools 34.0.0")
    with zipfile.ZipFile(path) as archive:
        require(archive.testzip() is None, "Corrupt APK archive")
        names = archive.namelist()
        require(any(n.startswith("lib/arm64-v8a/") and n.endswith(".so") for n in names),
                "Missing ARM64 native code")
        require(not any(n.startswith(("lib/armeabi-v7a/", "lib/x86/", "lib/x86_64/")) for n in names),
                "Unexpected ABI")
    run([java, "-jar", jar, "verify", "--verbose", "--print-certs", path],
        directory / "SIGNATURE.txt")
    manifest = run([aapt, "dump", "badging", path], directory / "MANIFEST.txt")
    for marker in (f"package: name='{PACKAGE}'", f"versionName='{version}'",
                   f"versionCode='{code}'", "native-code: 'arm64-v8a'", "launchable-activity:"):
        require(marker in manifest, f"Missing manifest marker: {marker}")

def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--godot", required=True, help="Godot 4.3 stable executable")
    parser.add_argument("--target", required=True, choices=["android", "windows"])
    parser.add_argument("--android-sdk", default=os.environ.get("ANDROID_HOME") or os.environ.get("ANDROID_SDK_ROOT"))
    parser.add_argument("--java", default="java")
    parser.add_argument("--smoke", action="store_true", help="Run complete rendered smoke tests (requires graphics display)")
    args = parser.parse_args()
    godot = executable(args.godot)
    git = executable("git")
    revision = subprocess.check_output([git, "rev-parse", "HEAD"], cwd=ROOT, text=True).strip()
    changes = subprocess.check_output([git, "status", "--porcelain", "--untracked-files=normal"], cwd=ROOT, text=True)
    require(not changes.strip(), "Use a clean checkout before exporting; untracked resources can change the binary")
    project = (ROOT / "project.godot").read_text(encoding="utf-8")
    presets = (ROOT / "export_presets.cfg").read_text(encoding="utf-8")
    version = setting(project, "config/version")
    code = setting(presets, "version/code")
    require(version == setting(presets, "version/name") and code.isdigit(), "Version mismatch")
    if args.target == "android":
        require(args.android_sdk, "Set --android-sdk or ANDROID_HOME")
        sdk = Path(args.android_sdk).expanduser().resolve()
        java = executable(args.java)
        tools = sdk / "build-tools" / "34.0.0"
        require((tools / "lib" / "apksigner.jar").is_file(), "Missing Android SDK build-tools 34.0.0")
        require((tools / ("aapt.exe" if os.name == "nt" else "aapt")).is_file(), "Missing aapt")
    root = ROOT / "build" / "local"
    root.mkdir(parents=True, exist_ok=True)
    directory = Path(tempfile.mkdtemp(prefix=f"{version}-{args.target}-", dir=root))
    try:
        engine_version = run([godot, "--version"], directory / "engine-version.log").strip()
        require(engine_version.startswith("4.3.stable"), "Expected Godot 4.3 stable")
        run([godot, "--headless", "--path", ROOT, "--editor", "--import"],
            directory / "import.log", reject_engine_errors=True)
        if args.smoke:
            log = run([godot, "--path", ROOT, "--rendering-method", "gl_compatibility",
                       "--audio-driver", "Dummy", "--resolution", "960x540",
                       "--script", "res://tests/prototype_smoke.gd"],
                      directory / "smoke.log", timeout=900, reject_engine_errors=True)
            require("Prototype smoke: 0 failures" in log, "Smoke completion marker missing")
        if args.target == "android":
            artifact = directory / "RoadsYetUnknown-dev.apk"
            preset, mode = "Android Dev", "--export-debug"
        else:
            artifact = directory / "RoadsYetUnknown.exe"
            preset, mode = "Windows Desktop", "--export-release"
        run([godot, "--headless", "--path", ROOT, mode, preset, artifact],
            directory / "export.log", reject_engine_errors=True)
        require(artifact.is_file() and artifact.stat().st_size > 0, "Empty or missing export")
        if args.target == "android":
            verify_android(artifact, sdk, java, version, code, directory)
        else:
            verify_windows(artifact)
        current_revision = subprocess.check_output([git, "rev-parse", "HEAD"], cwd=ROOT, text=True).strip()
        current_changes = subprocess.check_output([git, "status", "--porcelain", "--untracked-files=normal"], cwd=ROOT, text=True)
        require(revision == current_revision and not current_changes.strip(), "Source changed during build")
        digest = hashlib.sha256()
        with artifact.open("rb") as stream:
            for chunk in iter(lambda: stream.read(1024 * 1024), b""):
                digest.update(chunk)
        (directory / "SOURCE_COMMIT.txt").write_text(revision + "\n", encoding="utf-8")
        (directory / "SHA256SUMS.txt").write_text(f"{digest.hexdigest()}  {artifact.name}\n", encoding="utf-8")
        (directory / "BUILD_STATUS.txt").write_text(
            "Export structure validated.\n"
            + ("Rendered smoke passed.\n" if args.smoke else "Rendered smoke not requested.\n")
            + "Physical device launch, full reference captures and release approval not verified.\n",
            encoding="utf-8")
        print(f"Verified export structure: {artifact}")
    except Exception:
        print(f"Build incomplete; diagnostic files: {directory}", flush=True)
        raise

if __name__ == "__main__":
    main()

"""Verify the explicit visual regression inventory and nonempty output files."""
import argparse
from pathlib import Path
import re
import tempfile
import unittest

ROOT = Path(__file__).resolve().parents[1]
MINIMUM_FRAMES = 263
NAME = re.compile(r"[0-9]{2,3}-[a-z0-9][a-z0-9-]*\.png")
SOURCE_NAME = re.compile(r"""["']([0-9]{2,3}-[^"']+\.png)["']""")


def validate_manifest(entries, source_names, minimum=MINIMUM_FRAMES):
    if any(not NAME.fullmatch(name) for name in entries):
        raise ValueError("Invalid visual frame filename")
    if len(entries) != len(set(entries)):
        raise ValueError("Duplicate visual frame filename")
    if len(entries) < minimum:
        raise ValueError(f"Expected at least {minimum} required frames")
    if set(entries) != set(source_names):
        raise ValueError(
            f"Visual inventory differs from capture script: "
            f"missing={sorted(set(source_names) - set(entries))}, "
            f"extra={sorted(set(entries) - set(source_names))}"
        )
    return entries


def inventory():
    entries = (ROOT / "tests/visual_frames.txt").read_text(
        encoding="utf-8"
    ).splitlines()
    source = (ROOT / "tests/visual_capture.gd").read_text(encoding="utf-8")
    return validate_manifest(entries, SOURCE_NAME.findall(source))


def validate_outputs(folder, entries):
    missing = [
        name for name in entries
        if not (folder / name).is_file() or (folder / name).stat().st_size == 0
    ]
    if missing:
        raise ValueError("Missing or empty frames: " + ", ".join(missing))


class CheckerTests(unittest.TestCase):
    def test_inventory(self):
        self.assertGreaterEqual(len(inventory()), MINIMUM_FRAMES)

    def test_duplicate(self):
        with self.assertRaises(ValueError):
            validate_manifest(["01-a.png", "01-a.png"], ["01-a.png"], 1)

    def test_source_mismatch(self):
        with self.assertRaises(ValueError):
            validate_manifest(["01-a.png"], ["02-b.png"], 1)

    def test_minimum(self):
        with self.assertRaises(ValueError):
            validate_manifest(["01-a.png"], ["01-a.png"], 2)

    def test_invalid_name(self):
        with self.assertRaises(ValueError):
            validate_manifest(["../01-a.png"], ["../01-a.png"], 1)

    def test_missing_empty_and_present(self):
        with tempfile.TemporaryDirectory() as temp:
            folder = Path(temp)
            with self.assertRaises(ValueError):
                validate_outputs(folder, ["01-a.png"])
            file = folder / "01-a.png"
            file.touch()
            with self.assertRaises(ValueError):
                validate_outputs(folder, ["01-a.png"])
            file.write_bytes(b"test")
            validate_outputs(folder, ["01-a.png"])


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--self-test", action="store_true")
    args = parser.parse_args()
    if args.self_test:
        suite = unittest.defaultTestLoader.loadTestsFromTestCase(CheckerTests)
        return 0 if unittest.TextTestRunner(verbosity=2).run(suite).wasSuccessful() else 1
    try:
        entries = inventory()
        validate_outputs(ROOT / "visual-capture", entries)
    except (OSError, ValueError) as exc:
        print(f"Visual frame validation failed: {exc}")
        return 1
    print(f"Verified {len(entries)} required nonempty visual frames")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())

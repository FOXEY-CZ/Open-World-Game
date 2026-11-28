"""Dependency-free structural validation for development build artifacts."""
import struct
import zipfile


def require(condition, message):
    if not condition:
        raise RuntimeError(message)


def verify_windows(path):
    size = path.stat().st_size
    with path.open("rb") as stream:
        require(size >= 64 and stream.read(2) == b"MZ", "Missing DOS header")
        stream.seek(0x3C)
        offset, = struct.unpack("<I", stream.read(4))
        require(64 <= offset <= size - 24, "Invalid PE header offset")
        stream.seek(offset)
        require(stream.read(4) == b"PE\0\0", "Missing PE header")
        machine, sections, _, _, _, optional_size, flags = struct.unpack(
            "<HHIIIHH", stream.read(20))
        require(machine == 0x8664, "Expected Windows x86-64")
        require(1 <= sections <= 96, "Invalid PE section count")
        require(flags & 0x0002 and not flags & 0x2000, "Expected executable, not DLL")
        require(optional_size >= 112 and offset + 24 + optional_size + 40 * sections <= size,
                "Truncated PE optional header or section table")
        magic, = struct.unpack("<H", stream.read(2))
        require(magic == 0x20B, "Expected PE32+ optional header")


def verify_apk_archive(path):
    with zipfile.ZipFile(path) as archive:
        require(archive.testzip() is None, "Corrupt APK archive")
        entries = archive.infolist()
        names = [entry.filename for entry in entries]
        require(len(names) == len(set(names)), "Duplicate APK archive entry")
        require(any(entry.filename == "AndroidManifest.xml" and entry.file_size > 0
                    for entry in entries), "Missing Android manifest")
        libraries = [entry for entry in entries
                     if entry.filename.startswith("lib/") and entry.filename.endswith(".so")]
        require(any(entry.filename.startswith("lib/arm64-v8a/") and entry.file_size > 0
                    for entry in libraries), "Missing ARM64 native code")
        require(all(entry.filename.startswith("lib/arm64-v8a/") and entry.file_size > 0
                    for entry in libraries), "Unexpected ABI or empty native library")

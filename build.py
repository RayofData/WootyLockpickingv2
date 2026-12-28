"""Check Slice 01 offline and create a local WoW development archive."""

from hashlib import sha256
from io import BytesIO
from pathlib import Path
import re
import sys
from zipfile import ZipFile, ZipInfo

ROOT = Path(__file__).resolve().parent
ADDON = "WootyLockpickingV2"
MANIFEST = ADDON + ".toc"
FILES = ("UI/Bar.lua", "Startup.lua")


def read_package(folder):
    # Preserve manifest order while limiting the archive to reviewed paths.
    data = {}
    for path in (MANIFEST, *FILES):
        source = (folder / path).read_text(encoding="utf-8-sig")
        data[path] = source.replace("\r\n", "\n")

    metadata = {}
    order = []
    for line in data[MANIFEST].splitlines():
        line = line.strip()
        if line.startswith("##"):
            key, value = line[2:].split(":", 1)
            key = key.strip()
            if key in metadata:
                raise ValueError(f"Duplicate manifest field {key}")
            metadata[key] = value.strip()
        elif line and not line.startswith("#"):
            order.append(line.replace("\\", "/"))

    if tuple(order) != FILES:
        raise ValueError(f"Unexpected manifest files or order: {order}")
    if set(metadata) != {"Interface", "Title", "Author", "Version", "Notes"}:
        raise ValueError("Unexpected or missing manifest metadata")
    if metadata["Interface"] != "16001" or metadata["Author"] != "LJay":
        raise ValueError("Check the Forever interface and author")
    if re.sub(r"\|c[0-9a-fA-F]{8}|\|r", "", metadata["Title"]) != "Wooty Lockpicking":
        raise ValueError("Check the display title")
    if not re.fullmatch(r"\d+\.\d+\.\d+(?:-[a-zA-Z0-9.-]+)?", metadata["Version"]):
        raise ValueError("Expected a version such as 0.1.0-dev.1")
    for path, source in data.items():
        if re.search(r"(?i)[a-z]:[\\/]|/(?:home|users)/|\\\\[^\\\s]+\\", source):
            raise ValueError(f"Private machine path in {path}")
    return metadata["Version"], data


def run_checks(data, version, test_folder):
    sys.path.insert(0, str(ROOT / ".tools"))
    try:
        from lupa.lua51 import LuaRuntime, LuaError
    except ImportError as error:
        raise RuntimeError("Lua 5.1 runner missing. See README.md for Lupa setup.") from error

    lua = LuaRuntime(unpack_returned_tuples=True)
    try:
        for name in FILES:
            lua.compile(data[name], name="@" + name)
        suite = (test_folder / "slice01.lua").read_text(encoding="utf-8-sig")
        run = lua.compile(suite, name="@tests/slice01.lua")
        run(ADDON, version, lua.table_from(FILES), lua.table_from(data))
    except LuaError as error:
        raise RuntimeError(str(error)) from error


def archive(data):
    # Fixed ZIP metadata and uncompressed bytes keep builds identical.
    output = BytesIO()
    with ZipFile(output, "w") as package:
        for path, source in data.items():
            entry = ZipInfo(f"{ADDON}/{path}", (1980, 1, 1, 0, 0, 0))
            entry.create_system = 3
            entry.external_attr = 0o100644 << 16
            package.writestr(entry, source.encode("utf-8"))
    return output.getvalue()


def checked_package(folder, test_folder):
    version, data = read_package(folder)
    run_checks(data, version, test_folder)
    return version, archive(data)


def main():
    from tests.packaging import verify

    folder = ROOT / ADDON
    version, payload = checked_package(folder, ROOT / "tests")
    verify(folder, payload, checked_package)
    output = ROOT / "dist" / f"{ADDON}-{version}.zip"
    output.parent.mkdir(exist_ok=True)
    temporary = output.with_suffix(".zip.tmp")
    temporary.write_bytes(payload)
    temporary.replace(output)
    print(f"Built {output.relative_to(ROOT)}")
    print(f"SHA-256 {sha256(payload).hexdigest()}")


if __name__ == "__main__":
    try:
        main()
    except (OSError, ValueError, RuntimeError) as error:
        sys.exit(f"Build failed: {error}")

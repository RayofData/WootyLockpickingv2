"""Exercise the development packager against disposable copies only."""

from io import BytesIO
from pathlib import Path
from tempfile import TemporaryDirectory
from zipfile import ZipFile


def verify(folder, payload, build):
    paths = (folder.name + ".toc", "UI/Bar.lua", "Startup.lua")
    with ZipFile(BytesIO(payload)) as package:
        if package.namelist() != [f"{folder.name}/{path}" for path in paths]:
            raise ValueError("01-F: unexpected archive layout")
        if package.testzip() is not None:
            raise ValueError("01-F: unreadable ZIP entry")

    with TemporaryDirectory() as temp:
        copy = Path(temp) / folder.name
        (copy / "UI").mkdir(parents=True)
        checks = Path(temp) / "tests"
        checks.mkdir()
        suite = checks / "slice01.lua"
        suite.write_text("return true", encoding="utf-8")
        manifest, bar, startup = (copy / path for path in paths)

        def reject(case, expected):
            try:
                build(copy, checks)
            except (ValueError, RuntimeError, FileNotFoundError) as error:
                if expected in str(error):
                    return
                raise
            raise ValueError(f"01-F: build accepted {case}")

        for path in paths:
            (copy / path).write_bytes((folder / path).read_bytes())
        (copy / "private.txt").write_text("Excluded fixture", encoding="utf-8")
        if build(copy, checks)[1] != payload:
            raise ValueError("01-F: repeated build produced different bytes")

        original = manifest.read_bytes()
        manifest.write_bytes(original + b"\n../private.lua\n")
        reject("unlisted file", "Unexpected manifest")
        manifest.write_bytes(original.replace(b"16001", b"99999"))
        reject("wrong interface", "Forever interface")
        manifest.write_bytes(original)
        suite.write_text("error('offline failure')", encoding="utf-8")
        reject("failed scenario", "offline failure")
        suite.write_text("return true", encoding="utf-8")
        startup.write_text("local =", encoding="utf-8")
        reject("broken Lua", "Startup.lua")
        startup.write_text(r"-- C:\Users\example\private", encoding="utf-8")
        reject("private path", "Private machine path")
        bar.unlink()
        reject("missing file", "Bar.lua")

    print("01-F ZIP layout, repeatability and failure checks passed", flush=True)

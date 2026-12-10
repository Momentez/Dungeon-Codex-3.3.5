#!/usr/bin/env python3
"""Validate the WoW 3.3.5a addon and build DungeonCodex.zip."""

import argparse
from pathlib import Path, PurePosixPath
import re
import subprocess
import sys
from tempfile import TemporaryDirectory
from urllib.parse import unquote, urlsplit
from xml.etree import ElementTree
from zipfile import ZIP_DEFLATED, ZipFile, ZipInfo

ROOT = Path(__file__).resolve().parents[1]
ADDON = "DungeonCodex"
TOC = PurePosixPath(f"{ADDON}.toc")
VERSION = r"[0-9]+\.[0-9]+\.[0-9]+"
PRERELEASE = r"(?:-(?:beta|rc)\.[1-9][0-9]*)?"
ASSET_REFERENCE = re.compile(r'\bASSETS\s*\.\.\s*"((?:[^"\\]|\\.)+)"')
DIRECT_ASSET = re.compile(r'Interface\\\\AddOns\\\\DungeonCodex\\\\(Assets\\\\(?:[^"\\]|\\.)+)')
FONT_FILES = ("Assets/Fonts/JournalSans.ttf", "Assets/Fonts/JournalSansTC.ttf")
NOTICES = (
    "Assets/Fonts/OFL-Noto-CJK.txt",
    "Assets/Fonts/SOURCES.md",
    "Locales/Data/Coverage.json",
    "Locales/Data/Licenses/GPL-2.0.txt",
    "Locales/Data/Licenses/LibBabble-MIT.txt",
    "Locales/Data/WorldSources.md",
)
DOCS = ("README.md", "README.fr.md", "CHANGELOG.md", "CONTRIBUTING.md", "DATA_COVERAGE.md", "LOOT_AUDIT.md",
        "LOOT_PROGRESS.md", "TESTING.md", "AUDIT.md", "Locales/COVERAGE.md")
LINK = re.compile(r"(?<!!)\[[^\]\n]+\]\(([^\s)]+)\)")


def relative_path(value):
    value = value.replace("\\", "/")
    if any(part in ("", ".", "..") for part in value.split("/")) or ":" in value:
        raise ValueError(f"Invalid package path {value!r}")
    return PurePosixPath(value)


def source_file(path):
    source = ROOT / path
    if source.resolve() != source or not source.is_file():
        raise ValueError(f"Missing or nonregular package file {path}")
    return source


def manifest():
    files = set()
    metadata = {}
    for number, line in enumerate(source_file(TOC).read_text(encoding="utf-8-sig").splitlines(), 1):
        line = line.strip()
        if line.startswith("##"):
            name, sep, value = line[2:].partition(":")
            if sep:
                key = name.strip()
                if key in metadata:
                    raise ValueError(f"{TOC}:{number}: duplicate {key}")
                metadata[key] = value.strip()
        elif line and not line.startswith("#"):
            path = relative_path(line)
            if path in files or path.suffix not in (".lua", ".xml"):
                raise ValueError(f"{TOC}:{number}: invalid or duplicate runtime entry {path}")
            source_file(path)
            files.add(path)
    if metadata.get("Interface") != "30300":
        raise ValueError(f"{TOC} must target WoW interface 30300")
    version = metadata.get("Version", "")
    if not re.fullmatch(VERSION, version):
        raise ValueError(f"Invalid version in {TOC}: {version!r}")
    core = PurePosixPath("Core.lua")
    declared = re.search(r'^JD\.VERSION\s*=\s*"([^"]+)"', source_file(core).read_text(encoding="utf-8"), re.M)
    if core not in files or not declared or declared[1] != version:
        raise ValueError(f"Core version and load entry must match {TOC}")
    return version, files


def runtime_files(files, luac):
    # The WoW client also loads Bindings.xml automatically.
    files = files | {PurePosixPath("Bindings.xml")}
    assets = {PurePosixPath(path) for path in FONT_FILES}
    for path in sorted(files):
        source = source_file(path)
        if path.suffix == ".xml":
            ElementTree.parse(source)
            continue
        subprocess.run([luac, "-p", str(source)], check=True)
        code = source.read_text(encoding="utf-8")
        for value in ASSET_REFERENCE.findall(code):
            relative = value.replace("\\\\", "/")
            if not relative.endswith("/"):
                assets.add(PurePosixPath("Assets") / relative_path(relative))
        for value in DIRECT_ASSET.findall(code):
            assets.add(relative_path(value.replace("\\\\", "/")))
    for path in assets:
        source_file(path)
    return {TOC} | files | assets | {PurePosixPath(path) for path in NOTICES}


def check_local_links():
    docs = set(DOCS) | {path for path in NOTICES if path.endswith(".md")}
    for path in sorted(docs):
        source = source_file(PurePosixPath(path))
        for number, line in enumerate(source.read_text(encoding="utf-8").splitlines(), 1):
            for target in LINK.findall(line):
                parts = urlsplit(target.strip("<>"))
                if parts.scheme or parts.netloc or not parts.path:
                    continue
                if not (source.parent / unquote(parts.path)).exists():
                    raise ValueError(f"{path}:{number}: broken local link {target}")


def release_notes(version):
    changelog = source_file(PurePosixPath("CHANGELOG.md")).read_text(encoding="utf-8")
    sections = re.findall(r"^## ([^\n]+)\n(.*?)(?=^## |\Z)", changelog, re.M | re.S)
    matches = [body.strip() for title, body in sections if title == version]
    if len(matches) != 1 or not matches[0]:
        raise ValueError(f"CHANGELOG.md must have one nonempty section for {version}")
    return matches[0] + "\n"


def write_zip(output, files):
    output.parent.mkdir(parents=True, exist_ok=True)
    paths = sorted(files)
    members = [f"{ADDON}/{path.as_posix()}" for path in paths]
    if len(members) != len({name.casefold() for name in members}):
        raise ValueError("Package paths collide on a case-insensitive filesystem")
    with TemporaryDirectory(dir=output.parent) as temp:
        archive = Path(temp) / output.name
        with ZipFile(archive, "w") as package:
            for name, path in zip(members, paths):
                entry = ZipInfo(name, (1980, 1, 1, 0, 0, 0))
                entry.create_system = 3
                entry.external_attr = 0o100644 << 16
                package.writestr(entry, source_file(path).read_bytes(), ZIP_DEFLATED, compresslevel=9)
        with ZipFile(archive) as package:
            if package.namelist() != members or package.testzip() is not None:
                raise ValueError("Archive failed member and CRC validation")
        archive.replace(output)
    return len(members)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--output", type=Path, default=ROOT / "dist" / "DungeonCodex.zip")
    parser.add_argument("--luac", default="luac5.1", help="path to the Lua 5.1 compiler")
    parser.add_argument("--tag", help="release tag to compare with the packaged version")
    parser.add_argument("--release-notes", type=Path, help="write the current changelog section to this file")
    args = parser.parse_args()

    try:
        compiler = subprocess.run([args.luac, "-v"], capture_output=True, text=True, check=True)
        if not (compiler.stdout + compiler.stderr).startswith("Lua 5.1"):
            raise ValueError("The addon must be validated with a Lua 5.1 compiler")
        version, files = manifest()
        if args.tag and not re.fullmatch(re.escape(f"v{version}") + PRERELEASE, args.tag):
            raise ValueError(f"Release tag {args.tag!r} does not match v{version} in {TOC}")
        notes = release_notes(version)
        check_local_links()
        count = write_zip(args.output, runtime_files(files, args.luac))
        if args.release_notes:
            args.release_notes.parent.mkdir(parents=True, exist_ok=True)
            args.release_notes.write_text(notes, encoding="utf-8")
    except (OSError, ValueError, ElementTree.ParseError, subprocess.CalledProcessError) as error:
        print(f"Packaging failed: {error}", file=sys.stderr)
        return 1
    print(f"{ADDON} v{version}: {count} files in {args.output}")
    return 0


if __name__ == "__main__":
    sys.exit(main())

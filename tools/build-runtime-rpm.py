#!/usr/bin/env python3
"""Build a runtime-only RPM using the verified 0.5.5 ARM64 executable unchanged.

Requires rpm, rpmbuild and zstd on the development host. This is a runtime
asset rebuild, not a native compilation. The ordinary SDK workflow remains the
full native build path. No upload, tag or release is performed.
"""
import argparse
import hashlib
import json
import os
from pathlib import Path
import re
import shutil
import stat
import struct
import subprocess
import tempfile

ROOT = Path(__file__).resolve().parents[1]
BASE_SHA256 = "5e0443ed5461f009347914035e01ca777f34253821bd0399957445d60def0a1d"
BASE_COMMIT = "4f06e9d924d4d8d93b0bddd21644d045a8f7c487"


def digest(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def header_end(data, offset):
    if data[offset:offset+4] != b"\x8e\xad\xe8\x01":
        raise ValueError("Invalid RPM header")
    count, size = struct.unpack_from(">II", data, offset+8)
    return offset+16+count*16+size


def extract(rpm, destination):
    """Extract regular files/directories from a checked RPM without privileged installation."""
    data = rpm.read_bytes()
    end = header_end(data, 96)
    start = header_end(data, (end+7) & ~7)
    payload = data[start:]
    if payload.startswith(b"\x1f\x8b"):
        import gzip
        archive = gzip.decompress(payload)
    else:
        archive = subprocess.check_output(["zstd", "-dc"], input=payload)
    offset = 0
    while offset < len(archive):
        header = archive[offset:offset+110]
        if header[:6] not in (b"070701", b"070702"):
            raise ValueError("Invalid CPIO header")
        fields = [int(header[6+i*8:14+i*8], 16) for i in range(13)]
        mode, size, namesize = fields[1], fields[6], fields[11]
        offset += 110
        name = archive[offset:offset+namesize-1].decode()
        offset = (offset+namesize+3) & ~3
        content = archive[offset:offset+size]
        offset = (offset+size+3) & ~3
        if name == "TRAILER!!!":
            break
        name = name.removeprefix("./")
        relative = Path(name)
        if relative.is_absolute() or ".." in relative.parts:
            raise ValueError("Unsafe RPM path")
        target = destination/relative
        if stat.S_ISDIR(mode):
            target.mkdir(parents=True, exist_ok=True)
        elif stat.S_ISREG(mode):
            target.parent.mkdir(parents=True, exist_ok=True)
            target.write_bytes(content)
        else:
            raise ValueError("Unexpected RPM entry type: "+name)
        target.chmod(stat.S_IMODE(mode))


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("base_rpm", type=Path)
    parser.add_argument("output", type=Path)
    parser.add_argument("--stable", action="store_true", help="Allow the stable release specified in the source spec")
    args = parser.parse_args()
    base = args.base_rpm.resolve(strict=True)
    output = args.output.resolve()
    output.mkdir(parents=True, exist_ok=True)
    if digest(base) != BASE_SHA256:
        raise ValueError("The base RPM does not match the reviewed 0.5.5 package")
    if subprocess.check_output(["git", "-C", str(ROOT), "status", "--porcelain"]).strip():
        raise ValueError("Commit the source before building")
    subprocess.run(["python3", str(ROOT/"tools/audit-provenance.py")], check=True)
    original_paths = subprocess.check_output(["git", "-C", str(ROOT), "ls-tree", "-r", "--name-only", BASE_COMMIT, "--", "src"]).decode().splitlines()
    current_paths = subprocess.check_output(["git", "-C", str(ROOT), "ls-files", "src"]).decode().splitlines()
    if original_paths != current_paths:
        raise ValueError("Native file set changed: use the full SDK build")
    for name in original_paths:
        original = subprocess.check_output(["git", "-C", str(ROOT), "show", BASE_COMMIT+":"+name])
        current = (ROOT/name).read_bytes()
        if current == original:
            continue
        if not current.endswith(original):
            raise ValueError("Native source changed: "+name)
        prefix = current[:-len(original)]
        if not re.fullmatch(rb"(?:/\*(?:[^*]|\*(?!/))*\*/\s*)+", prefix):
            raise ValueError("Native source change is not leading licence comments: "+name)
    commit = subprocess.check_output(["git", "-C", str(ROOT), "rev-parse", "HEAD"]).decode().strip()
    source_spec = (ROOT/"rpm/harbour-tubefish.spec").read_text()
    version = re.search(r"^Version:\s+(\S+)", source_spec, re.M)[1]
    release = re.search(r"^Release:\s+(\S+)", source_spec, re.M)[1]
    if "test" not in release and not args.stable:
        raise ValueError("Use --stable explicitly to build the stable source spec")

    with tempfile.TemporaryDirectory(prefix="tubefish-ui-trial-") as temporary:
        work = Path(temporary)
        stage = work/"stage"
        extract(base, stage)
        native = stage/"usr/bin/harbour-tubefish"
        native_digest = digest(native)
        if struct.unpack_from("<H", native.read_bytes(), 18)[0] != 183:
            raise ValueError("Base executable is not ARM64")
        app = stage/"usr/share/harbour-tubefish"
        for directory in ("qml", "python"):
            for path in (ROOT/directory).rglob("*"):
                if path.is_file() and "__pycache__" not in path.parts and path.suffix != ".pyc":
                    target = app/path.relative_to(ROOT)
                    target.parent.mkdir(parents=True, exist_ok=True)
                    shutil.copyfile(path, target)
                    target.chmod(0o644)
        for name in ("LICENSE", "NOTICE"):
            shutil.copyfile(ROOT/name, app/name)
        for directory in ("licenses",):
            shutil.copytree(ROOT/directory, app/directory, dirs_exist_ok=True)
        (app/"docs").mkdir(exist_ok=True)
        shutil.copyfile(ROOT/"docs/LICENSING-AUDIT.md", app/"docs/LICENSING-AUDIT.md")
        for name in ("UPSTREAM.json", "provenance.json"):
            shutil.copyfile(ROOT/name, app/name)
        for name in ("harbour-tubefish.desktop", "harbour-tubefish-links.desktop"):
            shutil.copyfile(ROOT/name, stage/"usr/share/applications"/name)
        for path in (ROOT/"packaging").glob("*.profile"):
            shutil.copyfile(path, stage/"etc/sailjail/permissions"/path.name)
        shutil.copyfile(ROOT/"tools/android-links.py", app/"tools/android-links.py")
        for size in (86, 108, 128, 172):
            shutil.copyfile(ROOT/f"icons/{size}x{size}/harbour-tubefish.png",
                            stage/f"usr/share/icons/hicolor/{size}x{size}/apps/harbour-tubefish.png")
        if digest(native) != native_digest:
            raise ValueError("Native executable changed")

        query = "[%{REQUIRENAME}|%{REQUIREFLAGS}|%{REQUIREVERSION}\\n]"
        raw = subprocess.check_output(["rpm", "--define", "_dbpath "+str(work/"rpmdb"),
                                       "-qp", "--queryformat", query, str(base)]).decode()
        requirements = []
        for line in raw.splitlines():
            name, flags, wanted = line.split("|", 2)
            if name.startswith(("rpmlib(", "config(")):
                continue
            bits = int(flags) & 14
            operator = {0:"", 2:"<", 4:">", 8:"=", 10:"<=", 12:">="}.get(bits)
            if operator is None or "\n" in name or "%" in name:
                raise ValueError("Unexpected dependency expression")
            expression = name+(" "+operator+" "+wanted if operator else "")
            requirements.append("Requires: "+expression)
        top = work/"rpmbuild"
        for directory in ("BUILD", "BUILDROOT", "RPMS", "SOURCES", "SPECS", "SRPMS", "tmp"):
            (top/directory).mkdir(parents=True)
        spec = top/"SPECS/runtime.spec"
        spec.write_text("\n".join([
            "Name: harbour-tubefish", "Version: "+version, "Release: "+release,
            "Summary: TubeFish native Sailfish OS video client", "License: GPLv3 and LGPLv2+ and CC-BY-3.0",
            "URL: https://github.com/newuser124531/tubefish",
            "Packager: newuser124531", "AutoReqProv: no",
            "%global debug_package %{nil}", "%global __os_install_post %{nil}",
            "%global _build_id_links none", "%global _buildhost localhost",
            "%global _binary_payload w9.gzdio", *sorted(set(requirements)),
            "%description", "Runtime rebuild with updated runtime files and the unchanged verified 0.5.5 ARM64 executable.",
            "%prep", "%build", "%install", "mkdir -p %{buildroot}",
            'cp -a "'+str(stage)+'/." "%{buildroot}/"',
            "%post", "/usr/bin/update-desktop-database /usr/share/applications || :",
            "%postun", "/usr/bin/update-desktop-database /usr/share/applications || :",
            "%files", "%defattr(-,root,root,-)", "/usr/bin/harbour-tubefish",
            "/usr/share/harbour-tubefish", "/usr/share/applications/harbour-tubefish.desktop",
            "/usr/share/applications/harbour-tubefish-links.desktop",
            "%config(noreplace) /etc/sailjail/permissions/harbour-tubefish.profile",
            "%config(noreplace) /etc/sailjail/permissions/harbour-tubefish-links.profile",
            "/usr/share/icons/hicolor/*/apps/harbour-tubefish.png", ""]))
        subprocess.run(["rpmbuild", "--target", "aarch64-linux", "--define", "_topdir "+str(top),
                        "--define", "_tmppath "+str(top/"tmp"),
                        "--define", "_dbpath "+str(work/"rpmdb"), "-bb", str(spec)], check=True)
        packages = list((top/"RPMS").rglob("*.rpm"))
        if len(packages) != 1:
            raise ValueError("Expected exactly one RPM")
        package = output/packages[0].name
        metadata = subprocess.check_output(["rpm", "--define", "_dbpath "+str(work/"rpmdb"),
            "-qp", "--queryformat", "%{NAME}|%{VERSION}|%{RELEASE}|%{ARCH}", str(packages[0])]).decode()
        if metadata != "harbour-tubefish|"+version+"|"+release+"|aarch64":
            raise ValueError("Unexpected package identity or architecture: "+metadata)
        shutil.copyfile(packages[0], package)
        audit = work/"audit"
        extract(package, audit)
        expected = {p.relative_to(stage).as_posix():digest(p) for p in stage.rglob("*") if p.is_file()}
        actual = {p.relative_to(audit).as_posix():digest(p) for p in audit.rglob("*") if p.is_file()}
        if expected != actual or digest(audit/"usr/bin/harbour-tubefish") != native_digest:
            raise ValueError("Built RPM differs from the reviewed staging files")
        (output/"BUILD-PROVENANCE.json").write_text(json.dumps({
            "source_commit":commit, "package":package.name, "sha256":digest(package),
            "base_rpm_sha256":BASE_SHA256, "native_executable_sha256":native_digest,
            "native_compilation":False, "scope":"QML, Python, launcher icons and notices; unchanged 0.5.5 native executable",
            "native_source_check":"Identical to base, allowing only prepended C/C++ licence comments",
            "files":actual,
        }, indent=2)+"\n")
        shutil.copyfile(spec, output/"runtime.spec")
        print("Verified runtime RPM:", package)


if __name__ == "__main__":
    main()

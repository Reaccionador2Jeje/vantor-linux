#!/usr/bin/env bash
# Build the architecture-independent Wayland protocol XML data package for Nyan.
set -Eeuo pipefail

OUT=${1:-build/nyan-wayland}
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
WORK="$ROOT/build/wayland-protocols-work"
OUT="$ROOT/$OUT"
VERSION=1.49
ARCHIVE="wayland-protocols-$VERSION.tar.xz"
URL="https://gitlab.freedesktop.org/wayland/wayland-protocols/-/releases/$VERSION/downloads/$ARCHIVE"
# SHA-256 pinned from the official upstream release asset. The upstream release
# tag is signed; the release archive itself has no detached checksum/signature.
SHA256=ec4c8f74942d6dff7ace8b4ce4764f0ef9ff618a935d974ea77edee2ad240b14

for tool in curl sha256sum python3 meson ninja tar; do
  command -v "$tool" >/dev/null || { echo "Missing build tool: $tool" >&2; exit 1; }
done
rm -rf "$WORK" "$OUT"
mkdir -p "$WORK/downloads" "$WORK/stage" "$OUT"
curl -f -L --retry 3 --retry-delay 2 "$URL" -o "$WORK/downloads/$ARCHIVE"
printf '%s  %s\n' "$SHA256" "$WORK/downloads/$ARCHIVE" | sha256sum -c -

# The repository's extractor rejects path traversal, duplicate unsafe entries,
# and special files before writing anything to the source tree.
python3 "$ROOT/tools/extract-source.py" "$WORK/downloads/$ARCHIVE" "$WORK/source"
SRC="$WORK/source"
test -f "$SRC/meson.build"
grep -Fq "version: '$VERSION'" "$SRC/meson.build"
test -s "$SRC/COPYING"

# wayland-protocols installs only XML/data and a pkg-config descriptor. Disable
# upstream's scanner/C-client tests: those require an existing Wayland runtime
# and would make this pure-data package depend on the host's ABI. The protocol
# XML itself is validated below, independently of host libraries.
export SOURCE_DATE_EPOCH=0
meson setup "$WORK/build" "$SRC" \
  --prefix=/usr \
  --libdir=lib \
  --datadir=share \
  --buildtype=release \
  -Dtests=false
ninja -C "$WORK/build"
DESTDIR="$WORK/stage" ninja -C "$WORK/build" install

mkdir -p "$WORK/stage/usr/share/licenses/wayland-protocols" \
         "$WORK/stage/usr/share/doc/wayland-protocols"
install -m 0644 "$SRC/COPYING" "$WORK/stage/usr/share/licenses/wayland-protocols/COPYING"
install -m 0644 "$SRC/README.md" "$WORK/stage/usr/share/doc/wayland-protocols/README.md"
cat > "$WORK/stage/usr/share/doc/wayland-protocols/VANTOR-BUILD" <<EOF
wayland-protocols $VERSION
Upstream release asset: $URL
Pinned release archive SHA-256: $SHA256
Upstream project license: MIT/Expat (see /usr/share/licenses/wayland-protocols/COPYING)
Payload: protocol XML definitions and wayland-protocols.pc; architecture-independent data only.
Build: Meson + Ninja; upstream tests disabled because they require host Wayland scanner/client/server libraries.
Validation: every installed protocol XML parsed; install manifest matched upstream stable/staging/unstable XML set.
This package is a protocol-data foundation only; it is not libwayland, a compositor, or a desktop session.
EOF

python3 - "$SRC" "$WORK/stage" <<'PY'
from pathlib import Path
import sys
import xml.etree.ElementTree as ET

source = Path(sys.argv[1])
stage = Path(sys.argv[2])
installed = stage / "usr/share/wayland-protocols"
expected = {
    path.relative_to(source).as_posix()
    for phase in ("stable", "staging", "unstable")
    for path in (source / phase).rglob("*.xml")
}
actual = {path.relative_to(installed).as_posix() for path in installed.rglob("*.xml")}
if not expected or expected != actual:
    raise SystemExit(f"protocol install manifest mismatch: expected {len(expected)}, got {len(actual)}")
for relative in sorted(actual):
    path = installed / relative
    root = ET.parse(path).getroot()
    if root.tag != "protocol":
        raise SystemExit(f"unexpected protocol root in {relative}: {root.tag}")
    if not root.get("name"):
        raise SystemExit(f"protocol has no name: {relative}")
for required in (
    installed / "stable/xdg-shell/xdg-shell.xml",
    installed / "stable/presentation-time/presentation-time.xml",
    stage / "usr/share/pkgconfig/wayland-protocols.pc",
    stage / "usr/share/licenses/wayland-protocols/COPYING",
):
    if not required.is_file() or required.stat().st_size == 0:
        raise SystemExit(f"missing required installed file: {required}")
print(f"Validated {len(actual)} installed stable/staging/unstable protocol XML files and package metadata")
PY

# No target code, symlinks, or executable payload is allowed in this data-only
# package. This is also the ABI-independence assertion before using arch=all.
python3 - "$WORK/stage" <<'PY'
from pathlib import Path
import sys
root = Path(sys.argv[1])
allowed = {".xml", ".pc", ".md", ".txt", ""}
for path in root.rglob("*"):
    if path.is_symlink():
        raise SystemExit(f"symlink in package payload: {path}")
    if path.is_file():
        if path.suffix not in allowed:
            raise SystemExit(f"unexpected non-data payload: {path}")
        if path.stat().st_mode & 0o111:
            raise SystemExit(f"unexpected executable payload: {path}")
PY

PACKAGE="$OUT/wayland-protocols-$VERSION-all.tar.gz"
tar --sort=name --mtime='UTC 1970-01-01' --owner=0 --group=0 --numeric-owner \
  -czf "$PACKAGE" -C "$WORK/stage" .
python3 - "$PACKAGE" <<'PY'
import sys
import tarfile
from pathlib import PurePosixPath

archive = sys.argv[1]
with tarfile.open(archive, "r:gz") as bundle:
    seen = set()
    for member in bundle.getmembers():
        path = PurePosixPath(member.name)
        if path.is_absolute() or "\\" in member.name or ".." in path.parts:
            raise SystemExit(f"unsafe archive path: {member.name!r}")
        normalized = tuple(part for part in path.parts if part not in ("", "."))
        if normalized in seen:
            raise SystemExit(f"duplicate archive path: {member.name!r}")
        seen.add(normalized)
        if not (member.isdir() or member.isreg()):
            raise SystemExit(f"unsupported package archive entry: {member.name!r}")
print(f"Verified {len(seen)} safe regular-file/directory archive entries")
PY
sha256sum "$PACKAGE"
echo "Built and verified architecture-independent wayland-protocols $VERSION package: $PACKAGE"

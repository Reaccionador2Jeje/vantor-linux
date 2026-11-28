#!/usr/bin/env bash
# Build architecture-independent X.Org protocol headers for VANTOR Nyan.
set -Eeuo pipefail

ARCH=${1:-all}
OUT=${2:-build/nyan-desktop}
[[ "$ARCH" == all ]] || { echo "xorgproto is header/data-only; package architecture must be all" >&2; exit 2; }
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
WORK="$ROOT/build/xorgproto-work"
OUT="$ROOT/$OUT"
VERSION=2026.1
ARCHIVE="xorgproto-$VERSION.tar.xz"
URL="https://xorg.freedesktop.org/releases/individual/proto/$ARCHIVE"
SHA256=f9bfe4a9ed8c8ab9d2a3b0d49797f046052dadd06b7a8b45dbffaffb137e8290

for tool in curl sha256sum tar meson ninja gcc python3 gzip; do
  command -v "$tool" >/dev/null || { echo "Missing build tool: $tool" >&2; exit 1; }
done
rm -rf "$WORK" "$OUT/xorgproto-$VERSION-all.tar.gz"
mkdir -p "$WORK/downloads" "$WORK/source" "$WORK/stage" "$OUT"
curl -fL --retry 3 --retry-delay 2 "$URL" -o "$WORK/downloads/$ARCHIVE"
printf '%s  %s\n' "$SHA256" "$WORK/downloads/$ARCHIVE" | sha256sum -c -
tar -xJf "$WORK/downloads/$ARCHIVE" -C "$WORK/source"
SRC="$WORK/source/xorgproto-$VERSION"
test -f "$SRC/meson.build"
grep -q "version : '$VERSION'" "$SRC/meson.build"

# xorgproto installs only protocol headers and pkg-config data; no target
# compiler/CPU ABI is involved. Build/test on the CI host, publish as `all`.
export SOURCE_DATE_EPOCH=0
meson setup "$WORK/build" "$SRC" --prefix=/usr --buildtype=release -Dlegacy=false
ninja -C "$WORK/build"
ninja -C "$WORK/build" test
DESTDIR="$WORK/stage" ninja -C "$WORK/build" install

for path in \
  usr/include/X11/Xproto.h \
  usr/include/X11/extensions/randr.h \
  usr/include/X11/extensions/XI2.h \
  usr/share/pkgconfig/xproto.pc \
  usr/share/pkgconfig/randrproto.pc; do
  test -s "$WORK/stage/$path" || { echo "Missing expected xorgproto install file: $path" >&2; exit 1; }
done
# Prove the staged payload contains no executable or target-specific binary.
python3 - "$WORK/stage" <<'PY'
from pathlib import Path
import sys
root = Path(sys.argv[1])
files = [p for p in root.rglob('*') if p.is_file()]
if not files:
    raise SystemExit('empty xorgproto install tree')
for path in files:
    with path.open('rb') as f:
        if f.read(4) == b'\x7fELF':
            raise SystemExit(f'Unexpected ELF payload: {path}')
PY
mkdir -p "$WORK/stage/usr/share/doc/xorgproto"
cat > "$WORK/stage/usr/share/doc/xorgproto/VANTOR-BUILD" <<EOF
xorgproto $VERSION
Upstream source: $URL
Upstream source SHA-256: $SHA256
Package architecture: all (architecture-independent headers and pkg-config metadata)
Build: Meson + Ninja, source build, legacy protocol metadata disabled
Scope: X.Org protocol headers and pkg-config metadata for subsequent X11 builds.
No compiled binaries, X server, libraries, or desktop session are included.
EOF
# Normalize archive metadata and gzip timestamp for repeatable archive bytes.
tar --sort=name --mtime='UTC 1970-01-01' --owner=0 --group=0 --numeric-owner \
  -cf - -C "$WORK/stage" . | gzip -n > "$OUT/xorgproto-$VERSION-all.tar.gz"
tar -tzf "$OUT/xorgproto-$VERSION-all.tar.gz" >/dev/null
sha256sum "$OUT/xorgproto-$VERSION-all.tar.gz"
echo "Built, tested, and packaged architecture-independent xorgproto $VERSION"

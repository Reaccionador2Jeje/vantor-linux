#!/usr/bin/env bash
# Build the pinned X.Org protocol headers and pkg-config metadata from upstream.
set -Eeuo pipefail

ARCH=${1:-x86_64}
OUT=${2:-build/nyan-desktop}
[[ "$ARCH" == x86_64 ]] || { echo "Only x86_64 is supported by this first milestone" >&2; exit 2; }
[[ "$(uname -m)" == x86_64 ]] || { echo "Build must run on an x86_64 host" >&2; exit 2; }

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
WORK="$ROOT/build/xorgproto-work-$ARCH"
OUT="$ROOT/$OUT"
VERSION=2026.1
ARCHIVE="xorgproto-$VERSION.tar.xz"
URL="https://xorg.freedesktop.org/releases/individual/proto/$ARCHIVE"
SHA256=f9bfe4a9ed8c8ab9d2a3b0d49797f046052dadd06b7a8b45dbffaffb137e8290

for tool in curl sha256sum tar meson ninja gcc; do
  command -v "$tool" >/dev/null || { echo "Missing build tool: $tool" >&2; exit 1; }
done
rm -rf "$WORK" "$OUT/xorgproto-$VERSION-$ARCH.tar.gz"
mkdir -p "$WORK/downloads" "$WORK/source" "$WORK/stage" "$OUT"
curl -fL --retry 3 --retry-delay 2 "$URL" -o "$WORK/downloads/$ARCHIVE"
printf '%s  %s\n' "$SHA256" "$WORK/downloads/$ARCHIVE" | sha256sum -c -
tar -xJf "$WORK/downloads/$ARCHIVE" -C "$WORK/source"
SRC="$WORK/source/xorgproto-$VERSION"
test -f "$SRC/meson.build"

export SOURCE_DATE_EPOCH=0
meson setup "$WORK/build" "$SRC" \
  --prefix=/usr/local \
  --buildtype=release \
  -Dlegacy=false
ninja -C "$WORK/build"
ninja -C "$WORK/build" test
DESTDIR="$WORK/stage" ninja -C "$WORK/build" install

# This is a development foundation, not a runnable desktop: ensure the key
# X11 protocol headers and pkg-config interface are actually in the payload.
for path in \
  usr/local/include/X11/Xproto.h \
  usr/local/include/X11/extensions/randr.h \
  usr/local/include/X11/extensions/XI2.h \
  usr/local/share/pkgconfig/xproto.pc \
  usr/local/share/pkgconfig/randrproto.pc; do
  test -s "$WORK/stage/$path" || { echo "Missing expected xorgproto install file: $path" >&2; exit 1; }
done
grep -q "version : '$VERSION'" "$SRC/meson.build"
mkdir -p "$WORK/stage/usr/local/share/doc/xorgproto"
cat > "$WORK/stage/usr/local/share/doc/xorgproto/VANTOR-BUILD" <<EOF
xorgproto $VERSION
Upstream source: $URL
Upstream source SHA-256: $SHA256
Target package architecture: $ARCH
Build: Meson + Ninja, source build, legacy protocol metadata disabled
Scope: X.Org protocol headers and pkg-config metadata for subsequent X11 builds.
This package is a development foundation; it is not an X server or desktop session.
EOF

tar --sort=name --mtime='UTC 1970-01-01' --owner=0 --group=0 --numeric-owner \
  -czf "$OUT/xorgproto-$VERSION-$ARCH.tar.gz" -C "$WORK/stage" .
tar -tzf "$OUT/xorgproto-$VERSION-$ARCH.tar.gz" >/dev/null
sha256sum "$OUT/xorgproto-$VERSION-$ARCH.tar.gz"
echo "Built, tested, and packaged xorgproto $VERSION for $ARCH"

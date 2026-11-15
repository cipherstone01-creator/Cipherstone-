#!/usr/bin/env bash
# Cipherst0ne (Pty) Ltd - reproducible .deb build for CipherScan 0.1
# Usage: bash packaging/build-deb.sh
# Honours CARGO_TARGET_DIR so it works in CI and locally alike.
# The finished package is copied to ./debian-out/ for predictable CI upload.
set -euo pipefail
cd "$(dirname "$0")/.."

VERSION=0.1.0
TARGET_DIR="${CARGO_TARGET_DIR:-target}"

cargo build --release --locked

STAGE="$(mktemp -d)"
trap 'rm -rf "$STAGE"' EXIT
PKG="$STAGE/cipherscan_${VERSION}_amd64"
mkdir -p "$PKG/DEBIAN" "$PKG/usr/bin" "$PKG/usr/share/doc/cipherscan"

cp packaging/deb/DEBIAN/control "$PKG/DEBIAN/control"
cp packaging/deb/DEBIAN/postinst "$PKG/DEBIAN/postinst"
chmod 755 "$PKG/DEBIAN/postinst"
cp packaging/deb/copyright "$PKG/usr/share/doc/cipherscan/copyright"
cp README.md "$PKG/usr/share/doc/cipherscan/README.md"
cp "$TARGET_DIR/release/cipherscan" "$PKG/usr/bin/cipherscan"
chmod 755 "$PKG/usr/bin/cipherscan"

mkdir -p debian-out
dpkg-deb --build --root-owner-group "$PKG" "debian-out/cipherscan_${VERSION}_amd64.deb"
echo "built: debian-out/cipherscan_${VERSION}_amd64.deb"

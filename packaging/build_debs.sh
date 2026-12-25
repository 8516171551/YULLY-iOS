#!/usr/bin/env bash
set -euo pipefail

dylib="$1"
out="$2"
version="0.1.0"
mkdir -p "$out"

ldid -S "$dylib"

for kind in rootful rootless; do
    stage="$(mktemp -d)"
    if [ "$kind" = "rootless" ]; then
        libdir="$stage/var/jb/Library/MobileSubstrate/DynamicLibraries"
    else
        libdir="$stage/Library/MobileSubstrate/DynamicLibraries"
    fi
    mkdir -p "$libdir" "$stage/DEBIAN"
    cp "$dylib" "$libdir/YULLY.dylib"
    cp packaging/YULLY.plist "$libdir/YULLY.plist"
    cat > "$stage/DEBIAN/control" <<EOF
Package: com.yully.ios
Name: YULLY iOS
Version: $version
Architecture: iphoneos-arm64
Author: YULLY
Maintainer: YULLY <yully@users.noreply.github.com>
Section: Tweaks
Depends: firmware (>= 15.0)
Description: YULLY iOS executor for Roblox
 Build-verification package. DobbyHook and AI features are disabled.
EOF
    dpkg-deb --build --root-owner-group "$stage" "$out/YULLY-iOS-$version-$kind.deb" >/dev/null
    rm -rf "$stage"
done

(cd "$out" && sha256sum "YULLY-iOS-$version-rootful.deb" "YULLY-iOS-$version-rootless.deb" libmylibrary.dylib > SHA256SUMS)

#!/usr/bin/env bash
set -euo pipefail
umask 022

cd "$(dirname "$0")/.."
mode="${1:-all}"
case "$mode" in
    web|all) ;;
    *) echo "Usage: $0 [web|all]" >&2; exit 2 ;;
esac

version=$(sed -nE 's/^config\/version="([0-9]+\.[0-9]+\.[0-9]+)"$/\1/p' project.godot)
test -n "$version"
build_dir=$(mktemp -d)
trap 'rm -rf -- "$build_dir"' EXIT
mkdir -p dist/release dist/web "$build_dir"/{web,linux,windows}
touch dist/.gdignore
release_dir="$PWD/dist/release"
prefix="Kolpamania-v$version"
godot_bin="${GODOT_BIN:-godot}"

export_game() {
    local preset="$1" target="$2"
    local log="$build_dir/export-$preset.log"
    if ! "$godot_bin" --headless --path . --export-release "$preset" "$target" >"$log" 2>&1 ||
       ! test -s "$target" || grep -q '^SCRIPT ERROR:' "$log"; then
        cat "$log" >&2
        return 1
    fi
    echo "Exported $preset"
}

compose_notices() {
    cp LICENSE "$1/LICENSE"
    cat packaging/THIRD-PARTY.txt assets/Godot-LICENSE.txt         assets/Godot-COPYRIGHT.txt assets/OpenSans-LICENSE.txt assets/DejaVu-LICENSE.txt > "$1/THIRD-PARTY.txt"
}

"$godot_bin" --headless --editor --path . --import --quit >"$build_dir/import.log" 2>&1 || {
    cat "$build_dir/import.log" >&2
    exit 1
}
"$godot_bin" --headless --path . --script tests/test_game.gd

export_game Web "$build_dir/web/index.html"
compose_notices "$build_dir/web"
python3 packaging/prepare-web.py "$build_dir/web"
cp -r "$build_dir/web/." dist/web/
(cd "$build_dir/web" && zip -q -r "$release_dir/$prefix-web.zip" .)

assets=("$prefix-web.zip")
if [[ "$mode" == all ]]; then
    : "${APPIMAGETOOL:?Set APPIMAGETOOL to the appimagetool executable}"
    : "${APPIMAGE_RUNTIME:?Set APPIMAGE_RUNTIME to the x86_64 AppImage runtime}"
    : "${ANDROID_BUILD_TOOLS:?Set ANDROID_BUILD_TOOLS to the SDK build-tools directory}"
    : "${GODOT_ANDROID_KEYSTORE_RELEASE_PATH:?Set the Android release keystore path}"
    : "${GODOT_ANDROID_KEYSTORE_RELEASE_USER:?Set the Android release key alias}"
    : "${GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD:?Set the Android release key password}"

    export_game Linux "$build_dir/linux/Kolpamania.x86_64"
    export_game Windows "$build_dir/windows/Kolpamania.exe"
    export_game Android "$build_dir/Kolpamania.apk"
    "$ANDROID_BUILD_TOOLS/apksigner" verify "$build_dir/Kolpamania.apk"
    install -m 644 "$build_dir/Kolpamania.apk" "$release_dir/$prefix-android.apk"

    compose_notices "$build_dir/linux"
    compose_notices "$build_dir/windows"
    install -m 644 assets/icon.ico "$build_dir/windows/Kolpamania.ico"
    (cd "$build_dir/windows" && zip -q -r "$release_dir/$prefix-windows-x64-portable.zip" .)
    "${MAKENSIS:-makensis}" -V2 -INPUTCHARSET UTF8 \
        "-DOUTPUT=$release_dir/$prefix-windows-x64-setup.exe" \
        "-DSOURCE=$build_dir/windows" "-DICON=$PWD/assets/icon.ico" \
        "-DVERSION=$version" packaging/windows.nsi
    tar -czf "$release_dir/$prefix-linux-x64.tar.gz" -C "$build_dir" --transform "s,^linux,$prefix-linux-x64," linux

    app_dir="$build_dir/Kolpamania.AppDir"
    install -Dm755 packaging/AppRun "$app_dir/AppRun"
    install -Dm755 "$build_dir/linux/Kolpamania.x86_64" "$app_dir/usr/bin/Kolpamania.x86_64"
    install -Dm644 "$build_dir/linux/Kolpamania.pck" "$app_dir/usr/bin/Kolpamania.pck"
    install -Dm644 packaging/kolpamania.desktop "$app_dir/kolpamania.desktop"
    install -Dm644 assets/icon.png "$app_dir/kolpamania.png"
    install -Dm644 assets/icon.png "$app_dir/.DirIcon"
    compose_notices "$app_dir"
    ARCH=x86_64 APPIMAGE_EXTRACT_AND_RUN=1 "$APPIMAGETOOL" --no-appstream \
        --runtime-file "$APPIMAGE_RUNTIME" --mksquashfs-opt '-processors' --mksquashfs-opt '2' \
        "$app_dir" "$release_dir/$prefix-linux-x64.AppImage"

    assets+=("$prefix-android.apk" "$prefix-windows-x64-portable.zip"
             "$prefix-windows-x64-setup.exe" "$prefix-linux-x64.tar.gz" "$prefix-linux-x64.AppImage")
fi

(cd "$release_dir" && sha256sum "${assets[@]}" > SHA256SUMS && sha256sum --check SHA256SUMS)

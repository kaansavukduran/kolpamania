#!/usr/bin/env bash
set -euo pipefail

version=4.7.2
base="https://github.com/godotengine/godot-builds/releases/download/$version-stable"
godot_bin="$HOME/.local/bin/godot"
templates="${XDG_DATA_HOME:-$HOME/.local/share}/godot/export_templates/$version.stable"
temp_dir="$(mktemp -d)"
trap 'rm -rf -- "$temp_dir"' EXIT

download() {
    local filename="$1" digest="$2"
    curl --fail --location --silent --show-error --retry 3 "$base/$filename" -o "$temp_dir/$filename"
    printf '%s  %s\n' "$digest" "$temp_dir/$filename" | sha256sum --check -
}

if ! test -x "$godot_bin"; then
    engine="Godot_v$version-stable_linux.x86_64"
    download "$engine.zip" cadd3204e728a35d3f13adb7fd0d7902636b79f6b95c40c265eb73b6c35329e4
    unzip -oq "$temp_dir/$engine.zip" -d "$temp_dir"
    install -Dm755 "$temp_dir/$engine" "$godot_bin"
fi

if ! test -s "$templates/android_release.apk" ||
   ! test -s "$templates/linux_release.x86_64" ||
   ! test -s "$templates/windows_release_x86_64.exe" ||
   ! test -s "$templates/web_nothreads_release.zip"; then
    bundle="Godot_v$version-stable_export_templates.tpz"
    download "$bundle" f298490b8d44d934be425a5a65a51bf15f422428b229a06a6e11d9ffea248011
    mkdir -p "$templates"
    unzip -jo "$temp_dir/$bundle" 'templates/android_release.apk' 'templates/android_debug.apk' \
        'templates/linux_release.x86_64' 'templates/windows_release_x86_64*.exe' \
        'templates/web_nothreads_release.zip' 'templates/version.txt' -d "$templates"
fi

case "$("$godot_bin" --version)" in
    "$version".stable.*) ;;
    *) echo "Unexpected Godot version" >&2; exit 1 ;;
esac

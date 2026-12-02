#!/usr/bin/env bash
set -euo pipefail

: "${ANDROID_HOME:?Set ANDROID_HOME to the Android SDK directory}"
java_sdk="${JAVA_HOME_17_X64:-${JAVA_HOME:-}}"
: "${java_sdk:?Set JAVA_HOME to a Java JDK}"
config_dir="${XDG_CONFIG_HOME:-$HOME/.config}/godot"
settings="$config_dir/editor_settings-4.7.tres"
mkdir -p "$config_dir"

python3 - "$settings" "$ANDROID_HOME" "$java_sdk" <<'PY'
from pathlib import Path
import json
import sys

settings = Path(sys.argv[1])
keys = {
    "export/android/android_sdk_path": sys.argv[2],
    "export/android/java_sdk_path": sys.argv[3],
}
if settings.exists():
    lines = settings.read_text(encoding="utf-8").splitlines()
    lines = [line for line in lines if line.split(" = ", 1)[0] not in keys]
else:
    lines = ['[gd_resource type="EditorSettings" format=3]', "", "[resource]"]
lines.extend(f"{key} = {json.dumps(value)}" for key, value in keys.items())
settings.write_text("\n".join(lines) + "\n", encoding="utf-8")
PY

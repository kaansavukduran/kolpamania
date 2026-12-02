"""Replace the Godot PWA worker with a complete cache of this exact export."""

from hashlib import sha256
import json
from pathlib import Path
import sys

output = Path(sys.argv[1])
worker = output / "index.service.worker.js"
template = Path(__file__).with_name("service-worker.js").read_text(encoding="utf-8")
build = sha256(template.encode())
files = sorted(path for path in output.iterdir() if path.is_file() and path != worker)
for path in files:
    build.update(path.name.encode() + b"\0")
    with path.open("rb") as source:
        for chunk in iter(lambda: source.read(1024 * 1024), b""):
            build.update(chunk)

worker.write_text(
    template.replace("__BUILD_HASH__", build.hexdigest()[:24]).replace(
        "__BUILD_FILES__", json.dumps([path.name for path in files])
    ),
    encoding="utf-8",
)

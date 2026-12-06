#!/bin/bash
# Installs Kokoro-82M (ONNX build) into a private venv and downloads its weights once.
# usage: setup_tts.sh [dir]   (default ~/.cache/onboarding-video/tts)
set -euo pipefail
DIR="${1:-$HOME/.cache/onboarding-video/tts}"
REL=https://github.com/thewh1teagle/kokoro-onnx/releases/download/model-files-v1.0
mkdir -p "$DIR" && cd "$DIR"
[ -x venv/bin/python ] || python3 -m venv venv
venv/bin/python -c "import kokoro_onnx, soundfile" 2>/dev/null || venv/bin/pip -q install kokoro-onnx soundfile
[ -s kokoro-v1.0.onnx ] || curl -fsSL -o kokoro-v1.0.onnx "$REL/kokoro-v1.0.onnx"
[ -s voices-v1.0.bin ] || curl -fsSL -o voices-v1.0.bin "$REL/voices-v1.0.bin"
venv/bin/python - <<EOF
from kokoro_onnx import Kokoro
wav, sr = Kokoro("$DIR/kokoro-v1.0.onnx", "$DIR/voices-v1.0.bin").create("Ready.", voice="af_heart", lang="en-us")
assert len(wav) > 0 and sr == 24000
print("kokoro ok: $DIR/venv/bin/python")
EOF

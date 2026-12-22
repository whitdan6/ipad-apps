#!/bin/bash
# Create or refresh the custom `ipad9-coder` Ollama model from app-creator/Modelfile.ipad9-coder.
set -euo pipefail

CREATOR_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
MODELFILE="${MODELFILE:-$CREATOR_ROOT/Modelfile.ipad9-coder}"

OLLAMA="${OLLAMA:-$(command -v ollama 2>/dev/null || echo "$HOME/.local/bin/ollama")}"
if [ ! -x "$OLLAMA" ]; then
  echo "ERROR: ollama binary not found. Install Ollama or set OLLAMA=/path/to/ollama." >&2
  exit 1
fi
if [ ! -f "$MODELFILE" ]; then
  echo "ERROR: Modelfile not found at $MODELFILE" >&2
  exit 1
fi

echo "Building Ollama model 'ipad9-coder' from $MODELFILE..."
"$OLLAMA" create ipad9-coder -f "$MODELFILE"
echo "OK: 'ipad9-coder' is ready. Test with:"
echo "  \"$OLLAMA\" list"

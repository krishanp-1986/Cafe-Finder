#!/bin/sh

set -euo pipefail

SCRIPT_DIR="$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)"

mkdir -p "$HOME/Library/org.swift.swiftpm/security"
cp "$SCRIPT_DIR/macros.json" "$HOME/Library/org.swift.swiftpm/security/macros.json"

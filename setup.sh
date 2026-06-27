#!/bin/sh

set -euo pipefail

ROOT_DIR="$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)"
exec "$ROOT_DIR/ci_scripts/ci_post_clone.sh"

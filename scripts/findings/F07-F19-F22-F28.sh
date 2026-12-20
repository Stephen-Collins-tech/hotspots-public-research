#!/usr/bin/env bash
# hotspots train was removed in v6.0.0 (see docs/findings/F305-F310-F311-F313-trained-ranker-removed.md).
# This confirms the removal against the public hotspots-cli source rather than running anything,
# since there's no live feature left to exercise.
set -euo pipefail
REPO_PATH="${1:?Usage: F07-F19-F22-F28.sh <path-to-a-local-clone-of-hotspots>}"

MAIN_RS="$REPO_PATH/hotspots-cli/src/main.rs"
if [[ ! -f "$MAIN_RS" ]]; then
  echo "Expected to find hotspots-cli/src/main.rs under $REPO_PATH — point this at a clone of Stephen-Collins-tech/hotspots." >&2
  exit 1
fi

echo "== Commands enum (only Analyze and Diff remain) =="
sed -n '/^enum Commands/,/^}/p' "$MAIN_RS"

#!/usr/bin/env bash

set -euo pipefail

# Project directories
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PYTHIA="$ROOT/external/pythia8318"

# Runtime environment
export PYTHIA8DATA="$PYTHIA/share/Pythia8/xmldoc"
export DYLD_LIBRARY_PATH="$PYTHIA/lib:${DYLD_LIBRARY_PATH:-}"

# Simulation files
INPUT="$ROOT/powheg-run/pwgevents.lhe"
CONFIG="$ROOT/configs/pythia_settings_w_debugging.cmnd"
OUTPUT="$ROOT/data/test.hepmc"
LOG="$ROOT/test.log"

# Run simulation
"$ROOT/build/test" "$INPUT" "$CONFIG" "$OUTPUT" > "$LOG" 2>&1
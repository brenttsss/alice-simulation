#!/usr/bin/env bash

set -euo pipefail

# Project directories
PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PYTHIA="$PROJECT_ROOT/external/pythia8318"

# Runtime environment
export PYTHIA8DATA="$PYTHIA/share/Pythia8/xmldoc"
export DYLD_LIBRARY_PATH="$PYTHIA/lib:${DYLD_LIBRARY_PATH:-}"

# Simulation files
CONFIG="$PROJECT_ROOT/configs/W/pythia_settings_w_LOPS_debugging.cmnd"
OUTPUT="$PROJECT_ROOT/data/test.hepmc"
LOG="$PROJECT_ROOT/test_wplus_LOPS_no_earlyResDec.log"

# Run simulation
"$PROJECT_ROOT/build/W/LOPS/Wplus" "$CONFIG" "$OUTPUT" 2>&1 | tee "$LOG"
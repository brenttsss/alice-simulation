#!/usr/bin/env bash
set -euo pipefail

# Navigate to project root
cd "$(dirname "$0")/.."

# Check that N was provided
if [[ $# -ne 1 ]]; then
    echo "Usage: $0 <number_of_events>"
    exit 1
fi

N="$1"

# Validate N (postive integer)
if [[ ! "$N" =~ ^[0-9]+$ ]] || [[ "$N" =~ ^0+$ ]]; then
    echo "Error: N must be a positive integer"
    exit 1
fi

EXECUTABLE="$PWD/build/generate_w_LO_NLO"
CONFIG_FILE="$PWD/configs/puthia_settings.cmnd"

INPUT_FILE="/Users/brentonsuriah/alice-simulation/data/lhe/w_plus/w_muon_pwgevents_51274.lhe"

case "$INPUTFILE"

# Check if the LHE directory contains plus or minus W-boson events and set output directory accordingly
OUTPUT_DIR="$PWD/data/w_plus_muon.hepmc" 
OUTPUT_FILE="$PWD/data/w_plus_muon.hepmc"

# Check required files
if [[ ! -f "$INPUT_FILE" ]]; then
    echo "Error: .lhe not found"
    exit 1
fi

if [[ ! -x "$EXECUTABLE" ]]; then
    echo "Error: generate_w_LO_NLO not found or not executable"
    exit 1
fi

echo "STARTING"

./generate_w_LO_NLO INPUT_FILE OUTPUT_FILE 10000

echo "STOPPING"

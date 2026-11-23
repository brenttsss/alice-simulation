#!/usr/bin/env bash
set -euo pipefail

# Navigate to project root
cd "$(dirname "$0")/.."

SOURCE="$PWD/external/POWHEG-BOX/W/pwhg_main"
DEST="$PWD/powheg-run"

if [[ -f "$SOURCE" ]]; then
    mkdir -p "$DEST/"
    cp "$SOURCE" "$DEST/"
    echo "Successfully copied pwhg_main to $DEST"
else
    echo "Error: pwhg_main does not exist at $SOURCE"
    exit 1
fi

# Check that N was provided
if [[ $# -ne 2 ]]; then
    echo "Usage: $0 <number_of_events> <plus|minus>"
    exit 1
fi

N="$1"
CHARGE="$2"

# Validate N (postive integer)
if [[ ! "$N" =~ ^[0-9]+$ ]] || [[ "$N" =~ ^0+$ ]]; then
    echo "Error: N must be a positive integer"
    exit 1
fi

# Select W-boson charge
case "$CHARGE" in
    plus) 
        PDG_ID=24
        OUTPUT_DIR="$PWD/data/lhe/w_plus"
        ;;
    minus)
        PDG_ID=-24
        OUTPUT_DIR="$PWD/data/lhe/w_minus"
        ;;
    *)
        echo "Error: Charge must be 'plus' or 'minus'"
        exit 1
        ;;
esac

# POWHEG working directory
POWHEG_DIR="$PWD/powheg-run"
INPUT_FILE="$POWHEG_DIR/powheg.input"
EXECUTABLE="$POWHEG_DIR/pwhg_main"

# Check required files
if [[ ! -f "$INPUT_FILE" ]]; then
    echo "Error: powheg.input not found"
    exit 1
fi

if [[ ! -x "$EXECUTABLE" ]]; then
    echo "Error: pwhg_main not found or not executable"
    exit 1
fi

# Verify configuration parameters exist
for PARAM in numevts idvecbos; do
    if ! grep -Eq "^[[:space:]]*$PARAM[[:space:]]+" "$INPUT_FILE"; then
        echo "Error: $PARAM not found in powheg.input"
        exit 1
    fi
done

# Backup configuration
cp "$INPUT_FILE" "$INPUT_FILE.bak"

# Update numevts in powheg.input
sed -E \
    -e "s/^([[:space:]]*numevts[[:space:]]+)[0-9]+/\1$N/" \
    -e "s/^([[:space:]]*idvecbos[[:space:]]+)[^[:space:]]+/\1$PDG_ID/" \
    "$INPUT_FILE" > "$INPUT_FILE.tmp"

mv "$INPUT_FILE.tmp" "$INPUT_FILE"

echo "Updated numevts to $N"
echo "Updated charge to $CHARGE"

# Delete old LHE fles from the POWHEG working directory
shopt -s nullglob
OLD_FILES=("$POWHEG_DIR"/*.lhe)

if (( ${#OLD_FILES[@]} > 0 )); then
    rm -- "${OLD_FILES[@]}"
    echo "Deleted exisitng LHE files"
fi

# Execute POWHEG
cd "$POWHEG_DIR"

echo "Stating POWHEG simulation for $N events"

./pwhg_main

echo "POWHEG simulation finisihed"

# Find newly generated LHE files
LHE_FILES=("$POWHEG_DIR"/*.lhe)

if (( ${#LHE_FILES[@]} != 1 )); then
    echo "Error: Expected one new LHE file"
    echo "Found: ${#LHE_FILES[@]}"
    exit 1
fi

# Create output directory
mkdir -p "$OUTPUT_DIR"

# Unique output filename
TIMESTAMP="$(date +%Y%m%d_%H%M%S)"
OUTPUT_FILE="$OUTPUT_DIR/w_muon_pwgevents_$$.lhe"

# Move generated file
mv "${LHE_FILES[0]}" "$OUTPUT_FILE"

echo "Saved LHE file to:"
echo "$OUTPUT_FILE"
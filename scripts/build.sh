#!/usr/bin/env bash
set -euo pipefail

# Navigate to the project root
cd "$(dirname "$0")/.."

# Select source file (default: generate_w_LO.cc)
SOURCE_FILE="${1:-generate_w_LO.cc}"
# Check that the source file exists
if [[ ! -f "src/$SOURCE_FILE" ]]; then
    echo "Error: src/$SOURCE_FILE does not exist"
    exit 1
fi

# Output executable name (remove .cc extension) 
OUTPUT_NAME="${SOURCE_FILE%.cc}"

# HepMC3 paths
HEPMC_HOME="/opt/homebrew"
HEPMC_LIB="/opt/homebrew/lib"

if [[ ! -d "$HEPMC_LIB" ]]; then
    HEPMC_LIB="$HEPMC_HOME/lib64"
fi

# Create build directory
mkdir -p build

clang++ -std=c++17 -O2 \
    "src/$SOURCE_FILE" \
    $(/opt/homebrew/bin/pythia8-config --cxxflags) \
    $(/opt/homebrew/bin/pythia8-config --libs) \
    -I"$HEPMC_HOME/include" \
    -L"$HEPMC_LIB" \
    -lHepMC3 \
    -Wl,-rpath,"$HEPMC_LIB" \
    -o "build/$OUTPUT_NAME"

echo "Build complete: build/$OUTPUT_NAME"
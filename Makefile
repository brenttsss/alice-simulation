# ALICE Simulation Makefile (TEST ONLY)

.DEFAULT_GOAL := all

# Project directories
ROOT		:= $(CURDIR)
SRC			:= $(ROOT)/src
BUILD		:= $(ROOT)/build
EXTERNAL	:= $(ROOT)/external

# Local dependencies
PYTHIA		:= $(EXTERNAL)/pythia8318
PYTHIA_SRC	:= $(PYTHIA)
PYTHIA_CFG	:= $(PYTHIA)/bin/pythia8-config

# Compiler settings
CXX			:= g++
CXXFLAGS	:= -std=c++17 -O2 -Wall -Wextra

# PYTHI compilation and linking flags
PYTHIA_FLAGS	:= $(shell $(PYTHIA_CFG) --cxxflags --libs --hepmc3)

# Environment variables
export PYTHIA8 := $(PYTHIA)
export PYTHIA8DATA := $(PYTHIA)/share/Pythia8/xmldoc

# Targets
.PHONY: all test clean

# Default target
all: test

# Compile test program
test: $(BUILD)/test

$(BUILD)/test: $(SRC)/test.cc Makefile | $(BUILD) 
	$(CXX) $(CXXFLAGS) $< $(PYTHIA_FLAGS) -o $@

# Create build directory
$(BUILD):
	mkdir -p $(BUILD)

# Remove compiled test executable
clean:
	rm -f $(BUILD)/test
# ALICE Simulation Makefile

.DEFAULT_GOAL := all

# Remove a failed target if its file was modified during the unsuccessful build
.DELETE_ON_ERROR:

# Shell settings

# Uses bash for recipe execution
SHELL       := /bin/bash

# Ensures compilation failures are not masked by tee
.SHELLFLAGS := -o pipefail -c

# Project directories
ROOT        := $(CURDIR)
SRC         := $(ROOT)/src
BUILD       := $(ROOT)/build
INCLUDE     := $(ROOT)/include
EXTERNAL    := $(ROOT)/external

# Local dependencies
PYTHIA      := $(EXTERNAL)/pythia8318
PYTHIA_CFG  := $(PYTHIA)/bin/pythia8-config

# Compiler settings
CXX         := g++
CXXFLAGS    := -std=c++17 -O2 -Wall -Wextra
CPPFLAGS    := -I$(INCLUDE)

# PYTHIA compilation and linking flags
PYTHIA_FLAGS := $(shell $(PYTHIA_CFG) --cxxflags --libs --hepmc3)

# Environment variables
export PYTHIA8     := $(PYTHIA)
export PYTHIA8DATA := $(PYTHIA)/share/Pythia8/xmldoc

# Recursively discover all source files
SOURCES := $(shell find $(SRC) -type f -name '*.cc' | sort)

# Generate corresponding executable paths
TARGETS  := $(patsubst $(SRC)/%.cc,$(BUILD)/%,$(SOURCES))
PROGRAMS := $(patsubst $(BUILD)/%,%,$(TARGETS))
DEPS     := $(addsuffix .d,$(TARGETS))
LOGS     := $(addsuffix .log,$(TARGETS))

# Targets
.PHONY: all clean clean-logs list $(PROGRAMS)

# Compile all simulations
all: $(TARGETS)

# Compile individual simulations
$(PROGRAMS): %: $(BUILD)/%

# General compilation rule with build logging
$(BUILD)/%: $(SRC)/%.cc Makefile
	@mkdir -p $(@D)
	@{ \
		echo "ALICE Simulation Build"; \
		echo "Started:  $$(date '+%Y-%m-%d %H:%M:%S')"; \
		echo "Source:   $<"; \
		echo "Target:   $@"; \
		echo "Compiler: $(CXX)"; \
		echo "Flags:    $(CPPFLAGS) $(CXXFLAGS)"; \
		if $(CXX) $(CPPFLAGS) $(CXXFLAGS) \
			-MMD -MP -MF $@.d -MT $@ \
			$< $(PYTHIA_FLAGS) -o $@; then \
			echo "Build status: SUCCESS"; \
			echo "Finished: $$(date '+%Y-%m-%d %H:%M:%S')"; \
		else \
			status=$$?; \
			echo "Build status: FAILED (exit $$status)"; \
			echo "Finished: $$(date '+%Y-%m-%d %H:%M:%S')"; \
			exit $$status; \
		fi; \
	} 2>&1 | tee $@.log

# List available simulations
list:
	@printf '%s\n' $(PROGRAMS)

# Remove build logs only
clean-logs:
	@find $(BUILD) -type f -name '*.log' -delete 2>/dev/null || true

# Remove compiled executables, dependencies and logs
clean:
	rm -rf $(BUILD)

# Header dependency tracking
-include $(DEPS)
# ALICE Simulation

## Table of Contents
* [External Installations](#external-installations)
* [Directory Setup](#directory-set-up)

## External Installations

### PYTHIA (without Homebrew)
Download the compressed PYTHIA folder from the official [PYTHIA website](https://pythia.org/).
Unzip and expand it with:
```bash
tar xvfz pythia8318.tgz
```
Go into the decompressed PYTHIA folder:
```bash
cd pythia8318
```
To build PYTHIA with the HepMC3 plugins, it first needs to be configured using:
```bash
./configure --with-hepmc3
```
Then simply build PYTHIA using the regular `make` command.

### POWHEG
To download POWHEGBOX-V2, use the following command:
```bash
git clone git@gitlab.com:POWHEG-BOX/V2/POWHEG-BOX-V2.git
```
User processes should be downloaded independently using:
```bash
git submodule update --remote --init "process-of-interest"
```
Other user processes can be found on the [POWHEG GitLab website](https://gitlab.com/POWHEG-BOX). Enter the directory of the downloaded process and then:
```bash
make clean
make pwhg_main > powheg.log 2>&1
```
Verify the executable exists using:
```bash
ls -l pwhg_main
```
Check if `pwhg_main` is dynamically linked against LHAPDF:
```bash
otool -L pwhg_main
```
Check if LHAPDF is installed correctly:
```bash
lhapdf list --installed
```

### HEPMC3 (with Homebrew)
To install HepMC3, use:
```bash
brew install hepmc3
```

## Directory set-up
There are seven folders each with distinct purposes:
- `src/`
  C++ event generation and conversion
- `config/`
  PYTHIA settings and POWHEG input cards
- `scripts/`
  Build, execution and validation commands
- `data/lhe`
  POWHEG LHE output files
- `data/hepmc`
  Final events for O2 input
- `build/`
  Compiled executables
- `powheg-run/`
  Clean workspace for POWHEG job execution
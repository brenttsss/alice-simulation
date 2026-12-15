// PYTHIA 8 event generator with POWHEG inclusive mode ONLY
// Shower POWHEG-BOX LHE events with PowhegHooks matching
// Write HepMC3 using Pythia8Plugin/HepMC3.h
// Based on the POWJEG matching initialisation in PYTHIA8 main152.cc

#include "Pythia8/Pythia.h"
#include "Pythia8Plugins/HepMC3.h"
#include "Pythia8Plugins/PowhegHooks.h"

#include <cstdlib>
#include <exception>
#include <iostream>
#include <memory>
#include <string>

int main(int argc, char* argv[]) {

    using namespace Pythia8;

    if (argc != 4) {
        std::cerr <<
        "Usage: " << argv[0] <<
        " <input.lhe>" << 
        " <config.cmnd> " <<
        " <output.hepmc>\n";
        return 1;
    }

    const std::string input = argv[1];
    const std::string config = argv[2];
    const std::string output = argv[3];

    // Instantiate the PYTHIA event generator
    Pythia pythia;

    // Load in PYTHIA global settings (seed number and warnings)
    if (!pythia.readFile(config)) {
        std::cerr << "Cannot read PYTHIA global settings\n";
        return 1;
    }

    int nEvent = pythia.settings.mode("Main:numberOfEvents");
    int nError = pythia.settings.mode("Main:timesAllowErrors");

    if (!pythia.readString("Beams:LHEF = " + input)) {
        std::cerr << "Failed to configure LHE input\n";
        return 1;
    }

    // Initialise and list settings
    // If Pythia fails to initialise, exit with error
    if (!pythia.init()) {
            std::cerr << "PYTHIA initialisation failed\n";
            return 1;
    }

    // Counters for number of ISR/FSR emissions vetoed
    unsigned long int nISRveto = 0, nFSRveto = 0;

    // Begin event loop; generate until nEvent events are processed
    // or end of LHEF file
    int iEvent = 0, iError = 0;
    while (true) {

        // Generate the next event
        if (!pythia.next()) {

            // If failure because reached end of file then exit event loop
            if (pythia.info.atEndOfFile()) break;

            // Otherwise count event failure and continue/exit as necessary
            cout << "Warning: event " << iEvent << " failed" << endl;
            if (++iError == nError) {
                cout << "Error: too many event failures... exiting" << endl;
                break;
            }

            continue;
        }

        /*
         * Process dependent checks and analysis may be inserted here
         */

        // Update ISR/FSR veto counters
        nISRveto += pythia.settings.mode("POWHEG:nISRveto");
        nFSRveto += pythia.settings.mode("POWHEG:nFSRveto");

        // If nEvent is set, check and exit loop if necessary
        ++iEvent;
        if (nEvent != 0 && iEvent == nEvent) break;

    } // End of event loop

    // Statistics, histograms and veto information
    pythia.stat();
    cout << "Number of ISR emissions vetoed: " << nISRveto << endl;
    cout << "Number of FSR emissions vetoed: " << nFSRveto << endl;
    cout << endl;

    // Done.
    return 0;
}
import pyhepmc
import numpy as np
import matplotlib.pyplot as plt

filename = "/Users/brentonsuriah/Projects/alice-simulation/data/hepmc/wplus_muon.hepmc"

# Cross section from POWHEG
sigma_pb = 11748.5

bins = np.linspace(0, 150, 61)

muon_pt = []
muon_weights = []
all_weights = []
n_events = 0

with pyhepmc.open(filename) as f:
    for event in f:
        n_events += 1

        if n_events == 1:
            print("Momentum units:", event.momentum_unit)
            print("First event weights:", list(event.weights))
            print("HepMC cross section:", event.cross_section)

        # Assumes weight[0] is the nominal relative event weight
        weight = event.weights[0] if event.weights else 1.0
        all_weights.append(weight)

        # Find final-state muons, PDG = 13
        muons = [
            p for p in event.particles
            if abs(p.pid) == 13 and p.status == 1
        ]

        # One muon per W event: use the highest-pT candidate
        if not muons:
            continue

        muon = max(
            muons,
            key=lambda p: np.hypot(p.momentum.px, p.momentum.py)
        )

        pt = np.hypot(muon.momentum.px, muon.momentum.py)

        if n_events < 10:
            print(pt)

        muon_pt.append(pt)
        muon_weights.append(weight)

hist, edges = np.histogram(
    muon_pt,
    bins=bins,
    weights=muon_weights
)

bin_widths = np.diff(edges)
bin_centers = (edges[:-1] + edges[1:]) / 2

# Relative-weight normalisation
sum_weights = np.sum(all_weights)

if sum_weights == 0:
    raise ValueError("Total event weight is zero")

dsigma_dpt = sigma_pb * hist / (sum_weights * bin_widths)

plt.figure()

plt.stairs(dsigma_dpt,
           edges,
           label=r"POWHEG + Pythia",
           color="blue",
           linewidth=1.8)

plt.xlabel(r"$p_T^\mu$ [GeV]", fontsize=13)
plt.ylabel(
    r"$d\sigma/dp_T^\mu$ [pb/GeV]",
    fontsize=13
)
plt.yscale('log')
plt.ylim(ymin=1, ymax=10**9)
plt.xlim(xmin=0, xmax=80)
plt.title(r"$pp \to W \to \mu\nu$")
plt.legend()
plt.tight_layout()

plt.show()

print("Processed events:", n_events)
print("Sum of event weights:", sum_weights)
print("Integrated histogram cross section:",
      np.sum(dsigma_dpt * bin_widths), "pb")

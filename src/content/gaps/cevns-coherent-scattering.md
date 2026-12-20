---
title: "Coherent elastic neutrino-nucleus scattering (CEvNS) and new-physics constraints"
field: nuclear-physics
time_budget: semester
difficulty: 3
status: open
verified: true
evidence_papers:
  - doi: "10.1103/PhysRevD.9.1389"
    title: "Coherent effects of a weak neutral current"
  - doi: "10.1126/science.aao0990"
    title: "Observation of coherent elastic neutrino-nucleus scattering"
entry_steps:
  - "Read the COHERENT 2017 paper — focus on the measured event rate and the stopped-pion neutrino flux."
  - "Implement the spin-independent CEvNS cross section with a Woods-Saxon nuclear form factor in Python."
  - "Convolve the cross section with a stopped-pion neutrino spectrum and compute event rates above threshold for Ar and Ge."
  - "Compare your rates with the published COHERENT measurement and discuss sensitivity to non-standard interactions."
tags: ["cevns", "neutrino-nucleus", "detector-physics"]
---

## What is the gap?

CEvNS was first observed in 2017, opening a new window on neutrino-nucleus interactions and non-standard neutrino interactions. **Precision modeling of nuclear form factors and cross sections** is needed before next-generation detectors can turn event rates into tight new-physics constraints.

## Why is it still open?

Nuclear form factors for medium and heavy nuclei are not precisely known, and weak-charge radii differ from charge radii by neutron-skin effects. Radiative corrections and beyond-standard-model contributions add further uncertainty.

## What an undergraduate can do

A semester project: implement the CEvNS cross section with a Woods-Saxon form factor, convolve with a stopped-pion flux, and reproduce COHERENT's argon event rate. Then vary the neutron radius and neutrino magnetic moment to see how the predicted rate changes. This gives a concrete feel for how nuclear physics and neutrino constraints connect.

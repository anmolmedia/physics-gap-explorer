---
title: "Nuclear matrix elements for neutrinoless double-beta decay"
field: nuclear-physics
time_budget: thesis
difficulty: 5
status: open
verified: true
evidence_papers:
  - doi: "10.1103/RevModPhys.80.21"
    title: "Double beta decay, Majorana neutrinos, and neutrino mass"
  - doi: "10.1088/1361-6633/aa5bc5"
    title: "Status and future of nuclear matrix elements for neutrinoless double-beta decay: a review"
entry_steps:
  - "Read the Engel and Menendez review — focus on the spread among NME calculations across nuclear models."
  - "Use a shell-model or QRPA code (e.g. NuShellX for light candidates like 48Ca or 76Ge) to compute the transition matrix elements."
  - "Compare your result to at least three published NME values for the same isotope."
  - "Quantify how the uncertainty in the NME propagates to the inferred neutrino mass."
tags: ["double-beta-decay", "nuclear-matrix-elements", "neutrinos", "shell-model"]
---

## What is the gap?

Neutrinoless double-beta decay (0νββ) is the cleanest experimental probe of Majorana neutrino mass, but **the nuclear matrix elements (NMEs) differ by a factor of 2–3 between nuclear models**. The experimental half-life bound cannot be turned into a neutrino-mass bound without reducing this spread.

## Why is it still open?

Different approaches (shell model, QRPA, IBM-2, energy-density functional) rely on different model spaces and effective operators. Short-range correlations, two-body currents, and quenching of the axial coupling are not fully controlled. No model currently has a reliable, systematic error budget.

## What an undergraduate can do

A thesis-length project: compute NMEs for one or two candidate isotopes with a published shell-model interaction in NuShellX, reproduce published values, and then study sensitivity to one effective-operator choice (e.g. axial coupling gA). A careful uncertainty analysis is valuable even if it does not resolve the full discrepancy.

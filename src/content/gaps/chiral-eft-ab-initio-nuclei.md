---
title: "Ab initio nuclear structure from chiral effective field theory"
field: nuclear-physics
time_budget: semester
difficulty: 4
status: open
verified: true
evidence_papers:
  - arxiv: "nucl-th/0304018"
    title: "Accurate charge-dependent nucleon-nucleon potential at fourth order of chiral perturbation theory"
  - arxiv: "0811.1338"
    title: "Modern theory of nuclear forces"
entry_steps:
  - "Read 0811.1338 — focus on the chiral expansion and the power-counting of nuclear forces."
  - "Use an open-source no-core shell model or coupled-cluster code (or a simple two-body matrix diagonalization in Python) for 4He."
  - "Compute the ground-state energy with a chiral NN potential at leading and next-to-leading order."
  - "Compare convergence with model-space truncation and estimate the theoretical uncertainty from order truncation."
tags: ["ab-initio", "chiral-eft", "nuclear-structure", "shell-model"]
---

## What is the gap?

Chiral effective field theory gives a systematically improvable framework for nuclear forces, but **quantifying theoretical uncertainties for medium-mass nuclei** is still an active frontier. Order-by-order convergence is not always monotonic, and three-nucleon forces are expensive to include.

## Why is it still open?

Different uncertainty quantification methods (Bayesian, order-by-order residual, cutoff variation) do not always agree. Three-nucleon interactions are required for binding energies and radii but are computationally demanding and not fully constrained by data.

## What an undergraduate can do

A semester project: compute the 4He ground-state energy with a published chiral NN potential in a small harmonic-oscillator basis, track convergence with basis size, and estimate truncation uncertainty from the order-by-order results. Compare with published ab initio values.

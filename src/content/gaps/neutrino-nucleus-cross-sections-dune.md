---
title: "Neutrino-nucleus cross sections for long-baseline experiments"
field: nuclear-physics
time_budget: semester
difficulty: 3
status: open
verified: true
evidence_papers:
  - title: "Neutrino-nucleus interactions: review and outlook (Katori & Martini, J. Phys. G 2018)"
entry_steps:
  - "Read Katori & Martini — focus on quasielastic scattering and the MINERvA / T2K tension."
  - "Install GENIE and generate events for neutrino-argon scattering at DUNE energies."
  - "Compare the GENIE prediction to published MINERvA and T2K data."
  - "Identify which model parameters (axial mass, FSI) drive the discrepancy."
tags: ["neutrino-nucleus", "dune", "genie", "cross-sections"]
---

## What is the gap?

Long-baseline experiments (DUNE, Hyper-K, T2K) need precise neutrino-nucleus cross sections to turn event rates into oscillation parameters. **The current data and model predictions disagree** — the MINERvA and T2K cross-section measurements differ from each other and from generator predictions.

## Why is it still open?

Nuclear effects (Fermi motion, short-range correlations, final-state interactions) are hard to calculate precisely. Different experiments use different nuclear targets and flux shapes, making comparisons nontrivial. Generator tuning is empirical and not unique.

## What an undergraduate can do

A semester project: run GENIE for neutrino-argon scattering at DUNE energies, compare with MINERvA and T2K published cross sections, and vary one parameter at a time (axial mass, FSI strength) to see which reduces the discrepancy. Useful for training in both simulation and critical data comparison.

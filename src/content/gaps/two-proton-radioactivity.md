---
title: "Two-proton radioactivity and proton drip-line nuclei"
field: nuclear-physics
time_budget: weekend
difficulty: 2
status: open
verified: true
evidence_papers:
  - title: "Two-proton radioactivity: a review (Pfuetzner et al., Rev. Mod. Phys. 2012)"
entry_steps:
  - "Read the Pfuetzner review — focus on 45Fe, 48Ni, and the di-proton decay mechanism."
  - "Build a simple three-body model (core + two protons) in Python with Woods-Saxon potentials."
  - "Compute the Q_2p window and the estimated half-life using Gamow-type tunneling."
  - "Compare with the four known 2p emitters and discuss where the model works."
tags: ["two-proton-radioactivity", "exotic-nuclei", "drip-line"]
---

## What is the gap?

Two-proton radioactivity is a decay mode at (or near) the proton drip line where a nucleus emits two protons simultaneously. **Whether emission is "true" 2p decay (simultaneous) or "cascade" through an intermediate state** has been established for some isotopes but is not universal.

## Why is it still open?

The nuclear landscape near the proton drip line is poorly constrained experimentally, and the theoretical models (three-body tunneling, R-matrix) require inputs that are hard to fix from data. Which other isotopes will be 2p emitters, and their lifetimes, are predictions that still carry large uncertainties.

## What an undergraduate can do

A weekend project: build a three-body core + 2p model, compute the Q_2p window and half-life for a published candidate, and compare with experimental measurements. A careful reproducibility study of one nucleus is a self-contained project.

---
title: "The pairing mechanism of high-temperature superconductors"
field: condensed-matter
time_budget: thesis
difficulty: 5
status: open
evidence_papers:
  - arxiv: "cond-mat/0408370"
    title: "Computational complexity and fundamental limitations to fermionic quantum Monte Carlo simulations"
entry_steps:
  - "Read a review of cuprate superconductivity (e.g., Scalapino, Rev. Mod. Phys. 2012)."
  - "Implement a t-J or Hubbard cluster (4×4) with exact diagonalization in QuSpin."
  - "Compute the d-wave pairing susceptibility as a function of temperature and doping."
  - "Compare your small-cluster trends to the cuprate phase diagram — which features survive, which do not?"
tags: ["superconductivity", "cuprates", "hubbard-model"]
---

## What is the gap?

After nearly 40 years, there is **no accepted mechanism** for high-Tc superconductivity in the cuprates. Candidates include spin-fluctuation exchange, resonating valence bonds, and charge-order-driven pairing, but no controlled calculation predicts Tc from first principles.

## Why is it still open?

The cuprates are strongly correlated, so perturbative and mean-field methods fail. Quantum Monte Carlo is blocked by the sign problem. Cluster DMFT makes progress but cannot reach the doped 2D limit at low temperature.

## What an undergraduate can do

No — you will not solve high-Tc in a thesis. But you can do a **well-scoped computational study**: exact diagonalization of a t-J cluster, compute the d-wave pairing susceptibility, and produce a clean comparison to cuprate trends. Publishable as a first computational paper; excellent preparation for graduate work.

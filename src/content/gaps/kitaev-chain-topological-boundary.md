---
title: "Map the topological phase boundary of the 1D Kitaev chain numerically"
field: condensed-matter
time_budget: weekend
difficulty: 2
status: open
evidence_papers:
  - arxiv: "cond-mat/0010440"
    title: "Unpaired Majorana fermions in quantum wires"
entry_steps:
  - "Read cond-mat/0010440 — focus on the bulk Hamiltonian and the definition of the topological invariant."
  - "Build the 2×2 BdG matrix in Python (NumPy) for a finite chain with open boundary conditions (N = 20–50 sites)."
  - "Scan chemical potential μ and pairing Δ at fixed hopping t = 1; plot the zero-energy edge mode gap."
  - "Compare the numerical boundary to the analytical condition |μ| < 2t."
tags: ["kitaev-chain", "majorana", "topological"]
---

## What is the gap?

The 1D Kitaev chain has an exactly known topological phase boundary, but **mapping it numerically** from finite-size spectra is a standard exercise that exposes subtleties: finite-size splitting, how to identify edge modes, and convergence with N.

## Why is it still open?

The toy model itself is solved; what is not solved is **how the topological signature survives realistic perturbations** (disorder, long-range hopping, coupling to leads). The first step for any student entering Majorana physics is a clean baseline phase diagram.

## What an undergraduate can do

A weekend project: diagonalize the Bogoliubov–de Gennes Hamiltonian on a 30-site chain, scan (μ, Δ), and plot the minimum positive eigenvalue. Produce a clean figure and verify the boundary against |μ| < 2t. This becomes a baseline for a longer project on disorder or nanowire models.

---
title: "The fermion sign problem in quantum Monte Carlo"
field: condensed-matter
time_budget: semester
difficulty: 3
status: open
evidence_papers:
  - arxiv: "cond-mat/0408370"
    title: "Computational complexity and fundamental limitations to fermionic quantum Monte Carlo simulations"
entry_steps:
  - "Read cond-mat/0408370 — focus on the complexity argument and the half-filling exception."
  - "Install the ALF package (or QUEST) and run the half-filled 4×4 Hubbard model at U/t = 4."
  - "Repeat at filling n = 0.8 and n = 0.6, and plot the average sign vs inverse temperature β."
  - "Compare two auxiliary-field decompositions and document where the sign problem re-emerges."
tags: ["quantum-monte-carlo", "hubbard-model", "sign-problem"]
---

## What is the gap?

Quantum Monte Carlo (QMC) is the standard tool for interacting fermions, but the **fermion sign problem** makes it exponentially costly away from half-filling. There is no general, provably polynomial algorithm for generic fermion models at arbitrary filling.

## Why is it still open?

The barrier is **computational-complexity**, not a missing technique. Specific symmetries (particle-hole, time-reversal) eliminate the sign problem at half-filling, but no general prescription exists for doped regimes.

## What an undergraduate can do

You do not need to *solve* it. A semester project can **map the boundary** where the sign problem becomes severe: run a small Hubbard lattice at fixed U/t, scan filling from 0.5 to 0.9, and produce a "sign-problem phase diagram." That is a publishable computational result.

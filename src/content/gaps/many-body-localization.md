---
title: "Does many-body localization survive in the thermodynamic limit?"
field: condensed-matter
time_budget: semester
difficulty: 4
status: contested
evidence_papers:
  - arxiv: "1804.11065"
    title: "Colloquium: Many-body localization, thermalization, and entanglement"
entry_steps:
  - "Read 1804.11065 — focus on the debate between MBL and slow thermalization."
  - "Build a 1D disordered XXZ spin chain (L = 12–16) and compute the level-spacing ratio with QuSpin."
  - "Scan disorder strength W and locate the crossover between thermal and localized regimes."
  - "Compare finite-size scaling with the claims in 1804.11065 and later critiques."
tags: ["many-body-localization", "disorder", "thermalization"]
---

## What is the gap?

Many-body localization (MBL) was proposed as a stable, non-thermal phase of disordered interacting systems. Recent numerical and experimental work has questioned whether the MBL phase survives in the **thermodynamic limit**, or whether observed signatures are finite-size / finite-time artifacts.

## Why is it still open?

Small systems (L <= 20) are all that exact diagonalization can reach, and the relevant crossover times grow faster than any accessible simulation window. Experiments on cold atoms and superconducting qubits give conflicting interpretations.

## What an undergraduate can do

Run **exact diagonalization** on 1D disordered XXZ chains (L = 12–16) with QuSpin, compute the level-spacing ratio and entanglement entropy, and reproduce the finite-size scaling plot from the review. Your deliverable is a careful "how does the crossover look at these sizes?" report — not a resolution.

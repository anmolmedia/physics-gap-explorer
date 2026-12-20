---
title: "Benchmark classical Monte Carlo vs exact enumeration on small 2D Ising lattices"
field: condensed-matter
time_budget: weekend
difficulty: 1
status: open
evidence_papers:
  - arxiv: "0803.0217"
    title: "Monte Carlo methods in statistical physics: a review"
entry_steps:
  - "Read a short Metropolis Monte Carlo review and note the acceptance rule."
  - "Implement exact enumeration on a 4×4 periodic Ising lattice (2^16 = 65,536 states) in Python."
  - "Implement Metropolis MC at the same temperature grid and measure ⟨|M|⟩ and specific heat."
  - "Plot both curves together and note where finite-size effects and autocorrelation dominate."
tags: ["ising-model", "monte-carlo", "benchmark"]
---

## What is the gap?

Metropolis Monte Carlo is used everywhere, but **systematic errors** — thermalization, autocorrelation time, finite-size effects — are rarely quantified by beginners. Exact enumeration on a 4×4 lattice gives a ground-truth benchmark that exposes these errors directly.

## Why is it still open?

The physics of the 2D Ising model is solved (Onsager), but **methodological literacy** for simulation-based condensed matter work is still a bottleneck for undergraduates entering computational groups.

## What an undergraduate can do

A weekend project: build both exact enumeration and Metropolis MC for a 4×4 Ising lattice, compare ⟨E⟩, ⟨|M|⟩, and specific heat across 30 temperatures, and write up where MC deviates due to autocorrelation. Ideal first computational report.

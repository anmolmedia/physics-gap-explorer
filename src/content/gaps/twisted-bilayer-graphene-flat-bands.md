---
title: "Flat-band superconductivity and correlated phases in twisted bilayer graphene"
field: condensed-matter
time_budget: thesis
difficulty: 5
status: open
evidence_papers:
  - arxiv: "1803.02342"
    title: "Model for the metal-insulator transition in twisted bilayer graphene"
entry_steps:
  - "Read 1803.02342 — focus on the continuum model and the magic-angle condition."
  - "Implement the continuum Bistritzer–MacDonald Hamiltonian for twist angle θ = 1.05°–1.2°."
  - "Compute the flat-band bandwidth and density of states near magic angle."
  - "Compare tight-binding approximation error against the full continuum model."
tags: ["twisted-bilayer-graphene", "flat-bands", "moiré"]
---

## What is the gap?

Twisted bilayer graphene near 1.1° hosts flat bands with correlated insulating and superconducting phases, but **the pairing mechanism and the role of the moiré geometry** remain unresolved. The flat bands are small enough that many-body effects dominate, yet large enough that exact diagonalization is hard.

## Why is it still open?

The continuum model is well-defined, but adding Coulomb interactions produces a strongly correlated problem on a moiré lattice with ~10^4 orbitals per unit cell. Both weak-coupling and strong-coupling approaches disagree on whether superconductivity is phonon-mediated or purely electronic.

## What an undergraduate can do

A thesis-length project: implement the Bistritzer–MacDonald continuum model for a single twist angle, compute the bandwidth and wavefunctions, and test sensitivity to twist-angle disorder. That is a publishable computational study on its own.

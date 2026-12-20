---
title: "Compute edge-state localization in the Su–Schrieffer–Heeger (SSH) model"
field: condensed-matter
time_budget: weekend
difficulty: 2
status: open
evidence_papers:
  - arxiv: "cond-mat/0606461"
    title: "Topological phases and the quantum spin Hall effect in inverted InAs/GaSb quantum wells"
entry_steps:
  - "Read the tight-binding SSH dimerization model (two sites per unit cell, hopping t1, t2)."
  - "Build the N-cell Hamiltonian in Python or Kwant and diagonalize for N = 20–50."
  - "Plot wavefunction probability |ψ(x)|² for the two mid-gap states as t2/t1 varies."
  - "Verify the localization length diverges as the gap closes at t1 = t2."
tags: ["ssh-model", "edge-states", "tight-binding"]
---

## What is the gap?

The SSH model is the simplest 1D topological insulator, but **connecting its abstract Zak phase to observable edge-state localization** requires care. Students need a concrete baseline before touching 2D or interacting models.

## Why is it still open?

The non-interacting SSH model is solved; open questions start when you add **electron-electron interactions, disorder, or coupling to a lead** — but every one of those projects requires knowing the clean limit first.

## What an undergraduate can do

A weekend project: diagonalize the SSH Hamiltonian for varying t2/t1, plot the mid-gap edge states, measure their decay length ξ, and confirm the gap closes at t2 = t1. Excellent preparation for a semester project on disordered SSH chains.

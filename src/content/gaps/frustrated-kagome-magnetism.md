---
title: "Ground-state degeneracy and spin-liquid signatures on the Kagome lattice"
field: condensed-matter
time_budget: semester
difficulty: 3
status: open
evidence_papers:
  - arxiv: "1001.0555"
    title: "Spin liquids in frustrated magnets"
entry_steps:
  - "Read 1001.0555 — focus on the difference between classical and quantum spin liquids."
  - "Build a 12–18 site Kagome cluster with the antiferromagnetic Heisenberg model in QuSpin."
  - "Compute the low-energy spectrum and count ground-state degeneracy as a function of cluster size."
  - "Compare classical (Ising) vs quantum (Heisenberg) ground-state manifold."
tags: ["kagome", "frustrated-magnetism", "spin-liquids"]
---

## What is the gap?

The antiferromagnetic Kagome Heisenberg model is a canonical candidate for a **quantum spin liquid**, but whether the ground state has a spin gap, a topological degeneracy, or breaks lattice symmetry remains actively debated even after decades of work.

## Why is it still open?

Exact diagonalization is limited to ~36 sites, DMRG to cylinders of limited width, and the energy differences between competing candidate ground states are tiny — below the precision of many methods.

## What an undergraduate can do

A semester project: exact diagonalization of small Kagome clusters (12–18 sites) with QuSpin, computing the spin gap, structure factor, and ground-state degeneracy. Reproducing published ED benchmarks is publishable as a computational methods paper.

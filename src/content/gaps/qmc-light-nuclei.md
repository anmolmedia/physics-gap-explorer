---
title: "Quantum Monte Carlo for light nuclei"
field: nuclear-physics
time_budget: semester
difficulty: 4
status: open
verified: true
evidence_papers:
  - title: "Quantum Monte Carlo methods for nuclear physics (Carlson et al., Rev. Mod. Phys. 2015)"
entry_steps:
  - "Read the Carlson et al. review — focus on variational and diffusion Monte Carlo for A <= 12."
  - "Use an existing code (or write a minimal VMC in Python) for 4He with a simple NN potential."
  - "Compute the ground-state energy and compare with published VMC and GFMC results."
  - "Try one improvement (Jastrow correlation, DMC projection) and quantify the energy gain."
tags: ["qmc", "light-nuclei", "ab-initio", "variational-methods"]
---

## What is the gap?

Quantum Monte Carlo methods are among the most accurate tools for light nuclei (A <= 12), but **extending to heavier nuclei and to consistent three-nucleon forces** remains challenging. The sign problem re-emerges for fermions with certain interactions, and the computational cost grows rapidly.

## Why is it still open?

GFMC has a sign problem for nuclear Hamiltonians with strong tensor forces, requiring approximations like constrained-path. Three-nucleon interactions are expensive to include. Extending QMC to A >= 16 requires major algorithmic advances.

## What an undergraduate can do

A semester project: implement or run a VMC calculation for 4He with a simplified NN potential, compare with published values, and then add a Jastrow correlation or a DMC projection. The project is a genuine introduction to ab initio nuclear theory.

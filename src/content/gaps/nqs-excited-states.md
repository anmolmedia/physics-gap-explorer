---
title: "Neural-network quantum states for excited states and dynamics"
field: condensed-matter
time_budget: semester
difficulty: 3
status: open
evidence_papers:
  - arxiv: "1606.02318"
    title: "Solving the quantum many-body problem with artificial neural networks"
entry_steps:
  - "Read 1606.02318 and reproduce the 1D transverse-field Ising chain (L = 10) with NetKet."
  - "Extend to the 2D 4×4 Ising model and compare ground-state energy to exact diagonalization."
  - "Try the 'natural gradient' and 'stochastic reconfiguration' optimizers; log the wall-clock time."
  - "Attempt excited states via a penalty term or subspace projection; document convergence issues."
tags: ["neural-network-states", "variational-methods", "ising-model"]
---

## What is the gap?

Neural-network quantum states (NQS) match or beat traditional variational methods for **ground states** in 1D and small 2D systems. Extending them reliably to **excited states, real-time dynamics, and larger 2D lattices** is unresolved — scaling, optimization stability, and systematic error bars are all open.

## Why is it still open?

No consensus on the best ansatz (RBM vs. transformer vs. symmetry-aware), no principled way to certify that an NQS has converged to the true ground state in 2D, and no reliable protocol for excited states.

## What an undergraduate can do

Pick a concrete benchmark (2D transverse-field Ising at L = 4, 6), train an NQS with two different optimizers, and report **both accuracy and wall-clock cost** against exact diagonalization. A careful "where does NQS lose to ED?" report is a useful contribution.

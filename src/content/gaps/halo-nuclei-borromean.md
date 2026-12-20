---
title: "Two-neutron correlations in Borromean halo nuclei (6He, 11Li)"
field: nuclear-physics
time_budget: weekend
difficulty: 2
status: open
verified: true
evidence_papers:
  - doi: "10.1016/0370-1573(93)90141-Y"
    title: "Bound state properties of Borromean halo nuclei: 6He and 11Li"
entry_steps:
  - "Read the halo-nuclei review — focus on the core+n+n three-body picture and the Borromean condition."
  - "Build a simplified three-body model in Python (core + two neutrons with Gaussian or Woods-Saxon potentials)."
  - "Diagonalize the Hamiltonian and compute the two-neutron separation energy and matter radius."
  - "Vary the neutron-neutron pairing strength and track how the binding and radius respond."
tags: ["halo-nuclei", "few-body", "exotic-nuclei"]
---

## What is the gap?

Halo nuclei like 6He and 11Li are Borromean: the three-body system is bound while no two-body subsystem is. **How two-neutron pairing and the continuum shape the halo wavefunction** is still an active theoretical question, relevant to understanding the neutron drip line.

## Why is it still open?

Three-body continuum calculations are technically demanding, and experimental probes of the two-neutron angular correlation are limited. Effective three-body forces are needed to match binding energies, and their origin is not fully understood.

## What an undergraduate can do

A weekend project: implement a simple core+n+n three-body model in Python, diagonalize it, and compute binding energy and matter radius for parameters similar to 6He. Vary the n–n interaction and document sensitivity. This is a self-contained computational exercise in few-body halo physics.

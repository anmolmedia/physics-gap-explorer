---
title: "Current-driven skyrmion motion and pinning in chiral magnets"
field: condensed-matter
time_budget: semester
difficulty: 3
status: open
evidence_papers:
  - arxiv: "0911.2887"
    title: "Magnetic skyrmions in chiral magnets"
entry_steps:
  - "Read 0911.2887 — focus on the Dzyaloshinskii–Moriya interaction (DMI) and topological charge."
  - "Install MuMax3 or use a Python micromagnetic package."
  - "Initialize a single skyrmion in a 200×200 nm film with DMI and simulate spin-transfer torque."
  - "Measure skyrmion velocity vs current and add defect pinning sites; report the depinning threshold."
tags: ["skyrmions", "micromagnetics", "spintronics"]
---

## What is the gap?

Skyrmions are promising information carriers for spintronics, but **pinning by defects and thermal stability at room temperature** limit device performance. There is no universal model predicting depinning currents from material parameters.

## Why is it still open?

Micromagnetic simulations are tractable, but mapping simulated pinning thresholds to real materials (e.g., MnSi, FeGe, Co/Pt multilayers) requires parameters that are hard to measure and vary between films.

## What an undergraduate can do

A semester project: run a MuMax3 simulation of a single skyrmion moving under spin-transfer torque, then introduce a controlled density of point defects and measure the depinning threshold. Clean, publishable computational contribution.

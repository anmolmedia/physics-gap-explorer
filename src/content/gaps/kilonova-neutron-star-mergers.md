---
title: "Kilonova light curves and r-process yields from neutron star mergers"
field: nuclear-physics
time_budget: semester
difficulty: 3
status: open
verified: true
evidence_papers:
  - title: "Kilonovae (review, Metzger, Living Rev. Relativ. 2020)"
entry_steps:
  - "Read the Metzger kilonova review — focus on the radioactive heating mechanism and the role of lanthanides."
  - "Install pynucastro and integrate an r-process trajectory (temperature, density, Ye) from a published simulation."
  - "Compute the total radioactive heating rate and estimate the resulting bolometric light curve."
  - "Compare with the AT2017gfo kilonova observations (GW170817 counterpart) and discuss which uncertain inputs dominate."
tags: ["kilonova", "r-process", "neutron-star-mergers", "nuclear-astrophysics"]
---

## What is the gap?

GW170817 confirmed that neutron star mergers produce r-process elements and power kilonovae, but **the exact nuclear heating rate and the role of individual isotopes** are still poorly constrained. The kilonova light curve depends on nuclear masses, beta-decay rates, and fission yields that are mostly unmeasured.

## Why is it still open?

Fission recycling, the freeze-out trajectory, and the opacity of heavy elements all affect the predicted light curve. Different mass models and heating formulas give light curves that differ by factors of 2–3.

## What an undergraduate can do

A semester project: use pynucastro to compute the radioactive heating rate for a published r-process trajectory, convert to a simple bolometric light curve, and compare with AT2017gfo. Document which uncertain nuclear inputs — mass model, beta-decay rates, fission — drive the discrepancy.

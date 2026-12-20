---
title: "Identify 2D materials hosting the quantum spin Hall effect"
field: condensed-matter
time_budget: semester
difficulty: 3
status: open
evidence_papers:
  - arxiv: "cond-mat/0606461"
    title: "Topological phases and the quantum spin Hall effect in inverted InAs/GaSb quantum wells"
entry_steps:
  - "Read cond-mat/0606461 — focus on band inversion and the Z2 invariant."
  - "Use Kwant to build a 2D honeycomb/tight-binding model with spin-orbit coupling."
  - "Compute the conductance plateaus for a ribbon geometry and identify helical edge states."
  - "Scan material parameters (SOC strength, gap) and map where the topological phase survives."
tags: ["quantum-spin-hall", "topological-insulators", "kwant"]
---

## What is the gap?

Several 2D materials are predicted to host the quantum spin Hall (QSH) effect, but **which ones survive in realistic conditions (substrate, disorder, temperature)** is not settled. Candidate lists keep growing, and experimental confirmation lags behind predictions.

## Why is it still open?

DFT predictions of band inversion are sensitive to functional choice, substrate screening, and strain. Even when the bulk gap is topological, edge-state conductance is often masked by bulk conduction.

## What an undergraduate can do

A semester project: implement a tight-binding model of a candidate QSH material (e.g., functionalized bismuthene or WTe2 monolayer) in Kwant, compute helical edge conductance, and study how robust the gap is to disorder. Compare to published DFT numbers.

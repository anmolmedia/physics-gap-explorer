---
title: "Origin of T-linear resistivity in strange metals"
field: condensed-matter
time_budget: thesis
difficulty: 5
status: open
evidence_papers:
  - arxiv: "1610.03616"
    title: "Stranger than metals"
entry_steps:
  - "Read 1610.03616 — focus on the experimental phenomenology of T-linear resistivity."
  - "Study a Sachdev–Ye–Kitaev (SYK) or holographic model as a minimal strange-metal toy model."
  - "Implement a small SYK cluster in Python and compute the imaginary-time Green's function."
  - "Compare the T-linear self-energy scaling to cuprate transport data."
tags: ["strange-metals", "non-fermi-liquids", "syk-model"]
---

## What is the gap?

Many correlated metals — cuprates, twisted bilayer graphene, heavy fermions — show **T-linear resistivity** near optimal doping, which violates the standard Fermi-liquid T² prediction. There is no accepted microscopic explanation.

## Why is it still open?

Different theoretical frameworks (quantum criticality, SYK/holography, disorder-driven mechanisms) all reproduce T-linear resistivity but predict different companion signatures. Experimentally, the Planckian dissipation bound (ħ/k_B T) is suggestive but not derived from a controlled theory.

## What an undergraduate can do

A thesis-length project: implement a small SYK or coupled-SYK toy model numerically, compute the Green's function scaling, and compare with a published cuprate dataset. The goal is a clean computational study of the minimal model — not a resolution of the full problem.

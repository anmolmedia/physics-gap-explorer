---
title: "Asymmetric fission fragment distributions in actinides"
field: nuclear-physics
time_budget: semester
difficulty: 3
status: open
verified: true
evidence_papers:
  - doi: "10.1088/1361-6471/aa906f"
    title: "Nuclear fission: a review of experimental advances and phenomenology"
entry_steps:
  - "Read Andreyev et al. — focus on the symmetric vs asymmetric fission modes in actinides."
  - "Use TALYS or the GEF code to compute fission yields for U-235(n,f) and U-238(n,f)."
  - "Compare the calculated mass-yield curves with ENDF/B-VIII evaluations."
  - "Study the transition between asymmetric and symmetric fission as a function of excitation energy."
tags: ["nuclear-fission", "actinides", "fission-yields"]
---

## What is the gap?

Fission of actinides typically produces asymmetric mass distributions, but **the microscopic origin of the double-humped yield curve and its transition to symmetric fission with excitation energy** remains an active topic. Theoretical models do not yet predict fragment distributions at the accuracy needed for applications.

## Why is it still open?

Fission is a large-amplitude collective motion through a multidimensional potential energy surface. Microscopic calculations (HFB, time-dependent DFT) are expensive, and phenomenological models like GEF require tuning. Data for short-lived actinides and high excitation energies are limited.

## What an undergraduate can do

A semester project: run TALYS/GEF calculations for U-235 or U-238 fission yields, compare with ENDF evaluations, and analyze how the asymmetric peak evolves with incident neutron energy. A careful comparison highlights where models agree or diverge.

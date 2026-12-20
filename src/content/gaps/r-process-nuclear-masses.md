---
title: "Nuclear masses and beta-decay rates along the r-process path"
field: nuclear-physics
time_budget: semester
difficulty: 3
status: open
verified: true
evidence_papers:
  - doi: "10.1016/j.physrep.2007.05.002"
    title: "The r-process of stellar nucleosynthesis: astrophysics and nuclear physics achievements and mysteries"
entry_steps:
  - "Read the review — focus on how mass models and beta-decay half-lives shape the A ~ 130 and 195 abundance peaks."
  - "Use pynucastro or a published mass table to build a simplified r-process network."
  - "Run the network for a representative trajectory (temperature, density, Ye) and record the final abundance pattern."
  - "Swap between two mass models (e.g. FRDM vs HFB) and quantify the change in the second and third peaks."
tags: ["r-process", "nuclear-astrophysics", "nuclear-masses", "nucleosynthesis"]
---

## What is the gap?

About half of the heavy elements beyond iron are produced by the rapid neutron-capture process (r-process), but **the nuclear masses and beta-decay rates for the neutron-rich nuclei on the r-process path are mostly unmeasured**. Theoretical models diverge sharply far from stability.

## Why is it still open?

FRIB and other rare-isotope facilities can reach some waiting points, but the full path includes nuclei that will not be accessible experimentally for years. Different mass models predict different drip lines and different waiting points, changing the calculated abundance pattern.

## What an undergraduate can do

A semester project: use pynucastro (or a small custom network) to run a simplified r-process calculation with two different mass models and compare the resulting A ~ 130 and 195 peak positions and heights. The result quantifies how nuclear-mass uncertainty propagates to astrophysical observables.

---
title: "Nuclear equation of state and neutron star radii"
field: nuclear-physics
time_budget: thesis
difficulty: 5
status: open
verified: true
evidence_papers:
  - doi: "10.1016/j.physrep.2016.02.002"
    title: "The equation of state of hot, dense matter and neutron stars"
entry_steps:
  - "Read Lattimer and Prakash — focus on the symmetry energy and its slope parameter L."
  - "Implement the Tolman-Oppenheimer-Volkoff (TOV) equations in Python for a polytropic EOS and for a realistic tabulated EOS (e.g. SLy)."
  - "Compute the mass-radius relation and tidal deformability for each EOS."
  - "Compare with NICER radius measurements and gravitational-wave constraints and identify which EOS parameters dominate."
tags: ["equation-of-state", "neutron-stars", "tov-equations", "dense-matter"]
---

## What is the gap?

The equation of state (EOS) of dense nuclear matter controls neutron star radii and maximum masses. **At supra-nuclear densities, the EOS is not determined by laboratory data alone**, and different models predict radii differing by 1–3 km for a 1.4 solar-mass star.

## Why is it still open?

Heavy-ion collision data constrain symmetric nuclear matter near saturation density, but the symmetry energy and its slope at 2–3 times saturation density are uncertain. Phase transitions (quark matter, hyperons) can soften the EOS, changing the mass-radius relation.

## What an undergraduate can do

A thesis-length project: solve the TOV equations in Python for multiple candidate EOS (SLy, APR, a polytrope), compute M–R curves and tidal deformability, and compare with published NICER and LIGO/Virgo constraints. The project quantifies how EOS uncertainty maps onto observables.

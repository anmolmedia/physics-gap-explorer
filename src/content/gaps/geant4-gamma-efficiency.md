---
title: "Benchmark gamma-ray efficiency curves with Geant4"
field: nuclear-physics
time_budget: weekend
difficulty: 2
status: open
verified: true
evidence_papers:
  - doi: "10.1016/S0168-9002(03)01368-8"
    title: "Geant4—a simulation toolkit"
entry_steps:
  - "Read the Geant4 overview and run a basic example with a simple HPGe cylinder geometry."
  - "Simulate a Co-60 or Eu-152 gamma source and record full-energy peak counts."
  - "Plot simulated full-energy peak efficiency versus gamma energy and compare with a published detector calibration curve."
  - "Vary crystal dimensions and dead-layer thickness to see which parameter dominates the discrepancy."
tags: ["geant4", "gamma-spectroscopy", "detector-simulation"]
---

## What is the gap?

Geant4 is the standard toolkit for detector simulation, but **benchmarking simulated HPGe efficiency curves against measured calibration data** is a classic validation problem that exposes geometry, dead-layer, and physics-list uncertainties.

## Why is it still open?

Detector geometries are often imperfectly known (dead layers, crystal dimensions, mounting materials), and low-energy electromagnetic physics lists differ in their treatment of fluorescence and electron transport. A precise efficiency curve is needed before simulated yields can be trusted for nuclear-structure measurements.

## What an undergraduate can do

A weekend project: build a simple HPGe cylinder in Geant4, simulate Co-60 or Eu-152 lines, and compare the simulated efficiency curve with a published or measured calibration. Vary one geometry parameter at a time and document the sensitivity. This is a standard first detector-simulation project in nuclear physics.

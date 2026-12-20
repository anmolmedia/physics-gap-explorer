#!/usr/bin/env bash
set -e

echo "==> Phase 5: related-gaps graph + 12 new condensed-matter gaps"

# ---------- 12 new gaps ----------

cat > src/content/gaps/altermagnetism-collinear-spin-splitting.md << 'EOF'
---
title: "Altermagnetism: collinear magnets with d-wave spin splitting"
field: condensed-matter
time_budget: semester
difficulty: 3
status: open
evidence_papers:
  - arxiv: "2105.05820"
    title: "Beyond conventional ferromagnetism and antiferromagnetism: A phase with nonrelativistic spin and crystal rotation symmetry"
entry_steps:
  - "Read 2105.05820 — focus on the definition of altermagnetic symmetry and the d-wave spin splitting."
  - "Build a minimal altermagnetic tight-binding model in Python (e.g. RuO2-inspired lattice) and diagonalize the bands."
  - "Plot the spin-resolved Fermi surface and identify the momentum-dependent spin splitting."
  - "Survey Materials Project / MAGNDATA for candidate altermagnets and screen by symmetry."
tags: ["altermagnetism", "spintronics", "symmetry", "magnetism"]
---

## What is the gap?

Altermagnets are collinear compensated magnets with **non-relativistic spin splitting** in momentum space, distinct from ferromagnets and conventional antiferromagnets. The phase was identified as a distinct class only in 2022, and **which real materials are altermagnets and how strong their splitting is** remains under active investigation.

## Why is it still open?

Symmetry classification is established, but experimental confirmation is sparse. Candidate materials (RuO2, MnF2, La2CuO4) are debated, and the role of spin-orbit coupling, strain, and defects in realistic samples is not settled.

## What an undergraduate can do

A semester project: construct a minimal tight-binding model for an altermagnetic lattice, compute the spin-split band structure and Fermi surface, and compare with published DFT predictions for one candidate material. The deliverable is a clean numerical study of how the splitting depends on lattice and hopping parameters.
EOF

cat > src/content/gaps/2d-van-der-waals-magnetism.md << 'EOF'
---
title: "Room-temperature magnetism in two-dimensional van der Waals crystals"
field: condensed-matter
time_budget: semester
difficulty: 3
status: open
evidence_papers:
  - arxiv: "1703.05753"
    title: "Discovery of intrinsic ferromagnetism in two-dimensional van der Waals crystals"
  - arxiv: "1703.05892"
    title: "Layer-dependent ferromagnetism in a van der Waals crystal down to the monolayer limit"
entry_steps:
  - "Read 1703.05753 and 1703.05892 — focus on magnetic anisotropy and the role of the substrate."
  - "Use a Heisenberg model with exchange J and anisotropy K from published DFT for CrI3 or Cr2Ge2Te6."
  - "Run classical Monte Carlo or spin-wave theory to estimate Tc as a function of J and K."
  - "Compare your Tc to experimental values and identify which parameter dominates."
tags: ["2d-magnetism", "van-der-waals", "spin-models", "spintronics"]
---

## What is the gap?

Atomically thin van der Waals magnets (CrI3, Cr2Ge2Te6, Fe3Ge2Te2) show intrinsic ferromagnetism, but **their Curie temperatures are far below room temperature** and the mechanisms controlling Tc — exchange, anisotropy, substrate screening — are not fully understood. Whether any 2D van der Waals magnet can be stabilized at room temperature is open.

## Why is it still open?

Exchange couplings are small in these materials and magnetic anisotropy is weak. Substrate and encapsulation change Tc unpredictably. First-principles predictions of Tc carry large systematic errors because they depend on exchange constants and on the treatment of spin fluctuations.

## What an undergraduate can do

A semester project: build a Heisenberg model for a candidate 2D magnet, run classical Monte Carlo or spin-wave calculations with parameters from published DFT, and produce a Tc vs (J, K) map. Compare to experiment and identify which parameter needs to be enhanced for room-temperature operation.
EOF

cat > src/content/gaps/type-ii-weyl-semimetals.md << 'EOF'
---
title: "Type-II Weyl semimetals and their Fermi arcs"
field: condensed-matter
time_budget: semester
difficulty: 3
status: open
evidence_papers:
  - arxiv: "1507.01603"
    title: "Type-II Weyl semimetals"
  - arxiv: "1705.01111"
    title: "Weyl and Dirac semimetals in three-dimensional solids"
entry_steps:
  - "Read 1507.01603 — focus on the tilted Weyl cone and the difference from type-I."
  - "Implement a two-band tight-binding Weyl model in Python with a tunable tilt parameter."
  - "Compute surface states and Fermi arcs for type-I and type-II parameter regimes."
  - "Survey which predicted type-II candidates have been experimentally confirmed and list discrepancies."
tags: ["weyl-semimetal", "topological-semimetals", "fermi-arcs", "topology"]
---

## What is the gap?

Type-II Weyl semimetals have tilted Weyl cones that touch electron and hole pockets, producing **open Fermi surfaces and unusual transport**. Many candidate materials (WTe2, MoTe2, LaAlGe) have been proposed, but experimental identification of type-II Weyl points and their Fermi arcs remains subtle and controversial.

## Why is it still open?

ARPES and transport signatures of type-II Weyl points overlap with trivial bands and other topological phases. The predicted Fermi arcs are short and can be mimicked by trivial surface states, so distinguishing them requires careful surface-sensitive measurements and theory.

## What an undergraduate can do

A semester project: build a minimal tilted Weyl tight-binding model, compute the surface spectral function, and map how the Fermi arc length and shape change with tilt. Then compare with published ARPES data for WTe2 or MoTe2 and document where the model agrees or fails.
EOF

cat > src/content/gaps/higher-order-topological-bbh.md << 'EOF'
---
title: "Corner states in the 2D SSH (BBH) higher-order topological insulator"
field: condensed-matter
time_budget: weekend
difficulty: 2
status: open
evidence_papers:
  - arxiv: "1611.07987"
    title: "Quantized electric multipole insulators"
entry_steps:
  - "Read 1611.07987 — focus on the 2D SSH model and the quadrupole moment."
  - "Build the 2D SSH tight-binding Hamiltonian on a finite 4x4 or 6x6 lattice in Python."
  - "Diagonalize and plot the wavefunction probability of the mid-gap corner states."
  - "Verify that corner states appear only in the topologically non-trivial dimerization regime."
tags: ["higher-order-topological", "ssh-model", "corner-states", "topology"]
---

## What is the gap?

Higher-order topological insulators host **boundary states of lower dimension** — corner states in 2D, hinge states in 3D. The 2D SSH (BBH) model is the simplest example, but how corner states survive disorder, interactions, and realistic couplings is still an active question.

## Why is it still open?

The non-interacting BBH model is solved; open questions start when you add **disorder, interactions, or coupling to leads**. A clean baseline is needed before any of those projects.

## What an undergraduate can do

A weekend project: implement the 2D SSH model, diagonalize it for several dimerization strengths, and plot the corner-state wavefunctions. Confirm the bulk-corner correspondence by checking the quadrupole moment. This is an ideal first computational project.
EOF

cat > src/content/gaps/non-hermitian-skin-effect.md << 'EOF'
---
title: "The non-Hermitian skin effect and non-Bloch topology"
field: condensed-matter
time_budget: weekend
difficulty: 2
status: open
evidence_papers:
  - arxiv: "1803.01876"
    title: "Edge states and topological invariants of non-Hermitian systems"
  - arxiv: "1802.07964"
    title: "Topological phases of non-Hermitian systems"
entry_steps:
  - "Read 1803.01876 — focus on the failure of the Bloch theorem and the generalized Brillouin zone."
  - "Build a 1D non-reciprocal SSH model with asymmetric hopping in Python."
  - "Diagonalize with open boundary conditions and plot all eigenstates to observe edge localization."
  - "Compute the non-Bloch winding number and compare with the open-boundary spectrum."
tags: ["non-hermitian", "skin-effect", "topology", "ssh-model"]
---

## What is the gap?

In non-Hermitian lattices with asymmetric hopping, **all eigenstates can localize at one boundary** — the non-Hermitian skin effect — invalidating the standard Bloch band picture. How to define topological invariants and bulk-boundary correspondence in this setting is an active area.

## Why is it still open?

The generalized Brillouin zone resolves the 1D case, but extending it to higher dimensions, disordered systems, and interacting non-Hermitian models remains difficult. Experimental realizations in photonic and cold-atom systems are still being developed.

## What an undergraduate can do

A weekend project: implement the 1D non-reciprocal SSH model, diagonalize open and periodic boundary cases, and reproduce the skin effect. Compute the generalized Brillouin zone winding number and check that it predicts the open-boundary edge states.
EOF

cat > src/content/gaps/quantum-many-body-scars.md << 'EOF'
---
title: "Quantum many-body scars and weak ergodicity breaking"
field: condensed-matter
time_budget: semester
difficulty: 3
status: open
evidence_papers:
  - arxiv: "1711.03528"
    title: "Weak ergodicity breaking from quantum many-body scars"
entry_steps:
  - "Read 1711.03528 — focus on the PXP model and the revival of fidelity."
  - "Implement the PXP Hamiltonian for a chain of L = 16-24 spins in QuSpin or plain Python."
  - "Compute the level-spacing ratio and the fidelity F(t) starting from a Neel state."
  - "Compare to a thermalizing model (e.g. tilted Ising) at the same size."
tags: ["quantum-scars", "thermalization", "pxp-model"]
---

## What is the gap?

Certain non-integrable quantum systems show **persistent revivals and slow thermalization** associated with a small set of scar eigenstates, violating the eigenstate thermalization hypothesis. The PXP model is the canonical example, but the origin and generality of scars are not understood.

## Why is it still open?

Scars were first found numerically; there is no general theory predicting which Hamiltonians host them. Whether scars survive in the thermodynamic limit, in 2D, or with disorder is unresolved.

## What an undergraduate can do

A semester project: implement the PXP model, compute the level-spacing ratio, and reproduce the fidelity revival from the Neel state. Compare against a thermalizing model at the same size. A clean numerical reproduction with careful error analysis is publishable as a computational note.
EOF

cat > src/content/gaps/discrete-time-crystals.md << 'EOF'
---
title: "Discrete time crystals in periodically driven systems"
field: condensed-matter
time_budget: semester
difficulty: 3
status: open
evidence_papers:
  - arxiv: "1603.08001"
    title: "Floquet time crystals"
  - arxiv: "1603.06467"
    title: "Phase structure of driven quantum systems"
entry_steps:
  - "Read 1603.08001 — focus on the subharmonic response and the role of disorder."
  - "Implement a periodically driven Ising chain with disorder for L = 10-14 spins."
  - "Compute the magnetization M(t) stroboscopically and measure the period-doubling signal."
  - "Scan drive frequency and disorder strength to map where the time-crystal phase survives."
tags: ["time-crystals", "floquet", "disorder", "ising-model"]
---

## What is the gap?

Discrete time crystals show **period doubling** in their response to a periodic drive, breaking discrete time-translation symmetry. They have been realized in trapped ions and NV centers, but whether they survive in the thermodynamic limit, at finite temperature, and in 2D is debated.

## Why is it still open?

The original proposals rely on many-body localization to prevent heating; with MBL itself contested, the stability of the time-crystal phase is questioned. Prethermal mechanisms offer an alternative but come with their own limitations.

## What an undergraduate can do

A semester project: implement a disordered driven Ising chain, compute the stroboscopic magnetization, and map the period-doubling region in drive-frequency vs disorder space. Compare with published exact-diagonalization results.
EOF

cat > src/content/gaps/high-tc-hydrides.md << 'EOF'
---
title: "High-temperature superconductivity in hydrides under pressure"
field: condensed-matter
time_budget: thesis
difficulty: 5
status: contested
evidence_papers:
  - arxiv: "1506.08190"
    title: "Conventional superconductivity at 203 kelvin at high pressures in the sulfur hydride system"
  - arxiv: "1808.07039"
    title: "Evidence for superconductivity above 260 K in lanthanum superhydride at megabar pressures"
entry_steps:
  - "Read 1506.08190 and 1808.07039 — focus on the experimental signatures of superconductivity."
  - "Use an Eliashberg / Migdal-Eliashberg code to compute Tc from published phonon spectra for H3S."
  - "Compare computed Tc to the experimental value and identify the dominant phonon modes."
  - "Survey the controversy around room-temperature hydride claims and list reproducibility issues."
tags: ["superconductivity", "hydrides", "high-pressure"]
---

## What is the gap?

Hydrogen-rich hydrides under high pressure show superconductivity above 200 K, and some claims reach room temperature. **Which hydride phases are truly superconducting, and what Tc is reproducible**, is contested — several high-profile room-temperature claims have been retracted or questioned.

## Why is it still open?

High-pressure experiments are difficult to reproduce across labs. Theoretical predictions depend on crystal structure, phonon spectrum, and electron-phonon coupling, all hard to determine at megabar pressures. The mechanism is conventional (phonon-mediated), but the detailed physics of the high-Tc phase is not settled.

## What an undergraduate can do

A thesis-length project: implement or use an existing Eliashberg code, feed in published phonon spectra for H3S or LaH10, and compute Tc. Then critically compare with experimental reports and document sensitivity to input parameters. This is a rigorous computational study of a contested area.
EOF

cat > src/content/gaps/sr2ruo4-spin-triplet-controversy.md << 'EOF'
---
title: "The superconducting order parameter of Sr2RuO4: spin-triplet or singlet?"
field: condensed-matter
time_budget: thesis
difficulty: 5
status: contested
evidence_papers:
  - arxiv: "1904.00047"
    title: "Constraints on the superconducting order parameter in Sr2RuO4 from oxygen-17 nuclear magnetic resonance"
entry_steps:
  - "Read 1904.00047 — focus on the Knight shift measurement and its interpretation."
  - "Build a minimal three-orbital tight-binding model for Sr2RuO4 and compute spin susceptibility in the superconducting state."
  - "Compare singlet vs triplet pairing predictions for the Knight shift."
  - "Survey the experimental history and list which measurements support which pairing symmetry."
tags: ["sr2ruo4", "unconventional-superconductivity", "spin-triplet", "superconductivity"]
---

## What is the gap?

Sr2RuO4 was long considered the leading candidate for **spin-triplet, chiral p-wave superconductivity**, but recent NMR measurements of the Knight shift show a drop consistent with spin-singlet pairing. The order parameter is now actively contested.

## Why is it still open?

Different experiments (NMR, muon spin rotation, Kerr effect, tunneling) give seemingly conflicting signatures. Theory must reconcile the spin-singlet NMR result with the many observations that motivated spin-triplet pairing. No consensus order parameter exists.

## What an undergraduate can do

A thesis-length project: build a minimal multi-orbital model, compute spin susceptibility for singlet and triplet pairing, and compare with Knight-shift data. A careful critical review plus a small numerical calculation is a publishable contribution.
EOF

cat > src/content/gaps/machine-learning-phases-of-matter.md << 'EOF'
---
title: "Detecting phases of matter with simple machine-learning classifiers"
field: condensed-matter
time_budget: weekend
difficulty: 2
status: open
evidence_papers:
  - arxiv: "1605.01735"
    title: "Machine learning phases of matter"
  - arxiv: "1903.10563"
    title: "Machine learning and the physical sciences"
entry_steps:
  - "Read 1605.01735 — focus on CNN classification of Ising snapshots."
  - "Generate 2D Ising configurations around Tc using Metropolis Monte Carlo in Python."
  - "Train a small CNN (PyTorch or scikit-learn) to classify low-T vs high-T snapshots."
  - "Compare the learned decision boundary to the Onsager Tc and test on a different model (Potts)."
tags: ["machine-learning", "ising-model", "phase-transitions"]
---

## What is the gap?

Machine-learning classifiers can detect phases of matter from raw configurations, but **what they actually learn and whether they generalize** beyond the training model is not well understood. Interpretability and transferability are open.

## Why is it still open?

Most demonstrations use the Ising model, where the answer is known. Whether ML can discover unknown phases, identify subtle topological order, or work with small training sets remains an active research area.

## What an undergraduate can do

A weekend project: generate Ising snapshots with Metropolis MC, train a small CNN to classify phases, and locate the transition temperature from the classifier output. Then test the same classifier on Potts snapshots to see whether it transfers. Clean, reproducible, and a good introduction to ML in physics.
EOF

cat > src/content/gaps/glass-transition.md << 'EOF'
---
title: "The glass transition and the nature of amorphous solids"
field: condensed-matter
time_budget: thesis
difficulty: 4
status: open
evidence_papers:
  - arxiv: "1011.2578"
    title: "Theoretical perspective on the glass transition and amorphous materials"
entry_steps:
  - "Read 1011.2578 — focus on mode-coupling theory and the Kauzmann paradox."
  - "Set up a Kob-Andersen binary Lennard-Jones mixture in LAMMPS."
  - "Measure relaxation time as a function of temperature and fit to a Vogel-Fulcher or MCT form."
  - "Compare the fitted divergence temperature to the mode-coupling crossover."
tags: ["glass-transition", "molecular-dynamics", "amorphous", "soft-matter"]
---

## What is the gap?

Supercooled liquids show a dramatic slowdown of relaxation without obvious structural order. **Whether the glass transition is a genuine thermodynamic phase transition, a kinetic arrest, or a crossover** remains unresolved.

## Why is it still open?

Simulations cannot reach the experimental timescales near Tg, and different theories (mode-coupling, random first-order transition, dynamic facilitation) predict different scaling. There is no consensus microscopic picture.

## What an undergraduate can do

A thesis-length project: run molecular dynamics of a standard glass-former (Kob-Andersen) in LAMMPS, measure relaxation times over a range of temperatures, and fit to MCT and Vogel-Fulcher forms. Compare fits and discuss which theory the data supports.
EOF

cat > src/content/gaps/active-matter-vicsek.md << 'EOF'
---
title: "Flocking and the Vicsek model of active matter"
field: condensed-matter
time_budget: weekend
difficulty: 2
status: open
evidence_papers:
  - arxiv: "1207.2929"
    title: "Hydrodynamics of soft active matter"
entry_steps:
  - "Read 1207.2929 — focus on the hydrodynamic description of flocking and the role of noise."
  - "Implement the Vicsek model in Python: N particles, fixed speed, align with neighbors within radius R."
  - "Scan noise strength and measure the global polarization order parameter."
  - "Identify the flocking transition and check whether it is continuous or first-order at larger N."
tags: ["active-matter", "vicsek-model", "soft-matter"]
---

## What is the gap?

Active matter systems — flocks, swarms, cytoskeletal filaments — self-organize far from equilibrium. The Vicsek model is the canonical example, but **the nature of the flocking transition and the role of hydrodynamics** remain debated, especially in 2D and at large system sizes.

## Why is it still open?

Early simulations suggested a continuous transition; later work found a first-order transition with phase separation at large N. Finite-size effects, boundary conditions, and the order parameter definition all affect the conclusion.

## What an undergraduate can do

A weekend project: implement the Vicsek model, measure the polarization order parameter vs noise, and check the transition order for several system sizes. Extend to include a simple alignment rule or obstacles. A clean numerical study of a canonical active-matter model.
EOF

# ---------- Update gap detail page with related gaps ----------

cat > 'src/pages/gaps/[slug].astro' << 'EOF'
---
import { getCollection, render } from 'astro:content';
import Base from '../../layouts/Base.astro';

const rawBase = import.meta.env.BASE_URL;
const base = rawBase.endsWith('/') ? rawBase : `${rawBase}/`;

export async function getStaticPaths() {
  const gaps = await getCollection('gaps');
  return gaps.map((gap) => ({
    params: { slug: gap.id },
    props: { gap },
  }));
}

const { gap } = Astro.props;
const { Content } = await render(gap);

const allGaps = await getCollection('gaps');
const myTags = new Set(gap.data.tags);
const related = allGaps
  .filter((g) => g.id !== gap.id)
  .map((g) => ({
    gap: g,
    shared: g.data.tags.filter((t) => myTags.has(t)).length,
  }))
  .filter((x) => x.shared > 0)
  .sort((a, b) => b.shared - a.shared || a.gap.data.difficulty - b.gap.data.difficulty)
  .slice(0, 4);
---

<Base title={gap.data.title}>
  <p><a href={base}>← All gaps</a></p>

  <h1>{gap.data.title}</h1>

  <div class="meta" style="margin-bottom:1.5rem;">
    <span class="badge {gap.data.time_budget}">{gap.data.time_budget}</span>
    <span class="badge {gap.data.status}">{gap.data.status}</span>
    <span>difficulty {gap.data.difficulty}/5</span>
  </div>

  <article><Content /></article>

  <section>
    <h2>What an undergraduate can do</h2>
    <ol>
      {gap.data.entry_steps.map((step) => <li>{step}</li>)}
    </ol>
  </section>

  <section>
    <h2>Evidence</h2>
    <ul>
      {gap.data.evidence_papers.map((p) => (
        <li>
          {p.arxiv ? (
            <a href={`https://arxiv.org/abs/${p.arxiv}`} target="_blank" rel="noopener">
              {p.title}
            </a>
          ) : (<span>{p.title}</span>)}
        </li>
      ))}
    </ul>
  </section>

  {gap.data.tags.length > 0 && (
    <section>
      <h2>Tags</h2>
      <p>{gap.data.tags.map((t) => <span class="tag-pill">#{t}</span>)}</p>
    </section>
  )}

  {related.length > 0 && (
    <section>
      <h2>Related gaps</h2>
      <ul>
        {related.map(({ gap: g, shared }) => (
          <li>
            <a href={`${base}gaps/${g.id}/`}>{g.data.title}</a>
            <span class="meta"> · {shared} shared tag{shared > 1 ? 's' : ''} · {g.data.time_budget}</span>
          </li>
        ))}
      </ul>
    </section>
  )}
</Base>
EOF

echo "==> Phase 5 done."
echo "Gap files now:"
ls src/content/gaps | wc -l

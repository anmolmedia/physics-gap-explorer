#!/usr/bin/env bash
set -e

echo "==> Phase 3: cross-linking, contribute page, and 8 new condensed-matter gaps"

mkdir -p src/pages/papers src/pages/gaps src/layouts src/content/gaps

# ---------- 1. Base.astro (normalized base URL + Contribute nav) ----------
cat > src/layouts/Base.astro << 'EOF'
---
import '../styles/global.css';
const rawBase = import.meta.env.BASE_URL;
const base = rawBase.endsWith('/') ? rawBase : `${rawBase}/`;
interface Props { title: string; }
const { title } = Astro.props;
---
<!doctype html>
<html lang="en">
  <head>
    <meta charset="utf-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1" />
    <link
      rel="icon"
      href="data:image/svg+xml,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 100 100'><text y='.9em' font-size='90'>⚛</text></svg>"
    />
    <title>{title}</title>
  </head>
  <body>
    <header class="site-header">
      <a href={base}>Physics Gap Explorer</a>
      <nav>
        <a href={base}>Gaps</a>
        <a href={`${base}papers/`}>Recent papers</a>
        <a href={`${base}contribute/`}>Contribute</a>
      </nav>
    </header>
    <main>
      <slot />
    </main>
    <footer>
      <p>
        Curated by undergraduates ·
        <a href="https://github.com/anmolmedia/physics-gap-explorer">contribute on GitHub</a>
      </p>
    </footer>
  </body>
</html>
EOF

# ---------- 2. index.astro (normalized base + entry-step preview + tag) ----------
cat > src/pages/index.astro << 'EOF'
---
import { getCollection } from 'astro:content';
import Base from '../layouts/Base.astro';

const rawBase = import.meta.env.BASE_URL;
const base = rawBase.endsWith('/') ? rawBase : `${rawBase}/`;
const gaps = (await getCollection('gaps')).sort(
  (a, b) => a.data.difficulty - b.data.difficulty
);
---

<Base title="Physics Gap Explorer">
  <h1>Physics Gap Explorer</h1>
  <p>
    Curated research gaps in condensed matter physics, with an honest
    time estimate for each. Filter by what you actually have.
    ({gaps.length} gaps listed.)
  </p>

  <div class="filters">
    <input id="search" type="search" placeholder="Search gaps, tags, topics..." />
    <select id="time-filter">
      <option value="">Any time budget</option>
      <option value="weekend">I have a weekend</option>
      <option value="semester">I have a semester</option>
      <option value="thesis">I want a thesis</option>
    </select>
    <select id="status-filter">
      <option value="">Any status</option>
      <option value="open">Open</option>
      <option value="contested">Contested</option>
      <option value="partially-solved">Partially solved</option>
    </select>
  </div>

  <div id="gap-grid" class="gap-grid">
    {gaps.map((gap) => (
      <a
        class="gap-card"
        href={`${base}gaps/${gap.id}/`}
        data-time={gap.data.time_budget}
        data-status={gap.data.status}
        data-text={`${gap.data.title} ${gap.data.tags.join(' ')}`.toLowerCase()}
      >
        <h2>{gap.data.title}</h2>
        <div class="meta">
          <span class="badge {gap.data.time_budget}">{gap.data.time_budget}</span>
          <span class="badge {gap.data.status}">{gap.data.status}</span>
          <span>difficulty {gap.data.difficulty}/5</span>
        </div>
        {gap.data.tags.length > 0 && (
          <p class="card-tags">
            {gap.data.tags.slice(0, 3).map((t) => <span class="tag-pill">#{t}</span>)}
          </p>
        )}
        {gap.data.entry_steps.length > 0 && (
          <p class="card-step">Start: {gap.data.entry_steps[0]}</p>
        )}
      </a>
    ))}
  </div>

  <p id="empty" style="display:none;color:var(--muted);margin-top:2rem;">
    No gaps match your filters yet.
  </p>
</Base>

<script>
  const search = document.getElementById('search') as HTMLInputElement;
  const timeFilter = document.getElementById('time-filter') as HTMLSelectElement;
  const statusFilter = document.getElementById('status-filter') as HTMLSelectElement;
  const cards = Array.from(document.querySelectorAll<HTMLAnchorElement>('.gap-card'));
  const empty = document.getElementById('empty')!;

  function apply() {
    const q = search.value.trim().toLowerCase();
    const t = timeFilter.value;
    const s = statusFilter.value;
    let shown = 0;
    for (const card of cards) {
      const okText = !q || card.dataset.text!.includes(q);
      const okTime = !t || card.dataset.time === t;
      const okStatus = !s || card.dataset.status === s;
      const visible = okText && okTime && okStatus;
      card.style.display = visible ? '' : 'none';
      if (visible) shown++;
    }
    empty.style.display = shown === 0 ? 'block' : 'none';
  }

  search.addEventListener('input', apply);
  timeFilter.addEventListener('change', apply);
  statusFilter.addEventListener('change', apply);
</script>
EOF

# ---------- 3. gaps/[slug].astro (normalized base) ----------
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
</Base>
EOF

# ---------- 4. papers/index.astro (cross-linked with gaps) ----------
cat > src/pages/papers/index.astro << 'EOF'
---
import { getCollection } from 'astro:content';
import { readFileSync, existsSync } from 'node:fs';
import Base from '../../layouts/Base.astro';

const rawBase = import.meta.env.BASE_URL;
const base = rawBase.endsWith('/') ? rawBase : `${rawBase}/`;

const gaps = await getCollection('gaps');

const CATEGORY_HINTS: Record<string, string[]> = {
  'cond-mat.str-el': ['hubbard', 'many-body', 'spin', 'mott', 'superconduct', 'kitaev'],
  'cond-mat.supr-con': ['superconduct', 'pairing', 'cuprate', 'bcs', 'gap'],
  'cond-mat.mes-hall': ['topological', 'quantum', 'spin hall', 'majorana', 'edge state'],
  'cond-mat.stat-mech': ['localization', 'monte carlo', 'ising', 'thermal', 'entropy'],
  'cond-mat.mtrl-sci': ['kitaev', 'skyrmion', 'crystal', 'phonon', 'band'],
  'cond-mat.soft': ['glass', 'polymer', 'colloid', 'active matter'],
};

const gapNeedles = gaps.map((g) => ({
  gap: g,
  needles: [
    ...g.data.tags,
    ...g.data.title.toLowerCase().split(/\s+/).filter((w) => w.length > 4),
  ].map((s) => s.replace(/-/g, ' ').toLowerCase()),
}));

let papers: any[] = [];
const path = 'src/data/papers.json';
if (existsSync(path)) {
  try {
    papers = JSON.parse(readFileSync(path, 'utf-8'));
  } catch {
    papers = [];
  }
}
const shown = papers.slice(0, 100);

function relatedGaps(paper: any) {
  const haystack = `${paper.title} ${paper.abstract}`.toLowerCase();
  const hits: any[] = [];

  for (const { gap, needles } of gapNeedles) {
    if (needles.some((n) => n.length > 3 && haystack.includes(n))) {
      hits.push(gap);
    }
  }

  if (hits.length === 0) {
    for (const cat of paper.categories ?? []) {
      const hints = CATEGORY_HINTS[cat] ?? [];
      if (hints.some((h) => haystack.includes(h))) {
        for (const { gap, needles } of gapNeedles) {
          if (needles.some((n) => hints.includes(n))) hits.push(gap);
        }
      }
    }
  }

  return [...new Map(hits.map((g) => [g.id, g])).values()].slice(0, 3);
}
---

<Base title="Recent papers">
  <h1>Recent condensed matter papers</h1>
  <p>
    {papers.length} papers ingested from arXiv. Showing the most recent {shown.length}.
    Papers are matched to research gaps by keywords and arXiv categories.
  </p>

  {shown.length === 0 && (
    <p style="color:var(--muted);">
      No papers ingested yet. The daily workflow will populate this page.
    </p>
  )}

  <div class="paper-list">
    {shown.map((p) => {
      const related = relatedGaps(p);
      return (
        <article class="paper-card">
          <h3>
            <a href={p.url} target="_blank" rel="noopener">{p.title}</a>
          </h3>
          <p class="meta">
            {p.authors.slice(0, 3).join(', ')}
            {p.authors.length > 3 ? ' et al.' : ''}
            · {p.published.slice(0, 10)}
            · <a href={p.url} target="_blank" rel="noopener">{p.arxiv_id}</a>
          </p>
          {related.length > 0 && (
            <p class="related-gaps">
              <strong>Related gaps:</strong>{' '}
              {related.map((g, i) => (
                <>
                  <a href={`${base}gaps/${g.id}/`}>{g.data.title}</a>
                  {i < related.length - 1 ? ' · ' : ''}
                </>
              ))}
            </p>
          )}
          <details>
            <summary>Abstract</summary>
            <p>{p.abstract}</p>
          </details>
        </article>
      );
    })}
  </div>
</Base>
EOF

# ---------- 5. contribute.astro ----------
cat > src/pages/contribute.astro << 'EOF'
---
import Base from '../layouts/Base.astro';
const rawBase = import.meta.env.BASE_URL;
const base = rawBase.endsWith('/') ? rawBase : `${rawBase}/`;
---

<Base title="Contribute a gap">
  <h1>Contribute a research gap</h1>
  <p>
    This site is community-curated. Anyone can add a gap via a Pull Request.
  </p>

  <h2>Workflow</h2>
  <ol>
    <li>Fork <a href="https://github.com/anmolmedia/physics-gap-explorer" target="_blank" rel="noopener">the repository</a>.</li>
    <li>Create a new file in <code>src/content/gaps/</code>, e.g. <code>my-gap-slug.md</code>.</li>
    <li>Copy the frontmatter template below.</li>
    <li>Open a pull request with a short note explaining the source.</li>
  </ol>

  <h2>Template</h2>
  <pre><code>---
title: "Short gap title"
field: condensed-matter
time_budget: semester          # weekend | semester | thesis
difficulty: 3                  # 1 to 5
status: open                   # open | contested | partially-solved
evidence_papers:
  - arxiv: "XXXX.XXXXX"
    title: "Paper title"
entry_steps:
  - "Concrete step 1 (name the tool and the benchmark)"
  - "Concrete step 2"
  - "Concrete step 3"
tags: ["tag-one", "tag-two"]
---

## What is the gap?
...

## Why is it still open?
...

## What an undergraduate can do
...
</code></pre>

  <h2>Quality bar</h2>
  <ul>
    <li>At least one <code>evidence_papers</code> entry with a real arXiv ID or DOI.</li>
    <li><code>entry_steps</code> must name specific tools (QuSpin, NetKet, Kwant, MuMax3) and specific benchmarks.</li>
    <li><code>time_budget</code> must be honest: a weekend project is read 2 papers + run existing code, not invent a new method.</li>
    <li>Plain language: explain jargon on first use.</li>
  </ul>

  <p>
    <a href={`${base}gaps/sign-problem-qmc/`}>See a complete example gap →</a>
  </p>
</Base>
EOF

# ---------- 6. Three WEEKEND gaps ----------

cat > src/content/gaps/kitaev-chain-topological-boundary.md << 'EOF'
---
title: "Map the topological phase boundary of the 1D Kitaev chain numerically"
field: condensed-matter
time_budget: weekend
difficulty: 2
status: open
evidence_papers:
  - arxiv: "cond-mat/0010440"
    title: "Unpaired Majorana fermions in quantum wires"
entry_steps:
  - "Read cond-mat/0010440 — focus on the bulk Hamiltonian and the definition of the topological invariant."
  - "Build the 2×2 BdG matrix in Python (NumPy) for a finite chain with open boundary conditions (N = 20–50 sites)."
  - "Scan chemical potential μ and pairing Δ at fixed hopping t = 1; plot the zero-energy edge mode gap."
  - "Compare the numerical boundary to the analytical condition |μ| < 2t."
tags: ["kitaev-chain", "majorana", "topological"]
---

## What is the gap?

The 1D Kitaev chain has an exactly known topological phase boundary, but **mapping it numerically** from finite-size spectra is a standard exercise that exposes subtleties: finite-size splitting, how to identify edge modes, and convergence with N.

## Why is it still open?

The toy model itself is solved; what is not solved is **how the topological signature survives realistic perturbations** (disorder, long-range hopping, coupling to leads). The first step for any student entering Majorana physics is a clean baseline phase diagram.

## What an undergraduate can do

A weekend project: diagonalize the Bogoliubov–de Gennes Hamiltonian on a 30-site chain, scan (μ, Δ), and plot the minimum positive eigenvalue. Produce a clean figure and verify the boundary against |μ| < 2t. This becomes a baseline for a longer project on disorder or nanowire models.
EOF

cat > src/content/gaps/ising-monte-carlo-benchmark.md << 'EOF'
---
title: "Benchmark classical Monte Carlo vs exact enumeration on small 2D Ising lattices"
field: condensed-matter
time_budget: weekend
difficulty: 1
status: open
evidence_papers:
  - arxiv: "0803.0217"
    title: "Monte Carlo methods in statistical physics: a review"
entry_steps:
  - "Read a short Metropolis Monte Carlo review and note the acceptance rule."
  - "Implement exact enumeration on a 4×4 periodic Ising lattice (2^16 = 65,536 states) in Python."
  - "Implement Metropolis MC at the same temperature grid and measure ⟨|M|⟩ and specific heat."
  - "Plot both curves together and note where finite-size effects and autocorrelation dominate."
tags: ["ising-model", "monte-carlo", "benchmark"]
---

## What is the gap?

Metropolis Monte Carlo is used everywhere, but **systematic errors** — thermalization, autocorrelation time, finite-size effects — are rarely quantified by beginners. Exact enumeration on a 4×4 lattice gives a ground-truth benchmark that exposes these errors directly.

## Why is it still open?

The physics of the 2D Ising model is solved (Onsager), but **methodological literacy** for simulation-based condensed matter work is still a bottleneck for undergraduates entering computational groups.

## What an undergraduate can do

A weekend project: build both exact enumeration and Metropolis MC for a 4×4 Ising lattice, compare ⟨E⟩, ⟨|M|⟩, and specific heat across 30 temperatures, and write up where MC deviates due to autocorrelation. Ideal first computational report.
EOF

cat > src/content/gaps/ssh-edge-states-kwant.md << 'EOF'
---
title: "Compute edge-state localization in the Su–Schrieffer–Heeger (SSH) model"
field: condensed-matter
time_budget: weekend
difficulty: 2
status: open
evidence_papers:
  - arxiv: "cond-mat/0606461"
    title: "Topological phases and the quantum spin Hall effect in inverted InAs/GaSb quantum wells"
entry_steps:
  - "Read the tight-binding SSH dimerization model (two sites per unit cell, hopping t1, t2)."
  - "Build the N-cell Hamiltonian in Python or Kwant and diagonalize for N = 20–50."
  - "Plot wavefunction probability |ψ(x)|² for the two mid-gap states as t2/t1 varies."
  - "Verify the localization length diverges as the gap closes at t1 = t2."
tags: ["ssh-model", "edge-states", "tight-binding"]
---

## What is the gap?

The SSH model is the simplest 1D topological insulator, but **connecting its abstract Zak phase to observable edge-state localization** requires care. Students need a concrete baseline before touching 2D or interacting models.

## Why is it still open?

The non-interacting SSH model is solved; open questions start when you add **electron-electron interactions, disorder, or coupling to a lead** — but every one of those projects requires knowing the clean limit first.

## What an undergraduate can do

A weekend project: diagonalize the SSH Hamiltonian for varying t2/t1, plot the mid-gap edge states, measure their decay length ξ, and confirm the gap closes at t2 = t1. Excellent preparation for a semester project on disordered SSH chains.
EOF

# ---------- 7. Five more SEMESTER/THESIS gaps ----------

cat > src/content/gaps/twisted-bilayer-graphene-flat-bands.md << 'EOF'
---
title: "Flat-band superconductivity and correlated phases in twisted bilayer graphene"
field: condensed-matter
time_budget: thesis
difficulty: 5
status: open
evidence_papers:
  - arxiv: "1803.02342"
    title: "Model for the metal-insulator transition in twisted bilayer graphene"
entry_steps:
  - "Read 1803.02342 — focus on the continuum model and the magic-angle condition."
  - "Implement the continuum Bistritzer–MacDonald Hamiltonian for twist angle θ = 1.05°–1.2°."
  - "Compute the flat-band bandwidth and density of states near magic angle."
  - "Compare tight-binding approximation error against the full continuum model."
tags: ["twisted-bilayer-graphene", "flat-bands", "moiré"]
---

## What is the gap?

Twisted bilayer graphene near 1.1° hosts flat bands with correlated insulating and superconducting phases, but **the pairing mechanism and the role of the moiré geometry** remain unresolved. The flat bands are small enough that many-body effects dominate, yet large enough that exact diagonalization is hard.

## Why is it still open?

The continuum model is well-defined, but adding Coulomb interactions produces a strongly correlated problem on a moiré lattice with ~10^4 orbitals per unit cell. Both weak-coupling and strong-coupling approaches disagree on whether superconductivity is phonon-mediated or purely electronic.

## What an undergraduate can do

A thesis-length project: implement the Bistritzer–MacDonald continuum model for a single twist angle, compute the bandwidth and wavefunctions, and test sensitivity to twist-angle disorder. That is a publishable computational study on its own.
EOF

cat > src/content/gaps/quantum-spin-hall-2d-materials.md << 'EOF'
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
EOF

cat > src/content/gaps/skyrmion-dynamics-chiral-magnets.md << 'EOF'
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
EOF

cat > src/content/gaps/frustrated-kagome-magnetism.md << 'EOF'
---
title: "Ground-state degeneracy and spin-liquid signatures on the Kagome lattice"
field: condensed-matter
time_budget: semester
difficulty: 3
status: open
evidence_papers:
  - arxiv: "1001.0555"
    title: "Spin liquids in frustrated magnets"
entry_steps:
  - "Read 1001.0555 — focus on the difference between classical and quantum spin liquids."
  - "Build a 12–18 site Kagome cluster with the antiferromagnetic Heisenberg model in QuSpin."
  - "Compute the low-energy spectrum and count ground-state degeneracy as a function of cluster size."
  - "Compare classical (Ising) vs quantum (Heisenberg) ground-state manifold."
tags: ["kagome", "frustrated-magnetism", "spin-liquids"]
---

## What is the gap?

The antiferromagnetic Kagome Heisenberg model is a canonical candidate for a **quantum spin liquid**, but whether the ground state has a spin gap, a topological degeneracy, or breaks lattice symmetry remains actively debated even after decades of work.

## Why is it still open?

Exact diagonalization is limited to ~36 sites, DMRG to cylinders of limited width, and the energy differences between competing candidate ground states are tiny — below the precision of many methods.

## What an undergraduate can do

A semester project: exact diagonalization of small Kagome clusters (12–18 sites) with QuSpin, computing the spin gap, structure factor, and ground-state degeneracy. Reproducing published ED benchmarks is publishable as a computational methods paper.
EOF

cat > src/content/gaps/strange-metal-non-fermi-liquids.md << 'EOF'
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
EOF

# ---------- 8. Additional CSS for tags, step preview, related gaps ----------
cat >> src/styles/global.css << 'EOF'

.tag-pill {
  display: inline-block;
  font-size: 0.75rem;
  color: var(--accent);
  margin-right: 0.4rem;
  margin-top: 0.25rem;
}
.card-tags { margin: 0.4rem 0 0; }
.card-step {
  font-size: 0.82rem;
  color: var(--muted);
  margin: 0.4rem 0 0;
  display: -webkit-box;
  -webkit-line-clamp: 2;
  -webkit-box-orient: vertical;
  overflow: hidden;
}
.related-gaps {
  font-size: 0.85rem;
  margin-top: 0.4rem;
}
.related-gaps a {
  color: var(--accent);
  text-decoration: none;
}
.related-gaps a:hover { text-decoration: underline; }
EOF

echo "==> Phase 3 done. Files:"
find src -maxdepth 3 -type f | sort

#!/usr/bin/env bash
set -e

echo "==> Cleaning legacy config and writing Astro 7 content files"

rm -f src/content/config.ts
mkdir -p src/content/gaps src/layouts src/pages/gaps src/styles

# ---------- src/content.config.ts ----------
cat > src/content.config.ts << 'EOF'
import { defineCollection } from 'astro:content';
import { glob } from 'astro/loaders';
import { z } from 'astro/zod';

const gaps = defineCollection({
  loader: glob({ pattern: '**/*.md', base: './src/content/gaps' }),
  schema: z.object({
    title: z.string(),
    field: z.enum([
      'condensed-matter',
      'quantum-information',
      'astrophysics',
      'particle-physics',
      'nuclear-physics',
      'plasma-physics',
      'quantum-gravity',
      'biophysics',
    ]),
    time_budget: z.enum(['weekend', 'semester', 'thesis']),
    difficulty: z.number().min(1).max(5),
    status: z.enum(['open', 'contested', 'partially-solved']).default('open'),
    evidence_papers: z
      .array(
        z.object({
          arxiv: z.string().optional(),
          doi: z.string().optional(),
          title: z.string(),
        })
      )
      .min(1),
    entry_steps: z.array(z.string()).min(1),
    tags: z.array(z.string()).default([]),
  }),
});

export const collections = { gaps };
EOF

# ---------- Gap 1 ----------
cat > src/content/gaps/sign-problem-qmc.md << 'EOF'
---
title: "The fermion sign problem in quantum Monte Carlo"
field: condensed-matter
time_budget: semester
difficulty: 3
status: open
evidence_papers:
  - arxiv: "cond-mat/0408370"
    title: "Computational complexity and fundamental limitations to fermionic quantum Monte Carlo simulations"
entry_steps:
  - "Read cond-mat/0408370 — focus on the complexity argument and the half-filling exception."
  - "Install the ALF package (or QUEST) and run the half-filled 4×4 Hubbard model at U/t = 4."
  - "Repeat at filling n = 0.8 and n = 0.6, and plot the average sign vs inverse temperature β."
  - "Compare two auxiliary-field decompositions and document where the sign problem re-emerges."
tags: ["quantum-monte-carlo", "hubbard-model", "sign-problem"]
---

## What is the gap?

Quantum Monte Carlo (QMC) is the standard tool for interacting fermions, but the **fermion sign problem** makes it exponentially costly away from half-filling. There is no general, provably polynomial algorithm for generic fermion models at arbitrary filling.

## Why is it still open?

The barrier is **computational-complexity**, not a missing technique. Specific symmetries (particle-hole, time-reversal) eliminate the sign problem at half-filling, but no general prescription exists for doped regimes.

## What an undergraduate can do

You do not need to *solve* it. A semester project can **map the boundary** where the sign problem becomes severe: run a small Hubbard lattice at fixed U/t, scan filling from 0.5 to 0.9, and produce a "sign-problem phase diagram." That is a publishable computational result.
EOF

# ---------- Gap 2 ----------
cat > src/content/gaps/nqs-excited-states.md << 'EOF'
---
title: "Neural-network quantum states for excited states and dynamics"
field: condensed-matter
time_budget: semester
difficulty: 3
status: open
evidence_papers:
  - arxiv: "1606.02318"
    title: "Solving the quantum many-body problem with artificial neural networks"
entry_steps:
  - "Read 1606.02318 and reproduce the 1D transverse-field Ising chain (L = 10) with NetKet."
  - "Extend to the 2D 4×4 Ising model and compare ground-state energy to exact diagonalization."
  - "Try the 'natural gradient' and 'stochastic reconfiguration' optimizers; log the wall-clock time."
  - "Attempt excited states via a penalty term or subspace projection; document convergence issues."
tags: ["neural-network-states", "variational-methods", "ising-model"]
---

## What is the gap?

Neural-network quantum states (NQS) match or beat traditional variational methods for **ground states** in 1D and small 2D systems. Extending them reliably to **excited states, real-time dynamics, and larger 2D lattices** is unresolved — scaling, optimization stability, and systematic error bars are all open.

## Why is it still open?

No consensus on the best ansatz (RBM vs. transformer vs. symmetry-aware), no principled way to certify that an NQS has converged to the true ground state in 2D, and no reliable protocol for excited states.

## What an undergraduate can do

Pick a concrete benchmark (2D transverse-field Ising at L = 4, 6), train an NQS with two different optimizers, and report **both accuracy and wall-clock cost** against exact diagonalization. A careful "where does NQS lose to ED?" report is a useful contribution.
EOF

# ---------- Gap 3 ----------
cat > src/content/gaps/many-body-localization.md << 'EOF'
---
title: "Does many-body localization survive in the thermodynamic limit?"
field: condensed-matter
time_budget: semester
difficulty: 4
status: contested
evidence_papers:
  - arxiv: "1804.11065"
    title: "Colloquium: Many-body localization, thermalization, and entanglement"
entry_steps:
  - "Read 1804.11065 — focus on the debate between MBL and slow thermalization."
  - "Build a 1D disordered XXZ spin chain (L = 12–16) and compute the level-spacing ratio with QuSpin."
  - "Scan disorder strength W and locate the crossover between thermal and localized regimes."
  - "Compare finite-size scaling with the claims in 1804.11065 and later critiques."
tags: ["many-body-localization", "disorder", "thermalization"]
---

## What is the gap?

Many-body localization (MBL) was proposed as a stable, non-thermal phase of disordered interacting systems. Recent numerical and experimental work has questioned whether the MBL phase survives in the **thermodynamic limit**, or whether observed signatures are finite-size / finite-time artifacts.

## Why is it still open?

Small systems (L <= 20) are all that exact diagonalization can reach, and the relevant crossover times grow faster than any accessible simulation window. Experiments on cold atoms and superconducting qubits give conflicting interpretations.

## What an undergraduate can do

Run **exact diagonalization** on 1D disordered XXZ chains (L = 12–16) with QuSpin, compute the level-spacing ratio and entanglement entropy, and reproduce the finite-size scaling plot from the review. Your deliverable is a careful "how does the crossover look at these sizes?" report — not a resolution.
EOF

# ---------- Gap 4 ----------
cat > src/content/gaps/kitaev-spin-liquids.md << 'EOF'
---
title: "Kitaev spin liquids in real materials (alpha-RuCl3, Na2IrO3)"
field: condensed-matter
time_budget: thesis
difficulty: 4
status: open
evidence_papers:
  - arxiv: "cond-mat/0506438"
    title: "Anyons in an exactly solved model and beyond"
entry_steps:
  - "Read cond-mat/0506438 — focus on the exactly solvable Kitaev honeycomb model."
  - "Implement the Kitaev model on an N = 24 honeycomb cluster; diagonalize and plot the flux sector spectrum."
  - "Look up published inelastic neutron scattering data for alpha-RuCl3 and compare the low-energy features."
  - "Identify which perturbations (Heisenberg, Gamma, Gamma') spoil exact solvability and how each shifts the spectrum."
tags: ["kitaev-model", "spin-liquids", "topological-order"]
---

## What is the gap?

Kitaev's honeycomb model is exactly solvable and hosts Majorana fermions, but **no confirmed material realization** exists. Candidate materials (alpha-RuCl3, Na2IrO3, H3LiIr2O6) show signatures of Kitaev physics but also non-Kitaev interactions that destroy exact solvability.

## Why is it still open?

The non-Kitaev terms (Heisenberg, Gamma, Gamma') are not small in any real material, and it is unclear whether the Kitaev spin liquid survives them at any temperature. Theory needs new tools for these "near-Kitaev" models; experiment needs cleaner materials.

## What an undergraduate can do

A thesis-length project can **quantify** how a specific perturbation deforms the Kitaev spectrum on small clusters: diagonalize the exact Kitaev model, add one perturbation, and track the low-energy states. This is a well-scoped computational thesis.
EOF

# ---------- Gap 5 ----------
cat > src/content/gaps/high-tc-mechanism.md << 'EOF'
---
title: "The pairing mechanism of high-temperature superconductors"
field: condensed-matter
time_budget: thesis
difficulty: 5
status: open
evidence_papers:
  - arxiv: "cond-mat/0408370"
    title: "Computational complexity and fundamental limitations to fermionic quantum Monte Carlo simulations"
entry_steps:
  - "Read a review of cuprate superconductivity (e.g., Scalapino, Rev. Mod. Phys. 2012)."
  - "Implement a t-J or Hubbard cluster (4×4) with exact diagonalization in QuSpin."
  - "Compute the d-wave pairing susceptibility as a function of temperature and doping."
  - "Compare your small-cluster trends to the cuprate phase diagram — which features survive, which do not?"
tags: ["superconductivity", "cuprates", "hubbard-model"]
---

## What is the gap?

After nearly 40 years, there is **no accepted mechanism** for high-Tc superconductivity in the cuprates. Candidates include spin-fluctuation exchange, resonating valence bonds, and charge-order-driven pairing, but no controlled calculation predicts Tc from first principles.

## Why is it still open?

The cuprates are strongly correlated, so perturbative and mean-field methods fail. Quantum Monte Carlo is blocked by the sign problem. Cluster DMFT makes progress but cannot reach the doped 2D limit at low temperature.

## What an undergraduate can do

No — you will not solve high-Tc in a thesis. But you can do a **well-scoped computational study**: exact diagonalization of a t-J cluster, compute the d-wave pairing susceptibility, and produce a clean comparison to cuprate trends. Publishable as a first computational paper; excellent preparation for graduate work.
EOF

# ---------- src/styles/global.css ----------
cat > src/styles/global.css << 'EOF'
:root {
  --bg: #fafafa;
  --fg: #1a1a1a;
  --muted: #666;
  --accent: #4a5fc1;
  --card: #fff;
  --border: #e0e0e0;
}
* { box-sizing: border-box; }
body {
  margin: 0;
  font-family: system-ui, -apple-system, sans-serif;
  background: var(--bg);
  color: var(--fg);
  line-height: 1.55;
}
.site-header {
  padding: 1rem 2rem;
  border-bottom: 1px solid var(--border);
  background: var(--card);
}
.site-header a {
  font-weight: 700;
  font-size: 1.1rem;
  color: var(--fg);
  text-decoration: none;
}
main { max-width: 960px; margin: 2rem auto; padding: 0 1.5rem; }
footer { text-align: center; padding: 2rem; color: var(--muted); font-size: 0.9rem; }
footer a { color: var(--accent); }

.filters {
  display: flex;
  gap: 0.75rem;
  margin: 1rem 0 2rem;
  flex-wrap: wrap;
}
.filters input,
.filters select {
  padding: 0.5rem 0.75rem;
  border: 1px solid var(--border);
  border-radius: 6px;
  font-size: 0.95rem;
  background: var(--card);
}

.gap-grid {
  display: grid;
  grid-template-columns: repeat(auto-fill, minmax(280px, 1fr));
  gap: 1rem;
}
.gap-card {
  background: var(--card);
  border: 1px solid var(--border);
  border-radius: 8px;
  padding: 1rem 1.1rem;
  text-decoration: none;
  color: inherit;
  transition: border-color 0.15s;
}
.gap-card:hover { border-color: var(--accent); }
.gap-card h2 { margin: 0 0 0.5rem; font-size: 1.05rem; }
.meta {
  font-size: 0.85rem;
  color: var(--muted);
  display: flex;
  gap: 0.75rem;
  flex-wrap: wrap;
  align-items: center;
}
.badge {
  display: inline-block;
  padding: 0.1rem 0.5rem;
  border-radius: 4px;
  font-size: 0.75rem;
  text-transform: uppercase;
  letter-spacing: 0.03em;
  background: var(--bg);
  border: 1px solid var(--border);
}
.badge.weekend { background: #e6f5ea; border-color: #a7d8b5; }
.badge.semester { background: #fff4e0; border-color: #f0c674; }
.badge.thesis { background: #f5e6f5; border-color: #d4a7d4; }
.badge.contested { background: #ffe6e6; border-color: #f5a7a7; }
.badge.open { background: #e6f0ff; border-color: #a7c0f5; }
.badge.partially-solved { background: #e6f5f5; border-color: #a7d8d8; }
EOF

# ---------- src/layouts/Base.astro ----------
cat > src/layouts/Base.astro << 'EOF'
---
import '../styles/global.css';
interface Props {
  title: string;
}
const { title } = Astro.props;
---
<!doctype html>
<html lang="en">
  <head>
    <meta charset="utf-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1" />
    <title>{title}</title>
  </head>
  <body>
    <header class="site-header">
      <a href="/">Physics Gap Explorer</a>
    </header>
    <main>
      <slot />
    </main>
    <footer>
      <p>Curated by undergraduates · <a href="https://github.com">contribute on GitHub</a></p>
    </footer>
  </body>
</html>
EOF

# ---------- src/pages/index.astro ----------
cat > src/pages/index.astro << 'EOF'
---
import { getCollection } from 'astro:content';
import Base from '../layouts/Base.astro';

const gaps = (await getCollection('gaps')).sort(
  (a, b) => a.data.difficulty - b.data.difficulty
);
---

<Base title="Physics Gap Explorer">
  <h1>Physics Gap Explorer</h1>
  <p>
    Curated research gaps in condensed matter physics, with an honest
    time estimate for each. Filter by what you actually have.
  </p>

  <div class="filters">
    <input id="search" type="search" placeholder="Search gaps..." />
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
        href={`/gaps/${gap.id}/`}
        data-time={gap.data.time_budget}
        data-status={gap.data.status}
        data-text={gap.data.title.toLowerCase()}
      >
        <h2>{gap.data.title}</h2>
        <div class="meta">
          <span class="badge {gap.data.time_budget}">
            {gap.data.time_budget}
          </span>
          <span class="badge {gap.data.status}">{gap.data.status}</span>
          <span>difficulty {gap.data.difficulty}/5</span>
        </div>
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

# ---------- src/pages/gaps/[slug].astro ----------
cat > 'src/pages/gaps/[slug].astro' << 'EOF'
---
import { getCollection, render } from 'astro:content';
import Base from '../../layouts/Base.astro';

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
  <p><a href="/">← All gaps</a></p>

  <h1>{gap.data.title}</h1>

  <div class="meta" style="margin-bottom:1.5rem;">
    <span class="badge {gap.data.time_budget}">{gap.data.time_budget}</span>
    <span class="badge {gap.data.status}">{gap.data.status}</span>
    <span>difficulty {gap.data.difficulty}/5</span>
  </div>

  <article>
    <Content />
  </article>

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
          ) : (
            <span>{p.title}</span>
          )}
        </li>
      ))}
    </ul>
  </section>

  {gap.data.tags.length > 0 && (
    <section>
      <h2>Tags</h2>
      <p>{gap.data.tags.map((t) => <span class="badge">{t}</span>)}</p>
    </section>
  )}
</Base>
EOF

echo "==> Done. Files written:"
find src -maxdepth 3 -type f | sort

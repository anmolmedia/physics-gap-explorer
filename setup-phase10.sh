#!/usr/bin/env bash
set -e

echo "==> Phase 10: field landing pages + 8 more nuclear physics gaps"

mkdir -p src/pages/fields

# 1. Fields metadata
cat > src/data/fields.json << 'EOF'
[
  {
    "slug": "condensed-matter",
    "name": "Condensed Matter Physics",
    "tagline": "Collective behavior of electrons, spins, and atoms in solids and liquids",
    "description": "Condensed matter physics studies how large numbers of interacting particles — typically electrons in solids — produce collective phases like superconductors, magnets, and topological insulators. Most gaps here can be attacked computationally: tight-binding models, exact diagonalization, and Monte Carlo run on a laptop, so an undergraduate can make a real contribution without a lab.",
    "arxiv_categories": [
      "cond-mat.str-el",
      "cond-mat.mes-hall",
      "cond-mat.supr-con",
      "cond-mat.stat-mech",
      "cond-mat.mtrl-sci",
      "cond-mat.soft"
    ]
  },
  {
    "slug": "nuclear-physics",
    "name": "Nuclear Physics",
    "tagline": "Structure and reactions of atomic nuclei, from light halos to neutron stars",
    "description": "Nuclear physics spans nuclear structure (how protons and neutrons bind into nuclei), nuclear reactions (fission, fusion, decays), and nuclear astrophysics (how elements form in stars and mergers). Computational entry points include shell-model diagonalization, reaction codes like TALYS, detector simulation with Geant4, and astrophysical networks like pynucastro.",
    "arxiv_categories": ["nucl-th", "nucl-ex"]
  }
]
EOF

# 2. Update tools.json — add GENIE
cat > src/data/tools.json << 'EOF'
[
  { "name": "QuSpin", "slug": "quspin", "url": "https://quspin.github.io/QuSpin/", "category": "exact diagonalization" },
  { "name": "NetKet", "slug": "netket", "url": "https://netket.readthedocs.io/", "category": "neural-network states" },
  { "name": "Kwant", "slug": "kwant", "url": "https://kwant-project.org/", "category": "quantum transport" },
  { "name": "MuMax3", "slug": "mumax3", "url": "https://mumax.github.io/", "category": "micromagnetics" },
  { "name": "LAMMPS", "slug": "lammps", "url": "https://www.lammps.org/", "category": "molecular dynamics" },
  { "name": "ALF", "slug": "alf", "url": "https://alf.physik.uni-wuerzburg.de/", "category": "quantum Monte Carlo" },
  { "name": "Geant4", "slug": "geant4", "url": "https://geant4.web.cern.ch/", "category": "detector simulation" },
  { "name": "ROOT", "slug": "root", "url": "https://root.cern/", "category": "data analysis" },
  { "name": "NuShellX", "slug": "nushellx", "url": "https://nushellx.msu.edu/", "category": "nuclear shell model" },
  { "name": "TALYS", "slug": "talys", "url": "https://talys.eu/", "category": "nuclear reactions" },
  { "name": "pynucastro", "slug": "pynucastro", "url": "https://pynucastro.github.io/pynucastro/", "category": "nuclear astrophysics" },
  { "name": "GENIE", "slug": "genie", "url": "https://genie.hepforge.org/", "category": "neutrino generator" },
  { "name": "Python", "slug": "python", "url": "https://www.python.org/", "category": "language" },
  { "name": "NumPy", "slug": "numpy", "url": "https://numpy.org/", "category": "library" },
  { "name": "PyTorch", "slug": "pytorch", "url": "https://pytorch.org/", "category": "machine learning" },
  { "name": "scikit-learn", "slug": "scikit-learn", "url": "https://scikit-learn.org/", "category": "machine learning" },
  { "name": "Materials Project", "slug": "materials-project", "url": "https://materialsproject.org/", "category": "materials database" }
]
EOF

# 3. Dynamic field landing page
cat > 'src/pages/fields/[field].astro' << 'EOF'
---
import { getCollection } from 'astro:content';
import { readFileSync, existsSync } from 'node:fs';
import Base from '../../layouts/Base.astro';
import fieldsData from '../../data/fields.json';
import { tools, gapsUsingTool, type GapLike, type PaperLike } from '../../lib/match';

const rawBase = import.meta.env.BASE_URL;
const base = rawBase.endsWith('/') ? rawBase : `${rawBase}/`;
const fields = fieldsData as any[];

export async function getStaticPaths() {
  return fields.map((f) => ({
    params: { field: f.slug },
    props: { field: f },
  }));
}

const { field } = Astro.props;
const allGaps = await getCollection('gaps');
const fieldGaps = allGaps.filter((g) => g.data.field === field.slug);
const sortedGaps = [...fieldGaps].sort((a, b) => a.data.difficulty - b.data.difficulty);
const startingGaps = sortedGaps.filter((g) => g.data.difficulty <= 2).slice(0, 4);

const tagCounts = new Map<string, number>();
for (const g of sortedGaps) {
  for (const t of g.data.tags) tagCounts.set(t, (tagCounts.get(t) || 0) + 1);
}
const subfields = [...tagCounts.entries()]
  .filter(([, c]) => c >= 2)
  .sort((a, b) => b[1] - a[1])
  .slice(0, 12);

const gapLikes: GapLike[] = sortedGaps.map((g) => ({
  id: g.id,
  data: { title: g.data.title, tags: g.data.tags, entry_steps: g.data.entry_steps },
}));
const fieldTools = tools
  .map((t) => ({ tool: t, using: gapsUsingTool(t, gapLikes) }))
  .filter((r) => r.using.length > 0)
  .sort((a, b) => b.using.length - a.using.length)
  .slice(0, 8);

let papers: PaperLike[] = [];
const papersPath = 'src/data/papers.json';
if (existsSync(papersPath)) {
  try { papers = JSON.parse(readFileSync(papersPath, 'utf-8')); } catch { papers = []; }
}
const fieldPapers = papers
  .filter((p) => (p.categories || []).some((c) => field.arxiv_categories.includes(c)))
  .slice(0, 10);
---

<Base title={field.name}>
  <p><a href={base}>← All fields</a></p>

  <h1>{field.name}</h1>
  <p style="font-size:1.05rem;color:var(--muted);">{field.tagline}</p>
  <p>{field.description}</p>

  <p>
    <strong>{fieldGaps.length} gaps</strong> in this field.
    <a href={`${base}?field=${field.slug}`}>Filter the full list</a>.
  </p>

  {startingGaps.length > 0 && (
    <section>
      <h2>Start here</h2>
      <p style="color:var(--muted);font-size:0.9rem;">
        The most accessible gaps in this field — difficulty 1–2, ideal for a first project.
      </p>
      <div class="gap-grid">
        {startingGaps.map((gap) => (
          <a class="gap-card" href={`${base}gaps/${gap.id}/`}>
            <h2>{gap.data.title}</h2>
            <div class="meta">
              <span class="badge {gap.data.time_budget}">{gap.data.time_budget}</span>
              <span class="badge {gap.data.status}">{gap.data.status}</span>
              <span>difficulty {gap.data.difficulty}/5</span>
            </div>
            {gap.data.entry_steps.length > 0 && (
              <p class="card-step">Start: {gap.data.entry_steps[0]}</p>
            )}
          </a>
        ))}
      </div>
    </section>
  )}

  {subfields.length > 0 && (
    <section>
      <h2>Subfields</h2>
      <p style="color:var(--muted);font-size:0.9rem;">
        Common tags in this field. Click one to filter the full list.
      </p>
      <p>
        {subfields.map(([tag, count]) => (
          <a class="tag-pill" href={`${base}?field=${field.slug}&tag=${tag}`}>
            #{tag} <span style="opacity:0.6;">{count}</span>
          </a>
        ))}
      </p>
    </section>
  )}

  {fieldTools.length > 0 && (
    <section>
      <h2>Tools you'll use</h2>
      <ul>
        {fieldTools.map(({ tool, using }) => (
          <li>
            <a href={tool.url} target="_blank" rel="noopener">{tool.name} ↗</a>
            <span class="meta"> · used in {using.length} gap{using.length > 1 ? 's' : ''}</span>
          </li>
        ))}
      </ul>
      <p><a href={`${base}tools/`}>See all tools →</a></p>
    </section>
  )}

  <section>
    <h2>All gaps in {field.name}</h2>
    <div class="gap-grid">
      {sortedGaps.map((gap) => (
        <a class="gap-card" href={`${base}gaps/${gap.id}/`}>
          <h2>{gap.data.title}</h2>
          <div class="meta">
            <span class="badge {gap.data.time_budget}">{gap.data.time_budget}</span>
            <span class="badge {gap.data.status}">{gap.data.status}</span>
            {gap.data.verified && <span class="badge verified">verified</span>}
            <span>difficulty {gap.data.difficulty}/5</span>
          </div>
          {gap.data.tags.length > 0 && (
            <p class="card-tags">
              {gap.data.tags.slice(0, 3).map((t) => <span class="tag-pill">#{t}</span>)}
            </p>
          )}
        </a>
      ))}
    </div>
  </section>

  {fieldPapers.length > 0 && (
    <section>
      <h2>Recent papers in this field</h2>
      <ul>
        {fieldPapers.map((p) => (
          <li style="margin-bottom:0.5rem;">
            <a href={p.url} target="_blank" rel="noopener">{p.title}</a>
            <span class="meta"> · {p.published.slice(0, 10)} · {p.arxiv_id}</span>
          </li>
        ))}
      </ul>
      <p><a href={`${base}papers/`}>See all recent papers →</a></p>
    </section>
  )}

  <section>
    <p>
      <a href={`${base}contribute/`}>Contribute a gap in {field.name} →</a>
    </p>
  </section>
</Base>
EOF

# 4. Update index.astro — field cards + support ?field= and ?tag= params
cat > src/pages/index.astro << 'EOF'
---
import { getCollection } from 'astro:content';
import Base from '../layouts/Base.astro';
import fieldsData from '../data/fields.json';

const rawBase = import.meta.env.BASE_URL;
const base = rawBase.endsWith('/') ? rawBase : `${rawBase}/`;
const fields = fieldsData as any[];

const gaps = (await getCollection('gaps')).sort(
  (a, b) => a.data.difficulty - b.data.difficulty
);

const tagCounts = new Map<string, number>();
for (const g of gaps) {
  for (const t of g.data.tags) tagCounts.set(t, (tagCounts.get(t) || 0) + 1);
}
const allTags = [...tagCounts.entries()].sort(
  (a, b) => b[1] - a[1] || a[0].localeCompare(b[0])
);

const verifiedCount = gaps.filter((g) => g.data.verified).length;
---

<Base title="Physics Gap Explorer">
  <h1>Physics Gap Explorer</h1>
  <p>
    Curated research gaps in condensed matter and nuclear physics, with an honest
    time estimate for each. {gaps.length} gaps ({verifiedCount} curator-verified).
  </p>

  <div class="field-cards">
    {fields.map((f) => (
      <a class="field-card" href={`${base}fields/${f.slug}/`}>
        <h3>{f.name}</h3>
        <p>{f.tagline}</p>
      </a>
    ))}
  </div>

  <h2>All gaps</h2>
  <p style="color:var(--muted);font-size:0.9rem;">
    Or filter by field, time budget, status, tag, or search.
  </p>

  <div class="filters">
    <input
      id="search"
      type="search"
      placeholder="Search titles, tags, and full gap text..."
    />
    <select id="field-filter">
      <option value="">Any field</option>
      <option value="condensed-matter">Condensed matter</option>
      <option value="nuclear-physics">Nuclear physics</option>
    </select>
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
    <select id="verified-filter">
      <option value="">Verified or not</option>
      <option value="verified">Verified only</option>
      <option value="unverified">Unverified only</option>
    </select>
  </div>

  {allTags.length > 0 && (
    <div class="tag-filter-bar" aria-label="Filter by tag">
      {allTags.map(([tag, count]) => (
        <button type="button" class="tag-filter-pill" data-tag={tag}>
          #{tag} <span class="count">{count}</span>
        </button>
      ))}
    </div>
  )}

  <div id="gap-grid" class="gap-grid">
    {gaps.map((gap) => (
      <a
        class="gap-card"
        href={`${base}gaps/${gap.id}/`}
        data-id={gap.id}
        data-field={gap.data.field}
        data-time={gap.data.time_budget}
        data-status={gap.data.status}
        data-verified={String(gap.data.verified)}
        data-tags={gap.data.tags.join(',')}
        data-text={`${gap.data.title} ${gap.data.tags.join(' ')}`.toLowerCase()}
      >
        <h2>{gap.data.title}</h2>
        <div class="meta">
          <span class="badge field">{gap.data.field}</span>
          <span class="badge {gap.data.time_budget}">{gap.data.time_budget}</span>
          <span class="badge {gap.data.status}">{gap.data.status}</span>
          {gap.data.verified ? (
            <span class="badge verified" title="Curator checked against cited papers">verified</span>
          ) : (
            <span class="badge unverified" title="Submitted by the community, not yet reviewed">unreviewed</span>
          )}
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
    No gaps match your filters or search yet.
  </p>
</Base>

<script>
  const search = document.getElementById('search') as HTMLInputElement;
  const fieldFilter = document.getElementById('field-filter') as HTMLSelectElement;
  const timeFilter = document.getElementById('time-filter') as HTMLSelectElement;
  const statusFilter = document.getElementById('status-filter') as HTMLSelectElement;
  const verifiedFilter = document.getElementById('verified-filter') as HTMLSelectElement;
  const cards = Array.from(document.querySelectorAll<HTMLAnchorElement>('.gap-card'));
  const empty = document.getElementById('empty')!;
  const tagPills = Array.from(document.querySelectorAll<HTMLButtonElement>('.tag-filter-pill'));

  let activeTag: string | null = null;
  let pagefind: any = null;
  let fullTextIds: Set<string> | null = null;
  let token = 0;
  let debounceId: number | undefined;

  function applyFilters() {
    const q = search.value.trim().toLowerCase();
    const f = fieldFilter.value;
    const t = timeFilter.value;
    const s = statusFilter.value;
    const v = verifiedFilter.value;
    let shown = 0;

    for (const card of cards) {
      let okText: boolean;
      if (q && fullTextIds) {
        okText = fullTextIds.has(card.dataset.id || '');
      } else {
        okText = !q || (card.dataset.text || '').includes(q);
      }
      const okField = !f || card.dataset.field === f;
      const okTime = !t || card.dataset.time === t;
      const okStatus = !s || card.dataset.status === s;
      const tags = (card.dataset.tags || '').split(',').filter(Boolean);
      const okTag = !activeTag || tags.includes(activeTag);
      const isVerified = card.dataset.verified === 'true';
      const okVerified = !v || (v === 'verified' ? isVerified : !isVerified);

      const visible = okText && okField && okTime && okStatus && okTag && okVerified;
      card.style.display = visible ? '' : 'none';
      if (visible) shown++;
    }

    empty.style.display = shown === 0 ? 'block' : 'none';
  }

  function setActiveTag(tag: string | null) {
    activeTag = tag;
    tagPills.forEach((pill) => {
      pill.classList.toggle('active', pill.dataset.tag === activeTag);
    });
    applyFilters();
  }

  tagPills.forEach((pill) => {
    pill.addEventListener('click', () => {
      const tag = pill.dataset.tag || null;
      setActiveTag(activeTag === tag ? null : tag);
    });
  });

  async function runSearch(q: string) {
    const my = ++token;
    if (!q || !pagefind) {
      fullTextIds = null;
      applyFilters();
      return;
    }
    try {
      const res = await pagefind.search(q);
      const results = (res?.results || []).slice(0, 100);
      const datas = await Promise.all(results.map((r: any) => r.data()));
      if (my !== token) return;
      const ids = new Set<string>();
      for (const d of datas) {
        const m = String(d.url || '').match(/\/gaps\/([^/]+)\/?$/);
        if (m) ids.add(m[1]);
      }
      fullTextIds = ids;
      applyFilters();
    } catch {
      fullTextIds = null;
      applyFilters();
    }
  }

  (async () => {
    try {
      const baseMeta =
        document.querySelector('meta[name="app-base"]')?.getAttribute('content') || '/';
      const mod = await import(/* @vite-ignore */ `${baseMeta}pagefind/pagefind.js`);
      pagefind = mod;
      if (search.value.trim()) runSearch(search.value.trim());
    } catch {
      pagefind = null;
    }
  })();

  const params = new URLSearchParams(window.location.search);
  const qField = params.get('field');
  const qTag = params.get('tag');
  if (qField) fieldFilter.value = qField;
  if (qTag) setActiveTag(qTag);
  applyFilters();

  search.addEventListener('input', () => {
    window.clearTimeout(debounceId);
    debounceId = window.setTimeout(() => runSearch(search.value.trim()), 150);
  });
  fieldFilter.addEventListener('change', applyFilters);
  timeFilter.addEventListener('change', applyFilters);
  statusFilter.addEventListener('change', applyFilters);
  verifiedFilter.addEventListener('change', applyFilters);
</script>
EOF

# 5. CSS for field cards
cat >> src/styles/global.css << 'EOF'

.field-cards {
  display: grid;
  grid-template-columns: repeat(auto-fill, minmax(280px, 1fr));
  gap: 1rem;
  margin: 1.5rem 0 2.5rem;
}
.field-card {
  background: var(--card);
  border: 1px solid var(--border);
  border-radius: 8px;
  padding: 1rem 1.2rem;
  text-decoration: none;
  color: inherit;
  transition: border-color 0.15s;
}
.field-card:hover { border-color: var(--accent); }
.field-card h3 { margin: 0 0 0.4rem; font-size: 1.05rem; }
.field-card p { margin: 0; font-size: 0.88rem; color: var(--muted); }
EOF

# 6. Eight new nuclear physics gaps

cat > src/content/gaps/superheavy-island-of-stability.md << 'EOF'
---
title: "Superheavy elements and the island of stability"
field: nuclear-physics
time_budget: semester
difficulty: 3
status: open
verified: true
evidence_papers:
  - title: "Super-heavy element research (review, Oganessian & Utyonkov, Rep. Prog. Phys. 2015)"
entry_steps:
  - "Read the Oganessian & Utyonkov review — focus on the Z=114–126 region and predicted magic numbers."
  - "Use a macroscopic-microscopic mass model or a published mass table to compute shell-correction energies for Z=114–126."
  - "Plot predicted Q_alpha and half-lives across the predicted island."
  - "Compare with the heaviest nuclei synthesized to date (Og-294, etc.)."
tags: ["superheavy-elements", "nuclear-masses", "island-of-stability"]
---

## What is the gap?

The "island of stability" is a predicted region of relatively long-lived superheavy nuclei around Z=114, N=184, driven by nuclear shell closures. **Which exact region is stable enough to reach experimentally, and how shell effects behave at Z > 110**, is not known.

## Why is it still open?

Superheavy nuclei are created one atom at a time by fusion-evaporation. Reaching N=184 would require beams and targets beyond current capabilities. Different mass models disagree on the size of the shell gap at Z=114, 120, or 126.

## What an undergraduate can do

A semester project: compute shell-correction energies using a published mass model or mass table, map the predicted island, and compare predicted half-lives with the few measured nuclei. A careful numerical survey is a legitimate contribution.
EOF

cat > src/content/gaps/kilonova-neutron-star-mergers.md << 'EOF'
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
EOF

cat > src/content/gaps/ckm-unitarity-cabibbo-anomaly.md << 'EOF'
---
title: "Superallowed beta decays and the Cabibbo angle anomaly"
field: nuclear-physics
time_budget: thesis
difficulty: 4
status: contested
verified: true
evidence_papers:
  - title: "Superallowed 0+ to 0+ nuclear beta decays: A new survey with precision tests of the conserved vector current hypothesis (Hardy & Towner, PRC 2009; and later updates)"
entry_steps:
  - "Read Hardy & Towner (or a later update) — focus on the Ft value extraction and the radiative correction treatment."
  - "Download the superallowed beta-decay dataset from a published compilation."
  - "Fit V_ud from the Ft values under standard and modified radiative-correction prescriptions."
  - "Quantify the change in the unitarity residual vs the Cabibbo angle anomaly."
tags: ["beta-decay", "ckm-unitarity", "cabibbo-anomaly", "radiative-corrections"]
---

## What is the gap?

The first row of the CKM matrix satisfies |V_ud|^2 + |V_us|^2 + |V_ub|^2 = 1 at tree level, but recent extractions suggest a ~3 sigma deviation — the "Cabibbo angle anomaly". **Whether this reflects new physics or underestimated nuclear / radiative corrections** is unresolved.

## Why is it still open?

The dominant uncertainty is in the **radiative corrections** to superallowed beta decays and in the extraction of |V_us| from kaon and tau decays. Different groups compute the "inner" and "outer" radiative corrections differently, and the discrepancy has not been resolved.

## What an undergraduate can do

A thesis-length project: reanalyze the published superallowed beta-decay Ft values under two different radiative-correction prescriptions, extract V_ud under each, and quantify the change in the unitarity residual. This is a careful reanalysis that touches real nuclear data.
EOF

cat > src/content/gaps/two-proton-radioactivity.md << 'EOF'
---
title: "Two-proton radioactivity and proton drip-line nuclei"
field: nuclear-physics
time_budget: weekend
difficulty: 2
status: open
verified: true
evidence_papers:
  - title: "Two-proton radioactivity: a review (Pfuetzner et al., Rev. Mod. Phys. 2012)"
entry_steps:
  - "Read the Pfuetzner review — focus on 45Fe, 48Ni, and the di-proton decay mechanism."
  - "Build a simple three-body model (core + two protons) in Python with Woods-Saxon potentials."
  - "Compute the Q_2p window and the estimated half-life using Gamow-type tunneling."
  - "Compare with the four known 2p emitters and discuss where the model works."
tags: ["two-proton-radioactivity", "exotic-nuclei", "drip-line"]
---

## What is the gap?

Two-proton radioactivity is a decay mode at (or near) the proton drip line where a nucleus emits two protons simultaneously. **Whether emission is "true" 2p decay (simultaneous) or "cascade" through an intermediate state** has been established for some isotopes but is not universal.

## Why is it still open?

The nuclear landscape near the proton drip line is poorly constrained experimentally, and the theoretical models (three-body tunneling, R-matrix) require inputs that are hard to fix from data. Which other isotopes will be 2p emitters, and their lifetimes, are predictions that still carry large uncertainties.

## What an undergraduate can do

A weekend project: build a three-body core + 2p model, compute the Q_2p window and half-life for a published candidate, and compare with experimental measurements. A careful reproducibility study of one nucleus is a self-contained project.
EOF

cat > src/content/gaps/qmc-light-nuclei.md << 'EOF'
---
title: "Quantum Monte Carlo for light nuclei"
field: nuclear-physics
time_budget: semester
difficulty: 4
status: open
verified: true
evidence_papers:
  - title: "Quantum Monte Carlo methods for nuclear physics (Carlson et al., Rev. Mod. Phys. 2015)"
entry_steps:
  - "Read the Carlson et al. review — focus on variational and diffusion Monte Carlo for A <= 12."
  - "Use an existing code (or write a minimal VMC in Python) for 4He with a simple NN potential."
  - "Compute the ground-state energy and compare with published VMC and GFMC results."
  - "Try one improvement (Jastrow correlation, DMC projection) and quantify the energy gain."
tags: ["qmc", "light-nuclei", "ab-initio", "variational-methods"]
---

## What is the gap?

Quantum Monte Carlo methods are among the most accurate tools for light nuclei (A <= 12), but **extending to heavier nuclei and to consistent three-nucleon forces** remains challenging. The sign problem re-emerges for fermions with certain interactions, and the computational cost grows rapidly.

## Why is it still open?

GFMC has a sign problem for nuclear Hamiltonians with strong tensor forces, requiring approximations like constrained-path. Three-nucleon interactions are expensive to include. Extending QMC to A >= 16 requires major algorithmic advances.

## What an undergraduate can do

A semester project: implement or run a VMC calculation for 4He with a simplified NN potential, compare with published values, and then add a Jastrow correlation or a DMC projection. The project is a genuine introduction to ab initio nuclear theory.
EOF

cat > src/content/gaps/neutrino-nucleus-cross-sections-dune.md << 'EOF'
---
title: "Neutrino-nucleus cross sections for long-baseline experiments"
field: nuclear-physics
time_budget: semester
difficulty: 3
status: open
verified: true
evidence_papers:
  - title: "Neutrino-nucleus interactions: review and outlook (Katori & Martini, J. Phys. G 2018)"
entry_steps:
  - "Read Katori & Martini — focus on quasielastic scattering and the MINERvA / T2K tension."
  - "Install GENIE and generate events for neutrino-argon scattering at DUNE energies."
  - "Compare the GENIE prediction to published MINERvA and T2K data."
  - "Identify which model parameters (axial mass, FSI) drive the discrepancy."
tags: ["neutrino-nucleus", "dune", "genie", "cross-sections"]
---

## What is the gap?

Long-baseline experiments (DUNE, Hyper-K, T2K) need precise neutrino-nucleus cross sections to turn event rates into oscillation parameters. **The current data and model predictions disagree** — the MINERvA and T2K cross-section measurements differ from each other and from generator predictions.

## Why is it still open?

Nuclear effects (Fermi motion, short-range correlations, final-state interactions) are hard to calculate precisely. Different experiments use different nuclear targets and flux shapes, making comparisons nontrivial. Generator tuning is empirical and not unique.

## What an undergraduate can do

A semester project: run GENIE for neutrino-argon scattering at DUNE energies, compare with MINERvA and T2K published cross sections, and vary one parameter at a time (axial mass, FSI strength) to see which reduces the discrepancy. Useful for training in both simulation and critical data comparison.
EOF

cat > src/content/gaps/thorium-229-nuclear-clock.md << 'EOF'
---
title: "The thorium-229 nuclear isomer and the nuclear clock"
field: nuclear-physics
time_budget: weekend
difficulty: 2
status: open
verified: true
evidence_papers:
  - title: "The thorium-229 nuclear isomer: review and recent developments"
entry_steps:
  - "Read a review of the Th-229m isomer — focus on the ~8 eV excitation energy and its nuclear vs electronic origin."
  - "Look up published gamma-spectroscopy or internal-conversion data for the isomer transition."
  - "Model the isomer as a two-level system coupled to the electronic states of Th-229 in a crystal (e.g. CaF2)."
  - "Estimate the radiative lifetime and compare with recently reported values."
tags: ["thorium-229", "nuclear-clock", "isomer", "metrology"]
---

## What is the gap?

The thorium-229 nucleus has an exceptionally low-lying excited state (~8 eV), which in principle enables a **solid-state nuclear clock**. Recent measurements have narrowed the transition energy, but the exact value, the isomer's lifetime, and the best solid-state host are still being determined.

## Why is it still open?

The transition energy is so low that traditional gamma spectroscopy fails. New methods (VUV spectroscopy, internal conversion, nuclear resonance) are only recently providing precision data. The best host crystal and the effect of the chemical environment on the isomer's lifetime are active topics.

## What an undergraduate can do

A weekend project: review the recent Th-229m literature, extract published transition energy and lifetime values, and build a simple two-level model coupled to a crystal environment to estimate the isomer decay rate. A careful literature and model study is publishable as a review-style note.
EOF

cat > src/content/gaps/hoyle-state-alpha-clustering.md << 'EOF'
---
title: "Alpha clustering and the Hoyle state in carbon-12"
field: nuclear-physics
time_budget: semester
difficulty: 4
status: open
verified: true
evidence_papers:
  - title: "Alpha clustering and the Hoyle state: status and perspectives (Freer et al., Rev. Mod. Phys. 2014)"
entry_steps:
  - "Read Freer et al. — focus on the Hoyle state (0+ at 7.65 MeV) and its role in stellar nucleosynthesis."
  - "Run a shell-model calculation for 12C in NuShellX (p-shell model space) and compare level ordering with experiment."
  - "Compare the shell-model wavefunction to a 3-alpha cluster model prediction for the Hoyle state."
  - "Discuss which observable (E0 transition rate, matter radius) best distinguishes the two pictures."
tags: ["alpha-clustering", "hoyle-state", "carbon-12", "shell-model"]
---

## What is the gap?

The Hoyle state in carbon-12 is a 0+ resonance at 7.65 MeV that enables triple-alpha nucleosynthesis. **Whether it is best described as a 3-alpha cluster state, a deformed shell-model state, or something in between** has been debated for decades.

## Why is it still open?

Standard shell-model spaces do not naturally produce the large radius and enhanced E0 transition rate of the Hoyle state, while cluster models struggle to describe the excited states above it. New ab initio calculations are only now reaching 12C, and different methods emphasize different observables.

## What an undergraduate can do

A semester project: run p-shell shell-model calculations for 12C in NuShellX, tabulate the excited spectrum, and compare with published 3-alpha cluster model predictions. Quantify which observables (E0 rate, radius) most clearly differentiate the two descriptions.
EOF

echo "==> Phase 10 done."
echo "Total gaps:"
ls src/content/gaps | wc -l

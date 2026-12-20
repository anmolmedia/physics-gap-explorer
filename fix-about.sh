#!/usr/bin/env bash
set -e

echo "==> Fixing about.astro brace escaping"

cat > src/pages/about.astro << 'EOF'
---
import Base from '../layouts/Base.astro';
const rawBase = import.meta.env.BASE_URL;
const base = rawBase.endsWith('/') ? rawBase : `${rawBase}/`;
const year = new Date().getFullYear();
const bibtex = `@misc{physicsgapexplorer,
  author       = {{Physics Gap Explorer Contributors}},
  title        = {Physics Gap Explorer: A curated map of research gaps for undergraduates},
  year         = {2026},
  howpublished = {\\url{https://anmolmedia.github.io/physics-gap-explorer/}},
  note         = {Accessed: 2026}
}`;
---

<Base title="About">
  <h1>About Physics Gap Explorer</h1>

  <p>
    Physics Gap Explorer is a curated map of open research gaps in
    <strong>condensed matter physics</strong> and <strong>nuclear physics</strong>,
    written for undergraduates who want a concrete starting point for a first
    research project.
  </p>

  <h2>What is a "gap"?</h2>
  <p>
    A gap is a specific limitation, contradiction, or open question in the
    current literature. Each entry:
  </p>
  <ul>
    <li>states the gap in plain language,</li>
    <li>cites at least one paper that motivates it,</li>
    <li>gives a concrete, time-bounded project an undergraduate can do,</li>
    <li>names the tools and benchmarks needed to start.</li>
  </ul>

  <h2>What this is <em>not</em></h2>
  <ul>
    <li><strong>Not a comprehensive literature review.</strong> The initial set does not cover all subfields.</li>
    <li><strong>Not a peer-reviewed resource.</strong> Curator-verified entries are checked against their cited papers, but nothing here has been refereed.</li>
    <li><strong>Not a prescription.</strong> A gap listed here means "the field has not solved this", not "you must work on this".</li>
  </ul>

  <h2>Fields covered</h2>
  <ul>
    <li><strong>Condensed matter physics</strong> (<code>cond-mat.*</code>)</li>
    <li><strong>Nuclear physics</strong> (<code>nucl-th</code>, <code>nucl-ex</code>)</li>
  </ul>

  <h2>How entries are made</h2>
  <ul>
    <li>
      <strong>Curated entries</strong> — written and checked by the maintainer
      against the cited papers. Marked <span class="badge verified">verified</span>.
    </li>
    <li>
      <strong>Community submissions</strong> — submitted via the
      <a href={`${base}contribute/`}>Contribute</a> page. Start as
      <span class="badge unverified">unreviewed</span> until checked.
    </li>
  </ul>

  <h2>Data sources</h2>
  <ul>
    <li><strong>arXiv</strong> (official API) — daily ingestion from <code>cond-mat.*</code>, <code>nucl-th</code>, and <code>nucl-ex</code>.</li>
    <li><strong>Open Physics Problems</strong> — public list used as seed topics.</li>
    <li><strong>Hand curation</strong> — gap text, entry steps, and time estimates.</li>
  </ul>

  <h2>How to cite</h2>
  <p>If you use this resource in a course project, report, or paper:</p>
  <pre><code>{bibtex}</code></pre>

  <h2>Corrections and feedback</h2>
  <p>
    Open an issue or pull request on
    <a href="https://github.com/anmolmedia/physics-gap-explorer" target="_blank" rel="noopener">GitHub</a>.
  </p>

  <p style="color:var(--muted);font-size:0.9rem;margin-top:2rem;">
    Built with Astro · hosted on GitHub Pages · data from arXiv · © {year}
  </p>
</Base>
EOF

echo "==> about.astro fixed."

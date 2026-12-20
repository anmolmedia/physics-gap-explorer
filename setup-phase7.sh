#!/usr/bin/env bash
set -e

echo "==> Phase 7: gap→papers back-links + tools directory"

mkdir -p src/lib src/data src/pages/tools

# ---------- 1. Tool catalog ----------
cat > src/data/tools.json << 'EOF'
[
  { "name": "QuSpin", "slug": "quspin", "url": "https://quspin.github.io/QuSpin/", "category": "exact diagonalization" },
  { "name": "NetKet", "slug": "netket", "url": "https://netket.readthedocs.io/", "category": "neural-network states" },
  { "name": "Kwant", "slug": "kwant", "url": "https://kwant-project.org/", "category": "quantum transport" },
  { "name": "MuMax3", "slug": "mumax3", "url": "https://mumax.github.io/", "category": "micromagnetics" },
  { "name": "LAMMPS", "slug": "lammps", "url": "https://www.lammps.org/", "category": "molecular dynamics" },
  { "name": "ALF", "slug": "alf", "url": "https://alf.physik.uni-wuerzburg.de/", "category": "quantum Monte Carlo" },
  { "name": "Python", "slug": "python", "url": "https://www.python.org/", "category": "language" },
  { "name": "NumPy", "slug": "numpy", "url": "https://numpy.org/", "category": "library" },
  { "name": "PyTorch", "slug": "pytorch", "url": "https://pytorch.org/", "category": "machine learning" },
  { "name": "scikit-learn", "slug": "scikit-learn", "url": "https://scikit-learn.org/", "category": "machine learning" },
  { "name": "Materials Project", "slug": "materials-project", "url": "https://materialsproject.org/", "category": "materials database" }
]
EOF

# ---------- 2. Shared matching + tool-linking library ----------
cat > src/lib/match.ts << 'EOF'
import toolsData from '../data/tools.json';

export interface Tool {
  name: string;
  slug: string;
  url: string;
  category: string;
}

export const tools: Tool[] = toolsData as Tool[];

export interface GapLike {
  id: string;
  data: {
    title: string;
    tags: string[];
    entry_steps: string[];
  };
}

export interface PaperLike {
  arxiv_id: string;
  title: string;
  abstract: string;
  categories: string[];
  url: string;
  authors: string[];
  published: string;
}

const CATEGORY_HINTS: Record<string, string[]> = {
  'cond-mat.str-el': ['hubbard', 'many body', 'spin', 'mott', 'superconduct', 'kitaev'],
  'cond-mat.supr-con': ['superconduct', 'pairing', 'cuprate', 'bcs'],
  'cond-mat.mes-hall': ['topological', 'quantum', 'spin hall', 'majorana', 'edge state'],
  'cond-mat.stat-mech': ['localization', 'monte carlo', 'ising', 'thermal', 'entropy'],
  'cond-mat.mtrl-sci': ['kitaev', 'skyrmion', 'crystal', 'phonon', 'band'],
  'cond-mat.soft': ['glass', 'polymer', 'colloid', 'active matter'],
};

function normalize(s: string): string {
  return s.toLowerCase().replace(/-/g, ' ');
}

function escapeRegex(s: string): string {
  return s.replace(/[.*+?^${}()|[\]\\]/g, '\\$&');
}

function gapNeedles(gap: GapLike): string[] {
  return [
    ...gap.data.tags,
    ...gap.data.title.toLowerCase().split(/\s+/).filter((w) => w.length > 4),
  ].map(normalize);
}

export function gapsForPaper(paper: PaperLike, gaps: GapLike[], limit = 3): GapLike[] {
  const haystack = `${paper.title} ${paper.abstract}`.toLowerCase();
  const hits: GapLike[] = [];

  for (const gap of gaps) {
    const needles = gapNeedles(gap);
    if (needles.some((n) => n.length > 3 && haystack.includes(n))) {
      hits.push(gap);
    }
  }

  if (hits.length === 0) {
    for (const cat of paper.categories ?? []) {
      const hints = CATEGORY_HINTS[cat] ?? [];
      if (hints.some((h) => haystack.includes(h))) {
        for (const gap of gaps) {
          if (gapNeedles(gap).some((n) => hints.includes(n))) hits.push(gap);
        }
      }
    }
  }

  return [...new Map(hits.map((g) => [g.id, g])).values()].slice(0, limit);
}

export function papersForGap(gap: GapLike, papers: PaperLike[], limit = 5): PaperLike[] {
  const needles = gapNeedles(gap);
  const hits: PaperLike[] = [];
  for (const p of papers) {
    const haystack = `${p.title} ${p.abstract}`.toLowerCase();
    if (needles.some((n) => n.length > 3 && haystack.includes(n))) {
      hits.push(p);
    }
  }
  return hits.slice(0, limit);
}

// One-pass tool linking: matches all tool names in a single regex pass.
export function linkTools(text: string, base: string): string {
  if (!text) return text;
  const sorted = [...tools].sort((a, b) => b.name.length - a.name.length);
  const pattern = new RegExp(
    `\\b(${sorted.map((t) => escapeRegex(t.name)).join('|')})\\b`,
    'g'
  );
  const byName = new Map(tools.map((t) => [t.name, t]));
  return text.replace(pattern, (match) => {
    const tool = byName.get(match);
    if (!tool) return match;
    return `<a href="${base}tools/#${tool.slug}" class="tool-link">${match}</a>`;
  });
}

export function gapsUsingTool(tool: Tool, gaps: GapLike[]): GapLike[] {
  const re = new RegExp(`\\b${escapeRegex(tool.name)}\\b`);
  return gaps.filter((g) => g.data.entry_steps.some((s) => re.test(s)));
}
EOF

# ---------- 3. Gap detail page: related papers + linked tools ----------
cat > 'src/pages/gaps/[slug].astro' << 'EOF'
---
import { getCollection, render } from 'astro:content';
import { readFileSync, existsSync } from 'node:fs';
import Base from '../../layouts/Base.astro';
import { papersForGap, linkTools, type PaperLike } from '../../lib/match';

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

let papers: PaperLike[] = [];
const papersPath = 'src/data/papers.json';
if (existsSync(papersPath)) {
  try {
    papers = JSON.parse(readFileSync(papersPath, 'utf-8'));
  } catch {
    papers = [];
  }
}
const recentMatches = papersForGap(
  {
    id: gap.id,
    data: { title: gap.data.title, tags: gap.data.tags, entry_steps: gap.data.entry_steps },
  },
  papers,
  5
);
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
      {gap.data.entry_steps.map((step) => (
        <li><Fragment set:html={linkTools(step, base)} /></li>
      ))}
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

  {recentMatches.length > 0 && (
    <section>
      <h2>Recent papers on this topic</h2>
      <p style="color:var(--muted);font-size:0.9rem;">
        From the ingested arXiv feed — matched by keywords in title and abstract.
      </p>
      <ul>
        {recentMatches.map((p) => (
          <li style="margin-bottom:0.5rem;">
            <a href={p.url} target="_blank" rel="noopener">{p.title}</a>
            <span class="meta"> · {p.published.slice(0, 10)} · {p.arxiv_id}</span>
          </li>
        ))}
      </ul>
      <p>
        <a href={`${base}papers/`}>See all recent papers →</a>
      </p>
    </section>
  )}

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

# ---------- 4. Tools directory page ----------
cat > src/pages/tools/index.astro << 'EOF'
---
import { getCollection } from 'astro:content';
import Base from '../../layouts/Base.astro';
import { tools, gapsUsingTool, type GapLike } from '../../lib/match';

const rawBase = import.meta.env.BASE_URL;
const base = rawBase.endsWith('/') ? rawBase : `${rawBase}/`;

const gaps = await getCollection('gaps');
const gapLikes: GapLike[] = gaps.map((g) => ({
  id: g.id,
  data: {
    title: g.data.title,
    tags: g.data.tags,
    entry_steps: g.data.entry_steps,
  },
}));

const rows = tools
  .map((tool) => ({
    tool,
    using: gapsUsingTool(tool, gapLikes),
  }))
  .filter((r) => r.using.length > 0)
  .sort((a, b) => b.using.length - a.using.length || a.tool.name.localeCompare(b.tool.name));
---

<Base title="Tools">
  <h1>Tools used in these gaps</h1>
  <p>
    Every computational tool that appears in at least one gap's entry steps.
    Click the tool name to install it; click a gap to jump back to that entry.
  </p>

  {rows.length === 0 && (
    <p style="color:var(--muted);">No tools referenced yet.</p>
  )}

  <table class="tools-table">
    {rows.length > 0 && (
      <thead>
        <tr>
          <th>Tool</th>
          <th>Category</th>
          <th>Used in</th>
        </tr>
      </thead>
    )}
    <tbody>
      {rows.map(({ tool, using }) => (
        <tr id={tool.slug}>
          <td>
            <a href={tool.url} target="_blank" rel="noopener">{tool.name} ↗</a>
          </td>
          <td style="color:var(--muted);font-size:0.85rem;">{tool.category}</td>
          <td>
            {using.length} gap{using.length > 1 ? 's' : ''}:{' '}
            {using.map((g, i) => (
              <>
                <a href={`${base}gaps/${g.id}/`}>{g.data.title}</a>
                {i < using.length - 1 ? ', ' : ''}
              </>
            ))}
          </td>
        </tr>
      ))}
    </tbody>
  </table>
</Base>
EOF

# ---------- 5. Update Base.astro nav to include Tools ----------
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
    <meta name="app-base" content={base} />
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
        <a href={`${base}tools/`}>Tools</a>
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

# ---------- 6. CSS for tool links and tools table ----------
cat >> src/styles/global.css << 'EOF'

.tool-link {
  color: var(--accent);
  text-decoration: none;
  border-bottom: 1px dotted var(--accent);
}
.tool-link:hover { border-bottom-style: solid; }

.tools-table {
  width: 100%;
  border-collapse: collapse;
  margin-top: 1rem;
  font-size: 0.92rem;
}
.tools-table th, .tools-table td {
  border-bottom: 1px solid var(--border);
  padding: 0.6rem 0.5rem;
  text-align: left;
  vertical-align: top;
}
.tools-table th {
  font-size: 0.8rem;
  text-transform: uppercase;
  letter-spacing: 0.04em;
  color: var(--muted);
  font-weight: 600;
}
.tools-table a {
  color: var(--accent);
  text-decoration: none;
}
.tools-table a:hover { text-decoration: underline; }
EOF

echo "==> Phase 7 done."

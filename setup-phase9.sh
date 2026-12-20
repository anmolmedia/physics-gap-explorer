#!/usr/bin/env bash
set -e

echo "==> Phase 9: expand to Nuclear Physics"

# ---------- 1. scripts/fetch_arxiv.py: add nucl-th and nucl-ex ----------
cat > scripts/fetch_arxiv.py << 'EOF'
#!/usr/bin/env python3
"""Fetch recent condensed-matter and nuclear-physics papers from arXiv."""

import urllib.request
import urllib.parse
import xml.etree.ElementTree as ET
import json
import os
import sys
import time

CATEGORIES = [
    # Condensed matter
    "cond-mat.str-el",
    "cond-mat.mes-hall",
    "cond-mat.supr-con",
    "cond-mat.stat-mech",
    "cond-mat.mtrl-sci",
    "cond-mat.soft",
    # Nuclear physics
    "nucl-th",
    "nucl-ex",
]

DATA_FILE = "src/data/papers.json"
MAX_PAPERS = 800
MAX_PER_CATEGORY = 25

NS = {"a": "http://www.w3.org/2005/Atom"}


def strip_version(arxiv_id: str) -> str:
    if "/" in arxiv_id:
        base, num = arxiv_id.rsplit("/", 1)
        return f"{base}/{num.split('v')[0]}"
    return arxiv_id.split("v")[0]


def load_existing() -> list:
    if os.path.exists(DATA_FILE):
        with open(DATA_FILE) as f:
            return json.load(f)
    return []


def save(papers: list) -> None:
    os.makedirs(os.path.dirname(DATA_FILE), exist_ok=True)
    with open(DATA_FILE, "w") as f:
        json.dump(papers, f, indent=2, ensure_ascii=False)


def fetch_category(cat: str, max_results: int) -> bytes:
    params = urllib.parse.urlencode({
        "search_query": f"cat:{cat}",
        "start": 0,
        "max_results": max_results,
        "sortBy": "submittedDate",
        "sortOrder": "descending",
    })
    url = f"https://export.arxiv.org/api/query?{params}"
    req = urllib.request.Request(
        url, headers={"User-Agent": "physics-gap-explorer/1.0 (+github)"}
    )
    with urllib.request.urlopen(req, timeout=30) as resp:
        return resp.read()


def parse_feed(xml_data: bytes) -> list:
    root = ET.fromstring(xml_data)
    papers = []
    for entry in root.findall("a:entry", NS):
        raw_id = entry.find("a:id", NS).text.split("/abs/")[-1]
        base_id = strip_version(raw_id)
        papers.append({
            "arxiv_id": base_id,
            "title": " ".join(entry.find("a:title", NS).text.split()),
            "abstract": " ".join(entry.find("a:summary", NS).text.split()),
            "authors": [a.find("a:name", NS).text for a in entry.findall("a:author", NS)],
            "published": entry.find("a:published", NS).text,
            "categories": [c.attrib["term"] for c in entry.findall("a:category", NS)],
            "url": f"https://arxiv.org/abs/{base_id}",
        })
    return papers


def main() -> int:
    existing = load_existing()
    seen = {p["arxiv_id"] for p in existing}
    new_papers = []

    for cat in CATEGORIES:
        print(f"  fetching {cat} ...", flush=True)
        try:
            xml_data = fetch_category(cat, MAX_PER_CATEGORY)
        except Exception as e:
            print(f"    error: {e}", file=sys.stderr)
            continue
        time.sleep(3)
        try:
            batch = parse_feed(xml_data)
        except ET.ParseError as e:
            print(f"    parse error: {e}", file=sys.stderr)
            continue
        for p in batch:
            if p["arxiv_id"] not in seen:
                new_papers.append(p)
                seen.add(p["arxiv_id"])
        print(f"    {len(batch)} returned, {len(new_papers)} new so far")

    merged = new_papers + existing
    merged.sort(key=lambda p: p["published"], reverse=True)
    merged = merged[:MAX_PAPERS]

    save(merged)
    print(f"total papers: {len(merged)} ({len(new_papers)} new)")
    return 0


if __name__ == "__main__":
    sys.exit(main())
EOF
chmod +x scripts/fetch_arxiv.py

# ---------- 2. tools.json: add nuclear tools ----------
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
  { "name": "Python", "slug": "python", "url": "https://www.python.org/", "category": "language" },
  { "name": "NumPy", "slug": "numpy", "url": "https://numpy.org/", "category": "library" },
  { "name": "PyTorch", "slug": "pytorch", "url": "https://pytorch.org/", "category": "machine learning" },
  { "name": "scikit-learn", "slug": "scikit-learn", "url": "https://scikit-learn.org/", "category": "machine learning" },
  { "name": "Materials Project", "slug": "materials-project", "url": "https://materialsproject.org/", "category": "materials database" }
]
EOF

# ---------- 3. match.ts: add nuclear category hints ----------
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
  'nucl-th': ['shell model', 'nuclear matrix', 'double beta', 'neutrinoless', 'ab initio', 'chiral', 'equation of state', 'r-process', 'fission', 'halo', 'drip line', 'magic number', 'cevns'],
  'nucl-ex': ['spectroscopy', 'gamma', 'fission', 'halo', 'neutron', 'proton', 'beta decay', 'cevns', 'isomer', 'drip line'],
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

# ---------- 4. index.astro: field filter + field badge ----------
cat > src/pages/index.astro << 'EOF'
---
import { getCollection } from 'astro:content';
import Base from '../layouts/Base.astro';

const rawBase = import.meta.env.BASE_URL;
const base = rawBase.endsWith('/') ? rawBase : `${rawBase}/`;
const gaps = (await getCollection('gaps')).sort(
  (a, b) => a.data.difficulty - b.data.difficulty
);

const tagCounts = new Map<string, number>();
for (const g of gaps) {
  for (const t of g.data.tags) {
    tagCounts.set(t, (tagCounts.get(t) || 0) + 1);
  }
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
    Filter by field, time budget, status, or subfield tag.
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

# ---------- 5. gaps/[slug].astro: field badge + DOI link support ----------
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
    <span class="badge field">{gap.data.field}</span>
    <span class="badge {gap.data.time_budget}">{gap.data.time_budget}</span>
    <span class="badge {gap.data.status}">{gap.data.status}</span>
    {gap.data.verified ? (
      <span class="badge verified" title="Curator checked against cited papers">verified</span>
    ) : (
      <span class="badge unverified" title="Community submission, not yet reviewed">unreviewed</span>
    )}
    <span>difficulty {gap.data.difficulty}/5</span>
  </div>

  {!gap.data.verified && (
    <p class="meta" style="margin-bottom:1rem;color:#8a6a00;">
      This gap was submitted by the community and has not yet been reviewed
      against the cited papers. Treat it as a lead, not a curated entry.
    </p>
  )}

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
          ) : p.doi ? (
            <a href={`https://doi.org/${p.doi}`} target="_blank" rel="noopener">
              {p.title}
            </a>
          ) : (
            <span>{p.title}</span>
          )}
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

# ---------- 6. contribute.astro: field dropdown ----------
cat > src/pages/contribute.astro << 'EOF'
---
import Base from '../layouts/Base.astro';
const rawBase = import.meta.env.BASE_URL;
const base = rawBase.endsWith('/') ? rawBase : `${rawBase}/`;
---

<Base title="Contribute a gap">
  <h1>Contribute a research gap</h1>
  <p>
    Fill the form, preview the Markdown, then click
    <strong>Open prefilled GitHub PR</strong>. GitHub opens its editor with
    the filename and content already filled in — you just click
    <em>Propose new file</em>. (A GitHub account is required; if you don't have
    write access, GitHub will fork automatically.)
  </p>
  <p style="color:var(--muted);font-size:0.92rem;">
    Submissions start as <span class="badge unverified">unreviewed</span>.
    A maintainer marks them <span class="badge verified">verified</span> after
    checking them against the cited papers. See the
    <a href={`${base}about/`}>About page</a> for what "verified" means.
  </p>

  <form id="gap-form" class="gap-form">
    <label>Title
      <input id="f-title" type="text" placeholder="e.g. Disorder effects in the SSH chain" required />
    </label>

    <div class="form-row">
      <label>Field
        <select id="f-field">
          <option value="condensed-matter" selected>condensed-matter</option>
          <option value="nuclear-physics">nuclear-physics</option>
        </select>
      </label>
      <label>Time budget
        <select id="f-time">
          <option value="weekend">weekend</option>
          <option value="semester" selected>semester</option>
          <option value="thesis">thesis</option>
        </select>
      </label>
      <label>Difficulty (1–5)
        <input id="f-difficulty" type="number" min="1" max="5" value="3" />
      </label>
      <label>Status
        <select id="f-status">
          <option value="open" selected>open</option>
          <option value="contested">contested</option>
          <option value="partially-solved">partially-solved</option>
        </select>
      </label>
    </div>

    <label>Tags (comma-separated)
      <input id="f-tags" type="text" placeholder="e.g. ssh-model, disorder, tight-binding" />
    </label>

    <fieldset>
      <legend>Evidence paper (at least one)</legend>
      <div id="papers-container">
        <div class="paper-row">
          <input class="p-arxiv" type="text" placeholder="arXiv ID or leave blank" />
          <input class="p-title" type="text" placeholder="Paper title" />
        </div>
      </div>
      <button type="button" id="add-paper" class="btn-secondary">+ Add another paper</button>
    </fieldset>

    <label>Entry steps for an undergraduate (one per line)
      <textarea id="f-steps" rows="4" placeholder="Read paper X — focus on section Y&#10;Install tool Z and run benchmark A&#10;Compare against published result B"></textarea>
    </label>

    <label>What is the gap?
      <textarea id="f-gap" rows="3" required></textarea>
    </label>

    <label>Why is it still open?
      <textarea id="f-why" rows="3"></textarea>
    </label>

    <label>What an undergraduate can do
      <textarea id="f-ug" rows="3"></textarea>
    </label>

    <div class="form-actions">
      <button type="button" id="btn-preview" class="btn-secondary">Update preview</button>
      <button type="button" id="btn-copy" class="btn-secondary">Copy Markdown</button>
      <button type="button" id="btn-pr" class="btn-primary">Open prefilled GitHub PR →</button>
    </div>

    <p id="msg" class="form-msg" style="display:none;"></p>

    <h2>Preview</h2>
    <pre id="preview" class="preview"></pre>
  </form>
</Base>

<script>
  const REPO = 'anmolmedia/physics-gap-explorer';
  const $ = (id: string) => document.getElementById(id) as HTMLInputElement | HTMLTextAreaElement | HTMLSelectElement;

  function slugify(s: string): string {
    return s.toLowerCase()
      .replace(/[^a-z0-9]+/g, '-')
      .replace(/^-+|-+$/g, '')
      .slice(0, 60) || 'new-gap';
  }

  function getPapers(): { arxiv: string; title: string }[] {
    const rows = document.querySelectorAll('.paper-row');
    const out: { arxiv: string; title: string }[] = [];
    rows.forEach((row) => {
      const arxiv = (row.querySelector('.p-arxiv') as HTMLInputElement).value.trim();
      const title = (row.querySelector('.p-title') as HTMLInputElement).value.trim();
      if (title) out.push({ arxiv, title });
    });
    return out;
  }

  function buildMarkdown(): string {
    const title = ($('f-title') as HTMLInputElement).value.trim();
    const field = ($('f-field') as HTMLSelectElement).value;
    const time = ($('f-time') as HTMLSelectElement).value;
    const difficulty = ($('f-difficulty') as HTMLInputElement).value || '3';
    const status = ($('f-status') as HTMLSelectElement).value;
    const tags = ($('f-tags') as HTMLInputElement).value.split(',').map(t => t.trim()).filter(Boolean);
    const papers = getPapers();
    const steps = ($('f-steps') as HTMLTextAreaElement).value.split('\n').map(s => s.trim()).filter(Boolean);
    const gap = ($('f-gap') as HTMLTextAreaElement).value.trim();
    const why = ($('f-why') as HTMLTextAreaElement).value.trim();
    const ug = ($('f-ug') as HTMLTextAreaElement).value.trim();

    const q = (s: string) => JSON.stringify(s);

    const front = [
      '---',
      `title: ${q(title)}`,
      `field: ${field}`,
      `time_budget: ${time}`,
      `difficulty: ${difficulty}`,
      `status: ${status}`,
      'verified: false',
      'evidence_papers:',
      ...papers.map(p => {
        const lines = [`  - title: ${q(p.title)}`];
        if (p.arxiv) lines.unshift(`    arxiv: ${q(p.arxiv)}`);
        return lines.join('\n');
      }),
      'entry_steps:',
      ...steps.map(s => `  - ${q(s)}`),
      `tags: [${tags.map(q).join(', ')}]`,
      '---',
    ].join('\n');

    const body = [
      '',
      '## What is the gap?',
      '',
      gap || '_(describe the gap)_',
      '',
      '## Why is it still open?',
      '',
      why || '_(explain why it is unresolved)_',
      '',
      '## What an undergraduate can do',
      '',
      ug || '_(concrete, time-bounded entry point)_',
      '',
    ].join('\n');

    return front + body;
  }

  function validate(): string | null {
    if (!($('f-title') as HTMLInputElement).value.trim()) return 'Title is required.';
    const papers = getPapers();
    if (papers.length === 0) return 'At least one evidence paper (title) is required.';
    const steps = ($('f-steps') as HTMLTextAreaElement).value.split('\n').map(s => s.trim()).filter(Boolean);
    if (steps.length === 0) return 'At least one entry step is required.';
    if (!($('f-gap') as HTMLTextAreaElement).value.trim()) return 'Please fill "What is the gap?".';
    return null;
  }

  function showMsg(text: string, isError = false) {
    const el = $('msg') as HTMLElement;
    el.textContent = text;
    el.style.display = 'block';
    el.style.color = isError ? '#b00020' : '#1b5e20';
  }

  function updatePreview() {
    const md = buildMarkdown();
    ($('preview') as HTMLElement).textContent = md;
    return md;
  }

  function buildGitHubUrl(md: string): string {
    const title = ($('f-title') as HTMLInputElement).value.trim();
    const slug = slugify(title);
    const filename = `${slug}.md`;
    const dir = 'src/content/gaps';
    const url = new URL(`https://github.com/${REPO}/new/main/${dir}`);
    url.searchParams.set('filename', filename);
    url.searchParams.set('value', md);
    return url.toString();
  }

  ($('add-paper') as HTMLButtonElement).addEventListener('click', () => {
    const container = document.getElementById('papers-container')!;
    const row = document.createElement('div');
    row.className = 'paper-row';
    row.innerHTML = `
      <input class="p-arxiv" type="text" placeholder="arXiv ID" />
      <input class="p-title" type="text" placeholder="Paper title" />
    `;
    container.appendChild(row);
    updatePreview();
  });

  document.querySelectorAll('.gap-form input, .gap-form textarea, .gap-form select').forEach((el) => {
    el.addEventListener('input', updatePreview);
  });

  ($('btn-preview') as HTMLButtonElement).addEventListener('click', () => {
    updatePreview();
    showMsg('Preview updated.');
  });

  ($('btn-copy') as HTMLButtonElement).addEventListener('click', async () => {
    const md = updatePreview();
    try {
      await navigator.clipboard.writeText(md);
      showMsg('Markdown copied to clipboard.');
    } catch {
      showMsg('Copy failed — select the preview text and copy manually.', true);
    }
  });

  ($('btn-pr') as HTMLButtonElement).addEventListener('click', () => {
    const err = validate();
    if (err) { showMsg(err, true); return; }
    const md = updatePreview();
    const url = buildGitHubUrl(md);
    if (url.length > 7500) {
      showMsg('Content is too long for a prefilled URL. Use "Copy Markdown" and paste it into a new file on GitHub.', true);
      return;
    }
    window.open(url, '_blank', 'noopener');
    showMsg('GitHub opened in a new tab. Click "Propose new file" there.');
  });
</script>
EOF

# ---------- 7. about.astro: mention nuclear physics ----------
cat > src/pages/about.astro << 'EOF'
---
import Base from '../layouts/Base.astro';
const rawBase = import.meta.env.BASE_URL;
const base = rawBase.endsWith('/') ? rawBase : `${rawBase}/`;
const year = new Date().getFullYear();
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
  <pre><code>@misc{physicsgapexplorer,
  author       = {{Physics Gap Explorer Contributors}},
  title        = {Physics Gap Explorer: A curated map of research gaps for undergraduates},
  year         = {2026},
  howpublished = {\url{https://anmolmedia.github.io/physics-gap-explorer/}},
  note         = {Accessed: 2026}
}</code></pre>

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

# ---------- 8. Nine Nuclear Physics gaps ----------

cat > src/content/gaps/nuclear-double-beta-nme.md << 'EOF'
---
title: "Nuclear matrix elements for neutrinoless double-beta decay"
field: nuclear-physics
time_budget: thesis
difficulty: 5
status: open
verified: true
evidence_papers:
  - doi: "10.1103/RevModPhys.80.21"
    title: "Double beta decay, Majorana neutrinos, and neutrino mass"
  - doi: "10.1088/1361-6633/aa5bc5"
    title: "Status and future of nuclear matrix elements for neutrinoless double-beta decay: a review"
entry_steps:
  - "Read the Engel and Menendez review — focus on the spread among NME calculations across nuclear models."
  - "Use a shell-model or QRPA code (e.g. NuShellX for light candidates like 48Ca or 76Ge) to compute the transition matrix elements."
  - "Compare your result to at least three published NME values for the same isotope."
  - "Quantify how the uncertainty in the NME propagates to the inferred neutrino mass."
tags: ["double-beta-decay", "nuclear-matrix-elements", "neutrinos", "shell-model"]
---

## What is the gap?

Neutrinoless double-beta decay (0νββ) is the cleanest experimental probe of Majorana neutrino mass, but **the nuclear matrix elements (NMEs) differ by a factor of 2–3 between nuclear models**. The experimental half-life bound cannot be turned into a neutrino-mass bound without reducing this spread.

## Why is it still open?

Different approaches (shell model, QRPA, IBM-2, energy-density functional) rely on different model spaces and effective operators. Short-range correlations, two-body currents, and quenching of the axial coupling are not fully controlled. No model currently has a reliable, systematic error budget.

## What an undergraduate can do

A thesis-length project: compute NMEs for one or two candidate isotopes with a published shell-model interaction in NuShellX, reproduce published values, and then study sensitivity to one effective-operator choice (e.g. axial coupling gA). A careful uncertainty analysis is valuable even if it does not resolve the full discrepancy.
EOF

cat > src/content/gaps/island-of-inversion-shell-evolution.md << 'EOF'
---
title: "Island of inversion and shell evolution in neutron-rich nuclei"
field: nuclear-physics
time_budget: semester
difficulty: 3
status: open
verified: true
evidence_papers:
  - doi: "10.1016/j.ppnp.2008.05.001"
    title: "Nuclear magic numbers: new features far from stability"
entry_steps:
  - "Read the review — focus on the breakdown of the N = 20 shell closure around Mg and Ne isotopes."
  - "Run a small shell-model calculation in NuShellX or a Python sd-pf model for neutron-rich Mg isotopes (e.g. 32Mg)."
  - "Compute 2+ excitation energies and B(E2) transition strengths and compare to experimental trends."
  - "Vary the effective interaction (e.g. USDB vs SDPF-M) and note how the inversion strength changes."
tags: ["shell-evolution", "magic-numbers", "exotic-nuclei", "shell-model"]
---

## What is the gap?

The classic magic numbers (8, 20, 28, …) can break down far from stability. In the neutron-rich "island of inversion" around 31Na and 32Mg, intruder configurations dominate the ground state, but **the exact boundary and the role of three-nucleon forces** are still being mapped.

## Why is it still open?

Shell-model interactions fitted to stable nuclei often fail in exotic regions. Three-nucleon forces and continuum coupling become important near the drip line, and experimental data on very neutron-rich nuclei are sparse.

## What an undergraduate can do

A semester project: run shell-model calculations for neutron-rich Mg or Ne isotopes in NuShellX, compute 2+ energies and B(E2) values, and compare the effect of two different effective interactions. This reproduces published trends and gives a concrete feel for shell-evolution physics.
EOF

cat > src/content/gaps/chiral-eft-ab-initio-nuclei.md << 'EOF'
---
title: "Ab initio nuclear structure from chiral effective field theory"
field: nuclear-physics
time_budget: semester
difficulty: 4
status: open
verified: true
evidence_papers:
  - arxiv: "nucl-th/0304018"
    title: "Accurate charge-dependent nucleon-nucleon potential at fourth order of chiral perturbation theory"
  - arxiv: "0811.1338"
    title: "Modern theory of nuclear forces"
entry_steps:
  - "Read 0811.1338 — focus on the chiral expansion and the power-counting of nuclear forces."
  - "Use an open-source no-core shell model or coupled-cluster code (or a simple two-body matrix diagonalization in Python) for 4He."
  - "Compute the ground-state energy with a chiral NN potential at leading and next-to-leading order."
  - "Compare convergence with model-space truncation and estimate the theoretical uncertainty from order truncation."
tags: ["ab-initio", "chiral-eft", "nuclear-structure", "shell-model"]
---

## What is the gap?

Chiral effective field theory gives a systematically improvable framework for nuclear forces, but **quantifying theoretical uncertainties for medium-mass nuclei** is still an active frontier. Order-by-order convergence is not always monotonic, and three-nucleon forces are expensive to include.

## Why is it still open?

Different uncertainty quantification methods (Bayesian, order-by-order residual, cutoff variation) do not always agree. Three-nucleon interactions are required for binding energies and radii but are computationally demanding and not fully constrained by data.

## What an undergraduate can do

A semester project: compute the 4He ground-state energy with a published chiral NN potential in a small harmonic-oscillator basis, track convergence with basis size, and estimate truncation uncertainty from the order-by-order results. Compare with published ab initio values.
EOF

cat > src/content/gaps/r-process-nuclear-masses.md << 'EOF'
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
EOF

cat > src/content/gaps/nuclear-eos-neutron-stars.md << 'EOF'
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
EOF

cat > src/content/gaps/halo-nuclei-borromean.md << 'EOF'
---
title: "Two-neutron correlations in Borromean halo nuclei (6He, 11Li)"
field: nuclear-physics
time_budget: weekend
difficulty: 2
status: open
verified: true
evidence_papers:
  - doi: "10.1016/0370-1573(93)90141-Y"
    title: "Bound state properties of Borromean halo nuclei: 6He and 11Li"
entry_steps:
  - "Read the halo-nuclei review — focus on the core+n+n three-body picture and the Borromean condition."
  - "Build a simplified three-body model in Python (core + two neutrons with Gaussian or Woods-Saxon potentials)."
  - "Diagonalize the Hamiltonian and compute the two-neutron separation energy and matter radius."
  - "Vary the neutron-neutron pairing strength and track how the binding and radius respond."
tags: ["halo-nuclei", "few-body", "exotic-nuclei"]
---

## What is the gap?

Halo nuclei like 6He and 11Li are Borromean: the three-body system is bound while no two-body subsystem is. **How two-neutron pairing and the continuum shape the halo wavefunction** is still an active theoretical question, relevant to understanding the neutron drip line.

## Why is it still open?

Three-body continuum calculations are technically demanding, and experimental probes of the two-neutron angular correlation are limited. Effective three-body forces are needed to match binding energies, and their origin is not fully understood.

## What an undergraduate can do

A weekend project: implement a simple core+n+n three-body model in Python, diagonalize it, and compute binding energy and matter radius for parameters similar to 6He. Vary the n–n interaction and document sensitivity. This is a self-contained computational exercise in few-body halo physics.
EOF

cat > src/content/gaps/actinide-fission-yields.md << 'EOF'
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
EOF

cat > src/content/gaps/cevns-coherent-scattering.md << 'EOF'
---
title: "Coherent elastic neutrino-nucleus scattering (CEvNS) and new-physics constraints"
field: nuclear-physics
time_budget: semester
difficulty: 3
status: open
verified: true
evidence_papers:
  - doi: "10.1103/PhysRevD.9.1389"
    title: "Coherent effects of a weak neutral current"
  - doi: "10.1126/science.aao0990"
    title: "Observation of coherent elastic neutrino-nucleus scattering"
entry_steps:
  - "Read the COHERENT 2017 paper — focus on the measured event rate and the stopped-pion neutrino flux."
  - "Implement the spin-independent CEvNS cross section with a Woods-Saxon nuclear form factor in Python."
  - "Convolve the cross section with a stopped-pion neutrino spectrum and compute event rates above threshold for Ar and Ge."
  - "Compare your rates with the published COHERENT measurement and discuss sensitivity to non-standard interactions."
tags: ["cevns", "neutrino-nucleus", "detector-physics"]
---

## What is the gap?

CEvNS was first observed in 2017, opening a new window on neutrino-nucleus interactions and non-standard neutrino interactions. **Precision modeling of nuclear form factors and cross sections** is needed before next-generation detectors can turn event rates into tight new-physics constraints.

## Why is it still open?

Nuclear form factors for medium and heavy nuclei are not precisely known, and weak-charge radii differ from charge radii by neutron-skin effects. Radiative corrections and beyond-standard-model contributions add further uncertainty.

## What an undergraduate can do

A semester project: implement the CEvNS cross section with a Woods-Saxon form factor, convolve with a stopped-pion flux, and reproduce COHERENT's argon event rate. Then vary the neutron radius and neutrino magnetic moment to see how the predicted rate changes. This gives a concrete feel for how nuclear physics and neutrino constraints connect.
EOF

cat > src/content/gaps/geant4-gamma-efficiency.md << 'EOF'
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
EOF

# ---------- 9. CSS for field badge ----------
cat >> src/styles/global.css << 'EOF'

.badge.field {
  background: #f0f0ff;
  border-color: #c0c0f0;
  color: #3a3a8a;
}
EOF

echo "==> Phase 9 done."
echo "Gap files:"
ls src/content/gaps | wc -l

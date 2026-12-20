#!/usr/bin/env bash
set -e

echo "==> Phase 2: ingestion pipeline + deployment"

mkdir -p scripts src/data src/pages/papers .github/workflows

# ---------- scripts/fetch_arxiv.py ----------
cat > scripts/fetch_arxiv.py << 'EOF'
#!/usr/bin/env python3
"""Fetch recent condensed-matter papers from arXiv and append to src/data/papers.json."""

import urllib.request
import urllib.parse
import xml.etree.ElementTree as ET
import json
import os
import sys
import time

CATEGORIES = [
    "cond-mat.str-el",     # strongly correlated electrons
    "cond-mat.mes-hall",   # mesoscale and nanoscale physics
    "cond-mat.supr-con",   # superconductivity
    "cond-mat.stat-mech",  # statistical mechanics
    "cond-mat.mtrl-sci",   # materials science
    "cond-mat.soft",       # soft condensed matter
]

DATA_FILE = "src/data/papers.json"
MAX_PAPERS = 500
MAX_PER_CATEGORY = 25

NS = {"a": "http://www.w3.org/2005/Atom"}


def strip_version(arxiv_id: str) -> str:
    """Normalise both old-style (cond-mat/0408370) and new-style (2405.12345) IDs."""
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
        time.sleep(3)  # arXiv asks for >= 3s between requests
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

# ---------- astro.config.mjs ----------
cat > astro.config.mjs << 'EOF'
// @ts-check
import { defineConfig } from 'astro/config';
import mdx from '@astrojs/mdx';
import sitemap from '@astrojs/sitemap';

// Replace YOUR_USERNAME with your actual GitHub username
export default defineConfig({
  site: 'https://YOUR_USERNAME.github.io',
  base: '/physics-gap-explorer',
  integrations: [mdx(), sitemap()],
});
EOF

# ---------- src/layouts/Base.astro ----------
cat > src/layouts/Base.astro << 'EOF'
---
import '../styles/global.css';
const base = import.meta.env.BASE_URL;
interface Props { title: string; }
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
      <a href={base}>Physics Gap Explorer</a>
      <nav>
        <a href={base}>Gaps</a>
        <a href={`${base}papers/`}>Recent papers</a>
      </nav>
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

const base = import.meta.env.BASE_URL;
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
        href={`${base}gaps/${gap.id}/`}
        data-time={gap.data.time_budget}
        data-status={gap.data.status}
        data-text={gap.data.title.toLowerCase()}
      >
        <h2>{gap.data.title}</h2>
        <div class="meta">
          <span class="badge {gap.data.time_budget}">{gap.data.time_budget}</span>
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

const base = import.meta.env.BASE_URL;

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
      <p>{gap.data.tags.map((t) => <span class="badge">{t}</span>)}</p>
    </section>
  )}
</Base>
EOF

# ---------- src/pages/papers/index.astro ----------
cat > src/pages/papers/index.astro << 'EOF'
---
import { readFileSync, existsSync } from 'node:fs';
import Base from '../../layouts/Base.astro';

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
---

<Base title="Recent papers">
  <h1>Recent condensed matter papers</h1>
  <p>
    {papers.length} papers ingested from arXiv. Showing the most recent {shown.length}.
  </p>

  {shown.length === 0 && (
    <p style="color:var(--muted);">
      No papers ingested yet. The daily workflow will populate this page.
    </p>
  )}

  <div class="paper-list">
    {shown.map((p) => (
      <article class="paper-card">
        <h3>
          <a href={p.url} target="_blank" rel="noopener">{p.title}</a>
        </h3>
        <p class="meta">
          {p.authors.slice(0, 3).join(', ')}
          {p.authors.length > 3 ? ' et al.' : ''}
          · {p.published.slice(0, 10)}
          · {p.arxiv_id}
        </p>
        <details>
          <summary>Abstract</summary>
          <p>{p.abstract}</p>
        </details>
      </article>
    ))}
  </div>
</Base>
EOF

# ---------- .github/workflows/ingest.yml ----------
cat > .github/workflows/ingest.yml << 'EOF'
name: Ingest arXiv papers

on:
  schedule:
    - cron: '0 6 * * *'   # daily at 06:00 UTC
  workflow_dispatch:

jobs:
  ingest:
    runs-on: ubuntu-latest
    permissions:
      contents: write
    steps:
      - uses: actions/checkout@v4

      - uses: actions/setup-python@v5
        with:
          python-version: '3.12'

      - name: Fetch arXiv papers
        run: python scripts/fetch_arxiv.py

      - name: Commit if changed
        run: |
          git config user.name "gap-bot"
          git config user.email "gap-bot@users.noreply.github.com"
          git add src/data/papers.json
          if git diff --cached --quiet; then
            echo "No changes to commit"
          else
            git commit -m "chore: ingest new arXiv papers"
            git push
          fi
EOF

# ---------- .github/workflows/deploy.yml ----------
cat > .github/workflows/deploy.yml << 'EOF'
name: Deploy to GitHub Pages

on:
  push:
    branches: [main]
  workflow_dispatch:

permissions:
  contents: read
  pages: write
  id-token: write

concurrency:
  group: "pages"
  cancel-in-progress: false

jobs:
  build:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4

      - uses: actions/setup-node@v4
        with:
          node-version: '22.23.4'
          cache: 'npm'

      - run: npm ci
      - run: npm run build

      - uses: actions/upload-pages-artifact@v3
        with:
          path: dist

  deploy:
    needs: build
    runs-on: ubuntu-latest
    environment:
      name: github-pages
      url: ${{ steps.deployment.outputs.page_url }}
    steps:
      - id: deployment
        uses: actions/deploy-pages@v4
EOF

# ---------- Empty papers.json placeholder ----------
if [ ! -f src/data/papers.json ]; then
    echo '[]' > src/data/papers.json
fi

# ---------- Extra CSS for paper cards ----------
cat >> src/styles/global.css << 'EOF'

.site-header nav {
  display: inline-flex;
  gap: 1.25rem;
  margin-left: 1.5rem;
}
.site-header nav a { font-weight: 500; font-size: 0.95rem; }

.paper-list { display: flex; flex-direction: column; gap: 1rem; }
.paper-card {
  background: var(--card);
  border: 1px solid var(--border);
  border-radius: 8px;
  padding: 1rem 1.1rem;
}
.paper-card h3 { margin: 0 0 0.4rem; font-size: 1rem; }
.paper-card h3 a { color: var(--fg); text-decoration: none; }
.paper-card h3 a:hover { color: var(--accent); }
.paper-card details summary {
  cursor: pointer;
  color: var(--accent);
  font-size: 0.85rem;
  margin-top: 0.5rem;
}
.paper-card details p { font-size: 0.9rem; color: var(--fg); }
EOF

echo "==> Done. Files written:"
find scripts src .github -maxdepth 4 -type f | sort

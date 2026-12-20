#!/usr/bin/env bash
set -e

echo "==> Phase 4: Pagefind full-text search"

# 1. Install Pagefind as a dev dependency
npm install -D pagefind

# 2. Update package.json build script to run Pagefind after Astro build
node -e "const fs=require('fs');const p=JSON.parse(fs.readFileSync('package.json','utf8'));p.scripts=p.scripts||{};p.scripts.build='astro build && pagefind';fs.writeFileSync('package.json',JSON.stringify(p,null,2)+'\n');"

# 3. Pagefind config: exclude chrome and non-gap listings from the index
cat > pagefind.yml << 'EOF'
site: dist
exclude_selectors:
  - ".site-header"
  - "footer"
  - ".filters"
  - "#gap-grid"
  - ".paper-list"
  - ".gap-form"
EOF

# 4. Base.astro — add app-base meta for client-side Pagefind path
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

# 5. index.astro — full-text search via Pagefind with substring fallback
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
    <input
      id="search"
      type="search"
      placeholder="Search titles, tags, and full gap text..."
    />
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
        data-id={gap.id}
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
    No gaps match your filters or search yet.
  </p>
</Base>

<script>
  const search = document.getElementById('search') as HTMLInputElement;
  const timeFilter = document.getElementById('time-filter') as HTMLSelectElement;
  const statusFilter = document.getElementById('status-filter') as HTMLSelectElement;
  const cards = Array.from(document.querySelectorAll<HTMLAnchorElement>('.gap-card'));
  const empty = document.getElementById('empty')!;

  let pagefind: any = null;
  let fullTextIds: Set<string> | null = null;
  let token = 0;
  let debounceId: number | undefined;

  function applyFilters() {
    const q = search.value.trim().toLowerCase();
    const t = timeFilter.value;
    const s = statusFilter.value;
    let shown = 0;

    for (const card of cards) {
      let okText: boolean;
      if (q && fullTextIds) {
        okText = fullTextIds.has(card.dataset.id || '');
      } else {
        okText = !q || (card.dataset.text || '').includes(q);
      }
      const okTime = !t || card.dataset.time === t;
      const okStatus = !s || card.dataset.status === s;
      const visible = okText && okTime && okStatus;
      card.style.display = visible ? '' : 'none';
      if (visible) shown++;
    }

    empty.style.display = shown === 0 ? 'block' : 'none';
  }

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

  timeFilter.addEventListener('change', applyFilters);
  statusFilter.addEventListener('change', applyFilters);
</script>
EOF

echo "==> Phase 4 done."
echo "Files updated: package.json, pagefind.yml, src/layouts/Base.astro, src/pages/index.astro"

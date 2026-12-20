#!/usr/bin/env bash
set -e

echo "==> Phase 6: tag filter bar on homepage"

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
---

<Base title="Physics Gap Explorer">
  <h1>Physics Gap Explorer</h1>
  <p>
    Curated research gaps in condensed matter physics, with an honest
    time estimate for each. Filter by time budget, status, or subfield tag.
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
        data-time={gap.data.time_budget}
        data-status={gap.data.status}
        data-tags={gap.data.tags.join(',')}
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
  const tagPills = Array.from(document.querySelectorAll<HTMLButtonElement>('.tag-filter-pill'));

  let activeTag: string | null = null;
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
      const tags = (card.dataset.tags || '').split(',').filter(Boolean);
      const okTag = !activeTag || tags.includes(activeTag);

      const visible = okText && okTime && okStatus && okTag;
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

  timeFilter.addEventListener('change', applyFilters);
  statusFilter.addEventListener('change', applyFilters);
</script>
EOF

# Exclude the tag bar from Pagefind's index
cat > pagefind.yml << 'EOF'
site: dist
exclude_selectors:
  - ".site-header"
  - "footer"
  - ".filters"
  - ".tag-filter-bar"
  - "#gap-grid"
  - ".paper-list"
  - ".gap-form"
EOF

# CSS for the tag filter bar
cat >> src/styles/global.css << 'EOF'

.tag-filter-bar {
  display: flex;
  flex-wrap: wrap;
  gap: 0.4rem;
  margin: 0.25rem 0 1.5rem;
}
.tag-filter-pill {
  background: var(--card);
  border: 1px solid var(--border);
  border-radius: 999px;
  padding: 0.25rem 0.7rem;
  font-size: 0.8rem;
  color: var(--fg);
  cursor: pointer;
}
.tag-filter-pill:hover {
  border-color: var(--accent);
}
.tag-filter-pill.active {
  background: var(--accent);
  color: #fff;
  border-color: var(--accent);
}
.tag-filter-pill .count {
  opacity: 0.65;
  margin-left: 0.25rem;
  font-size: 0.75em;
}
.tag-filter-pill.active .count {
  opacity: 0.85;
}
EOF

echo "==> Phase 6 done."

#!/usr/bin/env bash
set -e

echo "==> Phase 8: verified flag + about page"

# ---------- 1. Schema: add verified field (default true) ----------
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
    verified: z.boolean().default(true),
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

# ---------- 2. Homepage: verified badge, filter, data attr ----------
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
    Curated research gaps in condensed matter physics, with an honest
    time estimate for each. {gaps.length} gaps ({verifiedCount} curator-verified).
    Filter by time budget, status, or subfield tag.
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
        data-time={gap.data.time_budget}
        data-status={gap.data.status}
        data-verified={String(gap.data.verified)}
        data-tags={gap.data.tags.join(',')}
        data-text={`${gap.data.title} ${gap.data.tags.join(' ')}`.toLowerCase()}
      >
        <h2>{gap.data.title}</h2>
        <div class="meta">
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
      const okTime = !t || card.dataset.time === t;
      const okStatus = !s || card.dataset.status === s;
      const tags = (card.dataset.tags || '').split(',').filter(Boolean);
      const okTag = !activeTag || tags.includes(activeTag);
      const isVerified = card.dataset.verified === 'true';
      const okVerified = !v || (v === 'verified' ? isVerified : !isVerified);

      const visible = okText && okTime && okStatus && okTag && okVerified;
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
  verifiedFilter.addEventListener('change', applyFilters);
</script>
EOF

# ---------- 3. Gap detail page: show verified badge ----------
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

# ---------- 4. About page ----------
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
    Physics Gap Explorer is a curated map of open research gaps in condensed
    matter physics, written for undergraduates who want a concrete starting
    point for a first research project.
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
    <li><strong>Not a comprehensive literature review.</strong> 25 gaps do not cover condensed matter.</li>
    <li><strong>Not a peer-reviewed resource.</strong> Curator-verified entries are checked against their cited papers, but nothing here has been refereed.</li>
    <li><strong>Not a prescription.</strong> A gap listed here means "the field has not solved this", not "you must work on this".</li>
  </ul>

  <h2>How entries are made</h2>
  <p>
    Entries come from two sources:
  </p>
  <ul>
    <li>
      <strong>Curated entries</strong> — written and checked by the maintainer
      against the cited papers. Each one is marked <span class="badge verified">verified</span>.
    </li>
    <li>
      <strong>Community submissions</strong> — anyone can submit a gap via the
      <a href={`${base}contribute/`}>Contribute</a> page. Submissions start as
      <span class="badge unverified">unreviewed</span> and are marked verified
      after a maintainer checks them against the cited papers.
    </li>
  </ul>
  <p>
    "Verified" means <em>checked against the cited papers by a curator</em>. It
    does not mean the gap is universally agreed to be open — that is rarely
    true in active fields.
  </p>

  <h2>Data sources</h2>
  <ul>
    <li><strong>arXiv</strong> (via the official API) — daily ingestion of recent condensed matter papers.</li>
    <li><strong>Open Physics Problems</strong> — public list of open problems in physics, used as a seed for gap topics.</li>
    <li><strong>Hand curation</strong> — the gap body text, entry steps, and time estimates.</li>
  </ul>
  <p>
    The site is a static build: no analytics, no tracking, no accounts. Everything
    is public and lives in the
    <a href="https://github.com/anmolmedia/physics-gap-explorer" target="_blank" rel="noopener">GitHub repository</a>.
  </p>

  <h2>How to cite</h2>
  <p>If you use this resource in a course project, report, or paper:</p>
  <pre><code>@misc{physicsgapexplorer,
  author       = {{Physics Gap Explorer Contributors}},
  title        = {Physics Gap Explorer: A curated map of research gaps for undergraduates},
  year         = {2026},
  howpublished = {\url{https://anmolmedia.github.io/physics-gap-explorer/}},
  note         = {Accessed: 2026}
}</code></pre>

  <h2>Corrections and feedback</h2>
  <p>
    If an entry is wrong, out of date, or missing an important paper, please
    open an issue or a pull request on
    <a href="https://github.com/anmolmedia/physics-gap-explorer" target="_blank" rel="noopener">GitHub</a>.
    The site improves in proportion to how many people push back on it.
  </p>

  <p style="color:var(--muted);font-size:0.9rem;margin-top:2rem;">
    Built with Astro · hosted on GitHub Pages · data from arXiv · © {year}
  </p>
</Base>
EOF

# ---------- 5. Header nav: add About ----------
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
        <a href={`${base}about/`}>About</a>
      </nav>
    </header>
    <main>
      <slot />
    </main>
    <footer>
      <p>
        Curated by undergraduates ·
        <a href="https://github.com/anmolmedia/physics-gap-explorer">contribute on GitHub</a>
        · <a href={`${base}about/`}>about</a>
      </p>
    </footer>
  </body>
</html>
EOF

# ---------- 6. Update contribute form: emit verified: false + note ----------
cat > src/pages/contribute.astro << 'EOF'
---
import Base from '../layouts/Base.astro';
const rawBase = import.meta.env.BASE_URL;
const base = rawBase.endsWith('/') ? rawBase : `${rawBase}/`;
const REPO = 'anmolmedia/physics-gap-explorer';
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
          <input class="p-arxiv" type="text" placeholder="arXiv ID e.g. cond-mat/0010440" />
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
      'field: condensed-matter',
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

# ---------- 7. CSS: verified / unverified badges ----------
cat >> src/styles/global.css << 'EOF'

.badge.verified {
  background: #e6f0ea;
  border-color: #a7d8b5;
  color: #1b5e20;
}
.badge.unverified {
  background: #fff4e0;
  border-color: #f0c674;
  color: #8a6a00;
}
EOF

echo "==> Phase 8 done."

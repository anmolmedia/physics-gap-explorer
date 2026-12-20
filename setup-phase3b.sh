#!/usr/bin/env bash
set -e

echo "==> Phase 3b: interactive contribute form with prefilled GitHub PR"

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
      <input id="f-tags" type="text" placeholder="ss... e.g. ssh-model, disorder, tight-binding" />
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

cat >> src/styles/global.css << 'EOF'

.gap-form {
  display: flex;
  flex-direction: column;
  gap: 1rem;
  margin-top: 1.5rem;
}
.gap-form label {
  display: flex;
  flex-direction: column;
  gap: 0.3rem;
  font-size: 0.9rem;
  color: var(--muted);
}
.gap-form input,
.gap-form textarea,
.gap-form select {
  padding: 0.5rem 0.65rem;
  border: 1px solid var(--border);
  border-radius: 6px;
  font-size: 0.95rem;
  background: var(--card);
  color: var(--fg);
  font-family: inherit;
}
.gap-form fieldset {
  border: 1px solid var(--border);
  border-radius: 8px;
  padding: 0.75rem 1rem;
}
.gap-form legend { font-size: 0.85rem; color: var(--muted); padding: 0 0.4rem; }
.form-row { display: flex; gap: 1rem; flex-wrap: wrap; }
.form-row label { flex: 1; min-width: 140px; }
.paper-row { display: flex; gap: 0.5rem; margin-bottom: 0.5rem; flex-wrap: wrap; }
.paper-row input { flex: 1; min-width: 180px; }
.form-actions { display: flex; gap: 0.75rem; flex-wrap: wrap; }
.btn-primary {
  background: var(--accent);
  color: #fff;
  border: none;
  border-radius: 6px;
  padding: 0.55rem 1rem;
  font-size: 0.95rem;
  cursor: pointer;
}
.btn-primary:hover { opacity: 0.92; }
.btn-secondary {
  background: var(--card);
  color: var(--fg);
  border: 1px solid var(--border);
  border-radius: 6px;
  padding: 0.5rem 0.9rem;
  font-size: 0.9rem;
  cursor: pointer;
}
.form-msg { font-size: 0.9rem; }
.preview {
  background: var(--card);
  border: 1px solid var(--border);
  border-radius: 8px;
  padding: 1rem;
  font-size: 0.8rem;
  overflow-x: auto;
  white-space: pre-wrap;
}
EOF

echo "==> Phase 3b done."

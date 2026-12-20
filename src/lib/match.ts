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

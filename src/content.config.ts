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

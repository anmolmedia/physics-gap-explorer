// @ts-check
import { defineConfig } from 'astro/config';
import mdx from '@astrojs/mdx';
import sitemap from '@astrojs/sitemap';

export default defineConfig({
  site: 'https://anmolmedia.github.io',
  base: '/physics-gap-explorer',
  integrations: [mdx(), sitemap()],
});

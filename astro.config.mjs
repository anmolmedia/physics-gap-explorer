// @ts-check
import { defineConfig } from 'astro/config';
import mdx from '@astrojs/mdx';
import sitemap from '@astrojs/sitemap';

// Replace YOUR_USERNAME with your actual GitHub username
export default defineConfig({
  site: 'https://anmolmedia.github.io',
  base: '/physics-gap-explorer',
  integrations: [mdx(), sitemap()],
});

import adapter from '@sveltejs/adapter-static';
import { sveltekit } from '@sveltejs/kit/vite';
import { defineConfig } from 'vite';

// The public origin, used for canonical links, Open Graph and the sitemap. Required for a build.
function siteUrl() {
	const url = process.env.SITE_URL?.replace(/\/$/, '');
	if (!url && process.argv.includes('build'))
		throw new Error('SITE_URL is not set (e.g. SITE_URL=https://clauduo.example npm run build)');
	return url || 'http://localhost:5173';
}

// Served under a sub-path on GitHub Pages (BASE_PATH=/clauduo); empty at a domain root.
const base = (process.env.BASE_PATH?.replace(/\/$/, '') ?? '') as '' | `/${string}`;

export default defineConfig({
	plugins: [
		sveltekit({
			compilerOptions: { runes: ({ filename }) => (filename.includes('node_modules') ? undefined : true) },
			adapter: adapter({ strict: true }),
			paths: { origin: siteUrl(), base, relative: false }, // absolute, so canonical and sitemap URLs are full
			prerender: { handleHttpError: 'fail', handleMissingId: 'fail' }
		})
	]
});

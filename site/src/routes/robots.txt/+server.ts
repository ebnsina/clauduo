import { resolve } from '$app/paths';

export const prerender = true;

export function GET({ url }) {
	return new Response(`User-agent: *\nAllow: /\n\nSitemap: ${url.origin}${resolve('/sitemap.xml')}\n`, {
		headers: { 'content-type': 'text/plain' }
	});
}

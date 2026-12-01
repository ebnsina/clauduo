import { resolve } from '$app/paths';

export const prerender = true;

export function GET({ url }) {
	const xml = `<?xml version="1.0" encoding="UTF-8"?>
<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9"><url><loc>${url.origin}${resolve('/')}</loc></url></urlset>
`;
	return new Response(xml, { headers: { 'content-type': 'application/xml' } });
}

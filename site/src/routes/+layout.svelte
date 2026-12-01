<script lang="ts">
	import type { Snippet } from 'svelte';
	import '#lib/ui/theme/index.css';
	import '../app.css';
	import { Button } from '#lib/ui/button/index.js';
	import { SiteFooter } from '#lib/ui/site-footer/index.js';
	import { SiteHeader } from '#lib/ui/site-header/index.js';
	import { ThemeToggle } from '#lib/ui/theme-toggle/index.js';
	import { REPO } from '#lib/site.js';

	let { children }: { children: Snippet } = $props();
</script>

<a class="skip" href="#main">Skip to content</a>
<SiteHeader
	mark="CD"
	links={[
		{ href: '#how', label: 'How it works' },
		{ href: '#features', label: 'Features' },
		{ href: '#faq', label: 'FAQ' },
		{ href: REPO, label: 'GitHub' }
	]}
>
	{#snippet brand()}Clauduo{/snippet}
	{#snippet actions()}
		<ThemeToggle />
		<Button variant="primary" href="#install">Install</Button>
	{/snippet}
</SiteHeader>

{@render children()}

<SiteFooter
	about="Switch between your Claude Code accounts from the macOS menu bar or notch."
	columns={[
		{
			title: 'Product',
			links: [
				{ href: '#features', label: 'Features' },
				{ href: '#install', label: 'Install' },
				{ href: `${REPO}/releases`, label: 'Releases' }
			]
		},
		{
			title: 'Project',
			links: [
				{ href: REPO, label: 'Source code' },
				{ href: `${REPO}/blob/main/CHANGELOG.md`, label: 'Changelog' },
				{ href: `${REPO}/issues`, label: 'Report a problem' }
			]
		}
	]}
>
	{#snippet brand()}Clauduo{/snippet}
	{#snippet bottom()}MIT licence. Not affiliated with Anthropic.{/snippet}
	{#snippet end()}<ThemeToggle />{/snippet}
</SiteFooter>

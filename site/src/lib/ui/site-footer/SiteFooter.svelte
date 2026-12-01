<!--
  SiteFooter: a brand column (2fr) and link columns (1fr each), 48px apart, then a bottom row with fine print on the
  left and the theme toggle on the right. Always dark (.on-dark) in both themes while everything inside adapts. Place it
  outside <main>, full-bleed; its own frame keeps the same edges as everything above. Two columns at 960px, one at 640px.
-->
<script lang="ts">
	import type { Snippet } from 'svelte';
	import type { HTMLAnchorAttributes, HTMLAttributes } from 'svelte/elements';
	import { reveal } from '../reveal/reveal.js';

	type Link = { label: string; href: string } & HTMLAnchorAttributes;
	type Column = { title: string; links: Link[] };
	type Props = {
		/** The wordmark, inside a link to brandHref. */
		brand: Snippet;
		brandHref?: string;
		/** One line on what the product does, under the brand. */
		about?: string;
		columns?: Column[];
		/** Left of the bottom row: copyright, licence. */
		bottom?: Snippet;
		/** Right of the bottom row: the theme toggle. */
		end?: Snippet;
	} & HTMLAttributes<HTMLElement>;

	let {
		brand,
		brandHref = '/',
		about,
		columns = [],
		bottom,
		end,
		class: className = '',
		...rest
	}: Props = $props();
</script>

<footer class="site-footer on-dark {className}" {...rest}>
	<div class="frame">
		<div class="grid" {@attach reveal({ stagger: true })}>
			<div>
				<!-- eslint-disable-next-line svelte/no-navigation-without-resolve -- the app passes a resolved href -->
				<a class="brand" href={brandHref}>{@render brand()}</a>
				{#if about}<p class="about">{about}</p>{/if}
			</div>
			{#each columns as column (column.title)}
				<div>
					<h2>{column.title}</h2>
					<ul>
						{#each column.links as { label, href, ...attrs } (label)}
							<!-- eslint-disable-next-line svelte/no-navigation-without-resolve -- the app passes a resolved href -->
							<li><a {href} {...attrs}>{label}</a></li>
						{/each}
					</ul>
				</div>
			{/each}
		</div>
		{#if bottom || end}
			<div class="row bottom">
				<span>
					{#if bottom}{@render bottom()}{/if}
				</span>
				{#if end}{@render end()}{/if}
			</div>
		{/if}
	</div>
</footer>

<style>
	.site-footer {
		font-size: var(--text-sm);
		background: var(--bg);
	}
	.grid {
		display: grid;
		grid-template-columns: 2fr repeat(3, 1fr);
		gap: var(--s-12);
		padding: var(--s-20) var(--inset) var(--s-16);
	}
	.brand {
		display: inline-flex;
		align-items: center;
		font: 900 var(--text-lg) / 1 var(--font-display);
		text-transform: uppercase;
		letter-spacing: 0.01em;
		text-decoration: none;
		color: var(--fg);
		white-space: nowrap;
	}
	.about {
		margin-top: var(--s-3);
		color: var(--fg-muted);
	}
	/* Column headings: The sans font 12px uppercase; an h2 so the footer has its own outline. */
	h2 {
		font: 500 var(--text-xs) / 1 var(--font-sans);
		text-transform: uppercase;
		letter-spacing: 0.08em;
		color: var(--fg-faint);
		margin-bottom: var(--s-4);
	}
	ul {
		list-style: none;
		padding: 0;
		margin: 0;
		display: grid;
		gap: var(--s-3);
	}
	ul a {
		display: inline-flex;
		align-items: center;
		gap: var(--s-2);
		color: var(--fg-muted);
		text-decoration: none;
	}
	ul a::before {
		content: '';
		width: 6px;
		height: 6px;
		flex: none;
		background: transparent;
		transition: background 140ms;
	}
	ul a:hover {
		color: var(--fg);
	}
	ul a:hover::before {
		background: var(--line-strong);
	}
	.bottom {
		display: flex;
		justify-content: space-between;
		align-items: center;
		gap: var(--s-4);
		padding: var(--s-8) var(--inset);
		color: var(--fg-faint);
	}
	@media (max-width: 960px) {
		.grid {
			grid-template-columns: 1fr 1fr;
		}
	}
	@media (max-width: 640px) {
		.grid {
			grid-template-columns: 1fr;
		}
	}
</style>

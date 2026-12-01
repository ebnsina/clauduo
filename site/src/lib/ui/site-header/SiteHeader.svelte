<!--
  SiteHeader: the sticky 68px top bar of a public page: brand left, nav centred, actions right, on the inset edge. It
  blends into the hero (transparent) and turns frosted once the page scrolls past 8px; without JavaScript it is always
  frosted. Its 1px bottom rule is always drawn, with blueprint crosses where it meets the guides (theme/frame.css).
  At 640px and below the nav moves behind a menu button that drops it down under the bar; Escape or a link closes it.
-->
<script lang="ts">
	import type { Snippet } from 'svelte';
	import type { HTMLAnchorAttributes, HTMLAttributes } from 'svelte/elements';
	import IconButton from '../button/IconButton.svelte';

	type Link = { label: string; href: string; current?: boolean } & HTMLAnchorAttributes;
	type Props = {
		/** The wordmark, inside a link to brandHref. */
		brand: Snippet;
		brandHref?: string;
		/** Initials in a 28px brand square before the wordmark; a line break ("AY\nAR") stacks them. */
		mark?: string;
		links?: Link[];
		/** Theme toggle, then the one main action. */
		actions?: Snippet;
		/** Bindable: whether the phone menu is open. */
		menuOpen?: boolean;
		/** The menu button opens your own panel (bind menuOpen) at 960px and below, instead of dropping the nav. */
		panelMenu?: boolean;
	} & HTMLAttributes<HTMLElement>;

	let {
		brand,
		brandHref = '/',
		mark,
		links = [],
		actions,
		menuOpen = $bindable(false),
		panelMenu = false,
		class: className = '',
		...rest
	}: Props = $props();

	let scrolled = $state(false);

	$effect(() => {
		const sync = () => (scrolled = scrollY > 8);
		sync();
		addEventListener('scroll', sync, { passive: true });
		return () => removeEventListener('scroll', sync);
	});
</script>

<svelte:window onkeydown={(e: KeyboardEvent) => e.key === 'Escape' && (menuOpen = false)} />

<header
	class="site-header {className}"
	class:scrolled
	class:open={menuOpen && !panelMenu}
	class:panel={panelMenu}
	{...rest}
>
	<div class="frame">
		<!-- eslint-disable-next-line svelte/no-navigation-without-resolve -- the app passes a resolved href -->
		<a class="brand" href={brandHref}>
			{#if mark}<span class="mark" aria-hidden="true">{mark}</span>{/if}
			{@render brand()}
		</a>
		<nav aria-label="Main">
			{#each links as { label, href, current, ...attrs } (label)}
				<!-- eslint-disable svelte/no-navigation-without-resolve -- the app passes a resolved href -->
				<a
					{href}
					aria-current={current ? 'page' : undefined}
					onclick={() => (menuOpen = false)}
					{...attrs}
				>
					{label}
				</a>
				<!-- eslint-enable svelte/no-navigation-without-resolve -->
			{/each}
		</nav>
		<div class="actions">
			{#if links.length || panelMenu}
				<span class="toggle">
					<IconButton
						label={menuOpen ? 'Close menu' : 'Open menu'}
						aria-expanded={menuOpen}
						onclick={() => (menuOpen = !menuOpen)}
					>
						<svg
							width="16"
							height="16"
							viewBox="0 0 24 24"
							fill="none"
							stroke="currentColor"
							stroke-width="1.5"
							aria-hidden="true"
						>
							<path d="M4 7h16M4 12h16M4 17h16" />
						</svg>
					</IconButton>
				</span>
			{/if}
			{#if actions}{@render actions()}{/if}
		</div>
	</div>
</header>

<style>
	.site-header {
		position: sticky;
		top: 0;
		z-index: 50;
		background: color-mix(in srgb, var(--bg) 86%, transparent);
		backdrop-filter: saturate(180%) blur(12px);
		border-bottom: 1px solid var(--line);
		transition:
			background 200ms,
			border-color 200ms,
			backdrop-filter 200ms;
	}
	:global(.js) .site-header:not(.scrolled) {
		background: transparent;
		backdrop-filter: none;
	}
	.frame {
		display: grid;
		grid-template-columns: 1fr auto 1fr;
		align-items: center;
		gap: var(--s-8);
		height: var(--header-h);
		padding: 0 var(--inset);
		border-color: transparent;
	}
	.brand {
		display: inline-flex;
		align-items: center;
		gap: var(--s-2);
		justify-self: start;
		font: 900 var(--text-lg) / 1 var(--font-display);
		text-transform: uppercase;
		letter-spacing: 0.01em;
		text-decoration: none;
		color: var(--fg);
		white-space: nowrap;
	}
	/* White on --brand is 5.5:1 in both themes, so the mark keeps a fixed white. */
	.mark {
		width: 28px;
		height: 28px;
		flex: none;
		background: var(--brand);
		color: #ffffff;
		display: grid;
		place-items: center;
		text-align: center;
		white-space: pre-line;
		font: 900 10px / 0.95 var(--font-display);
		letter-spacing: 0.02em;
	}
	nav {
		display: flex;
		gap: var(--s-8);
		font-size: var(--text-sm);
	}
	/* A 6px square before each link: faint on hover, brand on the current page. */
	nav a {
		display: inline-flex;
		align-items: center;
		gap: var(--s-2);
		color: var(--fg-soft);
		text-decoration: none;
		transition: color 140ms;
	}
	nav a::before {
		content: '';
		width: 6px;
		height: 6px;
		flex: none;
		background: transparent;
		transition: background 140ms;
	}
	nav a:hover,
	nav a[aria-current='page'] {
		color: var(--fg);
	}
	nav a:hover::before {
		background: var(--line-strong);
	}
	nav a[aria-current='page']::before {
		background: var(--brand);
	}
	.actions {
		grid-column: 3;
		justify-self: end;
		display: flex;
		align-items: center;
		gap: var(--s-4);
	}
	.toggle {
		display: none;
	}
	@media (max-width: 960px) {
		.panel .toggle {
			display: contents;
		}
	}
	@media (max-width: 640px) {
		/* The nav leaves the row here, so drop its column and the two gaps around it. */
		.frame {
			grid-template-columns: minmax(0, 1fr) auto;
			gap: var(--s-4);
		}
		nav {
			display: none;
		}
		.toggle {
			display: contents;
		}
		.actions {
			gap: var(--s-2);
		}
		.open nav {
			display: flex;
			flex-direction: column;
			gap: 0;
			position: absolute;
			top: 100%;
			left: 0;
			right: 0;
			padding: var(--s-2) var(--inset) var(--s-4);
			background: var(--bg);
			border-bottom: 1px solid var(--line);
		}
		.open nav a {
			padding: var(--s-3) 0;
		}
	}
</style>

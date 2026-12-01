<!--
  Badge: the one pill above a hero heading that points at the news worth a click. A link when given href, a span
  otherwise. Use one per page.
-->
<script lang="ts">
	import type { Snippet } from 'svelte';
	import type { HTMLAnchorAttributes } from 'svelte/elements';

	type Props = {
		href?: string;
		/** The 6px brand dot before the text, the only spot of colour in the badge. */
		dot?: boolean;
		children: Snippet;
	} & Omit<HTMLAnchorAttributes, 'children'>;

	let { href, dot = true, class: className = '', children, ...rest }: Props = $props();
</script>

<svelte:element
	this={href ? 'a' : 'span'}
	class="badge {className}"
	href={href || undefined}
	{...rest}
>
	{#if dot}<span class="dot" aria-hidden="true"></span>{/if}
	{@render children()}
</svelte:element>

<style>
	.badge {
		display: inline-flex;
		align-items: center;
		gap: var(--s-2);
		padding: var(--s-1) var(--s-3);
		border: 1px solid var(--line);
		border-radius: var(--radius);
		font: 500 var(--text-xs) / 1.6 var(--font-sans);
		color: var(--fg-muted);
		text-decoration: none;
	}
	.dot {
		width: 6px;
		height: 6px;
		flex: none;
		background: var(--brand);
		box-shadow: 0 0 0 3px var(--brand-tint);
	}
</style>

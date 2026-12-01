<!--
  AccordionItem: a native <details>. Its content animates height over 320ms (--ease-out) and opacity over 240ms in
  pure CSS (::details-content with interpolate-size); browsers without it open instantly, reduced motion keeps a 200ms
  fade, and it opens and closes without JavaScript.
-->
<script lang="ts">
	import type { Snippet } from 'svelte';
	import type { HTMLDetailsAttributes } from 'svelte/elements';
	import { getAccordion, hasAccordion } from './context.js';

	type Props = {
		/** The always-visible line: the question or step title. */
		summary: string | Snippet;
		open?: boolean;
		children: Snippet;
	} & Omit<HTMLDetailsAttributes, 'children' | 'open'>;

	let {
		summary,
		open = $bindable(false),
		name,
		class: className = '',
		children,
		...rest
	}: Props = $props();

	const group = hasAccordion() ? getAccordion() : undefined;

	function onclick(e: MouseEvent) {
		if (group?.alwaysOpen && open) e.preventDefault(); // keyboard activation of a summary is a click too
	}
</script>

<details
	class="item {group?.variant ?? 'plain'} {className}"
	name={name ?? group?.name}
	bind:open
	{...rest}
>
	<summary {onclick}>
		{#if typeof summary === 'string'}{summary}{:else}{@render summary()}{/if}
	</summary>
	<div class="content">{@render children()}</div>
</details>

<style>
	.item {
		interpolate-size: allow-keywords;
	}
	.item::details-content {
		height: 0;
		opacity: 0;
		overflow: clip;
		transition:
			height 320ms var(--ease-out),
			opacity 240ms ease,
			content-visibility 320ms allow-discrete;
	}
	.item[open]::details-content {
		height: auto;
		opacity: 1;
	}
	@media (prefers-reduced-motion: reduce) {
		.item::details-content {
			transition: opacity 200ms ease;
		}
	}

	:is(.faq, .split) summary {
		list-style: none;
		cursor: pointer;
	}
	:is(.faq, .split) summary::-webkit-details-marker {
		display: none;
	}
	:is(.faq, .split) summary::after {
		content: '+';
		font-family: var(--font-sans);
		color: var(--fg-faint);
	}

	/* FAQ: rules only between items, none above the first or below the last. */
	.faq:not(:first-child) {
		border-top: 1px solid var(--line);
	}
	.faq summary {
		display: flex;
		justify-content: space-between;
		gap: var(--s-6);
		padding: var(--s-8) var(--inset);
		font-size: var(--text-lg);
	}
	.faq[open] summary::after {
		content: '−';
	}
	.faq .content {
		max-width: var(--measure);
		padding: 0 var(--inset) var(--s-8);
		color: var(--fg-muted);
	}

	/* Split: closed items are muted 16px rows; the open one grows into a 22px title with its text and link. */
	.split {
		border-bottom: 1px solid var(--line);
	}
	.split:last-child {
		border-bottom: 0;
	}
	.split summary {
		display: flex;
		align-items: center;
		gap: var(--s-2);
		padding: var(--s-6) var(--inset);
		font-size: var(--text-base);
		color: var(--fg-muted);
	}
	.split[open] summary {
		padding-top: var(--s-16);
		color: var(--fg);
		font: 700 var(--text-xl) / 1.2 var(--font-sans);
		letter-spacing: -0.01em;
	}
	.split[open] summary::after {
		content: '';
	}
	.split .content {
		max-width: 34rem;
		padding: var(--s-2) var(--inset) var(--s-16);
		color: var(--fg-muted);
	}
	.split .content :global(a) {
		display: inline-block;
		margin-top: var(--s-6);
	}
</style>

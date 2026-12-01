<!-- Cell: one fact inside Cells: an h3 and a short muted text. Outer cells pad to --inset to keep the page's edges. -->
<script lang="ts">
	import type { Snippet } from 'svelte';
	import type { HTMLAttributes } from 'svelte/elements';

	type Props = { title: string; children?: Snippet } & Omit<
		HTMLAttributes<HTMLDivElement>,
		'children' | 'title'
	>;

	let { title, class: className = '', children, ...rest }: Props = $props();
</script>

<div class="cell {className}" {...rest}>
	<h3>{title}</h3>
	{#if children}<div class="body">{@render children()}</div>{/if}
</div>

<style>
	.cell {
		padding: var(--s-10) var(--s-8) var(--s-12);
		border-right: 1px solid var(--line);
		border-bottom: 1px solid var(--line);
	}
	.cell:nth-child(4n) {
		border-right: 0;
		padding-right: var(--inset);
	}
	.cell:nth-last-child(-n + 4) {
		border-bottom: 0;
	}
	.cell:nth-child(4n + 1) {
		padding-left: var(--inset);
	}
	h3 {
		font-size: var(--text-base);
		font-weight: 500;
	}
	.body {
		margin-top: var(--s-3);
		color: var(--fg-muted);
		font: var(--text-sm) / 1.5 var(--font-sans);
	}
	.body :global(p + p) {
		margin-top: var(--s-3);
	}
	@media (max-width: 960px) {
		.cell:nth-child(n) {
			padding-inline: var(--s-8);
			border-right: 1px solid var(--line);
			border-bottom: 1px solid var(--line);
		}
		.cell:nth-child(2n) {
			border-right: 0;
			padding-right: var(--inset);
		}
		.cell:nth-child(odd) {
			padding-left: var(--inset);
		}
		.cell:nth-last-child(-n + 2) {
			border-bottom: 0;
		}
	}
	@media (max-width: 640px) {
		.cell:nth-child(n) {
			border-right: 0;
			border-bottom: 1px solid var(--line);
			padding-inline: var(--inset);
		}
		.cell:last-child {
			border-bottom: 0;
		}
	}
</style>

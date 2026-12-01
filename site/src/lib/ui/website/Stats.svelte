<!--
  Stats: four centred numbers divided by rules, with a dated note under them so the reader knows when the figures were
  true. Two columns at 960px and below. Stat children stagger in.
-->
<script lang="ts">
	import type { Snippet } from 'svelte';
	import type { HTMLAttributes } from 'svelte/elements';
	import { reveal } from '../reveal/reveal.js';

	type Props = {
		/** Fine print under the numbers, e.g. "Figures as of 30 November 2026". */
		note?: string;
		children: Snippet;
	} & Omit<HTMLAttributes<HTMLDivElement>, 'children'>;

	let { note, class: className = '', children, ...rest }: Props = $props();
</script>

<div class={className} {...rest}>
	<div class="stats" {@attach reveal({ stagger: true })}>{@render children()}</div>
	{#if note}<p class="stats-note" {@attach reveal()}>{note}</p>{/if}
</div>

<style>
	.stats {
		display: grid;
		grid-template-columns: repeat(4, 1fr);
	}
	.stats-note {
		text-align: center;
		padding: var(--s-6);
		border-top: 1px dashed var(--line);
		font: italic var(--text-xs) / 1 var(--font-sans);
		color: var(--fg-soft);
	}
	@media (max-width: 960px) {
		.stats {
			grid-template-columns: 1fr 1fr;
		}
	}
</style>

<!--
  Cells: a four-column grid of short facts divided by 1px rules, no outer border (the row supplies it). Use multiples
  of four Cell children so no row is half empty. Two columns at 960px and below, one at 640px. Children stagger in.
-->
<script lang="ts">
	import type { Snippet } from 'svelte';
	import type { HTMLAttributes } from 'svelte/elements';
	import { reveal } from '../reveal/reveal.js';

	type Props = { children: Snippet } & Omit<HTMLAttributes<HTMLDivElement>, 'children'>;

	let { class: className = '', children, ...rest }: Props = $props();
</script>

<div class="cells {className}" {...rest} {@attach reveal({ stagger: true })}>
	{@render children()}
</div>

<style>
	.cells {
		display: grid;
		grid-template-columns: repeat(4, 1fr);
		border-top: 1px solid var(--line);
	}
	@media (max-width: 960px) {
		.cells {
			grid-template-columns: 1fr 1fr;
		}
	}
	@media (max-width: 640px) {
		.cells {
			grid-template-columns: 1fr;
		}
	}
</style>

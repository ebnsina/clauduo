<!-- Tiles: product tiles two to a row (one at 960px and below), sharing a height so their footers line up. -->
<script lang="ts">
	import type { Snippet } from 'svelte';
	import type { HTMLAttributes } from 'svelte/elements';
	import { reveal } from '../reveal/reveal.js';

	type Props = { children: Snippet } & Omit<HTMLAttributes<HTMLDivElement>, 'children'>;

	let { class: className = '', children, ...rest }: Props = $props();
</script>

<div class="tiles {className}" {...rest} {@attach reveal({ stagger: true })}>
	{@render children()}
</div>

<style>
	.tiles {
		display: grid;
		grid-template-columns: 1fr 1fr;
		gap: var(--s-8);
		padding: 0 var(--inset) var(--s-24);
	}
	@media (max-width: 960px) {
		.tiles {
			grid-template-columns: 1fr;
		}
	}
</style>

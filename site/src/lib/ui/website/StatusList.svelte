<!--
  StatusList: what exists today and what is coming, in rows of name, description and a Soon badge, divided by rules.
  What works carries no badge. At 960px and below the description moves under the name. Rows stagger in.
-->
<script lang="ts">
	import type { HTMLAttributes } from 'svelte/elements';
	import Soon from '../badge/Soon.svelte';
	import { reveal } from '../reveal/reveal.js';

	type Item = { name: string; desc: string; soon?: boolean };
	type Props = { items: Item[] } & HTMLAttributes<HTMLUListElement>;

	let { items, class: className = '', ...rest }: Props = $props();
</script>

<ul class="status-list {className}" {...rest} {@attach reveal({ stagger: true })}>
	{#each items as item (item.name)}
		<li>
			<span class="name">{item.name}</span>
			<span class="desc">{item.desc}</span>
			<span>
				{#if item.soon}<Soon />{/if}
			</span>
		</li>
	{/each}
</ul>

<style>
	ul {
		list-style: none;
		margin: 0;
		padding: 0;
		border-top: 1px solid var(--line);
	}
	li {
		display: grid;
		grid-template-columns: 14rem 1fr auto;
		gap: var(--s-8);
		align-items: baseline;
		padding: var(--s-6) var(--inset);
		border-bottom: 1px solid var(--line);
	}
	li:last-child {
		border-bottom: 0;
	}
	.name {
		font-weight: 500;
	}
	.desc {
		color: var(--fg-muted);
		font-size: var(--text-sm);
	}
	@media (max-width: 960px) {
		li {
			grid-template-columns: 1fr auto;
		}
		.desc {
			grid-column: 1 / -1;
			grid-row: 2;
		}
	}
</style>

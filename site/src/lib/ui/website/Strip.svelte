<!--
  Strip: a quiet centred interlude between heavier sections: a small heading, four names with captions and a line of
  fine print. For partners, integrations or sources; say plainly if they are not endorsements.
-->
<script lang="ts">
	import type { HTMLAttributes } from 'svelte/elements';
	import { reveal } from '../reveal/reveal.js';

	type Item = { name: string; caption?: string };
	type Props = {
		title: string;
		items: Item[];
		/** Fine print under the names. */
		fine?: string;
	} & Omit<HTMLAttributes<HTMLDivElement>, 'title'>;

	let { title, items, fine, class: className = '', ...rest }: Props = $props();
</script>

<div class="strip {className}" {...rest}>
	<h2 {@attach reveal()}>{title}</h2>
	<ul {@attach reveal({ stagger: true })}>
		{#each items as item (item.name)}
			<li>
				{item.name}{#if item.caption}<small>{item.caption}</small>{/if}
			</li>
		{/each}
	</ul>
	{#if fine}<p class="fine" {@attach reveal()}>{fine}</p>{/if}
</div>

<style>
	.strip {
		text-align: center;
		padding: var(--s-20) var(--inset);
	}
	h2 {
		font-size: var(--text-xl);
	}
	ul {
		list-style: none;
		margin: var(--s-12) 0 0;
		padding: 0;
		display: grid;
		grid-template-columns: repeat(4, 1fr);
		gap: var(--s-6);
	}
	li {
		font: 500 var(--text-sm) / 1.3 var(--font-sans);
		color: var(--fg-muted);
	}
	small {
		display: block;
		margin-top: var(--s-1);
		font-size: var(--text-xs);
		color: var(--fg-faint);
		font-weight: 400;
	}
	.fine {
		margin-top: var(--s-10);
		font: italic var(--text-xs) / 1 var(--font-sans);
		color: var(--fg-faint);
	}
	@media (max-width: 960px) {
		ul {
			grid-template-columns: 1fr 1fr;
		}
	}
</style>

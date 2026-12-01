<!--
  SectionHead: a section's opening line. Label, h2 and lede on the left; actions on the right, aligned to the bottom,
  wrapping under the title on narrow screens. Fades in as it scrolls into view.
-->
<script lang="ts">
	import type { Snippet } from 'svelte';
	import type { HTMLAttributes } from 'svelte/elements';
	import { reveal } from '../reveal/reveal.js';

	type Props = {
		/** The small uppercase line above the heading. */
		label?: string;
		title: string;
		lede?: string | Snippet;
		actions?: Snippet;
	} & Omit<HTMLAttributes<HTMLDivElement>, 'title'>;

	let { label, title, lede, actions, class: className = '', ...rest }: Props = $props();
</script>

<div class="head {className}" {...rest} {@attach reveal()}>
	<div>
		{#if label}<span class="label">{label}</span>{/if}
		<h2 class:labelled={label}>{title}</h2>
		{#if typeof lede === 'string'}<p>{lede}</p>{:else if lede}<p>{@render lede()}</p>{/if}
	</div>
	{#if actions}<div class="actions">{@render actions()}</div>{/if}
</div>

<style>
	.head {
		display: flex;
		justify-content: space-between;
		align-items: flex-end;
		gap: var(--s-12);
		flex-wrap: wrap;
		padding: var(--s-24) var(--inset);
	}
	h2 {
		font-size: var(--text-3xl);
	}
	h2.labelled {
		margin-top: var(--s-4);
	}
	p {
		margin-top: var(--s-6);
		color: var(--fg-muted);
		max-width: 38rem;
		font-size: var(--text-lg);
	}
	.actions {
		display: flex;
		gap: var(--s-3);
		flex-wrap: wrap;
	}
	@media (max-width: 640px) {
		.head {
			padding-block: var(--s-16);
		}
		h2 {
			font-size: var(--text-2xl);
		}
	}
</style>

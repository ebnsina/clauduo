<!-- NotFound: a big the display font number, a plain sentence and actions, centred in at least 70% of the viewport height. -->
<script lang="ts">
	import type { Snippet } from 'svelte';
	import type { HTMLAttributes } from 'svelte/elements';

	type Props = {
		code?: string | number;
		/** The sentence: what happened, plainly. */
		children: Snippet;
		actions?: Snippet;
	} & Omit<HTMLAttributes<HTMLElement>, 'children'>;

	let { code = 404, children, actions, class: className = '', ...rest }: Props = $props();
</script>

<div class="lost {className}" {...rest}>
	<div class="num">{code}</div>
	<p>{@render children()}</p>
	{#if actions}<div class="actions">{@render actions()}</div>{/if}
</div>

<style>
	.lost {
		min-height: 70vh;
		display: grid;
		place-content: center;
		text-align: center;
		gap: var(--s-4);
		padding: var(--inset);
	}
	.num {
		font: 800 var(--text-hero) / 1 var(--font-display);
		letter-spacing: -0.035em;
	}
	.actions {
		display: flex;
		flex-wrap: wrap;
		justify-content: center;
		gap: var(--s-3);
	}
</style>

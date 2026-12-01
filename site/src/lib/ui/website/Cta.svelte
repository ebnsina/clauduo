<!-- Cta: the page's closing next step: one heading, one sentence and the buttons, centred. Each part fades in. -->
<script lang="ts">
	import type { Snippet } from 'svelte';
	import type { HTMLAttributes } from 'svelte/elements';
	import { reveal } from '../reveal/reveal.js';

	type Props = {
		title: string;
		text?: string;
		actions?: Snippet;
	} & Omit<HTMLAttributes<HTMLDivElement>, 'title'>;

	let { title, text, actions, class: className = '', ...rest }: Props = $props();
</script>

<div class="cta {className}" {...rest}>
	<h2 {@attach reveal()}>{title}</h2>
	{#if text}<p {@attach reveal()}>{text}</p>{/if}
	{#if actions}<div class="actions" {@attach reveal()}>{@render actions()}</div>{/if}
</div>

<style>
	.cta {
		text-align: center;
		padding: var(--s-32) var(--inset);
	}
	h2 {
		font-size: var(--text-3xl);
	}
	p {
		color: var(--fg-muted);
		margin-top: var(--s-6);
	}
	.actions {
		display: flex;
		flex-wrap: wrap;
		justify-content: center;
		gap: var(--s-3);
		margin-top: var(--s-10);
	}
	@media (max-width: 640px) {
		.cta {
			padding-block: var(--s-20);
		}
		h2 {
			font-size: var(--text-2xl);
		}
	}
</style>

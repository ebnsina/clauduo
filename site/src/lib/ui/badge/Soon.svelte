<!-- Soon: the only status marker on public pages. What works carries no badge; what isn't ready gets this one. -->
<script lang="ts">
	import type { Snippet } from 'svelte';
	import type { HTMLAttributes } from 'svelte/elements';

	type Props = { children?: Snippet } & Omit<HTMLAttributes<HTMLSpanElement>, 'children'>;

	let { class: className = '', children, ...rest }: Props = $props();
</script>

<span class="soon {className}" {...rest}>
	{#if children}{@render children()}{:else}Soon{/if}
</span>

<style>
	.soon {
		display: inline-flex;
		align-items: center;
		height: 1.375rem;
		padding: 0 var(--s-2);
		border-radius: var(--radius);
		background: var(--brand-tint);
		color: var(--brand-text);
		font: 500 var(--text-xs) / 1 var(--font-sans);
		letter-spacing: 0.02em;
		white-space: nowrap;
		vertical-align: middle;
	}
</style>

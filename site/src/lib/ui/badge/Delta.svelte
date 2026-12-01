<!--
  Delta: a change chip beside a KPI. tone names the outcome for the person, not the arrow: lower latency is "good".
-->
<script lang="ts">
	import type { Snippet } from 'svelte';
	import type { HTMLAttributes } from 'svelte/elements';

	type Props = { tone: 'good' | 'bad'; children: Snippet } & Omit<
		HTMLAttributes<HTMLSpanElement>,
		'children'
	>;

	let { tone, class: className = '', children, ...rest }: Props = $props();
</script>

<span class="delta {tone} {className}" {...rest}>{@render children()}</span>

<style>
	.delta {
		display: inline-flex;
		align-items: center;
		flex: none;
		height: 1.25rem;
		padding: 0 6px;
		border-radius: var(--radius);
		font: 600 11px / 1 var(--font-mono);
		white-space: nowrap;
	}
	.good {
		background: var(--brand-tint);
		color: var(--brand-text);
	}
	.bad {
		background: var(--danger-tint);
		color: var(--danger);
	}
</style>

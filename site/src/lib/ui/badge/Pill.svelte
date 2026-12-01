<!--
  Pill: a status in dashboard tables and sheet headers. The word carries the meaning; the colour only backs it up.
-->
<script lang="ts">
	import type { Snippet } from 'svelte';
	import type { HTMLAttributes } from 'svelte/elements';

	type Status = 'default' | 'off' | 'success' | 'warning' | 'info' | 'danger';
	type Props = { status?: Status; children: Snippet } & Omit<
		HTMLAttributes<HTMLSpanElement>,
		'children'
	>;

	let { status = 'default', class: className = '', children, ...rest }: Props = $props();
</script>

<span class="pill {status} {className}" {...rest}>{@render children()}</span>

<style>
	.pill {
		display: inline-flex;
		align-items: center;
		gap: 6px;
		height: 1.375rem;
		padding: 0 var(--s-2);
		border-radius: var(--radius);
		font: 600 var(--text-xs) / 1 var(--font-sans);
		white-space: nowrap;
		background: var(--pill-tint, var(--brand-tint));
		color: var(--pill-text, var(--brand-text));
	}
	.pill::before {
		content: '';
		width: 6px;
		height: 6px;
		flex: none;
		background: currentColor;
	}
	.off {
		--pill-tint: var(--bg-subtle);
		--pill-text: var(--fg-faint);
	}
	.success {
		--pill-tint: var(--success-tint);
		--pill-text: var(--success);
	}
	.warning {
		--pill-tint: var(--warning-tint);
		--pill-text: var(--warning);
	}
	.info {
		--pill-tint: var(--info-tint);
		--pill-text: var(--info);
	}
	.danger {
		--pill-tint: var(--danger-tint);
		--pill-text: var(--danger);
	}
</style>

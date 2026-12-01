<!--
  IconButton: an icon-only action (settings, close, copy). label is required: it is the accessible name and tooltip.
  ghost drops the border and fill at rest (top bars, sheet headers); size "xs" is 28px for inline actions in cells.
-->
<script lang="ts">
	import type { Snippet } from 'svelte';
	import type { HTMLButtonAttributes } from 'svelte/elements';

	type Props = {
		label: string;
		ghost?: boolean;
		size?: 'md' | 'xs';
		/** The browser's own tooltip; defaults to the label. Pass false when a Tooltip already shows it. */
		title?: string | false;
		children: Snippet;
	} & Omit<HTMLButtonAttributes, 'children' | 'aria-label' | 'title'>;

	let {
		label,
		ghost = false,
		size = 'md',
		title,
		type = 'button',
		class: className = '',
		children,
		...rest
	}: Props = $props();
</script>

<button
	class="icon-btn {size} {className}"
	class:ghost
	{type}
	aria-label={label}
	title={title === false ? undefined : (title ?? label)}
	{...rest}
>
	{@render children()}
</button>

<style>
	.icon-btn {
		width: 2.5rem;
		height: 2.5rem;
		display: inline-grid;
		place-items: center;
		flex: none;
		padding: 0;
		border-radius: var(--radius);
		border: 1px solid var(--line-strong);
		background: var(--bg);
		color: var(--fg-muted);
		cursor: pointer;
		transition:
			background var(--dur-fast) ease,
			border-color var(--dur-fast) ease,
			color var(--dur-fast) ease,
			transform var(--dur-press) var(--ease-out);
	}
	.icon-btn:hover {
		color: var(--fg);
		border-color: var(--hover-line);
	}
	.icon-btn:active {
		transform: scale(0.97);
	}
	.ghost {
		border-color: transparent;
		background: none;
	}
	.ghost:hover {
		background: var(--bg-subtle);
		border-color: var(--hover-line);
	}
	.xs {
		width: 1.75rem;
		height: 1.75rem;
	}
	/* Icons passed in share one grid cell, so a component can swap two icons in place (see CopyButton). */
	.icon-btn > :global(svg) {
		grid-area: 1 / 1;
	}
	@media (prefers-reduced-motion: reduce) {
		.icon-btn:active {
			transform: none;
		}
	}
</style>

<!--
  Button: one control for every action. A link when given href, a <button> otherwise.
  Variants: default (outline), primary (the one main action), danger (the final destructive step), danger-outline
  (opens a confirmation, never deletes on its own), link (text at control height).
-->
<script lang="ts">
	import type { Snippet } from 'svelte';
	import type { HTMLAnchorAttributes, HTMLButtonAttributes } from 'svelte/elements';

	type Variant = 'default' | 'primary' | 'danger' | 'danger-outline' | 'link';
	type Props = {
		variant?: Variant;
		/** Shows a spinner left of the label, keeps the label, and ignores clicks until cleared. */
		loading?: boolean;
		href?: string;
		/** A single key that clicks this button (not while typing, not with ⌘, Ctrl or Alt). Said in the tooltip. */
		shortcut?: string;
		children: Snippet;
	} & Omit<HTMLButtonAttributes, 'children'> &
		Omit<HTMLAnchorAttributes, 'children' | 'type'>;

	let {
		variant = 'default',
		loading = false,
		href,
		shortcut,
		type = 'button',
		disabled,
		title,
		children,
		...rest
	}: Props = $props();

	let el = $state<HTMLElement>();
	const tooltip = $derived(title ?? (shortcut ? `Shortcut: ${shortcut.toUpperCase()}` : undefined));

	function onkeydown(e: KeyboardEvent) {
		if (!shortcut || !el || disabled || loading || e.metaKey || e.ctrlKey || e.altKey) return;
		const t = e.target as HTMLElement;
		if (t.closest('input, textarea, select, [contenteditable="true"]')) return;
		if (e.key.toLowerCase() === shortcut.toLowerCase()) {
			e.preventDefault();
			el.click();
		}
	}
</script>

<svelte:window {onkeydown} />

{#if href && !disabled}
	<!-- eslint-disable svelte/no-navigation-without-resolve -- the app passes an already resolved href -->
	<a
		bind:this={el}
		class="btn {variant}"
		{href}
		title={tooltip}
		aria-busy={loading || undefined}
		{...rest as HTMLAnchorAttributes}
	>
		{@render children()}
	</a>
	<!-- eslint-enable svelte/no-navigation-without-resolve -->
{:else}
	<button
		bind:this={el}
		class="btn {variant}"
		{type}
		{disabled}
		title={tooltip}
		aria-busy={loading || undefined}
		{...rest as HTMLButtonAttributes}
	>
		{@render children()}
	</button>
{/if}

<style>
	/* The sans font 14/500, square corners, 40px (--control-h), even padding, never wraps. */
	.btn {
		display: inline-flex;
		align-items: center;
		justify-content: center;
		gap: var(--s-2);
		height: var(--control-h);
		padding: 0 1.125rem;
		border-radius: var(--radius);
		border: 1px solid var(--line-strong);
		background: var(--bg);
		color: var(--fg);
		font: 500 var(--text-sm) / 1 var(--font-sans);
		letter-spacing: -0.005em;
		text-decoration: none;
		cursor: pointer;
		white-space: nowrap;
		transition:
			background var(--dur-fast) ease,
			border-color var(--dur-fast) ease,
			transform var(--dur-press) var(--ease-out);
	}
	.btn:hover {
		background: var(--bg-subtle);
		border-color: var(--hover-line);
		color: var(--fg);
	}
	.btn:active {
		transform: scale(0.97);
	}

	/* Filled: a flat fill that darkens 12% on hover. The same deep tone in both themes. */
	.primary {
		--btn-fill: var(--accent);
		--btn-text: var(--accent-fg);
	}
	.danger {
		--btn-fill: var(--danger-strong);
		--btn-text: #ffffff;
	}
	.btn:is(.primary, .danger) {
		background: var(--btn-fill);
		border-color: var(--btn-fill);
		color: var(--btn-text);
	}
	.btn:is(.primary, .danger):hover {
		background: color-mix(in srgb, var(--btn-fill) 88%, #000);
		border-color: color-mix(in srgb, var(--btn-fill) 88%, #000);
		color: var(--btn-text);
	}

	.btn.danger-outline {
		border-color: var(--danger);
		color: var(--danger);
	}
	.btn.danger-outline:hover {
		background: var(--danger-tint);
		border-color: var(--danger);
		color: var(--danger);
	}

	.btn.link,
	.btn.link:hover {
		background: none;
		border-color: transparent;
		color: var(--brand-text);
		text-decoration: underline;
		text-decoration-color: transparent;
		text-underline-offset: 0.2em;
	}
	.btn.link:hover {
		text-decoration-color: currentColor;
	}

	.btn:disabled {
		opacity: 0.45;
		cursor: not-allowed;
		pointer-events: none;
	}

	/* Loading: a spinner before the label; the label stays so the width never jumps. */
	.btn[aria-busy='true'] {
		pointer-events: none;
		cursor: progress;
	}
	.btn[aria-busy='true']::before {
		content: '';
		width: 0.875rem;
		height: 0.875rem;
		flex: none;
		border-radius: 50%;
		border: 1.5px solid currentColor;
		border-right-color: transparent;
		animation: spin 700ms linear infinite;
	}
	@keyframes spin {
		to {
			transform: rotate(360deg);
		}
	}
	@keyframes pulse {
		50% {
			opacity: 0.35;
		}
	}
	@media (prefers-reduced-motion: reduce) {
		.btn:active {
			transform: none;
		}
		.btn[aria-busy='true']::before {
			animation: pulse 1.2s ease-in-out infinite;
		}
	}
</style>

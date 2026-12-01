<!--
  CopyButton: copies text and proves it. The icon cross-fades to a check for 1.6s (opacity, scale and blur, 160ms
  ease-out), screen readers hear "Copied", and a refused clipboard is said plainly instead of failing silently.
-->
<script lang="ts">
	import IconButton from './IconButton.svelte';

	type Props = {
		/** The text to copy, or a function that returns it at click time. */
		text: string | (() => string);
		label?: string;
		ghost?: boolean;
		size?: 'md' | 'xs';
		class?: string;
	};
	let { text, label = 'Copy', ghost = true, size = 'xs', class: className = '' }: Props = $props();

	const SHOW_MS = 1600;
	let copied = $state(false);
	let message = $state('');
	let timer: ReturnType<typeof setTimeout> | undefined;

	async function copy(event: MouseEvent) {
		event.stopPropagation(); // a copy inside a clickable row must not open the row
		clearTimeout(timer);
		try {
			await navigator.clipboard.writeText(typeof text === 'function' ? text() : text);
			copied = true;
			message = 'Copied';
			timer = setTimeout(() => (copied = false), SHOW_MS);
		} catch (err) {
			console.error('CopyButton: copy failed', err);
			message = "Couldn't copy. Select the text and copy it by hand.";
		}
	}
</script>

<IconButton
	{label}
	{ghost}
	{size}
	class="copy {className}"
	data-copied={copied || undefined}
	onclick={copy}
>
	<svg
		class="icon"
		width="14"
		height="14"
		viewBox="0 0 24 24"
		fill="none"
		stroke="currentColor"
		stroke-width="1.5"
		aria-hidden="true"
	>
		<rect x="8" y="8" width="12" height="12" /><path d="M16 8V4H4v12h4" />
	</svg>
	<svg
		class="done"
		width="14"
		height="14"
		viewBox="0 0 24 24"
		fill="none"
		stroke="currentColor"
		stroke-width="2"
		aria-hidden="true"
	>
		<path d="M5 12.5l4.5 4.5L19 7" />
	</svg>
</IconButton>
<span class="visually-hidden" aria-live="polite">{message}</span>

<style>
	:global(.copy) > svg {
		transition:
			opacity var(--dur-fast) var(--ease-out),
			transform var(--dur-fast) var(--ease-out),
			filter var(--dur-fast) var(--ease-out);
	}
	:global(.copy) > .done,
	:global(.copy[data-copied]) > .icon {
		opacity: 0;
		transform: scale(0.25);
		filter: blur(4px);
	}
	:global(.copy[data-copied]) > .done {
		opacity: 1;
		transform: none;
		filter: none;
	}
	:global(.copy[data-copied]) {
		color: var(--brand-text);
	}
	@media (prefers-reduced-motion: reduce) {
		:global(.copy) > svg {
			transform: none !important;
			filter: none !important;
		}
	}
</style>

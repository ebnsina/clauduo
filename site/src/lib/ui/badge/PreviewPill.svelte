<!-- PreviewPill: a caveat for the whole screen ("Example · sample data") in the top bar. Hidden at 640px and below. -->
<script lang="ts">
	import type { Snippet } from 'svelte';
	import type { HTMLAttributes } from 'svelte/elements';

	type Props = { children: Snippet } & Omit<HTMLAttributes<HTMLSpanElement>, 'children'>;

	let { class: className = '', children, ...rest }: Props = $props();
</script>

<span class="preview-pill {className}" {...rest}>{@render children()}</span>

<style>
	.preview-pill {
		padding: 2px 8px;
		border-radius: var(--radius);
		background: var(--brand-tint);
		color: var(--brand-text);
		font-size: 11px;
		font-weight: 600;
		white-space: nowrap;
	}
	@media (max-width: 640px) {
		.preview-pill {
			display: none;
		}
	}
</style>

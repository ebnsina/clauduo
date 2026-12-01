<!-- Actions: a row of buttons, 12px apart, wrapping on narrow screens. align="end" puts them bottom-right in forms. -->
<script lang="ts">
	import type { Snippet } from 'svelte';

	let { align = 'start', children }: { align?: 'start' | 'end'; children: Snippet } = $props();
</script>

<div class="actions" class:end={align === 'end'}>{@render children()}</div>

<style>
	.actions {
		display: flex;
		flex-wrap: wrap;
		align-items: center;
		gap: var(--s-3);
	}
	.end {
		justify-content: flex-end;
	}
</style>

<!-- Stat: one number in Stats, in mono with tabular figures, rolling into place. -->
<script lang="ts">
	import type { HTMLAttributes } from 'svelte/elements';
	import RollingNumber from './RollingNumber.svelte';

	type Props = {
		value: string | number;
		label: string;
	} & HTMLAttributes<HTMLDivElement>;

	let { value, label, class: className = '', ...rest }: Props = $props();
</script>

<div class="stat {className}" {...rest}>
	<div class="num">
		<RollingNumber {value} />
	</div>
	<p>{label}</p>
</div>

<style>
	.stat {
		padding: var(--s-16) var(--s-4);
		text-align: center;
		border-right: 1px solid var(--line);
	}
	.stat:last-child {
		border-right: 0;
	}
	/* A number, so mono. */
	.num {
		font: 400 var(--text-3xl) / 1 var(--font-mono);
		letter-spacing: -0.03em;
		font-variant-numeric: tabular-nums;
	}
	p {
		margin-top: var(--s-4);
		font-size: var(--text-sm);
		color: var(--fg-muted);
	}
	@media (max-width: 960px) {
		.stat:nth-child(2) {
			border-right: 0;
		}
		.stat:nth-child(-n + 2) {
			border-bottom: 1px solid var(--line);
		}
	}
	@media (max-width: 640px) {
		.stat {
			padding-block: var(--s-10);
		}
	}
</style>

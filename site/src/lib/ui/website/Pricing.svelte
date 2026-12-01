<!--
  Pricing: two columns with a rule between them: the plan, its price and a short promise on the left, what is
  included on the right. Stacks at 960px and below.
-->
<script lang="ts">
	import type { HTMLAttributes } from 'svelte/elements';
	import { reveal } from '../reveal/reveal.js';

	type Props = {
		/** The plan name, shown as a label. */
		plan: string;
		price: string;
		/** The short promise under the price. */
		note?: string;
		/** What is included, one line each. */
		features: string[];
	} & HTMLAttributes<HTMLDivElement>;

	let { plan, price, note, features, class: className = '', ...rest }: Props = $props();
</script>

<div class="pricing {className}" {...rest}>
	<div {@attach reveal()}>
		<span class="label">{plan}</span>
		<div class="price">{price}</div>
		{#if note}<p class="promise">{note}</p>{/if}
	</div>
	<div {@attach reveal()}>
		<ul class="checks" {@attach reveal({ stagger: true })}>
			{#each features as feature (feature)}<li>{feature}</li>{/each}
		</ul>
	</div>
</div>

<style>
	.pricing {
		display: grid;
		grid-template-columns: 1fr 1fr;
	}
	.pricing > div {
		padding: var(--s-24) var(--inset);
	}
	.pricing > div + div {
		border-left: 1px solid var(--line);
	}
	.price {
		font: 800 var(--text-hero) / 1 var(--font-display);
		letter-spacing: -0.035em;
		margin-top: var(--s-4);
	}
	.promise {
		margin-top: var(--s-4);
		color: var(--fg-muted);
	}
	.checks {
		list-style: none;
		padding: 0;
		margin: 0;
		display: grid;
		gap: var(--s-6);
	}
	.checks li {
		display: flex;
		gap: var(--s-3);
		align-items: baseline;
	}
	.checks li::before {
		content: '—';
		color: var(--fg-faint);
		font-family: var(--font-sans);
	}
	@media (max-width: 960px) {
		.pricing {
			grid-template-columns: 1fr;
		}
		.pricing > div + div {
			border-left: 0;
			border-top: 1px solid var(--line);
		}
	}
	@media (max-width: 640px) {
		.pricing > div {
			padding-block: var(--s-16);
		}
	}
</style>

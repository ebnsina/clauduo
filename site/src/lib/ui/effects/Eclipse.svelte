<!--
  Eclipse: a dark surface whose bottom is the edge of a huge circle, its rim lit by --brand, with a glint drifting along
  it. A footer sits inside and stays transparent, so the surface shows through:
  <Eclipse><SiteFooter … /></Eclipse>
-->
<script lang="ts">
	import type { Snippet } from 'svelte';
	import type { HTMLAttributes } from 'svelte/elements';

	type Props = {
		/** Leave 7rem for the horizon instead of 13rem. */
		compact?: boolean;
		children: Snippet;
	} & HTMLAttributes<HTMLDivElement>;

	let { compact = false, class: className, children, ...rest }: Props = $props();
</script>

<div class={['eclipse', 'on-dark', compact && 'compact', className]} {...rest}>
	{@render children()}
</div>

<style>
	/* #0c0d10 is the eclipse's own near-black (the circle must match the surface exactly); no token holds it. */
	.eclipse {
		--eclipse-bg: #0c0d10;
		--horizon: 9rem;
		position: relative;
		isolation: isolate;
		overflow: hidden;
		background: var(--eclipse-bg);
		padding-bottom: 13rem;
	}
	.compact {
		--horizon: 4.5rem;
		padding-bottom: 7rem;
	}
	/* The page column's guide rules would cut across the horizon. */
	.eclipse :global(.frame) {
		border-color: transparent;
	}
	.eclipse::before {
		content: '';
		position: absolute;
		z-index: -1;
		left: 50%;
		top: calc(100% - var(--horizon));
		width: max(150%, 1800px);
		aspect-ratio: 1;
		transform: translateX(-50%);
		border-radius: 50%;
		background: radial-gradient(
			closest-side,
			var(--eclipse-bg) 96%,
			color-mix(in srgb, var(--brand) 12%, var(--eclipse-bg)) 99.5%,
			color-mix(in srgb, var(--brand) 25%, var(--eclipse-bg))
		);
		box-shadow:
			0 -1px 0 0 color-mix(in srgb, var(--brand) 30%, #ffffff),
			0 -4px 14px 0 color-mix(in srgb, var(--brand) 85%, transparent),
			0 -22px 70px 4px color-mix(in srgb, var(--brand) 45%, transparent),
			0 -80px 200px 30px color-mix(in srgb, var(--brand) 16%, transparent);
	}
	/* The glint: a small bright spot drifting along the rim. */
	.eclipse::after {
		content: '';
		position: absolute;
		z-index: -1;
		top: calc(100% - var(--horizon));
		left: 50%;
		width: 7rem;
		height: 3px;
		transform: translate(-50%, -1px);
		border-radius: 50%;
		background: radial-gradient(
			closest-side,
			#ffffff,
			color-mix(in srgb, var(--brand) 60%, transparent),
			transparent
		);
		filter: blur(1px);
		box-shadow: 0 0 24px 6px color-mix(in srgb, var(--brand) 55%, transparent);
		animation: glint 14s ease-in-out infinite alternate;
	}
	@keyframes glint {
		from {
			margin-left: -18%;
		}
		to {
			margin-left: 18%;
		}
	}
	@media (prefers-reduced-motion: reduce) {
		.eclipse::after {
			animation: none;
		}
	}
</style>

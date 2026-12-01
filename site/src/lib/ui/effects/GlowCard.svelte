<!--
  GlowCard: a dark card with one soft --brand glow in the top-right corner that slowly breathes. Always dark (on-dark
  tokens), whatever the page theme. CSS only.
  <GlowCard><span class="label">Exports</span><h3>…</h3><p>…</p></GlowCard>
-->
<script lang="ts">
	import type { Snippet } from 'svelte';
	import type { HTMLAttributes } from 'svelte/elements';

	type Props = { children: Snippet } & HTMLAttributes<HTMLDivElement>;

	let { class: className, children, ...rest }: Props = $props();
</script>

<div class={['glow-card', 'on-dark', className]} {...rest}>
	{@render children()}
</div>

<style>
	/* #06140f is a green-black tuned to the default emerald; no token holds it because it is this effect's own surface.
	   Secondary text is brightened inside: --fg-muted 13.0:1, --fg-faint 7.9:1. */
	.glow-card {
		position: relative;
		isolation: isolate;
		overflow: hidden;
		background: #06140f;
		--fg-muted: #d6d6dc;
		--fg-faint: #a7a7b0;
	}
	.glow-card::before {
		content: '';
		position: absolute;
		inset: -20%;
		z-index: -1;
		pointer-events: none;
		background: radial-gradient(
			45% 40% at 82% 12%,
			color-mix(in srgb, var(--brand) 42%, transparent),
			transparent 72%
		);
		animation: breathe 14s ease-in-out infinite alternate;
	}
	@keyframes breathe {
		from {
			opacity: 0.65;
			translate: 0 0;
		}
		to {
			opacity: 1;
			translate: -5% 4%;
		}
	}
	@media (prefers-reduced-motion: reduce) {
		.glow-card::before {
			animation: none;
		}
	}
</style>

<!--
  RollingNumber: when 60% of it is in view, each digit rolls through 0–9 twice to its value, like an odometer: 1.6s,
  --ease-out, each digit 90ms after the one to its left. Commas, points and units stay still. Screen readers read the
  real value; without JavaScript, or under reduced motion, the plain number shows and nothing rolls.
-->
<script lang="ts">
	import type { HTMLAttributes } from 'svelte/elements';

	type Props = { value: string | number } & HTMLAttributes<HTMLSpanElement>;

	let { value, ...rest }: Props = $props();

	const text = $derived(String(value).trim());
	let el = $state<HTMLElement>();
	let reels = $state(false);
	let rolled = $state(false);

	const chars = $derived.by(() => {
		let d = 0;
		return [...text].map((ch) => ({ ch, digit: /\d/.test(ch), d: /\d/.test(ch) ? d++ : 0 }));
	});

	$effect(() => {
		if (!el || !/\d/.test(text) || matchMedia('(prefers-reduced-motion: reduce)').matches) return;
		reels = true;
		const io = new IntersectionObserver(
			([e]) => {
				if (!e.isIntersecting) return;
				requestAnimationFrame(() => (rolled = true));
				io.disconnect();
			},
			{ threshold: 0.6 }
		);
		io.observe(el);
		return () => io.disconnect();
	});
</script>

<span bind:this={el} {...rest}>
	{#if reels}
		<span class="visually-hidden">{text}</span>
		{#each chars as { ch, digit, d }, i (i)}
			{#if digit}
				<span class="roll" aria-hidden="true">
					<span
						class="reel"
						style:--d={d}
						style:transform={rolled ? `translateY(-${10 + Number(ch)}em)` : undefined}
						data-to={ch}
					>
						{#each { length: 20 }, k (k)}<span>{k % 10}</span>{/each}
					</span>
				</span>
			{:else}
				<span aria-hidden="true">{ch}</span>
			{/if}
		{/each}
	{:else}
		{text}
	{/if}
</span>

<style>
	.roll {
		display: inline-block;
		height: 1em;
		overflow: hidden;
		vertical-align: top;
	}
	.reel {
		display: block;
		transform: translateY(0);
		transition: transform 1.6s var(--ease-out);
		transition-delay: calc(var(--d, 0) * 90ms);
	}
	.reel > span {
		display: block;
		height: 1em;
		line-height: 1;
	}
	@media (prefers-reduced-motion: reduce) {
		.reel {
			transition: none;
		}
	}
</style>

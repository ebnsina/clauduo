<!--
  AsciiField: a grid of drifting text characters behind a closing call to action. The centre stays clear for the
  headline; characters near the pointer gather into denser glyphs and light up in --brand, then fade back.
  <AsciiField><h2>…</h2>…</AsciiField>
-->
<script lang="ts">
	import type { Snippet } from 'svelte';
	import type { HTMLAttributes } from 'svelte/elements';
	import { paint, prefersReducedMotion, tokenRgb } from './canvas.js';

	type Props = { children?: Snippet } & HTMLAttributes<HTMLDivElement>;

	let { class: className, children, ...rest }: Props = $props();

	let host = $state<HTMLDivElement>();
	let canvas = $state<HTMLCanvasElement>();

	const CW = 9; // character cell, px
	const CH = 15;
	const RAMP = ' ..::--==++**##'; // light to dense
	const REACH = 150; // pointer radius, px
	const rgb = (c: number[]) => `rgb(${c.join(' ')})`;

	// Smooth drifting field from a few layered waves (0..1).
	const field = (x: number, y: number, t: number) =>
		0.5 +
		0.22 * Math.sin(x * 0.045 + t * 0.35) * Math.cos(y * 0.11 - t * 0.22) +
		0.16 * Math.sin((x + y) * 0.03 - t * 0.18) +
		0.12 * Math.cos(x * 0.013 - y * 0.05 + t * 0.27);

	$effect(() => {
		if (!host || !canvas) return;
		const ctx = canvas.getContext('2d');
		if (!ctx) return; // no 2D canvas: the field is decoration, the content stands on its own
		const el = host;
		const cv = canvas;
		const reduced = prefersReducedMotion();
		let w = 0;
		let h = 0;
		let cols = 0;
		let rows = 0;
		let faint = '';
		let brand = '';
		const ptr = { x: -1e4, y: -1e4, power: 0, target: 0 };

		const draw = (t: number) => {
			ctx.clearRect(0, 0, w, h);
			ptr.power += (ptr.target - ptr.power) * 0.08;
			const cx = w / 2;
			const cy = h / 2;
			for (let j = 0; j < rows; j++) {
				for (let i = 0; i < cols; i++) {
					const x = i * CW;
					const y = j * CH;
					// Clear an ellipse in the middle for the headline.
					const ex = (x - cx) / (w * 0.34);
					const ey = (y - cy) / (h * 0.42);
					const open = Math.min(1, Math.max(0, (Math.hypot(ex, ey) - 0.75) / 0.5));
					// Pointer: gather (denser glyphs) and light up.
					const near = ptr.power * Math.max(0, 1 - Math.hypot(x - ptr.x, y - ptr.y) / REACH) ** 1.5;
					const v = Math.min(1, field(i, j, t) * open + near * 0.9);
					const k = Math.floor(v * (RAMP.length - 1));
					if (k <= 0) continue;
					ctx.globalAlpha = near > 0.08 ? 0.35 + near * 0.65 : 0.22 + v * 0.35;
					ctx.fillStyle = near > 0.08 ? brand : faint;
					ctx.fillText(RAMP[k], x, y);
				}
			}
			ctx.globalAlpha = 1;
		};

		// Reduced motion: no loop, so the still field redraws only when the pointer moves.
		const move = (e: PointerEvent) => {
			const r = el.getBoundingClientRect();
			ptr.x = e.clientX - r.left;
			ptr.y = e.clientY - r.top;
			ptr.target = 1;
			if (reduced) {
				ptr.power = 1;
				draw(0);
			}
		};
		const leave = () => {
			ptr.target = 0;
			if (reduced) {
				ptr.power = 0;
				draw(0);
			}
		};
		el.addEventListener('pointermove', move);
		el.addEventListener('pointerleave', leave);

		const stop = paint(el, {
			interval: 60, // about 16 frames a second
			still: 0,
			measure() {
				const dpr = Math.min(devicePixelRatio || 1, 2);
				w = el.clientWidth;
				h = el.clientHeight;
				cv.width = Math.round(w * dpr);
				cv.height = Math.round(h * dpr);
				ctx.setTransform(dpr, 0, 0, dpr, 0, 0);
				cols = Math.ceil(w / CW);
				rows = Math.ceil(h / CH);
				faint = rgb(tokenRgb(el, '--fg-faint'));
				brand = rgb(tokenRgb(el, '--brand'));
				ctx.font = `500 11px ${getComputedStyle(el).getPropertyValue('--font-mono')}`;
				ctx.textBaseline = 'top';
			},
			draw
		});
		return () => {
			stop();
			el.removeEventListener('pointermove', move);
			el.removeEventListener('pointerleave', leave);
		};
	});
</script>

<div bind:this={host} class={['ascii', className]} {...rest}>
	<canvas bind:this={canvas} aria-hidden="true"></canvas>
	{@render children?.()}
</div>

<style>
	.ascii {
		position: relative;
		isolation: isolate;
		overflow: hidden;
	}
	canvas {
		position: absolute;
		inset: 0;
		width: 100%;
		height: 100%;
		z-index: -1;
		pointer-events: none;
	}
</style>

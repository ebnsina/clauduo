<!--
  DitherField: slow clouds of tone drawn as small --brand squares (ordered 4×4 Bayer dithering), framing a hero while the
  centre stays calm for the headline. One canvas pixel per 4px square, scaled up by CSS with crisp edges.
  <DitherField underHeader><Hero … /></DitherField>
-->
<script lang="ts">
	import type { Snippet } from 'svelte';
	import type { HTMLAttributes } from 'svelte/elements';
	import { paint, tokenRgb } from './canvas.js';

	type Props = {
		/** Pull up behind a transparent site header; the field stays calm under it so the logo and nav sit on clean background. */
		underHeader?: boolean;
		children?: Snippet;
	} & HTMLAttributes<HTMLDivElement>;

	let { underHeader = false, class: className, children, ...rest }: Props = $props();

	let host = $state<HTMLDivElement>();
	let canvas = $state<HTMLCanvasElement>();

	const SIZE = 4; // square size in CSS px
	const BAYER = [0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5].map((v) => (v + 0.5) / 16);
	const hash = (x: number, y: number) => {
		const v = Math.sin(x * 12.9898 + y * 78.233) * 43758.5453;
		return v - Math.floor(v);
	};
	// Smooth value noise, 0..1.
	const noise = (x: number, y: number) => {
		const ix = Math.floor(x);
		const iy = Math.floor(y);
		let fx = x - ix;
		let fy = y - iy;
		fx = fx * fx * (3 - 2 * fx);
		fy = fy * fy * (3 - 2 * fy);
		const a = hash(ix, iy);
		const b = hash(ix + 1, iy);
		const c = hash(ix, iy + 1);
		const d = hash(ix + 1, iy + 1);
		return a + (b - a) * fx + (c - a) * fy + (a - b - c + d) * fx * fy;
	};
	const smooth = (e0: number, e1: number, x: number) => {
		const t = Math.min(1, Math.max(0, (x - e0) / (e1 - e0)));
		return t * t * (3 - 2 * t);
	};

	$effect(() => {
		if (!host || !canvas) return;
		const ctx = canvas.getContext('2d');
		if (!ctx) return; // no 2D canvas: the field is decoration, the content stands on its own
		const el = host;
		const cv = canvas;
		let cols = 1;
		let rows = 1;
		let img = ctx.createImageData(1, 1);
		let colour: [number, number, number] = [0, 0, 0];
		let headerRows = 0; // rows behind the header, where the field fades to calm

		return paint(el, {
			interval: 50, // about 20 frames a second
			still: 8,
			measure() {
				headerRows = underHeader
					? Math.ceil((parseFloat(getComputedStyle(el).getPropertyValue('--header-h')) * 16) / SIZE)
					: 0;
				cols = Math.max(1, Math.ceil(el.clientWidth / SIZE));
				rows = Math.max(1, Math.ceil(el.clientHeight / SIZE));
				cv.width = cols;
				cv.height = rows;
				img = ctx.createImageData(cols, rows);
				colour = tokenRgb(el, '--brand');
			},
			draw(t) {
				const data = img.data;
				const scale = 1 / Math.max(rows, 170);
				for (let j = 0; j < rows; j++) {
					// Clear band under the header, then a gentle ramp.
					const calm = headerRows ? smooth(headerRows * 1.3, headerRows * 3.4, j) : 1;
					for (let i = 0; i < cols; i++) {
						const x = i * scale;
						const y = j * scale;
						// Drifting clouds, denser toward the edges so the field frames the content, calm in the middle.
						const clouds =
							noise(x * 1.4 + t * 0.06, y * 1.4) * 0.6 + noise(x * 3, y * 3 - t * 0.05) * 0.4;
						const ex = (i / cols - 0.5) / 0.5;
						const ey = (j / rows - 0.4) / 0.62;
						const frame = smooth(0.45, 1.15, Math.hypot(ex, ey));
						const tone = 0.8 * calm * smooth(0.28, 0.82, clouds * 0.55 + frame * 0.62); // capped: never a solid block
						const o = (j * cols + i) * 4;
						data[o] = colour[0];
						data[o + 1] = colour[1];
						data[o + 2] = colour[2];
						// On squares vary in strength with the tone, which gives depth instead of a flat on/off look.
						data[o + 3] = tone > BAYER[(j & 3) * 4 + (i & 3)] ? Math.round(110 + 145 * tone) : 0;
					}
				}
				ctx.putImageData(img, 0, 0);
			}
		});
	});
</script>

<div bind:this={host} class={['dither', underHeader && 'under-header', className]} {...rest}>
	<canvas bind:this={canvas} aria-hidden="true"></canvas>
	{@render children?.()}
</div>

<style>
	.dither {
		position: relative;
		isolation: isolate;
		overflow: hidden;
	}
	.under-header {
		margin-top: calc(-1 * var(--header-h));
		padding-top: var(--header-h);
	}
	canvas {
		position: absolute;
		inset: 0;
		width: 100%;
		height: 100%;
		z-index: -2;
		pointer-events: none;
		image-rendering: pixelated;
		opacity: 0.62;
	}
	/* A soft page-coloured glow behind the text keeps the headline clean. */
	.dither::before {
		content: '';
		position: absolute;
		z-index: -1;
		pointer-events: none;
		left: 50%;
		top: 3rem;
		width: min(62rem, 96%);
		height: 36rem;
		transform: translateX(-50%);
		background: radial-gradient(
			closest-side,
			var(--bg) 66%,
			color-mix(in srgb, var(--bg) 70%, transparent) 84%,
			transparent
		);
	}
</style>

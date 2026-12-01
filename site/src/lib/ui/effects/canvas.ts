// Shared by the canvas effects: redraws on resize and theme change, a throttled frame loop that stops off screen and in
// hidden tabs, and one still frame under reduced motion. Returns the cleanup for an $effect.

export type Painter = {
	/** Size the canvas and read the colours. Called first and on every resize or theme change. */
	measure(): void;
	draw(seconds: number): void;
	/** Milliseconds between frames. */
	interval: number;
	/** The time drawn for the still frame (first paint, and reduced motion). */
	still: number;
};

export const prefersReducedMotion = () => matchMedia('(prefers-reduced-motion: reduce)').matches;

// A colour token as [r, g, b] (0–255), whatever format it uses (hex, rgb(), oklch(), color-mix()). The browser resolves
// it on a probe inside the host, so scoped overrides apply; computed colours come back as rgb() or color(srgb …).
export function tokenRgb(host: Element, token: string): [number, number, number] {
	const probe = document.createElement('i');
	probe.style.cssText = `position:absolute;visibility:hidden;color:var(${token})`;
	host.append(probe);
	const c = getComputedStyle(probe).color;
	probe.remove();
	const n = c.match(/[\d.]+/g)?.map(Number) ?? [];
	if (c.startsWith('color(srgb') && n.length >= 3)
		return n.slice(0, 3).map((v) => Math.round(v * 255)) as [number, number, number];
	if (c.startsWith('rgb') && n.length >= 3) return n.slice(0, 3) as [number, number, number];
	throw new Error(`effects: could not read ${token} ("${c}")`);
}

export function paint(host: HTMLElement, p: Painter): () => void {
	const reduced = prefersReducedMotion();
	let raf = 0;
	let last = 0;
	let onScreen = true;
	let stopped = false;

	const redraw = () => {
		if (stopped) return;
		p.measure();
		p.draw(reduced ? p.still : performance.now() / 1000);
	};
	const tick = (now: number) => {
		raf = requestAnimationFrame(tick);
		if (now - last > p.interval) {
			p.draw(now / 1000);
			last = now;
		}
	};
	const sync = () => {
		const run = !reduced && !stopped && onScreen && !document.hidden;
		if (run && !raf) raf = requestAnimationFrame(tick);
		if (!run && raf) {
			cancelAnimationFrame(raf);
			raf = 0;
		}
	};

	p.measure();
	p.draw(p.still);

	const resize = new ResizeObserver(redraw);
	resize.observe(host);
	const theme = new MutationObserver(redraw);
	theme.observe(document.documentElement, { attributes: true, attributeFilter: ['data-theme'] });
	const scheme = matchMedia('(prefers-color-scheme: dark)');
	scheme.addEventListener('change', redraw);
	void document.fonts?.ready.then(redraw);
	const view = new IntersectionObserver(([e]) => {
		onScreen = e.isIntersecting;
		sync();
	});
	view.observe(host);
	document.addEventListener('visibilitychange', sync);
	sync();

	return () => {
		stopped = true;
		sync();
		resize.disconnect();
		theme.disconnect();
		view.disconnect();
		scheme.removeEventListener('change', redraw);
		document.removeEventListener('visibilitychange', sync);
	};
}

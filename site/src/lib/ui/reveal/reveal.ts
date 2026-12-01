// reveal: a Svelte attachment that fades and rises an element (or, with stagger, its children) the first time it
// scrolls into view. Server-rendered HTML stays visible: hiding starts only once this runs, and anything already on
// screen is marked shown in the same frame, so nothing above the fold waits on an animation.
//   <section {@attach reveal()}>…</section>      <ul {@attach reveal({ stagger: true })}>…</ul>
import type { Attachment } from 'svelte/attachments';

type Options = { stagger?: boolean };

export function reveal({ stagger = false }: Options = {}): Attachment<HTMLElement> {
	return (node) => {
		const targets = stagger ? ([...node.children] as HTMLElement[]) : [node];
		targets.forEach((el, i) => {
			el.dataset.reveal = '';
			if (stagger) el.style.setProperty('--i', String(Math.min(i, 8)));
		});
		const show = (el: Element) => el.classList.add('in');
		const inView = (el: Element) => {
			const r = el.getBoundingClientRect();
			return r.top < innerHeight && r.bottom > 0;
		};
		targets.filter(inView).forEach(show);
		const io = new IntersectionObserver(
			(entries) =>
				entries.forEach((e) => {
					if (!e.isIntersecting) return;
					show(e.target);
					io.unobserve(e.target);
				}),
			{ rootMargin: '0px 0px -10% 0px' }
		);
		targets.filter((el) => !el.classList.contains('in')).forEach((el) => io.observe(el));
		return () => io.disconnect();
	};
}

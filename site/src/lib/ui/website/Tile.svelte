<!--
  Tile: the product shown in HTML instead of a screenshot that goes stale: a window with a mono title bar and its
  content (usually a <pre>), then a footer with an optional icon, the name, one line and an action. Colour code with
  .tok-k (keys), .tok-s (strings), .tok-n (numbers), .tok-c (comments): tone and weight only.
-->
<script lang="ts">
	import type { Snippet } from 'svelte';
	import type { HTMLAttributes } from 'svelte/elements';
	import Soon from '../badge/Soon.svelte';

	type Props = {
		name: string;
		/** The mono text in the window's title bar, e.g. "GET /v1/items". */
		bar?: string;
		/** A short italic tag after the name, e.g. "REST". */
		tag?: string;
		soon?: boolean;
		desc?: string;
		/** An 18px icon in a 40px bordered box, leading the footer. */
		icon?: Snippet;
		action?: Snippet;
		/** The window content. */
		children: Snippet;
	} & Omit<HTMLAttributes<HTMLElement>, 'children'>;

	let {
		name,
		bar,
		tag,
		soon = false,
		desc,
		icon,
		action,
		class: className = '',
		children,
		...rest
	}: Props = $props();
</script>

<article class="tile {className}" {...rest}>
	<div class="screen">
		{#if bar}<div class="bar" aria-hidden="true"><i></i><i></i><i></i><span>{bar}</span></div>{/if}
		{@render children()}
	</div>
	<div class="foot">
		{#if icon}<div class="icon" aria-hidden="true">{@render icon()}</div>{/if}
		<div class="meta">
			<div class="name">
				{name}
				{#if tag}<span class="rule"></span><em>{tag}</em>{/if}
				{#if soon}<Soon />{/if}
			</div>
			{#if desc}<p class="desc">{desc}</p>{/if}
		</div>
		{#if action}<div class="action">{@render action()}</div>{/if}
	</div>
</article>

<style>
	.tile {
		display: flex;
		flex-direction: column;
		height: 100%;
		border: 1px solid var(--line);
		border-radius: var(--radius-lg);
		background: var(--bg-code);
		overflow: hidden;
		text-align: left;
		min-width: 0;
	}
	.screen {
		flex: 1;
		border-bottom: 1px solid var(--line);
		min-height: 20rem;
	}
	.bar {
		display: flex;
		align-items: center;
		gap: var(--s-2);
		height: 2.75rem;
		padding: 0 var(--s-6);
		border-bottom: 1px solid var(--line);
		font: var(--text-xs) / 1 var(--font-mono);
		color: var(--fg-faint);
	}
	.bar i {
		width: 9px;
		height: 9px;
		border-radius: 50%;
		border: 1px solid var(--line-strong);
	}
	.bar span {
		margin-left: var(--s-2);
		overflow: hidden;
		text-overflow: ellipsis;
		white-space: nowrap;
	}
	.screen :global(pre) {
		margin: 0;
		padding: var(--s-6) var(--s-8);
		font-size: 0.78rem;
		line-height: 1.75;
		overflow-x: auto;
		background: none;
		border: 0;
	}
	.screen :global(.tok-k) {
		color: var(--fg-muted);
	}
	.screen :global(:is(.tok-s, .tok-n)) {
		color: var(--fg);
	}
	.screen :global(.tok-n) {
		font-weight: 500;
	}
	.screen :global(.tok-c) {
		color: var(--fg-faint);
	}
	.foot {
		display: flex;
		align-items: center;
		gap: var(--s-4);
		padding: var(--s-6);
		background: var(--bg);
	}
	.icon {
		width: 2.5rem;
		height: 2.5rem;
		flex: none;
		border: 1px solid var(--line-strong);
		border-radius: var(--radius);
		display: grid;
		place-items: center;
	}
	.icon :global(svg) {
		width: 18px;
		height: 18px;
	}
	.meta {
		min-width: 0;
	}
	.name {
		display: flex;
		align-items: center;
		gap: var(--s-3);
		font: 700 var(--text-lg) / 1.2 var(--font-sans);
	}
	.rule {
		width: 2rem;
		height: 1px;
		background: var(--line-strong);
	}
	em {
		font: italic 400 var(--text-sm) / 1 var(--font-sans);
		color: var(--fg-faint);
	}
	.desc {
		font: var(--text-sm) / 1.4 var(--font-sans);
		color: var(--fg-muted);
		margin-top: var(--s-1);
	}
	.action {
		margin-left: auto;
	}
	@media (max-width: 640px) {
		.foot {
			flex-wrap: wrap;
		}
		.action {
			margin-left: 0;
		}
	}
</style>

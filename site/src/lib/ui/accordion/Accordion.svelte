<!--
  Accordion: a group of AccordionItems. name makes it exclusive (the browser keeps at most one open); alwaysOpen keeps
  exactly one open, so the last open item cannot be closed. variant "faq" is a quiet list of questions; "split" puts
  the list beside a visual (2fr list, 3fr visual on --bg-subtle), stacking at 960px.
-->
<script lang="ts">
	import type { Snippet } from 'svelte';
	import type { HTMLAttributes } from 'svelte/elements';
	import { setAccordion } from './context.js';

	type Props = {
		variant?: 'plain' | 'faq' | 'split';
		/** Shared by the items, so opening one closes the last. Native HTML: works without JavaScript. */
		name?: string;
		/** Exactly one open: a click on the open item does nothing. Implies a shared name. */
		alwaysOpen?: boolean;
		/** The split variant's visual, shown beside the list. */
		visual?: Snippet;
		children: Snippet;
	} & Omit<HTMLAttributes<HTMLDivElement>, 'children'>;

	let {
		variant = 'plain',
		name,
		alwaysOpen = false,
		visual,
		class: className = '',
		children,
		...rest
	}: Props = $props();

	const id = $props.id();
	setAccordion({
		get variant() {
			return variant;
		},
		get name() {
			return name ?? (alwaysOpen ? id : undefined);
		},
		get alwaysOpen() {
			return alwaysOpen;
		}
	});
</script>

{#if variant === 'split'}
	<div class="split {className}" {...rest}>
		<div class="list">{@render children()}</div>
		<div class="visual">{@render visual?.()}</div>
	</div>
{:else}
	<div class="accordion {variant} {className}" {...rest}>{@render children()}</div>
{/if}

<style>
	.split {
		display: grid;
		grid-template-columns: 2fr 3fr;
		border-top: 1px solid var(--line);
	}
	.list {
		display: flex;
		flex-direction: column;
		border-right: 1px solid var(--line);
	}
	.visual {
		min-width: 0;
		padding: var(--s-10) var(--inset) var(--s-10) var(--s-10);
		background: var(--bg-subtle);
	}
	@media (max-width: 960px) {
		.split {
			grid-template-columns: minmax(0, 1fr);
		}
		.list {
			border-right: 0;
			border-bottom: 1px solid var(--line);
		}
		.visual {
			padding-inline: var(--inset);
		}
	}
</style>

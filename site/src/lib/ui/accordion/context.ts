import { createContext } from 'svelte';

export type AccordionGroup = {
	readonly variant: 'plain' | 'faq' | 'split';
	/** Shared by every item, so the browser keeps at most one open. */
	readonly name: string | undefined;
	/** The open item cannot be closed by a click. */
	readonly alwaysOpen: boolean;
};

export const [getAccordion, setAccordion, hasAccordion] = createContext<AccordionGroup>();

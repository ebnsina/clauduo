<!--
  ThemeToggle: switches light and dark, remembers the choice, and otherwise follows the system setting (also when it
  changes while the page is open). Pair it with the inline script in the theme docs so the first paint is right.
  The sun and moon share one spot and cross-fade with a little scale and blur.
-->
<script lang="ts">
	import IconButton from '../button/IconButton.svelte';

	type Props = { storageKey?: string; ghost?: boolean };
	let { storageKey = 'ui-theme', ghost = false }: Props = $props();

	let theme = $state<'light' | 'dark'>('light');

	function read(): string | null {
		try {
			return localStorage.getItem(storageKey);
		} catch {
			return null; // storage blocked: follow the system
		}
	}

	$effect(() => {
		const root = document.documentElement;
		const media = matchMedia('(prefers-color-scheme: dark)');
		theme = (root.dataset.theme as 'light' | 'dark') || (media.matches ? 'dark' : 'light');
		root.dataset.theme = theme;
		const follow = (e: MediaQueryListEvent) => {
			if (!read()) theme = root.dataset.theme = e.matches ? 'dark' : 'light';
		};
		media.addEventListener('change', follow);
		return () => media.removeEventListener('change', follow);
	});

	function toggle() {
		theme = theme === 'dark' ? 'light' : 'dark';
		document.documentElement.dataset.theme = theme;
		try {
			localStorage.setItem(storageKey, theme);
		} catch {
			// storage blocked: the choice lasts for this page only
		}
	}
</script>

<IconButton
	label={theme === 'dark' ? 'Switch to light theme' : 'Switch to dark theme'}
	{ghost}
	class="theme-toggle"
	onclick={toggle}
>
	<svg
		class="moon"
		class:shown={theme === 'light'}
		width="16"
		height="16"
		viewBox="0 0 24 24"
		fill="none"
		stroke="currentColor"
		stroke-width="1.5"
		aria-hidden="true"
	>
		<path d="M21 12.8A9 9 0 1 1 11.2 3a7 7 0 0 0 9.8 9.8Z" />
	</svg>
	<svg
		class="sun"
		class:shown={theme === 'dark'}
		width="16"
		height="16"
		viewBox="0 0 24 24"
		fill="none"
		stroke="currentColor"
		stroke-width="1.5"
		aria-hidden="true"
	>
		<circle cx="12" cy="12" r="4" /><path
			d="M12 2v2M12 20v2M4.9 4.9l1.4 1.4M17.7 17.7l1.4 1.4M2 12h2M20 12h2M4.9 19.1l1.4-1.4M17.7 6.3l1.4-1.4"
		/>
	</svg>
</IconButton>

<style>
	svg {
		opacity: 0;
		transform: scale(0.25);
		filter: blur(4px);
		transition:
			opacity var(--dur-fast) var(--ease-out),
			transform var(--dur-fast) var(--ease-out),
			filter var(--dur-fast) var(--ease-out);
	}
	.shown {
		opacity: 1;
		transform: none;
		filter: none;
	}
	@media (prefers-reduced-motion: reduce) {
		svg {
			transform: none;
			filter: none;
		}
	}
</style>

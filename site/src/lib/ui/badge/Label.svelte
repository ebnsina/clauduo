<!--
  Label: the small uppercase line that names a section above its heading, with an optional 14px brand icon.
  Its look is the theme's global .label (theme/base.css), so prose and components share one rule.
-->
<script lang="ts">
	import type { Snippet } from 'svelte';
	import type { HTMLAttributes } from 'svelte/elements';

	type Props = { icon?: Snippet; children: Snippet } & Omit<
		HTMLAttributes<HTMLSpanElement>,
		'children'
	>;

	let { icon, class: className = '', children, ...rest }: Props = $props();
</script>

<span class="label {className}" {...rest}>{@render icon?.()}{@render children()}</span>

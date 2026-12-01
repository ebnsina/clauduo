<script lang="ts">
	// The app's panel drawn in HTML: stays sharp at any size and follows the page theme. Figures are examples.
	const accounts = [
		{ name: 'Office', email: 'you@company.com · Team', five: 62, week: 38, resets: '16:00', active: true },
		{ name: 'Personal', email: 'you@personal.me · Max', five: 14, week: 71, resets: '19:30', active: false }
	];
</script>

<figure class="preview" aria-label="The Clauduo panel with an Office and a Personal account and their plan usage">
	<div class="bar" aria-hidden="true">
		<span class="tab">Office · 62%</span>
	</div>
	<div class="panel" aria-hidden="true">
		<div class="head">
			<strong>Claude accounts</strong>
			<span class="mono faint">↻ ⚙</span>
		</div>
		{#each accounts as a (a.name)}
			<div class="account">
				<span class="avatar" class:active={a.active}>{a.name[0]}</span>
				<div class="body">
					<div class="name">
						{a.name}
						{#if a.active}<span class="tag">ACTIVE</span>{/if}
					</div>
					<div class="faint small">{a.email}</div>
					<div class="limit">
						<span>5-hour</span><span class="mono">{a.five}% · resets {a.resets}</span>
						<span class="meter"><span style="width: {a.five}%"></span></span>
					</div>
					<div class="limit">
						<span>Weekly</span><span class="mono">{a.week}%</span>
						<span class="meter"><span style="width: {a.week}%"></span></span>
					</div>
				</div>
				<span class="open">Open</span>
			</div>
		{/each}
		<div class="foot"><span>+ Add account</span><span class="faint">Quit</span></div>
	</div>
	<figcaption class="faint small">Example accounts. Usage comes from Claude Code's own status line data.</figcaption>
</figure>

<style>
	.preview {
		display: grid;
		justify-items: center;
		gap: var(--s-3);
		width: min(100%, 26rem);
		margin-top: var(--s-8);
		text-align: left;
	}
	.bar {
		width: 100%;
		display: flex;
		justify-content: center;
	}
	.tab {
		padding: var(--s-1) var(--s-4);
		background: var(--fg);
		color: var(--bg);
		font: 500 var(--text-xs) / 1.4 var(--font-mono);
	}
	.panel {
		width: 100%;
		border: 1px solid var(--line-strong);
		background: var(--bg);
		box-shadow: 0 24px 48px -24px rgb(0 0 0 / 0.35); /* floating surface: the one place a shadow belongs */
	}
	.head,
	.foot {
		display: flex;
		justify-content: space-between;
		padding: var(--s-3) var(--s-4);
		font-size: var(--text-sm);
	}
	.head {
		border-bottom: 1px solid var(--line);
	}
	.foot {
		border-top: 1px solid var(--line);
	}
	.account {
		display: grid;
		grid-template-columns: auto 1fr auto;
		gap: var(--s-3);
		align-items: start;
		padding: var(--s-3) var(--s-4);
	}
	.account + .account {
		border-top: 1px solid var(--line);
	}
	.avatar {
		display: grid;
		place-items: center;
		width: 1.75rem;
		height: 1.75rem;
		border: 1px solid var(--line-strong);
		font-weight: 600;
		font-size: var(--text-sm);
	}
	.avatar.active {
		background: var(--fg);
		color: var(--bg);
		border-color: var(--fg);
	}
	.body {
		display: grid;
		gap: var(--s-1);
		min-width: 0;
	}
	.name {
		display: flex;
		gap: var(--s-2);
		align-items: center;
		font-weight: 500;
		font-size: var(--text-sm);
	}
	.tag {
		padding: 0 var(--s-1);
		border: 1px solid var(--line-strong);
		color: var(--fg-muted);
		font: 600 0.625rem / 1.4 var(--font-mono);
	}
	.limit {
		display: grid;
		grid-template-columns: 1fr auto;
		gap: 2px var(--s-2);
		font-size: var(--text-xs);
		color: var(--fg-muted);
	}
	.meter {
		grid-column: 1 / -1;
		height: 4px;
		background: var(--bg-subtle);
	}
	.meter span {
		display: block;
		height: 100%;
		background: var(--brand);
	}
	.open {
		padding: 2px var(--s-2);
		border: 1px solid var(--line-strong);
		font-size: var(--text-xs);
	}
	.faint {
		color: var(--fg-faint);
	}
	.small {
		font-size: var(--text-xs);
	}
</style>

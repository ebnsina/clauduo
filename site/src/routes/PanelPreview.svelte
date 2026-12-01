<script lang="ts">
	// The app's menu bar label and panel drawn in HTML: sharp at any size, follows the page theme. Figures are examples.
	const accounts = [
		{ name: 'Office', email: 'you@company.com · Team', five: 62, week: 38, active: true },
		{ name: 'Personal', email: 'you@personal.me · Max', five: 14, week: 71, active: false }
	];
</script>

<figure class="preview" aria-label="The Clauduo menu bar label and panel, with an Office and a Personal account and their plan usage">
	<div class="bar" aria-hidden="true">
		<span class="tab">5h 62% · W 38%</span>
	</div>
	<div class="panel" aria-hidden="true">
		<div class="head">
			<strong>Claude accounts</strong>
			<span class="faint">⚙</span>
		</div>
		{#each accounts as a (a.name)}
			<div class="account">
				<span class="avatar" class:active={a.active}>{a.name[0]}</span>
				<div class="body">
					<div class="name">{a.name}</div>
					<div class="muted small">{a.email}</div>
					<div class="usage">
						<span>5h <span class="meter"><span style="width: {a.five}%"></span></span> <span class="mono">{a.five}%</span></span>
						<span>Week <span class="meter"><span style="width: {a.week}%"></span></span> <span class="mono">{a.week}%</span></span>
					</div>
				</div>
				<span class="open">Open</span>
			</div>
		{/each}
		<div class="foot">+ Add account</div>
	</div>
</figure>

<style>
	.preview {
		display: grid;
		justify-items: center;
		gap: var(--s-3);
		width: min(100%, 24rem);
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
		color: var(--fg-muted);
	}
	.account {
		display: grid;
		grid-template-columns: auto 1fr auto;
		gap: var(--s-3);
		align-items: center;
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
		gap: 2px;
		min-width: 0;
	}
	.name {
		font-weight: 500;
		font-size: var(--text-sm);
	}
	.usage {
		display: flex;
		flex-wrap: wrap;
		gap: var(--s-1) var(--s-4);
		margin-top: 2px;
		font-size: 0.6875rem;
		color: var(--fg-muted);
	}
	.usage > span {
		display: inline-flex;
		align-items: center;
		gap: var(--s-1);
	}
	.meter {
		display: inline-block;
		width: 2.5rem;
		height: 3px;
		background: var(--bg-subtle);
	}
	.meter span {
		display: block;
		height: 100%;
		background: var(--fg);
	}
	.open {
		padding: 2px var(--s-2);
		border: 1px solid var(--line-strong);
		font-size: var(--text-xs);
	}
	.muted {
		color: var(--fg-muted);
	}
	.faint {
		color: var(--fg-faint);
	}
	.small {
		font-size: var(--text-xs);
	}
</style>

<script lang="ts">
	import { resolve } from '$app/paths';
	import { page } from '$app/state';
	import { Accordion, AccordionItem } from '#lib/ui/accordion/index.js';
	import { Actions } from '#lib/ui/actions/index.js';
	import { Badge } from '#lib/ui/badge/index.js';
	import { Button, CopyButton } from '#lib/ui/button/index.js';
	import { DitherField } from '#lib/ui/effects/index.js';
	import { reveal } from '#lib/ui/reveal/index.js';
	import { Cell, Cells, Cta, SectionHead } from '#lib/ui/website/index.js';
	import PanelPreview from './PanelPreview.svelte';
	import { AUTHOR, DESCRIPTION, INSTALL, NAME, REPO, TITLE } from '#lib/site.js';

	const home = page.url.origin + resolve('/');

	const faqs = [
		{
			q: 'Is Clauduo made by Anthropic?',
			a: 'No. Clauduo is an independent, open-source app. It uses two things Claude Code documents: the CLAUDE_CONFIG_DIR setting, which picks the folder a login lives in, and the status line data, which reports plan usage.'
		},
		{
			q: 'How does it keep two logins apart?',
			a: 'Each account gets its own folder, such as ~/.claude-office. Claude Code stores the login, settings and history for that account there, so signing in to one never signs you out of another.'
		},
		{
			q: 'Where does the usage number come from?',
			a: 'Claude Code sends 5-hour and weekly limit figures to your status line after each reply. When you turn on "Show plan usage", Clauduo saves that data for each account and still runs your own status line. It shows for Pro, Max and Team plans.'
		},
		{
			q: 'Does it send my data anywhere?',
			a: 'No. Clauduo has no server and no analytics. Your account list stays in ~/Library/Application Support/Clauduo on your Mac.'
		},
		{
			q: 'Why does macOS warn about the app?',
			a: 'Clauduo is not notarized by Apple yet. The install command clears the download flag for you. If you download the zip by hand, right-click the app and choose Open the first time.'
		},
		{
			q: 'How do I uninstall it?',
			a: 'Turn off "Show plan usage" in Settings so your status line goes back to how it was, quit the app, then move Clauduo from Applications to the Trash. Your Claude Code folders stay as they are.'
		}
	];

	const jsonLd = JSON.stringify([
		{
			'@context': 'https://schema.org',
			'@type': 'SoftwareApplication',
			name: NAME,
			description: DESCRIPTION,
			applicationCategory: 'DeveloperApplication',
			operatingSystem: 'macOS 14 or later',
			offers: { '@type': 'Offer', price: '0', priceCurrency: 'USD' },
			url: home,
			codeRepository: REPO,
			author: { '@type': 'Person', name: AUTHOR.name, url: AUTHOR.url },
			license: 'https://opensource.org/licenses/MIT'
		},
		{
			'@context': 'https://schema.org',
			'@type': 'FAQPage',
			mainEntity: faqs.map((f) => ({
				'@type': 'Question',
				name: f.q,
				acceptedAnswer: { '@type': 'Answer', text: f.a }
			}))
		}
	]).replace(/</g, '\\u003c');
</script>

<svelte:head>
	<title>{TITLE}</title>
	<meta name="description" content={DESCRIPTION} />
	<link rel="canonical" href={home} />
	<meta property="og:type" content="website" />
	<meta property="og:site_name" content={NAME} />
	<meta property="og:title" content={TITLE} />
	<meta property="og:description" content={DESCRIPTION} />
	<meta property="og:url" content={home} />
	<meta name="twitter:card" content="summary" />
	<meta name="twitter:title" content={TITLE} />
	<meta name="twitter:description" content={DESCRIPTION} />
	{@html `<script type="application/ld+json">${jsonLd}</script>`}
</svelte:head>

<main id="main" class="frame">
	<div class="row">
	<DitherField underHeader>
	<section class="hero">
		<Badge>Free and open source · macOS 14+</Badge>
		<h1>Every Claude account, one click away</h1>
		<p class="lede">
			Clauduo is a menu bar and notch app for people with more than one Claude Code account. Office and
			personal stay signed in side by side, and you can see how much of each plan is left.
		</p>
		<div class="install" id="install">
			<code>{INSTALL}</code>
			<CopyButton text={INSTALL} label="Copy install command" />
		</div>
		<Actions>
			<Button href={REPO}>View on GitHub</Button>
			<Button variant="primary" href={`${REPO}/releases/latest`}>Download for Mac</Button>
		</Actions>
	</section>
	</DitherField>
	</div>

	<div class="row product">
		<PanelPreview />
	</div>

	<div class="row" id="how">
		<SectionHead
			label="How it works"
			title="Set up in under a minute"
			lede="No sign-outs, no copying config files, no shell aliases to remember."
		/>
	</div>
	<div class="row steps" {@attach reveal({ stagger: true })}>
		<div>
			<span class="mono">01</span>
			<h3>Install</h3>
			<p>Paste the install command into Terminal. Clauduo appears in your menu bar.</p>
		</div>
		<div>
			<span class="mono">02</span>
			<h3>Add your accounts</h3>
			<p>Name one Office, another Personal, and sign in to each. Your existing login is already there.</p>
		</div>
		<div>
			<span class="mono">03</span>
			<h3>Open either one</h3>
			<p>Click Open to start Claude Code as that account, or make it the default for new terminals.</p>
		</div>
	</div>

	<section class="row" id="features">
		<SectionHead
			label="Features"
			title="Built for two accounts, fine with ten"
			lede="Everything you need to keep work and personal Claude use apart, and nothing you don't."
		/>
		<Cells>
			<Cell title="Menu bar or notch">
				Pick where it lives. On a MacBook with a notch, a slim tab wraps it and opens on hover.
			</Cell>
			<Cell title="Separate logins">
				Each account has its own folder, so its sign-in, settings and history never mix.
			</Cell>
			<Cell title="Plan usage at a glance">
				5-hour and weekly limits per account, with reset times, and the active one in the menu bar.
			</Cell>
			<Cell title="Last session details">
				Model, context used and session cost from each account's most recent Claude Code session.
			</Cell>
			<Cell title="Terminal follows along">
				Mark an account active and every new terminal runs <code>claude</code> as that account.
			</Cell>
			<Cell title="Works with any terminal">
				Open a Terminal window in one click, or copy the command for iTerm, Ghostty or Warp.
			</Cell>
			<Cell title="Sign in and out">
				Manage each account's login from the panel without remembering any commands.
			</Cell>
			<Cell title="Stays on your Mac">
				No server, no tracking. A 400 KB native app that opens at login if you want it to.
			</Cell>
		</Cells>
	</section>

	<section class="row" id="faq">
		<SectionHead label="FAQ" title="Questions people ask" />
		<Accordion variant="faq">
			{#each faqs as f (f.q)}
				<AccordionItem summary={f.q}><p>{f.a}</p></AccordionItem>
			{/each}
		</Accordion>
	</section>

	<div class="row" id="about">
		<SectionHead
			label="About"
			title="Made by Ebn Sina"
			lede="Clauduo is an independent project by Ebn Sina, built for anyone who keeps work and personal Claude use apart. It's free, MIT-licensed, and open to issues and pull requests."
		>
			{#snippet actions()}
				<Button href={AUTHOR.url}>More from Ebn Sina</Button>
			{/snippet}
		</SectionHead>
	</div>

	<div class="row">
		<Cta title="Stop signing out to switch accounts" text="Free, open source, and installed with one command.">
			{#snippet actions()}
				<Button href={REPO}>Read the source</Button>
				<Button variant="primary" href="#install">Install Clauduo</Button>
			{/snippet}
		</Cta>
	</div>
</main>

<style>
	.hero {
		display: grid;
		grid-template-columns: minmax(0, 1fr); /* lets the long install command scroll instead of widening the page */
		justify-items: center;
		text-align: center;
		align-content: center;
		gap: var(--s-6);
		min-height: calc(100svh - var(--header-h) - 2px); /* one screen under the header; 2px for the header and row rules */
		padding: var(--s-16) var(--inset);
	}
	@media (max-height: 760px) {
		.hero {
			gap: var(--s-4);
			padding-block: var(--s-8);
		}
	}
	.product {
		display: grid;
		justify-items: center;
		padding: var(--s-16) var(--inset);
	}
	h1 {
		font-size: var(--text-hero);
		max-width: 16ch;
	}
	.lede {
		max-width: 60ch;
		color: var(--fg-muted);
		font-size: var(--text-lg);
	}
	.install {
		display: flex;
		align-items: center;
		gap: var(--s-2);
		max-width: 100%;
		padding: var(--s-2) var(--s-2) var(--s-2) var(--s-4);
		border: 1px solid var(--line);
		background: var(--bg-code);
	}
	.install code {
		min-width: 0;
		font-size: var(--text-sm);
		overflow-x: auto;
		white-space: nowrap;
		text-align: left;
	}
	.steps {
		display: grid;
		grid-template-columns: repeat(3, minmax(0, 1fr));
	}
	.steps > div {
		display: grid;
		gap: var(--s-3);
		align-content: start;
		padding: var(--s-12) var(--inset);
	}
	.steps > div + div {
		border-left: 1px solid var(--line);
	}
	.steps h3 {
		font: 600 var(--text-lg) / 1.2 var(--font-sans);
	}
	.steps p {
		color: var(--fg-muted);
	}
	@media (max-width: 760px) {
		.hero {
			padding-block: var(--s-12);
		}
		.steps {
			grid-template-columns: 1fr;
		}
		.steps > div + div {
			border-left: 0;
			border-top: 1px solid var(--line);
		}
	}
</style>

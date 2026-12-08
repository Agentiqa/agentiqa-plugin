# Agentiqa CLI Plugin

Agentiqa for your coding agent: test what it builds before you ship. Free with Community Edition.

Agentiqa is an AI Quality System for production AI agents and web apps. This plugin brings the Agentiqa CLI into Claude Code, Cursor and Codex: an AI agent tests your web app like a real user, can call your API endpoints with the same login session, and reports bugs with reproduction steps, screenshots, and video when ffmpeg is available. Save the checks that matter as test plans and re-run them before each release.

Use it from a coding agent (Claude Code, Cursor, Codex) or from a terminal: `npx -y agentiqa@latest`

## What it tests

- **Web apps:** `agentiqa explore` opens your app in a real browser and works through it like a user; `agentiqa run` re-runs your saved test plans.
- **APIs behind the app:** during a test, the agent can send HTTP requests to your endpoints with the browser's login session, to set up test data or to check what the API holds after a UI action.

## Plans

- **Community (free):** 20 runs a month.
- **Pro ($39/month):** more runs a month.
- **Teams and businesses:** on request.

See [pricing](https://agentiqa.com/en/pricing?utm_source=github&utm_medium=readme&utm_campaign=plugin&utm_content=pricing).

## What it finds

- Visual bugs (layout issues, overflow, contrast problems)
- Logical bugs (broken validation, stale state, wrong behavior)
- UX issues (confusing flows, missing feedback)
- Accessibility problems
- Failed API requests during a UI flow

Each issue includes severity, category, confidence score, and step-by-step reproduction instructions.

[Learn more](https://agentiqa.com/en?utm_source=github&utm_medium=readme&utm_campaign=plugin&utm_content=learn-more)

## Install

### Claude Code

```
/plugin marketplace add Agentiqa/agentiqa-plugin
/plugin install agentiqa@agentiqa
```

### Cursor

```
/add-plugin https://github.com/Agentiqa/agentiqa-plugin
```

### Codex CLI

```bash
codex plugin marketplace add Agentiqa/agentiqa-plugin
```

### Other / Terminal

```bash
npx -y agentiqa@latest login
npx -y agentiqa@latest explore "Test the signup flow" --url http://localhost:3000
```

Or install it globally: `npm install -g agentiqa`

## Example

### Coding Agents

Once the plugin is installed, ask the assistant in natural language — it picks the right command for the request.

Open-ended discovery runs `agentiqa explore`:

> "Test the login page for bugs"

> "QA the checkout flow on http://localhost:3000/checkout"

Fixed, enumerated, or repeatable checks (and regression re-checks) run `agentiqa run` against a saved or local test plan:

> "Re-run my checkout regression plan against http://localhost:3000"

> "Verify these steps: log in, add the Pro plan to the cart, check the cart shows it"

The skill runs the command in the background and presents results when done:

```
Done — 12 actions, 0 issues in 84s
Verdict: ship
Artifacts: /tmp/agentiqa-abc123 (12 screenshots)
```

### Re-run saved plans

Re-run the test plans you saved, picked by label, then read the verdicts:

```bash
agentiqa run --label-ids regression
agentiqa runs get <plan-id>
```

In the [Agentiqa app](https://agentiqa.com?utm_source=github&utm_medium=readme&utm_campaign=plugin&utm_content=home), open **Run from CLI** for a project, tick the labels you want, and copy the generated command.

### Review results

After a run, `agentiqa review` shows what AI Quality Manager found. You approve or reject each item.

## Setup details

### For video recording (optional)

Install ffmpeg to enable video recording of test sessions:

```bash
brew install ffmpeg
```

Without ffmpeg, tests still work — screenshots are saved as fallback.

## Links

- [Agentiqa](https://agentiqa.com?utm_source=github&utm_medium=readme&utm_campaign=plugin&utm_content=home)
- [CLI on npm](https://www.npmjs.com/package/agentiqa)
- [CLI docs](https://docs.agentiqa.com/docs/cli)

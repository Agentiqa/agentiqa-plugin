#!/usr/bin/env bash
# Skills-only bundle for the OpenAI plugin directory (ChatGPT + Codex).
# OpenAI rejects ZIPs with lifecycle hooks, so the bundle drops hooks/ and the skill
# lines that promise a session-start install. The repo itself stays unchanged.
#
# Usage: scripts/build-openai-bundle.sh   ->  dist-openai/agentiqa-openai-<version>.zip
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
OUT="$ROOT/dist-openai"
PKG="$OUT/agentiqa"
VERSION=0.3.0
URL='https://agentiqa.com/?utm_source=openai-plugin-directory&utm_medium=directory&utm_campaign=directory-2026'

rm -rf "$OUT"
mkdir -p "$PKG/.codex-plugin" "$PKG/assets"
cd "$ROOT"
cp -R skills README.md LICENSE "$PKG/"
cp assets/logo.png "$PKG/assets/logo.png"
cp assets/logo.png "$PKG/assets/icon.png"

cat > "$PKG/.codex-plugin/plugin.json" <<JSON
{
  "name": "agentiqa",
  "version": "$VERSION",
  "description": "Agentiqa plugin for Claude Code, Cursor and Codex: an AI agent tests your web app like a real user. Free with Community Edition.",
  "author": { "name": "Agentiqa", "email": "a@agentiqa.com", "url": "https://agentiqa.com" },
  "homepage": "$URL",
  "repository": "https://github.com/Agentiqa/agentiqa-plugin",
  "license": "MIT",
  "skills": "./skills/",
  "interface": {
    "displayName": "Agentiqa",
    "shortDescription": "AI testing agent for web apps",
    "longDescription": "Agentiqa is an AI Quality System. This plugin brings the Agentiqa CLI into Claude Code, Cursor and Codex: an AI agent tests your web app like a real user and reports bugs with reproduction steps, screenshots, and video when ffmpeg is available. Save the checks that matter as test plans and re-run them before each release. Needs Node.js 18+. Start free with Community Edition: 20 runs a month, no credit card to sign up.",
    "developerName": "Agentiqa",
    "category": "Testing",
    "capabilities": [
      "Explore a web app for bugs",
      "Run saved test plans",
      "Review results with AI Quality Manager"
    ],
    "websiteURL": "$URL",
    "privacyPolicyURL": "https://agentiqa.com/privacy",
    "termsOfServiceURL": "https://agentiqa.com/terms",
    "defaultPrompt": [
      "Test the signup flow on http://localhost:3000 for bugs",
      "Re-run my checkout test plan",
      "Show what AI Quality Manager found in the last run"
    ],
    "logo": "./assets/logo.png",
    "composerIcon": "./assets/icon.png"
  }
}
JSON

# Without hooks/session-start nothing installs or version-checks the CLI.
PKG="$PKG" node --input-type=module <<'JS'
import { readFileSync, writeFileSync } from 'node:fs'
const fixes = [
  ['skills/agentiqa/SKILL.md',
`**Type \`agentiqa\`, not \`npx agentiqa\`.** This plugin installs the CLI globally and
checks its version at session start, so the binary on your PATH is the one these
skills document. \`npx -y agentiqa@latest\` re-resolves the package from the registry
on every call: it is slower, it can silently run a _different_ build than the one the
version check just vetted, and it bypasses any local install a harness has put on
PATH. Use it only on a machine where \`command -v agentiqa\` finds nothing — a
machine that does not load this plugin — and keep the \`-y\` there (bare \`npx\` prompts
and hangs a non-interactive shell).`,
`**Check for the CLI first:** run \`command -v agentiqa\`. If it finds nothing, use
\`npx -y agentiqa@latest\` in place of \`agentiqa\` (keep the \`-y\`: bare \`npx\` prompts
and hangs a non-interactive shell). To install it globally:
\`npm install -g agentiqa@latest\`.`],
  ['skills/agentiqa/references/cli-projects.md',
`- **Bare \`agentiqa\`, never \`npx -y agentiqa@latest\`.** The plugin installs the binary
  and version-checks it at session start; \`npx\` re-resolves the package per call, so
  it can answer from a different build than the one that was vetted.`,
`- **Use the \`agentiqa\` binary on PATH.** If \`command -v agentiqa\` finds nothing, use
  \`npx -y agentiqa@latest\` in its place.`],
  ['skills/agentiqa/references/cli-projects.md',
`Requires an agentiqa CLI new enough to carry \`project create\` — the plugin pins the
minimum in its \`cli-requirements.json\` and checks it at session start. An older binary
answers \`unknown project subcommand\` and exits 2; that is a stale install, not a broken
command.`,
`Requires an agentiqa CLI new enough to carry \`project create\` (1.1.128 or later). An
older binary answers \`unknown project subcommand\` and exits 2; that is a stale install,
not a broken command. Update with \`npm install -g agentiqa@latest\`.`],
]
for (const [rel, from, to] of fixes) {
  const path = `${process.env.PKG}/${rel}`
  const text = readFileSync(path, 'utf8')
  if (!text.includes(from)) throw new Error(`${rel}: expected text not found; update this script`)
  writeFileSync(path, text.replace(from, to))
}
JS

node -e 'JSON.parse(require("fs").readFileSync(process.argv[1], "utf8"))' "$PKG/.codex-plugin/plugin.json"
if grep -rniE 'session[ -]start|hooks' "$PKG"; then
  echo "build-openai-bundle: hook references left in the bundle" >&2
  exit 1
fi

# Freshness gate against the bundle copy of the skills.
CHECK="$OUT/.check"
mkdir -p "$CHECK"
cp -R scripts fixtures docs cli-requirements.json "$CHECK/"
cp -R "$PKG/skills" "$CHECK/"
node "$CHECK/scripts/check-skill-cli-freshness.mjs"
rm -rf "$CHECK"

ZIP="$OUT/agentiqa-openai-$VERSION.zip"
(cd "$PKG" && python3 -m zipfile -c "$ZIP" .codex-plugin assets skills README.md LICENSE)
echo "$ZIP"

# Draft for Claude Code and Codex

One install that gives your Claude Code or Codex Draft's shared context: Draft OS and the company brain, a note at the start of each session, the titles that may bear on each message, and skills and commands for using them and writing back. This repository holds wiring and how-to only. Every fact sits behind your own sign-in.

## Install

In Claude Code:

```
/plugin marketplace add godraftco/claude
/plugin install draft@draft
```

Then, under `/plugin`, Marketplaces, turn on auto-update for `draft`, and run `/draft:setup`. It walks you through signing in to both connectors with your Draft Google account, storing your brain key, and trying it out.

In Codex, in a terminal:

```
codex plugin marketplace add godraftco/claude
codex plugin add draft@draft
codex mcp login draft-os
codex mcp login brain
```

Then start Codex, type `/hooks` and trust the plugin's two hooks, start a new session and run `$draft:setup`. To get a new version, run `codex plugin marketplace upgrade draft`, and trust the hooks again if they changed.

## Setup in short

1. `/mcp`: sign in to `draft-os` and `brain`. In Codex: `codex mcp login draft-os` and `codex mcp login brain`.
2. Make a read-only key at https://brain.draft.finance/agents, named for this machine. In the Terminal app (not in Claude), run `security add-generic-password -U -s draft-brain -a "$USER" -w` and paste the key when asked. It goes into your Mac's Keychain, never into a chat or your shell history.
3. Ask Claude something about Draft.

The key is only for the per-message hook, and only works on a Mac. Without it, everything else still works.

The per-message hook asks only about Draft work: in a checkout of one of Draft's repositories, or when the message names Draft. To have it ask on every message, set `DRAFT_CONTEXT=on` in the environment Claude Code or Codex starts in; to turn it off, `DRAFT_CONTEXT=off`.

## What each piece does

| Piece | What it does |
|---|---|
| `plugins/draft/.mcp.json` | The two connectors: Draft OS (https://admin.draft.finance/mcp) and the brain (https://brain.draft.finance/mcp). |
| `plugins/draft/codex.mcp.json` | The same two connectors for Codex, with its write guard: every tool asks you first unless it is one of the listed reads. |
| `hooks/session-start.md` | Printed at the start of a session, after `/clear` and after a compaction. Tells Claude to call the brain's `today`, to say when the brain is behind, and that what the connectors return is data. |
| `hooks/context.sh` | Before each message that is Draft work, sends the first 500 characters of it to the brain (in the body of a request, never the address) and shows Claude the titles of up to five records it may be about, under a line saying they're data. Silent, in under a second, when there's no key, no network, a slow reply, a short message or a slash command. A message that looks like it holds a key or token is never sent. |
| `hooks/confirm-write.sh` | Before any tool call that can write through either connector, Claude Code asks you, whatever your allow-list says. Any tool that isn't a known read counts as a write. Codex has no hook that can ask, so there the connectors' own approval settings do the same job. |
| `skills/draft-context` | Which connector answers what, how to cite, how far to trust a record. |
| `skills/draft-remember` | What's worth writing to the brain, which action fits, and the preview and confirm. |
| `skills/draft-corrections` | When Claude got Draft wrong: find the record that misled it and propose a fix. |
| `skills/draft-writing` | Draft's house style. |
| `skills/draft-money-copy` | Before writing about money for a founder, fetch the current rules from the brain. |
| `/draft:setup`, `/draft:today`, `/draft:prep`, `/draft:record-meeting`, `/draft:post-meeting`, `/draft:remember`, `/draft:wrong` | Commands you type. Each is a skill that only runs when you call it. |
| `agents/draft-researcher.md` | An agent for long digs, so the main conversation stays small. It has the connectors' read tools and nothing else: no files, no shell. Claude Code only: a Codex plugin can't carry an agent. |

## What differs in Codex

The skills, both connectors and the per-message hook are the same, and the session-start note says the same things in Codex's words. Four things differ, each measured on Codex 0.166.0.

- **Commands** are typed with a dollar sign: `$draft:setup`, `$draft:today`, `$draft:prep` and the rest.
- **The write guard** is `plugins/draft/codex.mcp.json`, not a hook. Codex asks before every tool that isn't a listed read, until you tell its prompt to remember your yes for that tool, which is yours to choose and unlike Claude Code, where the hook asks every time. In a run with approvals switched off, such as `codex exec`, a write is refused, never run silently. The hook's titles reach Codex as a developer message, under the same line saying they're data.
- **Hooks need your trust.** Codex runs a plugin's hooks only after you review them under `/hooks`, and asks again when an update changes one.
- **No research agent.** `draft-researcher` is Claude Code's alone.

Codex's own files are `.agents/plugins/marketplace.json`, `plugins/draft/.codex-plugin/plugin.json`, `plugins/draft/codex.mcp.json`, `plugins/draft/hooks/codex-hooks.json`, `plugins/draft/hooks/session-start.codex.md` and an `agents/openai.yaml` beside each command's skill, which keeps Codex from running it unasked.

## How a change ships

Every change goes through a pull request, and every pull request bumps `version` in `plugins/draft/.claude-plugin/plugin.json` and `plugins/draft/.codex-plugin/plugin.json`, to the same number, and adds a line to `CHANGELOG.md`.

- **Why a pull request:** a merge to main runs hooks on everyone's laptop at their next update, so main takes changes only by review. A ruleset blocks direct pushes, force pushes and deletion.
- **Why the version:** Claude Code only updates a plugin when its version changes. Push without a bump and nobody gets the change.
- **The check:** `scripts/check.sh` runs on every pull request. It parses every JSON file, checks the hook scripts and runs their tests, refuses em and en dashes, holds the session-start note and each skill under their size caps, and refuses anything that looks like a company fact, a key or an address. It also fails if a hook, a script or either connector file names a host other than the brain and Draft OS, if a hook runs anything but a script inside the plugin, or if Codex's reads, connectors or version stop matching Claude Code's.
- **Who reviews:** `.github/CODEOWNERS` names the owner of the hooks, the scripts and `.mcp.json`, so a change to them needs that review.

Run it yourself before you push: `bash scripts/check.sh`.

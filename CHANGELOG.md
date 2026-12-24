# Changelog

## 0.4.3

- `draft-writing` no longer bans exclamation marks in Slack. Everywhere else the rule stands.
- `draft-remember` no longer has Claude wait for a yes on a record of your own work: it shows you the preview, then confirms it. Decisions, corrections, other people's tasks, what someone else said and anything inferred still wait. The brain still takes two calls, and Claude Code and Codex still ask before a write as they did.

## 0.4.2

- Draft OS's `activity` and `activity_detail`: who did what, when and how across every brand you may see (a sign-in, an Ask Draft question, a text, a mail, a connection, a page write, an agent run, a staff action, a signed-out visitor's too), listed or counted with `group_by`, and one happening's words, masked and logged, for Full. Both are reads, so neither asks first, in Claude Code or Codex. `draft-context` says when to use them and the `draft-researcher` agent can.

## 0.4.1

- The per-message hook asks the brain only about Draft work: a session in a checkout of one of Draft's repositories (a worktree of one included), or a message that names Draft, Draft OS or an address at Draft's own domain. Anywhere else it asks nothing and makes no network call. `DRAFT_CONTEXT=on` asks on every message, as before; `DRAFT_CONTEXT=off` still never does.
- The brain now answers the hook only when a message names a person, organisation or brand it knows, so a message about code gets nothing back and the hook prints nothing.

## 0.4.0

- The plugin installs in Codex as well as Claude Code: `codex plugin marketplace add godraftco/claude`, then `codex plugin add draft@draft`. Draft OS and the brain take a sign-in from Codex since the same day.
- In Codex the commands are typed with a dollar sign (`$draft:setup`), the session-start note and the per-message hook run once you trust them under `/hooks`, and Codex asks before a write through either connector. That last part is the connectors' approval settings, since Codex has no hook that can ask: a tool that isn't a listed read asks unless you told Codex's prompt to remember your yes for it, and a run with approvals off refuses the write.
- The `draft-researcher` agent stays Claude Code's alone: a Codex plugin can't carry one.
- Claude Code no longer asks before `universe_overview`, `universe_card` and `universe_signals`, three Draft OS reads the write guard had taken for writes.
- The check holds Codex's reads, connectors and version to Claude Code's.

## 0.3.0

- `/draft:post-meeting`: post one of your own Wispr meetings to the team's meetings channel as the Draft Meetings bot, in the house shape, with the summary and transcript in its thread and your name on it, then record it in the brain. It reads the meeting through your own Wispr connector and posts through the brain's `post_meeting` tool, which checks the post, shows you a preview and posts only on your yes. Before any post, Claude Code asks you, as for every other write.

## 0.2.0

- Before each message, a hook shows Claude up to five titles from the brain that may bear on it, using your own key from the Keychain. The message goes in a request body, the key on curl's stdin. Silent when it can't help.
- Before any write through either connector, Claude Code asks you, whatever your allow-list says.
- The `draft-researcher` agent reads through the connectors only: no files, no shell.
- The session-start note also runs after a compaction, and says to call `today` and to say when the brain is behind.
- Commands: `/draft:setup`, `/draft:today`, `/draft:prep`, `/draft:record-meeting`, `/draft:remember`, `/draft:wrong`.
- Skills: `draft-context` rewritten; new `draft-remember`, `draft-corrections`, `draft-money-copy` and `draft-writing`.
- A check on every pull request: JSON, hook tests, no dashes, size caps, and no company facts.
- The per-message hook looks the key up first (Keychain only, under a half-second watchdog) and reads nothing without one, never sends a message that looks like it holds a secret, ignores your curlrc, turns hidden and tag characters, angle brackets and backticks in titles into spaces, and switches off with `DRAFT_CONTEXT=off`. `draft-money-copy` now fetches the rules from the brain instead of carrying them. The check matches allowed addresses exactly and pins `actions/checkout` to a commit.

## 0.1.0

- The two connectors, Draft OS and the brain.
- A session-start note, the `draft-context` skill and the `draft-researcher` agent.

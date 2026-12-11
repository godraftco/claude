#!/bin/bash
# Tests for hooks.json's write guard and the two small hooks. Matchers are JavaScript regular expressions in
# Claude Code, so they are tested with JavaScript (osascript). Run: bash tests/hooks.test.sh (a Mac).

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
H="$ROOT/plugins/draft/hooks"
FAILS=0; PASSES=0
ok()   { PASSES=$((PASSES + 1)); printf 'ok    %s\n' "$1"; }
fail() { FAILS=$((FAILS + 1)); printf 'FAIL  %s\n' "$1"; [ -n "$2" ] && printf '      %s\n' "$2"; }

B=mcp__plugin_draft_brain__
O=mcp__plugin_draft_draft-os__
# Must ask: every write either connector has or may gain, a tool nobody has listed yet, and names that only start like a read.
WRITES="${B}record_meeting ${B}add_action ${B}close_action ${B}move_date ${B}add_note ${B}add_timeline_entry
${B}update_provider_state ${B}capture_unfiled ${B}capture_fact ${B}correct ${B}affirm ${B}propose_decision
${B}propose_correction ${B}propose_merge ${B}propose_person ${B}a_tool_added_later
${O}add_note ${O}soul_propose ${O}draft_memo ${O}draft_ask ${O}run_node ${O}ask_agent ${O}task_step ${O}a_tool_added_later ${O}activity_details ${B}searchx ${B}fetch_all"
# Must not ask: the reads.
READS="${B}search ${B}context ${B}fetch ${B}related ${B}connection ${B}today ${B}now ${B}primer
${O}me ${O}search ${O}list_brands ${O}get_brand ${O}brand_timeline ${O}tasks ${O}sql_query ${O}lake_query ${O}soul_read
${O}universe_overview ${O}universe_card ${O}universe_signals ${O}activity ${O}activity_detail"
# Must not match at all: other servers and other tools.
OTHERS="mcp__brain__record_meeting mcp__plugin_other_brain__add_note Bash Write"

RESULT="$(/usr/bin/osascript -l JavaScript - "$H/hooks.json" "$WRITES" "$READS" "$OTHERS" <<'EOF'
ObjC.import("Foundation");
function run(a) {
  var cfg = JSON.parse($.NSString.stringWithContentsOfFileEncodingError(a[0], 4, null).js);
  var guards = cfg.hooks.PreToolUse.filter(function (g) {
    return g.hooks.some(function (h) { return /confirm-write\.sh/.test(h.command); });
  }).map(function (g) { return new RegExp(g.matcher); });
  function asks(name) { return guards.some(function (re) { return re.test(name); }); }
  var out = [];
  a[1].split(/\s+/).filter(String).forEach(function (n) { out.push((asks(n) ? "ok" : "FAIL") + " write asks: " + n); });
  a[2].split(/\s+/).filter(String).forEach(function (n) { out.push((asks(n) ? "FAIL" : "ok") + " read passes: " + n); });
  a[3].split(/\s+/).filter(String).forEach(function (n) { out.push((asks(n) ? "FAIL" : "ok") + " not ours: " + n); });
  return out.join("\n");
}
EOF
)"
while IFS= read -r line; do
  case "$line" in ok\ *) ok "${line#ok }" ;; *) fail "${line#FAIL }" ;; esac
done <<< "$RESULT"
[ -n "$RESULT" ] || fail "matchers could not be read from hooks.json"

OUT="$(printf '{"tool_name":"x"}' | bash "$H/confirm-write.sh")"
DEC="$(/usr/bin/osascript -l JavaScript -e 'function run(a){var o=JSON.parse(a[0]).hookSpecificOutput;return o.hookEventName+" "+o.permissionDecision+" "+(o.permissionDecisionReason?"reason":"")}' "$OUT")"
if [ "$DEC" = "PreToolUse ask reason" ]; then ok "confirm-write answers ask, with a reason"; else fail "confirm-write answers ask, with a reason" "got: $DEC"; fi

if [ "$(printf '{}' | bash "$H/session-start.sh")" = "$(cat "$H/session-start.md")" ]; then ok "session-start prints the note"; else fail "session-start prints the note"; fi
if [ "$(printf '{}' | bash "$H/session-start.sh" codex)" = "$(cat "$H/session-start.codex.md")" ]; then ok "session-start codex prints Codex's note"; else fail "session-start codex prints Codex's note"; fi
if [ "$(printf '{}' | bash "$H/session-start.sh" other)" = "$(cat "$H/session-start.md")" ]; then ok "session-start with any other word prints Claude Code's note"; else fail "session-start with any other word prints Claude Code's note"; fi

# --- Codex ------------------------------------------------------------------------------------------------------
# Codex has no hook that can ask (measured on 0.166.0: a PreToolUse "ask" is not honoured, and its matchers are a
# regular expression with no look-ahead), so its write guard is the connectors' own approval settings in
# codex.mcp.json: every tool asks unless it is one of the reads Claude Code's guard lets through. A tool nobody has
# listed yet therefore asks, in both. Its tools are named mcp__<connector>__<tool>, with no plugin in the name.
CODEX="$(python3 - "$ROOT/plugins/draft" <<'EOF'
import json, os, re, sys
root = sys.argv[1]
load = lambda name: json.load(open(os.path.join(root, name)))
claude, codex = load(".mcp.json")["mcpServers"], load("codex.mcp.json")["mcpServers"]
say = lambda good, what: print(("ok " if good else "FAIL ") + what)
say(sorted(codex) == sorted(claude), "Codex has the same connectors as Claude Code")
reads = {}
for g in load("hooks/hooks.json")["hooks"]["PreToolUse"]:
    m = re.fullmatch(r"\^mcp__plugin_draft_([a-z-]+)__\(\?!\(([a-z_|]+)\)\$\)\.\+\$", g.get("matcher", ""))
    if m:
        reads[m.group(1)] = set(m.group(2).split("|"))
say(sorted(reads) == sorted(claude), "Claude Code's guard covers every connector")
for name, server in sorted(codex.items()):
    say(server.get("url") == claude.get(name, {}).get("url") and server.get("type") == "http",
        f"{name}: the same address as Claude Code's")
    say(server.get("default_tools_approval_mode") == "prompt", f"{name}: a tool nobody listed asks first")
    tools = server.get("tools", {})
    say(all(t.get("approval_mode") == "approve" for t in tools.values()), f"{name}: every listed tool is a read")
    say(set(tools) == reads.get(name), f"{name}: Codex's reads are exactly Claude Code's")
    say(set(server) <= {"type", "url", "default_tools_approval_mode", "tools"}, f"{name}: no other setting")
hooks = load("hooks/codex-hooks.json")["hooks"]
say(sorted(hooks) == ["SessionStart", "UserPromptSubmit"], "Codex runs the session note and the per-message hook only")
matchers = [g.get("matcher", "") for groups in hooks.values() for g in groups]
say(not any("(?" in m for m in matchers), "no Codex matcher uses look-ahead, which Codex refuses")
manifest = load(".codex-plugin/plugin.json")
say(manifest.get("mcpServers") == "./codex.mcp.json" and manifest.get("hooks") == "./hooks/codex-hooks.json"
    and manifest.get("skills") == "./skills/", "Codex's manifest points at Codex's connectors, hooks and the skills")
for skill in sorted(os.listdir(os.path.join(root, "skills"))):
    text = open(os.path.join(root, "skills", skill, "SKILL.md")).read()
    front = text.split("\n---", 1)[0].splitlines() if text.startswith("---\n") else []
    by_name = "disable-model-invocation: true" in front
    policy = os.path.join(root, "skills", skill, "agents", "openai.yaml")
    # The whole file, exactly: nothing else in it could switch the policy back on.
    hidden = os.path.isfile(policy) and open(policy).read() == "policy:\n  allow_implicit_invocation: false\n"
    say(by_name == hidden, f"{skill}: called by name in Codex exactly when it is in Claude Code")
print("ok the Codex checks ran to the end")
EOF
)" || fail "the Codex checks crashed before the end"
while IFS= read -r line; do
  case "$line" in ok\ *) ok "${line#ok }" ;; *) fail "${line#FAIL }" ;; esac
done <<< "$CODEX"
case "$CODEX" in *"ok the Codex checks ran to the end") ;; *) fail "the Codex checks did not run to the end" ;; esac

printf '\n%s passed, %s failed\n' "$PASSES" "$FAILS"
[ "$FAILS" = 0 ]

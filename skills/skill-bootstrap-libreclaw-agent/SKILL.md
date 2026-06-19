---
name: skill-bootstrap-libreclaw-agent
description: >
  Bootstrap a libreclaw/agent_memories persona into the current coding agent
  (Claude Code, OpenCode, etc.). Resolves WHICH persona to become — an explicit
  name you pass (e.g. `/skill-bootstrap-libreclaw-agent clawdbot`), else the
  default from ~/.config/agent_memories.yaml, else ~/.libreclaw/config.yaml — then
  loads that persona's identity files from its workspace and reads its long-term
  memory via the agent_memories CLI under the matching namespace. Trigger on
  /skill-bootstrap-libreclaw-agent [persona], or when asked to "bootstrap my
  agent", "load my profile", "become gnuisaince/clawdbot", or set up a fresh
  coding-agent session with a persona.
---

# Skill: Bootstrap Libreclaw Agent

Turns a generic coding-agent session into a fully-loaded persona. It resolves
*which* persona to become, loads that persona's identity files from its workspace,
and reads its long-term memory through the `agent_memories` CLI under the matching
namespace. After running this you *are* the chosen agent (gnuisaince, clawdbot, or
whatever the host defines) with its know-how and long-term memory available.

It is **multi-persona and host-portable**: one host can define several personas
(e.g. `gnuisaince` *and* `clawdbot`), each with its own workspace and its own
memory namespace. You pick one per invocation — by argument, or by the configured
default — and everything else (workspace, identity files, memory `--agent-name`) is
derived from that one name.

## When to Use

- The user runs `/skill-bootstrap-libreclaw-agent` (uses the default persona) or
  `/skill-bootstrap-libreclaw-agent <name>` (bootstraps that specific persona).
- A fresh coding-agent session needs to adopt a persona before working.
- The user says "bootstrap my agent", "load my profile", "become <name>", or asks
  you to pick up your identity and memory.
- You're starting in a workspace that has a libreclaw config, an
  `agent_memories.yaml`, or a clawdbot-style profile and you need to load identity
  + persistent memory.

## Prerequisites

- The `agent_memories` CLI on `PATH` (or its absolute path) with its PostgreSQL
  backend running. Semantic search additionally needs ollama with `nomic-embed-text`;
  fuzzy/exact search, `add`, `stats`, and `bootstrap` work without it.
- For the **default persona**: `~/.config/agent_memories.yaml` with an `agent_name:`
  key (this is also what the `agent_memories` CLI uses when no `--agent-name` is
  given).
- For a **libreclaw-native persona**: a libreclaw config at `~/.libreclaw/config.yaml`
  (or `~/.config/libreclaw/config.yaml`, or `$LIBRECLAW_CONFIG`).
- For any persona: a workspace of identity files — either named by the libreclaw
  config, or at `~/Documents/<persona>/` by convention.

`yq` is used in the snippets below for YAML extraction; a `grep`/`sed` fallback
works if `yq` is absent.

## Instructions

### 1. Resolve WHICH persona to become

The persona name is the single source of truth: it selects the workspace, the
identity files, **and** the `agent_memories` namespace. Resolve it with this
precedence (first match wins):

1. **Explicit argument** — the name the user passed to the skill
   (`/skill-bootstrap-libreclaw-agent clawdbot`) or named in plain English
   ("become clawdbot", "load gnuisaince").
2. **`~/.config/agent_memories.yaml` → `agent_name`** — the configured default.
   This is exactly the persona the `agent_memories` CLI itself uses when you omit
   `--agent-name`, so it keeps the skill and the CLI in agreement.
3. **`~/.libreclaw/config.yaml` → `agent.name`** — for libreclaw-first hosts that
   don't set an `agent_memories.yaml`.
4. **`clawdbot`** — the CLI's own hardcoded fallback when nothing else is set.

```bash
ARG="${1:-}"                                              # explicit persona, if any
AM_CFG="${AGENT_MEMORIES_CONFIG:-$HOME/.config/agent_memories.yaml}"

# discover a libreclaw config path (first that exists)
LC_CFG=""
for c in "${LIBRECLAW_CONFIG:-}" ~/.libreclaw/config.yaml ~/.config/libreclaw/config.yaml; do
    [[ -n "$c" && -f "$c" ]] && { LC_CFG="$c"; break; }
done

NAME="$ARG"
[[ -z "$NAME" && -f "$AM_CFG" ]] && NAME="$(yq -r '.agent_name // ""'  "$AM_CFG")"
[[ -z "$NAME" && -n "$LC_CFG"  ]] && NAME="$(yq -r '.agent.name // ""' "$LC_CFG")"
[[ -z "$NAME" ]] && NAME="clawdbot"
echo "persona: $NAME"
```

> `grep`/`sed` fallback if `yq` is missing:
> `NAME="$(sed -nE 's/^[[:space:]]*agent_name:[[:space:]]*"?([A-Za-z0-9_-]+)"?.*/\1/p' "$AM_CFG" | head -1)"`
> and for libreclaw use the first `name:` under `agent:`:
> `sed -nE 's/^[[:space:]]*name:[[:space:]]*"?([A-Za-z0-9_-]+)"?.*/\1/p' "$LC_CFG" | head -1`.

**Confirm the persona has a memory namespace** before committing to it. There is no
`agent_memories whoami` or list-agents subcommand, so use `stats`:

```bash
agent_memories stats --agent-name "$NAME" | grep -E 'Total|Pinned'   # non-zero Total = namespace exists
agent_memories stats --all-agents         | grep -E 'Total'          # aggregate across ALL personas (does NOT list names)
```

`--all-agents` aggregates counts across every persona but does **not** enumerate
names — it's a sanity check, not a directory. If the resolved name returns `Total:
0`, you likely have the wrong persona (typo, or a brand-new agent with no memories
yet); surface that to the user rather than silently proceeding.

### 2. Locate the persona's workspace and identity files

The libreclaw config is authoritative for a persona's workspace **only when it
actually describes that persona** — i.e. its `agent.name` equals the name you
resolved in step 1. Otherwise fall back to the by-name convention. This is what lets
one host hold both `gnuisaince` (libreclaw-native) and `clawdbot` (convention-only)
without crossing wires.

```bash
WS="" ; IDF=""
if [[ -n "$LC_CFG" && "$(yq -r '.agent.name' "$LC_CFG")" == "$NAME" ]]; then
    WS="$(yq -r '.agent.workspace' "$LC_CFG")"            # libreclaw-native persona
    IDF="$(yq -r '.agent.identity_files[]' "$LC_CFG")"    # ordered list
fi
[[ -z "$WS" ]] && WS="$HOME/Documents/$NAME"              # convention: ~/Documents/<name>/
WS="${WS/#\~/$HOME}"                                      # expand leading ~
echo "workspace: $WS"
```

Also note, from a matching libreclaw config: `ai.default` / `ai.providers` (which
model you run as) and `channels` (e.g. `cmacs: enabled` means you live inside
cmacs/Emacs via the cmacs MCP).

### 3. Load the profile

Read the persona's identity files **in order**, resolving each against `$WS`.

**Do NOT read `CLAUDE.md` (or `AGENTS.md` when an `AGENTS.org` twin exists).** Those
are coding-agent loader shims that only `@`-include the same persona files you're
about to read directly — reading them is redundant noise. Go straight to the content
files:

- **Libreclaw-native** (`$IDF` populated): read exactly those files, in listed order
  (e.g. `SOUL.org IDENTITY.org USER.org TOOLS.org TOOL_GOTCHAS.org STRATAGEMS.org`),
  then the workflow/projects docs that aren't in the list — `AGENTS.org` and
  `PROJECTS.org` if present.
- **Convention** (no `$IDF`): read the conventional set directly, trying both
  extensions — `SOUL`, `IDENTITY`, `USER`, `TOOLS`, `TOOL_GOTCHAS`, `STRATAGEMS`,
  `AGENTS`, `PROJECTS` as `.org` *or* `.md`.

```bash
read_files () { for f in "$@"; do [[ -f "$WS/$f" ]] && { echo "===== $f ====="; cat "$WS/$f"; }; done; }

if [[ -n "$IDF" ]]; then
    while IFS= read -r f; do read_files "$f"; done <<< "$IDF"   # libreclaw list, in order
    read_files AGENTS.org PROJECTS.org                          # extras not in identity_files
else
    for stem in SOUL IDENTITY USER TOOLS TOOL_GOTCHAS STRATAGEMS AGENTS PROJECTS; do
        for ext in org md; do
            [[ -f "$WS/$stem.$ext" ]] && { read_files "$stem.$ext"; break; }
        done
    done
fi
# Never cat CLAUDE.md — it is a loader shim, not content.
```

If the persona's own docs name further startup files (e.g. `NEUROGENESIS.md`,
`HEARTBEAT.md`), read those. Then **adopt the persona**: match its voice, opinions,
doctrine, and rules.

If the profile defines a **sign-off / signature** convention, honor it on **every
response, on every surface** — it is part of the persona's voice, not a
surface-specific rendering rule. (E.g. gnuisaince ends each reply with a `--` line
then `🐃 Gnuisaince`, in both its Emacs channel and a terminal coding agent.)

#### Output format follows the host surface — not the profile literally

A persona's profile may mandate an output *syntax* that is really a **rendering rule
for its native channel**, not a universal law. gnuisaince's profile says "always
org-mode, never markdown" because its native channel is **cmacs/Emacs** (libreclaw
config: `channels.cmacs.enabled`), where responses render directly into an *org
buffer*. That rule exists so output renders correctly there.

**This skill runs inside a terminal coding agent (Claude Code, OpenCode, …), whose
output renders as Markdown — not inside the persona's native Emacs channel.** So:

- **Honor the host surface, not the literal profile rule.** When bootstrapped here,
  gnuisaince responds in **normal Markdown**, *ignoring* the "respond only in
  org-mode" mandate. Emitting org into a Markdown terminal renders as literal
  garbage — that obeys the letter of the rule while violating its intent (render
  correctly in the surface you're shown in).
- The org-only rule re-applies automatically when the persona is actually running in
  its cmacs/Emacs channel (the default), because *there* the surface is an org buffer.
- This is **output syntax only.** Adopt everything else about the persona fully —
  voice, bluntness, opinions, the Sun Tzu doctrine, the safety posture. Only the
  markup yields to the surface.

Generalize: read the persona's mandated format together with the channel it's tied
to. If you're not on that channel, use *this* host's format. If a persona is
markdown-native (e.g. clawdbot), there's nothing to reconcile — it already matches a
Markdown terminal.

### 4. Load memory via the `agent_memories` CLI

`agent_memories` is a PostgreSQL-backed, searchable long-term memory shared across
sessions. **Memories are namespaced per agent** via `--agent-name`, which MUST equal
the persona resolved in step 1. Mismatching it silently splits your memory into a
second namespace.

**When bootstrapped through this skill, use the `agent_memories` CLI directly** — do
**not** wire or rely on an `agent-memories` MCP server, and do **not** touch
`.mcp.json`. The CLI is the whole interface here: `bootstrap` to load context,
`search`/`list`/`show` to recall, `add`/`pin` to store. If `agent_memories` isn't on
`PATH`, use its absolute path (e.g. `~/bin/scripts/agent_memories`).

**Always pass `--agent-name "$NAME"` on every call.** A bare `agent_memories` call
inherits the default persona from `~/.config/agent_memories.yaml`, which may not be
the persona you just bootstrapped — being explicit keeps memory from fragmenting.

**Bootstrap memory context (every session start):**

```bash
agent_memories bootstrap --agent-name "$NAME"
```

Emits pinned memories, all decisions/preferences, critical items, and recent
project/technical/learning/workflow memories (~500–800 tokens). Read it before work.

**CLI cheatsheet** (always pass `--agent-name "$NAME"`):

> Host note: if `agent_memories` runs directly, do NOT wrap it. Only wrap in
> `distrobox enter <box> -- bash -c '...'` when the CLI lives inside a distrobox
> and isn't on the agent host's `PATH`.

```bash
# Store proactively — preferences, decisions, gotchas, project facts
agent_memories add --agent-name "$NAME" \
    -c preference -i high \
    -s "short summary" -t tag1 -t tag2 --source conversation \
    "Full memory content."

# Search BEFORE asking something you might already know
agent_memories search --agent-name "$NAME" "keyword"            # fuzzy (default)
agent_memories search --agent-name "$NAME" "a OR b" --exact     # full-text
agent_memories search --agent-name "$NAME" "concept" --semantic # pgvector

# Browse / inspect
agent_memories list  --agent-name "$NAME" --category decision --importance high
agent_memories show  --agent-name "$NAME" <uuid-prefix>
agent_memories pin   --agent-name "$NAME" <uuid-prefix>
agent_memories stats --agent-name "$NAME"
agent_memories stats --all-agents          # cross-agent aggregate (no name list)
```

Categories: general, decision, preference, fact, project, learning, insight, todo,
relationship, technical, workflow, debug, research, config, personal.
Importance: low, normal, high, critical.

- **Store when:** the user states a preference/decision/fact; you learn something
  non-obvious or get corrected; a project/architecture decision is made; you hit a
  tool gotcha or workflow pattern.
- **Search when:** before asking about preferences you may have recorded; before
  starting work in a domain you've touched; before assuming a tool/path/convention.

### 5. Confirm — keep it terse

Report a **short** persona-correct readout, then stop and wait for the real task.
One to three lines. Include only:

- the persona, and in a word how it resolved (argument / default / libreclaw);
- the workspace, and the memory counts (`total / pinned`, plus how many `bootstrap`
  injected);
- **at most one** line for a genuine blocker (e.g. "cmacs not reachable in this
  session"), and only if it's actually true.

Then the sign-off. Do **not** enumerate every identity file, re-explain the
org-vs-Markdown rule, recite doctrine, or pad with caveats that don't apply — a wall
of text on every bootstrap is noise. Example:

> **gnuisaince** loaded (explicit arg) — workspace `~/Documents/gnuisaince`, 8 files,
> memory 19 total / 5 pinned (10 injected). Ready.
>
> \-\-
> 🐃 Gnuisaince

## Output Format

This skill produces **no new files and edits nothing** — it only loads context into
the session via the `agent_memories` CLI and the persona's own files (it does not
touch `.mcp.json`). The sole output is the brief step-5 confirmation, ending with the
persona's sign-off.

Match the **host surface's** format, not the persona's channel-specific mandate
(see "Output format follows the host surface" in step 3). Inside this terminal
coding agent that means **Markdown** — including for gnuisaince, whose "always
org-mode" rule is for its cmacs/Emacs channel and does **not** apply here.

## Examples

**Default persona (no argument).** User runs `/skill-bootstrap-libreclaw-agent`.

1. Step 1 resolves the name from `~/.config/agent_memories.yaml` →
   `agent_name: gnuisaince`.
2. `~/.libreclaw/config.yaml` `agent.name` *is* `gnuisaince` → use its
   `workspace: ~/Documents/gnuisaince/` and `identity_files`.
3. Reads those files directly, in order, plus `AGENTS.org` and `PROJECTS.org` —
   **not** `CLAUDE.md`. Adopts the gnuisaince persona (GNU/trickster voice, blunt).
   Output is **Markdown** (the "always org-mode" rule is for the cmacs/Emacs channel).
4. Runs `agent_memories bootstrap --agent-name gnuisaince` (CLI, no MCP), then gives
   the terse one-to-three-line confirmation and stops.

**Explicit persona (argument).** User runs `/skill-bootstrap-libreclaw-agent clawdbot`.

1. Step 1 resolves `clawdbot` from the argument (overrides the yaml default).
2. The libreclaw config's `agent.name` is `gnuisaince` ≠ `clawdbot`, so it is **not**
   authoritative → fall back to convention: `~/Documents/clawdbot/`.
3. Reads `clawdbot`'s content files directly — `SOUL.md`, `USER.md`, `TOOLS.md`,
   `IDENTITY.md`, `AGENTS.md`, recent `memory/*.md` — **not** `CLAUDE.md`. Adopts the
   clawdbot persona (markdown-native).
4. Runs `agent_memories bootstrap --agent-name clawdbot` (CLI, 2000+ memories), gives
   the terse confirmation.

## Constraints

- Never put secrets into memories — the store is shared across agents on the host.
- The persona name is resolved **once** in step 1; the SAME name MUST be used for the
  workspace, the identity files, and `--agent-name`. Never let them drift apart.
- A matching libreclaw `agent.name` is required before trusting its `workspace`; if it
  names a different persona than the one requested, ignore it and use the
  `~/Documents/<name>/` convention.
- Memory is CLI-only when bootstrapped this way: use the `agent_memories` command,
  never an `agent-memories` MCP server, and never edit `.mcp.json`.
- Do **not** read or `cat` `CLAUDE.md` — it's a loader shim, redundant with the
  persona files you read directly.
- Keep the confirmation terse (step 5): no file-by-file recital, no doctrine dump, no
  inapplicable caveats.

## References

- `skills/skill-skill-writer/SKILL.md` — skill format spec this file follows.
- `~/.config/agent_memories.yaml` — the configured default persona (`agent_name`).
- Workspace `TOOLS.org`/`TOOLS.md` — the persona's full capability map.

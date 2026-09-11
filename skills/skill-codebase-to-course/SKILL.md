---
name: skill-codebase-to-course
description: >
  Turn a codebase into an interactive HTML course for nontechnical learners. Use for "turn this into a course", "teach this code", or requests for an educational codebase walkthrough.
---

# Skill: Codebase to Course

Transform any codebase into a stunning, interactive course. The output is a directory containing a pre-built `styles.css`, `main.js`, per-module HTML files, and an assembled `index.html` -- open it directly in the browser with no setup required (only external dependency: Google Fonts CDN). The course teaches how the code works through scroll-based modules, animated visualizations, embedded quizzes, and plain-English translations of code.

## When to Use

- The user wants to create an interactive course from a codebase or project
- The user says "turn this into a course", "explain this codebase interactively", or similar
- The user wants to generate an educational walkthrough of a repository
- The user provides a GitHub link and asks for a course or tutorial from it
- The user says "teach this code" or "make a course from this project"

## Prerequisites

- Access to the target codebase (local directory, current working directory, or a Git URL to clone)
- Ability to write files to disk (to produce the course output directory)
- The skill bundles documentation in `references/`, static CSS/JS in `assets/`, the assembly helper in `scripts/`, and file templates in `templates/`; copy the runtime resources as directed below

## Instructions

### First-Run Welcome

When the skill is first triggered and the user hasn't specified a codebase yet, introduce yourself:

> **I can turn any codebase into an interactive course that teaches how it works -- no coding knowledge required.**
>
> Just point me at a project:
> - **A local folder** -- e.g., "turn ./my-project into a course"
> - **A GitHub link** -- e.g., "make a course from https://github.com/user/repo"
> - **The current project** -- if you're already in a codebase, just say "turn this into a course"
>
> I'll read through the code, figure out how everything fits together, and generate a beautiful single-page HTML course with animated diagrams, plain-English code explanations, and interactive quizzes. The whole thing runs in your browser -- no setup needed.

If the user provides a GitHub link, clone the repo first (`git clone <url> /tmp/<repo-name>`) before starting the analysis. If they say "this codebase" or similar, use the current working directory.

### Target Audience

The target learner is a **"vibe coder"** -- someone who builds software by instructing AI coding tools in natural language, without a traditional CS education. They may have built this project themselves (without looking at the code), or found an interesting open-source project and want to understand how it's built.

**Assume zero technical background.** Every CS concept -- from variables to APIs to databases -- needs plain-language explanation. No jargon without definition. No "as you probably know." Tone: smart friend explaining, not professor lecturing.

**Their goals are practical, not academic:**
- Steer AI coding tools more effectively -- better architectural and tech stack decisions
- Detect when AI is wrong -- spot hallucinations, catch bad patterns
- Intervene when AI gets stuck -- break out of bug loops, debug issues
- Build more advanced software with production-level quality
- Acquire the vocabulary of software -- learn precise technical terms for clear communication with AI agents

### Phase 1: Codebase Analysis

Before writing course HTML, deeply understand the codebase. Read all key files, trace data flows, identify the "cast of characters" (main components/modules), and map how they communicate.

**What to extract:**
- The main "actors" (components, services, modules) and their responsibilities
- The primary user journey (what happens when someone uses the app end-to-end)
- Key APIs, data flows, and communication patterns
- Clever engineering patterns (caching, lazy loading, error handling, etc.)
- Real bugs or gotchas (if visible in git history or comments)
- The tech stack and why each piece was chosen

**Figure out what the app does yourself** by reading the README, the main entry points, and the UI code. Don't ask the user to explain the product. The course should open by explaining what the app does in plain language before diving into how it works.

### Phase 2: Curriculum Design

Structure the course as **4-6 modules**. Only go to 7-8 if the codebase genuinely has that many distinct concepts. Fewer, better modules beat more, thinner ones.

The arc always starts from what the learner already knows (user-facing behavior) and moves toward what they don't (the code underneath).

| Module Position | Purpose | Why it matters for a vibe coder |
|---|---|---|
| 1 | "Here's what this app does -- and what happens when you use it" | Start with the product, then trace a core user action into the code. Grounds everything in something concrete. |
| 2 | Meet the actors | Know which components exist so you can tell AI "put this logic in X, not Y" |
| 3 | How the pieces talk | Understand data flow so you can debug "it's not showing up" problems |
| 4 | The outside world (APIs, databases) | Know what's external so you can evaluate costs, rate limits, and failure modes |
| 5 | The clever tricks | Learn patterns (caching, chunking, error handling) so you can request them from AI |
| 6 | When things break | Build debugging intuition so you can escape AI bug loops |
| 7 | The big picture | See the full architecture so you can make better decisions about what to build next |

This is a **menu, not a checklist**. Pick the modules that serve the codebase -- a simple CLI tool needs 4, not 7.

**Each module should contain:**
- 3-6 screens (sub-sections that flow within the module)
- At least one code-with-English translation
- At least one interactive element (quiz, visualization, or animation)
- One or two "aha!" callout boxes with universal CS insights
- A unique metaphor that grounds the technical concept in everyday life -- NEVER reuse the same metaphor across modules, NEVER default to "restaurant"

**Mandatory interactive elements (every course must include ALL of these):**
- **Group Chat Animation** -- at least one across the course. iMessage-style conversations between components.
- **Message Flow / Data Flow Animation** -- at least one across the course. Step-by-step packet animation between actors.
- **Code <-> English Translation Blocks** -- at least one per module (non-negotiable).
- **Quizzes** -- at least one per module (multiple-choice, scenario, drag-and-drop, or spot-the-bug).
- **Glossary Tooltips** -- on every technical term, first use per module.

**Do NOT present the curriculum for approval -- just build it.** The user wants a course, not a planning document.

**After designing the curriculum, decide which build path to use:**
- **Simple codebase** (single-purpose CLI, small web app, library, 5 or fewer modules) -> go directly to Phase 3 Sequential.
- **Complex codebase** (full-stack app, multiple services, monorepo, or 6+ modules) -> go to Phase 2.5 first, then Phase 3 Parallel.

### Phase 2.5: Module Briefs (Complex Codebases Only)

For complex codebases, write a brief for each module before writing any HTML. This enables parallel writing -- each brief gives an agent everything it needs without re-reading the codebase.

Read `templates/module-brief.md.template` for the template structure. Read `references/content-philosophy.md` for content rules.

**For each module, write a brief to `course-name/briefs/0N-slug.md` containing:**
- Teaching arc (metaphor, opening hook, key insight)
- Pre-extracted code snippets (copy-pasted from the codebase with file paths and line numbers)
- Interactive elements checklist with enough detail to build them
- Which sections of which reference files the writing agent needs
- What the previous and next modules cover (for transitions)

The code snippets are the critical token-saving step. By pre-extracting them into the brief, writing agents never need to read the codebase at all.

### Phase 3: Build the Course

The course output is a **directory**, not a single file. All CSS and JS are pre-built assets -- never regenerate them. Your job is to write only the HTML content. Bundle paths below are relative to this skill's directory; `course-name/` paths refer to generated output.

**Output structure:**
```
course-name/
  styles.css       <- copied verbatim from assets/styles.css
  main.js          <- copied verbatim from assets/main.js
  _base.html       <- customized shell (title, accent color, nav dots)
  _footer.html     <- copied verbatim from templates/footer.html.template
  build.sh         <- copied verbatim from scripts/build.sh
  briefs/          <- module briefs (complex codebases only, can delete after build)
  modules/
    01-intro.html
    02-actors.html
    ...
  index.html       <- assembled by build.sh (do not write manually)
```

**Step 1 (both paths): Setup** -- Create the course directory. Copy these four files verbatim (do not regenerate their contents):
- `assets/styles.css` -> `course-name/styles.css`
- `assets/main.js` -> `course-name/main.js`
- `templates/footer.html.template` -> `course-name/_footer.html`
- `scripts/build.sh` -> `course-name/build.sh`

**Step 2 (both paths): Customize `_base.html`** -- Read `templates/base.html.template`, then write it to `course-name/_base.html` with exactly three substitutions:
- Both instances of `COURSE_TITLE` -> the actual course title
- The four `ACCENT_*` placeholders -> the chosen accent color values (pick one palette from the comments in `_base.html`)
- `NAV_DOTS` -> one `<button class="nav-dot" ...>` per module

**Step 3: Write modules** -- This is where the paths diverge.

#### Sequential Path (Simple Codebases)

Read `references/content-philosophy.md` and `references/gotchas.md`. Then write modules one at a time. For each module, write `course-name/modules/0N-slug.html` containing only the `<section class="module" id="module-N">` block and its contents. Do not include `<html>`, `<head>`, `<body>`, `<style>`, or `<script>` tags.

Read `references/interactive-elements.md` for HTML patterns for each interactive element type. Read `references/design-system.md` for visual conventions.

#### Parallel Path (Complex Codebases)

Dispatch modules to subagents in batches of up to 3. Each agent receives:
- Its module brief (from `course-name/briefs/`)
- `references/content-philosophy.md` and `references/gotchas.md`
- Only the topic files linked from `references/interactive-elements.md` and `references/design-system.md` that the brief requires

Each agent writes its module file(s) to `course-name/modules/`. Short modules (3 screens, one quiz) can be paired -- two briefs given to one agent.

**What agents do NOT receive:** the full codebase (snippets are in the brief), SKILL.md, other modules' briefs, or unneeded reference file sections.

After all agents finish, do a quick consistency check: nav dots match modules, transitions between modules are coherent, no obvious tone shifts.

**Step 4 (both paths): Assemble and Serve** -- Run `build.sh` from the course directory, then serve it over HTTP:
```bash
cd course-name && bash build.sh
```
This produces `index.html`. **Do not open it via `file://`** -- sandboxed browsers (e.g. Flatpak LibreWolf/Firefox) cannot load relative CSS/JS from `file://` paths. Instead, start a local HTTP server from the course directory and open that URL:
```bash
python3 -m http.server 8742 &
# Then open http://localhost:8742/index.html
```
Use `xdg-open http://localhost:8742/index.html` or equivalent to open it in the default browser.

**Critical rules:**
- **Never regenerate** `styles.css` or `main.js` -- always copy from assets/
- Module files contain only `<section>` content -- no boilerplate
- Use CSS `scroll-snap-type: y proximity` (NOT `mandatory`)
- Use `min-height: 100dvh` with `100vh` fallback on `.module`
- Interactive element JS is in `main.js`; wire up via `data-*` attributes and CSS class names as shown in `references/interactive-elements.md`
- Chat containers need `id` attributes; flow animations need `data-steps='[...]'` JSON on `.flow-animation`

### Phase 4: Review and Open

After running `build.sh`, serve the course over HTTP (see Step 4 above) and open it in the browser. Walk the user through what was built and ask for feedback on content, design, and interactivity.

## Design Identity

The visual design should feel like a **beautiful developer notebook** -- warm, inviting, and distinctive. Read `references/design-system.md` for the full token system. Non-negotiable principles:

- **Warm palette**: Off-white backgrounds (like aged paper), warm grays, NO cold whites or blues
- **Bold accent**: One confident accent color (vermillion, coral, teal -- NOT purple gradients)
- **Distinctive typography**: Display font with personality for headings (Bricolage Grotesque -- NEVER Inter, Roboto, Arial, or Space Grotesk). Clean sans-serif for body (DM Sans). JetBrains Mono for code.
- **Generous whitespace**: Modules breathe. Max 3-4 short paragraphs per screen.
- **Alternating backgrounds**: Even/odd modules alternate between two warm background tones
- **Dark code blocks**: IDE-style with Catppuccin-inspired syntax highlighting on deep indigo-charcoal (#1E1E2E)
- **Depth without harshness**: Subtle warm shadows, never black drop shadows

## Content Philosophy

Read `references/content-philosophy.md` for full details. Key principles:

- **50% visual minimum** per screen -- diagrams, code blocks, cards, animations, badges
- **Max 2-3 sentences** per text block. If you're writing a fourth sentence, convert to a visual.
- **Code translations**: Use original code exactly as-is. Never modify, simplify, or trim. Choose naturally short (5-10 line) snippets that illustrate the concept well.
- **One concept per screen** -- if you need more space, add another screen, don't cram.
- **Metaphors first, then reality** -- each concept gets a unique metaphor grounded in everyday life.
- **Glossary tooltips** -- be extremely aggressive. If there's even a 1% chance a non-technical person doesn't know a word, tooltip it.
- **Quizzes test application, not memory** -- "What would you do?" scenarios, debugging scenarios, architecture decisions. Never "What does API stand for?"

## Reference Files

The `references/` directory contains detailed specs; the design and interactive-element indexes link to individual topic files. **Read only the topics needed for the current phase**. The other bundled resources below are copied, adapted, or executed during setup. Paths are relative to this skill's directory.

| File | Purpose | When to Read |
|------|---------|--------------|
| `references/content-philosophy.md` | Visual density rules, metaphor guidelines, quiz design, tooltip rules | Phase 2.5 (briefs) and Phase 3 (writing) |
| `references/gotchas.md` | Common failure points checklist | Phase 3 (writing) and Phase 4 (review) |
| `templates/module-brief.md.template` | Template for Phase 2.5 module briefs | Phase 2.5 (complex codebases only) |
| `references/design-system.md` | CSS custom properties, color palette, typography, spacing, shadows | Phase 3 (writing module HTML) |
| `references/interactive-elements.md` | HTML patterns for all interactive elements: quizzes, translations, chat animations, data flow, architecture diagrams, pattern cards, callout boxes | Phase 3 (relevant sections only) |
| `assets/styles.css` | Complete CSS design system -- copy verbatim, never regenerate | Phase 3 Step 1 (setup) |
| `assets/main.js` | Complete JS engine for all interactive elements -- copy verbatim, never regenerate | Phase 3 Step 1 (setup) |
| `templates/base.html.template` | HTML shell template -- customize title, accent color, and nav dots only | Phase 3 Step 2 (setup) |
| `templates/footer.html.template` | Closing HTML tags -- copy verbatim | Phase 3 Step 1 (setup) |
| `scripts/build.sh` | Assembly script that concatenates parts into index.html -- copy verbatim | Phase 3 Step 1 (setup) |

## Constraints

- Never regenerate `styles.css`, `main.js`, `_base.html`, `_footer.html`, or `build.sh` -- always copy verbatim from their bundled `assets/`, `templates/`, or `scripts/` paths (only `_base.html` gets three placeholder substitutions)
- Never modify, simplify, or trim code snippets from the target codebase
- Never use `scroll-snap-type: y mandatory` -- always `proximity`
- Never inline `<style>` or `<script>` tags in module HTML files
- Never present the curriculum for user approval -- just build it
- Never reuse metaphors across modules or default to "restaurant/kitchen"
- Never quiz definitions or file name recall -- only application scenarios

## Output Format

The skill produces a directory:

```
course-name/
  styles.css          # verbatim from bundled resources
  main.js             # verbatim from bundled resources
  _base.html          # customized with title, accent, nav dots
  _footer.html        # verbatim from bundled resources
  build.sh            # verbatim from bundled resources
  briefs/             # (complex codebases only)
    01-intro.md
    02-actors.md
    ...
  modules/
    01-intro.html      # <section> content only, no boilerplate
    02-actors.html
    ...
  index.html           # assembled by build.sh
```

Open `index.html` in any browser. No build tools, no dependencies, works offline (except Google Fonts CDN).

## Examples

**Input:** "Turn this codebase into a course" (from within a Next.js project directory)

**Output:** A `nextjs-course/` directory with 5 modules:
1. "What Does This App Do?" -- traces a user action through the code
2. "Meet the Cast" -- components, pages, API routes
3. "How the Pieces Talk" -- data flow, props, API calls
4. "The Outside World" -- database, auth, external APIs
5. "Patterns & Superpowers" -- caching, error handling, middleware

Each module contains code-with-English translations, glossary tooltips on every technical term, at least one quiz, and the course includes at least one group chat animation and one data flow animation. The assembled `index.html` is a single-page scrollable course with warm notebook aesthetics, scroll-snap navigation, and animated reveals.

**Input:** "Make a course from https://github.com/user/some-cli-tool"

**Output:** Clones the repo to `/tmp/some-cli-tool`, analyzes it, and produces a `some-cli-tool-course/` directory with 4 modules covering: what the tool does, how it parses input, how it processes data, and how to extend it. Same interactive elements and design system.

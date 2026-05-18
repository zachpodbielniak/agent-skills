---
name: skill-suno-lyrics
description: >
  Generate Suno AI song lyrics, a style prompt, and candidate song names from
  the context of a project (codebase, README, docs, commit history, or a topic
  description). Handles TTS-safe annunciation for acronyms, technical terms,
  and unusual pronunciations. Trigger when the user asks to write a song,
  generate Suno lyrics, make a track about a project, "turn this codebase into
  a song", or mentions "suno", "song lyrics", "anthem", or "theme song".
---

# Skill: Suno Lyrics Generator

Generate a complete Suno AI prompt package — lyrics, an optional style prompt, and one or more candidate song titles — using a project's source material as inspiration. Lyrics are written so Suno's text-to-speech vocal engine pronounces technical terms, acronyms, and project-specific jargon correctly. The style prompt is constructed without referencing any artist or band name, since Suno rejects those references.

## When to Use

- User asks to "make a song", "write lyrics", or "generate a Suno prompt" about a project
- User wants a theme song, anthem, jingle, or hype track for a codebase, library, tool, or initiative
- User mentions "suno", "suno AI", "lyrics", or asks for music generation input
- User provides a topic, project, or context and wants it turned into a song

## Prerequisites

- Some source of context for the song. One or more of:
  - The current project directory (README, source files, docs, commit history)
  - A specific file the user points to
  - A topic, theme, or description the user provides verbally
- If the user does not provide a style, you generate one
- If the user provides a style, use it verbatim and skip style generation

## Instructions

1. **Gather the context.** Determine what the song is about:
   - If the user provided a topic in the request, use it directly
   - Otherwise, read the project `README.md`, top-level docs, and skim `git log --oneline -30` for themes
   - Identify: project name, purpose, vibe (serious infrastructure? whimsical CLI tool? rebellious open-source manifesto?), key concepts, recurring terms, and notable jargon

2. **Decide the song's angle.** Pick one of:
   - **Hero anthem** — celebrates what the project does
   - **Origin story** — narrates how/why it exists
   - **User POV** — sung from the perspective of someone using it
   - **Internals POV** — sung from the perspective of the code itself ("I am the daemon...")
   - **Manifesto** — declares values, philosophy, or stance
   - Pick the angle that best matches the project's tone. When in doubt, ask or default to hero anthem.

3. **Choose the structure.** Standard Suno-friendly structure is:
   ```
   [Intro]
   [Verse 1]
   [Pre-Chorus]
   [Chorus]
   [Verse 2]
   [Pre-Chorus]
   [Chorus]
   [Bridge]
   [Chorus]
   [Outro]
   ```
   Shorter songs can drop the Bridge and Pre-Chorus. Use Suno section tags in square brackets — they control structure.

4. **Write the lyrics**, applying the pronunciation rules in the **Reference: Pronunciation Annunciation** section below. Every line that contains an acronym, version string, or unusually pronounced technical term must be rewritten phonetically.

5. **Add production/vocal cues** sparingly in square brackets where they help:
   - `[Whispered]`, `[Shouted]`, `[Layered harmonies]`, `[Spoken word]`
   - `[Heavy guitar riff]`, `[Drum fill]`, `[Synth swell]`, `[Beat drop]`
   - `[Female vocal]`, `[Male vocal]`, `[Choir]`
   - Avoid stacking more than one cue per line — Suno can get confused

6. **Generate the style prompt** (only if the user did not supply one):
   - Apply the rules in the **Reference: Style Prompt Rules** section below
   - 1–3 sentences, comma-separated descriptors
   - Cover: genre, sub-genre, tempo, instrumentation, production qualities, vocal character, era/decade feel, mood
   - **Never** reference any artist, band, album, or song name

7. **Generate one to three candidate song names.** Names should be:
   - Evocative and memorable
   - Related to the project but not literally just the project's name (unless that's perfect)
   - 1–6 words typically

8. **Emit the final output** in the exact format specified in **Output Format** below.

## Reference: Pronunciation Annunciation

Suno's vocal engine reads text largely as English phonetics. Anything ambiguous gets mangled. Rewrite per these rules:

### Acronyms spelled letter-by-letter

Insert periods between letters so the engine voices each letter. Use uppercase letters separated by periods.

| Raw | Write as |
|-----|----------|
| API | A.P.I. |
| CLI | C.L.I. |
| SSH | S.S.H. |
| SQL (when said as letters) | S.Q.L. |
| HTML | H.T.M.L. |
| CSS | C.S.S. |
| URL | U.R.L. |
| JSON (when said as letters, rare) | J.S.O.N. |
| AGPLv3 | A.G.P.L. v.3 |
| GPLv2 | G.P.L. v.2 |
| MIT | M.I.T. |
| BSD | B.S.D. |
| TCP/IP | T.C.P. slash I.P. |
| HTTP | H.T.T.P. |
| HTTPS | H.T.T.P.S. |
| AWS | A.W.S. |
| GCP | G.C.P. |
| K8s | K. eights |
| IDE | I.D.E. |

### Acronyms pronounced as words

Spell them phonetically so the engine doesn't fall back to letter-by-letter.

| Raw | Write as |
|-----|----------|
| GNU | ga-noo |
| SQL (when said "sequel") | sequel |
| GIF | jiff or ghiff (pick one, stay consistent) |
| JSON (when said "jay-son") | jay-son |
| YAML | yah-mul |
| NaN | nan |
| regex | redge-ex |
| sudo | soo-doo |
| tmux | tee-mux |
| nginx | engine-x |
| pgsql | post-gres |
| psql | P.S.Q.L. |
| zsh | zee-shell |
| bash | bash |
| GUI | gooey |
| BIOS | bye-os |
| NaN | nan |
| ASCII | as-key |
| WYSIWYG | wizzy-wig |

### Tool and command names

| Raw | Write as |
|-----|----------|
| vim | vim |
| emacs | ee-macs |
| neovim | nee-oh-vim |
| kubectl | cube-control (community accepted), or cube-cuttle |
| systemd | system-D |
| ls | L.S. |
| cd | C.D. |
| grep | grep |
| awk | awk (one syllable) |
| sed | sed |
| jq | jay-Q. |
| curl | curl |
| wget | W.get |
| ssh-keygen | S.S.H. key-gen |

### Version numbers and identifiers

- `3.14` → `three point one four`
- `v1.0` → `v.1.0` or `version one point oh`
- `Python 3.12` → `Python three point twelve`
- `IPv6` → `I.P. v.6`
- `RFC 2119` → `R.F.C. twenty-one nineteen`
- `404` → `four-oh-four`
- `200 OK` → `two hundred O.K.`

### Punctuation as rhythm control

- Comma → short pause
- Em-dash or ellipsis → longer pause
- Period at end of line → full stop
- Use line breaks to enforce phrasing
- Avoid semicolons (Suno ignores them)

### Project-specific terms

For any term in the project that has a non-obvious pronunciation, define a phonetic spelling once and use it consistently. Pick what sounds best when sung — favor syllables that scan to common stress patterns.

## Reference: Style Prompt Rules

### What works

- **Genre + sub-genre stack**: `industrial metal, mathcore, post-hardcore`
- **Tempo and feel**: `mid-tempo`, `up-tempo`, `slow burn`, `driving`, `frantic`, `120 BPM`
- **Instrumentation**: `distorted guitars`, `analog synths`, `808 drums`, `acoustic piano`, `programmed beats`, `live drums`, `string section`
- **Production qualities**: `lo-fi`, `polished`, `gritty`, `compressed`, `wide stereo`, `dry mix`, `reverb-drenched`, `tape saturation`
- **Vocal character**: `gravelly male vocal`, `airy female vocal`, `screamed`, `spoken word`, `pitched-up`, `layered harmonies`, `unison choir`
- **Era cues**: `1990s production`, `early 2000s emo`, `1980s synth-wave`, `modern trap`
- **Mood**: `triumphant`, `melancholy`, `defiant`, `wistful`, `aggressive`, `playful`

### What does NOT work

- **Any artist, band, album, or song name** — Suno will reject the prompt. Do not say "like Metallica", "in the style of Daft Punk", "Beatles-esque", "Radiohead-inspired", or anything similar.
- **Copyrighted lyrics** — never quote real songs
- **Real people's names** as performers — only describe sonic qualities

### Template

```
<genre stack>, <tempo/feel>, <key instruments>, <vocal character>, <production quality>, <mood>, <era cue if relevant>
```

### Examples of compliant style prompts

- `industrial metal, mid-tempo, distorted guitars, mechanical drum loops, gravelly male vocal, gritty 1990s production, defiant mood`
- `synth-wave, up-tempo, analog synths, gated reverb drums, airy female vocal, polished 1980s sheen, triumphant`
- `acoustic folk, slow burn, fingerpicked guitar, upright bass, warm male vocal with harmonies, dry intimate production, wistful`
- `glitchy IDM, mid-tempo, broken beats, modular synth textures, processed pitched vocals, lo-fi grain, contemplative`

## Output Format

Emit the result as plain text in exactly this layout. Do not add commentary, explanations, or extra sections before or after.

```
lyrics:
<full lyrics including [Section] tags>

style:
<style prompt — one to three comma-separated phrases on a single block; omit this section entirely only if the user provided their own style and asked you not to repeat it>

name:
<song name 1>
<song name 2 (optional)>
<song name 3 (optional)>
```

- The `lyrics:`, `style:`, and `name:` labels are lowercase, each followed by a colon and newline
- A blank line separates each section
- If the user supplied a style, include it verbatim under `style:` so the output is copy-paste ready

## Examples

### Example: Hero anthem for a fictional CLI tool "gitctl"

**Input:** "Write a Suno song about gitctl, our unified git CLI that works across GitHub, GitLab, Forgejo, and Gitea."

**Result:**

```
lyrics:
[Intro]
[Spoken word]
One C.L.I. to rule them all...

[Verse 1]
Woke up to a pull request
Forge in the morning, no time to rest
Github, Gitlab, Forge-joh, Gi-tee-uh
Switching tabs is a tragedy

[Pre-Chorus]
Type the command, hit return
Watch the unified A.P.I. burn
Through the noise, through the chrome
One tool brings the workflow home

[Chorus]
git-control, git-control
Every forge, every protocol
M.I.T. license, open source soul
git-control, git-control

[Verse 2]
S.S.H. keys in a single place
Pipelines running at the same pace
Issues, labels, webhooks too
One config does it all for you

[Pre-Chorus]
Type the command, hit return
Watch the unified A.P.I. burn
Through the noise, through the chrome
One tool brings the workflow home

[Chorus]
git-control, git-control
Every forge, every protocol
M.I.T. license, open source soul
git-control, git-control

[Bridge]
[Heavy guitar riff]
No more context switching
No more browser tabs
Just the terminal humming
And the merge that lands

[Chorus]
git-control, git-control
Every forge, every protocol
M.I.T. license, open source soul
git-control, git-control

[Outro]
[Whispered]
One C.L.I. to rule them all

style:
driving alternative rock, mid-tempo, distorted guitars, prominent bass, live drums, gritty male vocal with shouted backing harmonies, polished 2000s production, defiant and triumphant mood

name:
One C.L.I. to Rule Them All
git-control
The Unified Forge
```

### Example: User-supplied style

**Input:** "Make a song about the GNU project. Style: a cappella sea shanty."

**Result:**

```
lyrics:
[Intro]
[Layered harmonies]
Heave away, ga-noo, heave away

[Verse 1]
In nineteen eighty-three a coder took a stand
With a manifesto in his hand
Said the code shall be free, the source shall be shown
Under A.G.P.L. and G.P.L. v.2

[Chorus]
Heave away, ga-noo, heave away
Free as in freedom, that's the way
Heave away, ga-noo, heave away
We sail with R.M.S. today

[Verse 2]
ee-macs in the morning, bash by the night
The compiler hums, the kernel's in flight
From the Hurd we dreamed to the world we made
The four freedoms never fade

[Chorus]
Heave away, ga-noo, heave away
Free as in freedom, that's the way
Heave away, ga-noo, heave away
We sail with R.M.S. today

[Outro]
[Whispered]
Free as in freedom, not free as in beer

style:
a cappella sea shanty

name:
The Ballad of ga-noo
Heave Away R.M.S.
Four Freedoms Shanty
```

## Constraints

- **Never reference real artists, bands, albums, or songs** in the style prompt — Suno will reject it
- **Never quote copyrighted lyrics** from existing songs
- **Always annunciate** acronyms, version strings, and unusually pronounced terms — even if it looks odd in writing, it sounds correct when sung
- **Do not exceed Suno's lyric length limit** (~3000 characters per generation). Trim verses if the song runs long
- **Do not add commentary** outside the `lyrics:` / `style:` / `name:` sections in the final output
- **If the user supplied a style**, use it verbatim — do not "improve" it
- **Stay tonally appropriate** to the project — a security audit tool gets a different vibe than a whimsical screensaver

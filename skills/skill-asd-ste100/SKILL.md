---
name: skill-asd-ste100
description: >
  Write, rewrite, or review technical text in ASD-STE100 Simplified Technical English: procedures, warnings, runbooks, manuals. Use for "STE" or controlled-language reviews.
---

# Skill: ASD-STE100 Simplified Technical English

## Description

Apply the ASD-STE100 controlled language to technical documentation. STE limits vocabulary, verb forms, and sentence length so that procedures and descriptions have one interpretation, also for readers whose first language is not English and for machine translation. This skill writes new STE text, converts existing text to STE, and reviews text for STE problems. A bundled Bash linter finds mechanical problems; the agent does the semantic work that a script cannot do.

## When to Use

- The user asks for "STE", "Simplified Technical English", "ASD-STE100", or controlled-language technical writing.
- Convert procedures, runbooks, knowledge-base articles, maintenance manuals, or safety instructions to STE.
- Review documentation for STE compliance, or lint a docs tree before translation or release.
- Not for marketing copy, legal text, fiction, or conversational replies, unless the user explicitly asks for STE.

## Prerequisites

- The text to process, in Markdown, org-mode, or plain text.
- Bash 5+, GNU awk, and coreutils for the linter (Fedora packages: `bash`, `gawk`, `coreutils`).
- Optional but authoritative: the user's copy of the ASD-STE100 specification and dictionary (free on request from ASD at <https://www.asd-ste100.org>). Without it, results are STE-oriented, not certified compliant.

## Instructions

### 1. Classify the text and agree on the target

1. Read the whole input before you change it. Keep its markup format: org stays org, Markdown stays Markdown.
2. Classify each block as **procedural** (instructions the reader does), **descriptive** (how something is or works), or **safety** (warning or caution). A document usually has all three.
3. Find the project's technical names: products, components, commands, files, configuration keys, UI labels. Check for an existing term list. If none exists and the document is long, start one (see [word choice](references/word-choice.md#term-list-format)).
4. If the user has the specification or dictionary, ask which issue the project uses and follow it. Otherwise continue with the bundled references, and report that the result needs dictionary confirmation.

### 2. Load the rules

Read [writing rules](references/writing-rules.md) for every task. Read [word choice](references/word-choice.md) when you replace vocabulary or decide on technical names.

### 3. Run the linter for a first pass

From the skill root:

```bash
bash scripts/ste-lint.sh --mode procedural path/to/procedure.org
bash scripts/ste-lint.sh --mode descriptive --allow bearing path/to/overview.md
```

- Use `--mode procedural` for instruction text (20-word sentences, passive is an error) and `--mode descriptive` for other text (25 words, six-sentence paragraphs). For a mixed document, lint each part with its mode, or lint descriptive and apply the procedural limits manually.
- Pass technical names that end in `-ing` or that collide with the word map as `--allow WORD`.
- Output is `FILE:LINE: [rule] message`; exit status 1 means findings, 2 means a usage or input error. Each finding is a candidate. Past participles used as adjectives ("the valve is closed") are correct STE, although the passive heuristic reports them.
- The linter checks sentence and paragraph length, the starter word map in [assets/word-map.csv](assets/word-map.csv), `-ing` forms, passive and perfect verb patterns, and contractions. It skips code blocks, headings, and tables.

### 4. Write or rewrite

Apply the rules block by block. For each block:

- **Procedural:** one command for each sentence, in the imperative. Put the condition first ("If ..., ..."). Split compound steps into numbered steps. Move instructions out of notes.
- **Descriptive:** topic sentence first, one topic for each paragraph, active voice where possible.
- **Safety:** select warning (injury or death) or caution (damage to equipment or data). Start with a command, then give the risk. Never remove or weaken safety content.
- **Vocabulary:** replace unapproved words, keep technical names consistent, and break noun clusters longer than three words.

Keep these exactly as they are: code, commands, paths, configuration keys, numbers, units, tolerances, part numbers, UI labels, and quoted error messages. If a sentence is ambiguous, ask the user or mark it; do not guess the technical meaning.

### 5. Check what the linter cannot check

- Every word is approved with its approved meaning and part of speech, or it is a recorded technical name or verb.
- No noun cluster has more than three words.
- Each procedural sentence has one instruction (or simultaneous actions) and the condition comes first.
- Safety instructions have the correct type and structure.
- The same thing has the same name everywhere.
- The meaning did not change: compare each rewritten step with the original.

### 6. Verify and report

Run the linter again on the result. Explain each remaining finding (for example a technical name or an adjectival participle) or fix it.

## Output Format

- **Rewrite or write:** the STE text in the original markup format, edited in place when the user gave a file. Then a short list of **words to confirm**: technical names and replacements that need confirmation against the dictionary.
- **Review only:** findings as `location — rule — problem — suggested STE text`, most severe first (safety, then meaning, then procedural structure, then vocabulary and length). Do not edit files.
- Never state that a text is "STE compliant" unless it was checked against the user's copy of the dictionary; write "STE-oriented" otherwise.

## Examples

### Example: Knowledge-base procedure to STE

**Input:** "Convert this troubleshooting step to STE":

> In order to ensure that the agent is properly configured, you should verify that the collector endpoint has been set correctly prior to restarting the application. If the configuration file isn't being read, it is recommended to check the file permissions.

**Linter (procedural mode):** reports `in order to`, `prior to`, `ensure`, `verify`, `'has been'` (verb tense), `'been set'`, `'being read'` and `'is recommended'` (passive), `restarting` (`-ing`), `isn't` (contraction), and a 26-word sentence. The rewrite gives no findings.

**Result:**

```markdown
1. Make sure that the collector endpoint in the agent configuration file is correct.
2. Stop the application.
3. Start the application.
4. If the agent does not read the configuration file, do a check of the file permissions.
```

Words to confirm: `collector endpoint`, `agent`, `configuration file`, and `application` are technical names. "Restart" became "stop" and "start". "Check" became "do a check of".

### Example: Safety instruction

**Input:** "Be careful not to delete the data directory, as this will result in permanent loss of collected metrics."

**Result:**

```markdown
CAUTION: DO NOT DELETE THE DATA DIRECTORY. IF YOU DELETE IT, YOU WILL LOSE ALL THE METRICS THAT THE AGENT COLLECTED.
```

It is a caution because the risk is data loss, not injury. Words to confirm: `delete` as a computer-process technical verb, and `data directory` and `metrics` as technical names.

## Constraints

- Do not change technical facts, values, code, or safety content to make a sentence comply. If compliance and accuracy conflict, keep accuracy and report the conflict.
- Do not reproduce the ASD-STE100 dictionary or large parts of the specification; they are copyrighted by ASD. Summaries and individual word decisions are acceptable.
- Do not claim certified compliance without the user's dictionary.
- Do not apply STE to code comments, commit messages, or chat replies unless the user asks.

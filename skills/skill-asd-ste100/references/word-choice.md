# Word Choice

How to pick words when the text must follow the ASD-STE100 dictionary. The tables are starting points, not a substitute for the dictionary. When you do not have the dictionary, mark each replacement you could not confirm.

## Decision order for each content word

1. Is it an approved word with the approved meaning and part of speech? Keep it.
2. Is it a technical name or technical verb in a permitted category (component, software, process, unit)? Keep it, and use it the same way every time. Add it to the project's term list.
3. Does the dictionary give an approved alternative? Use that alternative and change the sentence structure as necessary.
4. Otherwise, write the idea again with approved words. Do not invent a new technical name to avoid a rewrite.

## Common replacements

These also appear in [the linter word map](../assets/word-map.csv). The approved alternative often needs a different sentence structure.

| Unapproved | Approved alternative | Example rewrite |
|------------|----------------------|-----------------|
| utilize | USE | "Use the wrench." |
| perform | DO | "Do the test." |
| ensure, verify | MAKE SURE | "Make sure that the valve is closed." |
| obtain, retrieve | GET | "Get the log file from the server." |
| commence, initiate | START | "Start the service." |
| terminate | STOP | "Stop the process." |
| inspect | EXAMINE | "Examine the cable for damage." |
| rotate | TURN | "Turn the knob clockwise." |
| attempt | TRY | "Try the connection again." |
| allow | LET | "Let the engine cool." |
| indicate, demonstrate | SHOW | "The LED shows the status." |
| maintain | KEEP | "Keep the door closed." |
| prior to | BEFORE | "Before you start the pump, ..." |
| in order to | TO | "To remove the cover, ..." |
| subsequently | THEN, AFTER | "Then install the cover." |
| be able to | CAN | "The agent can send data." |

## Approved words with a restricted meaning

The dictionary approves some words with only one meaning. Typical traps:

- `CLOSE` means "to shut". For "near", write `NEAR`.
- `RIGHT` is a direction. For "correct", write `CORRECT`.
- `CHECK` is approved as a noun. For the verb, write "do a check of" or "make sure that".

Confirm each of these against the issue of the dictionary that the project uses.

## Technical names and verbs in software text

Software text has many technical names: product names, command names, file names, protocol names, configuration keys, and UI labels. Put code, commands, paths, and keys in code markup so that they are not prose. Use UI labels exactly as the screen shows them.

Computer-process verbs (for example `click`, `download`, `compile`) are technical verbs only when the project or the dictionary category permits them. Record each one you use in the term list, and use the same verb for the same action every time.

## Term list format

Keep the decisions in a CSV beside the documents so that the linter and later writers use the same vocabulary. Pass the file as `--map` only when it uses the `unapproved,approved` columns; give technical names to the linter with `--allow`.

```csv
term,status,note
collector endpoint,technical name,URL that receives agent data
restart,unapproved,write "stop" then "start"
mounting bracket,technical name,-ing allowed in a name
```

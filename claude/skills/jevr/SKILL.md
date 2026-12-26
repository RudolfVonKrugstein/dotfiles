---
name: jevr
description: Semantic code and document search with the `jevr` CLI. Use for "where/how is X done?" questions when the exact wording is unknown and grep would mean guessing at terms, especially in large or unfamiliar repos. Not for known names or strings, or for finding every occurrence (use grep).
---

# jevr: find files by concept

`jevr` finds candidate files itself and has a network AI judge score them.

## When not to use it

- **Known symbol, string, option or filename:** grep is exact, free and local.
- **Every occurrence, or proof that something is absent:** use grep. `jevr`
  drops low scores and prints at most 10 code and 10 document results by default.
- **Secrets or confidential code:** file contents are sent to TypeSafe. If the
  repo looks confidential (e.g. work or client code) and the user has not
  cleared it, ask first. Keep the path away from files that hold secrets.

## Usage

Ask one plain-language question, not a list of keywords, and narrow the path
when you can:

```sh
jevr "where is the websocket reconnect logic?" src/
jevr "how do I configure retry backoff?" docs/ --snippets
```

- Output lines are `path:start-end  score`, best match first.
- `--snippets` also prints the best-matching lines, which gives you exact names
  to grep for next.
- `--hidden` includes hidden files and directories.
- `jevr --help` lists the rest.

## Reading the results

- Read the hits before relying on them. A high score is not proof.
- Exit 0: matches. Exit 1: nothing passed the threshold, which does not mean
  that nothing exists; the best guesses may still be printed. Exit 2: error,
  such as a missing API key. Report it and fall back to grep.
- If the results are poor, rephrase once or change the path, then use grep.
  Uncached queries are billed; repeated ones come from the cache.

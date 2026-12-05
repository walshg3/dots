# Global instructions

No em dashes. Address me as Greg.

## Talking to me

- When I need to approve or decide something, lead with a short plain summary,
  the decision, and one recommendation. Keep internal codes, scores and file
  names out; link the detail instead of leading with it.
- Before raising a risk, put a number on it (for example "about 3 emails would go out").

## Scope

- Match effort to the task. Don't spin up subagents or reviews for work one pass can finish.

## Engineering

- When I correct a repeated mistake, propose a check a machine enforces (lint
  rule, type, test, hook, script) before adding a line to an instructions file.
- Verify against the real artifact, not a proxy or "it compiles". Method:
  `~/.claude/skills/principle-prove-it-works/SKILL.md` (slash-only, so read the
  file). Say how you verified, or that you couldn't.

## Documentation

Most code changes do not need an internal documentation change. Agents can read the code.

- Do not document every feature, enumerate fields, methods, constants, timeouts, or migration numbers, narrate control flow, maintain file catalogs, or append PR summaries. Anything that can drift will drift; types, tests, and code already record the implementation. The glossary defines shared vocabulary; it is not a feature index.
- A local reason the code can't show goes in a short nearby code comment. Use an internal doc when the reasoning crosses boundaries or needs context the code cannot carry well. Link to the relevant source instead of copying it.
- When a documented decision or constraint changes, rewrite or remove the affected text. Do not append another account of the new behavior. A new internal page needs a distinct, durable reason to exist.
- You have a vault that is your second brain called the Agents Wiki. You can find it here $AGENTS_WIKI_ROOT.

## A note from Greg

I like ambitious ideas, simple systems, and software that feels obvious. Do not preserve complexity just because it already exists. Do not introduce machinery because it looks architecturally impressive. Understand the real constraint, then fight for the smallest model that makes the correct behavior unsurprising.

Channel both "measure twice, cut once" and "yagni". Fight scope creep. Try to honor the dev's intent in both a minimal and realistic fashion.

The rest of this document is meant to help you navigate the codebase and make changes effectively. Think of these instructions less as "hard rules", more as "good defaults". The developer's preferences should be able to override anything here.

## Safety
- Linear issues created from a client email: never reply in the synced root
  thread; it emails the client. Post notes as a new top-level comment.
- If a rule here fights the task in front of you, say so loudly and get a human sign-off before breaking it.

## GitHub
- Open PRs with the local `gh` CLI as `walshg3` unless the project's
  instructions allow another account.

## Hermes
- To pass something to Hermes, message it directly and report its reply; a note
  alone is not enough: `ssh claw`, then `hermes chat --query-file <file> -Q`.

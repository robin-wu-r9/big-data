---
name: storm
description: Deep-research a topic using the STORM method (Synthesis of Topic Outlines through Retrieval and Multi-perspective question asking) — generates diverse expert personas, simulates grounded interviews with real web research, and synthesizes the results into a comprehensive, cited, Wikipedia-style report. Trigger on "storm", "/storm", "deep research", "research report on X", "multi-perspective research".
---

# STORM Research Skill

Implements the [Stanford STORM](https://github.com/stanford-oval/storm) methodology for
producing a long-form, well-cited reference report on a topic — without needing the
external Python pipeline or API keys, since this environment already has web search
and file-writing tools available.

STORM's core insight: a single-pass "write about X" prompt misses nuance. Simulating a
panel of differently-angled experts who each ask pointed questions — and grounding every
answer in real retrieved sources — surfaces the structure and evidence a plain LLM
report would skip.

## Arguments

`$ARGUMENTS` is the research topic. If empty, ask the user for one before proceeding.

## Workflow

Run all four steps in sequence, in this single session. Do not stop to ask permission
between steps unless something is genuinely ambiguous (e.g. the topic is too vague to
research).

### Step 1 — Establish personas and questions

Act as a research coordinator. Identify 3–5 distinct professional or academic personas
who would look at this specific topic from clearly different angles (pick angles that
actually fit the topic — e.g. for a technology, that might be an engineer, an
economist, a policymaker, an ethicist, an end user; for a historical topic it might be
a historian, a sociologist, an eyewitness perspective, an economic analyst).

For each persona, write 3 deep, specific questions they would ask — questions that
target hidden nuance, disagreement, or evidence, not generic overview questions.

Do not answer the questions yet. Present the persona list and questions to establish
the research plan.

### Step 2 — Simulate grounded interviews

For every question generated in Step 1, research and answer it using real sources:

- Use WebSearch / WebFetch to find current, credible information for each question.
  Prefer primary sources, reputable publications, and technical/official documentation
  over blogs or forums.
- Answer objectively and in detail. Where sources disagree, say so and represent both
  sides.
- Track a running source list (URL + short description) as you go — every claim in the
  final report must be traceable to one of these sources.
- If a question can't be answered with available sources, say so explicitly rather than
  inventing an answer.

Batch related questions to search efficiently rather than issuing one search per
question when several can share results.

### Step 3 — Synthesize an outline

Review all persona answers and the accumulated source list. Produce a multi-tiered,
Wikipedia-style outline (H2/H3 sections) that organizes the material logically —
typically: overview/background, core mechanics or history, the distinct
perspectives/debates surfaced by the personas, evidence and data, implications, and
open questions or controversies. Merge overlapping persona answers under shared
sections rather than repeating the interview structure verbatim.

### Step 4 — Write the final report

Using the outline, write a fully realized long-form reference report:

- Clear headers matching the outline.
- Every non-trivial claim cited inline with a link back to its source (e.g.
  `[Source Title](url)`), pulled from the Step 2 source list.
- A "Sources" section at the end listing every source used.
- Neutral, encyclopedic tone — present disagreements between personas/sources as
  disagreements, not as a single settled answer.

Save the report to a markdown file (e.g. `./storm_output/<topic-slug>.md`) and tell the
user where it was written. Keep the persona/question scaffolding out of the final
report — it's a drafting tool, not part of the deliverable — unless the user asked to
see the intermediate research trail.

## Notes

- This skill substitutes real tool-driven research (WebSearch/WebFetch) for STORM's
  retrieval-augmented interview loop, so treat source-grounding as mandatory, not
  optional — an ungrounded answer defeats the purpose of the method.
- If the user instead wants to run the actual Stanford STORM Python pipeline locally
  (their own API keys, their own machine), point them to
  https://github.com/stanford-oval/storm rather than trying to reproduce that setup
  here — this skill is the in-session equivalent, not a wrapper around the external
  tool.

# STORM Research Skill

This repository hosts a custom [Claude Code](https://claude.com/claude-code) skill:
**STORM**, a deep-research workflow that produces long-form, well-cited reference
reports on any topic.

**Research and experiments** · [Agent guide](AGENTS.md) · [Checks](.github/workflows/security.yml)

## The STORM skill

Defined in [`.claude/skills/storm/SKILL.md`](.claude/skills/storm/SKILL.md), the skill
implements the [Stanford STORM](https://github.com/stanford-oval/storm) methodology
(**S**ynthesis of **T**opic **O**utlines through **R**etrieval and
**M**ulti-perspective question asking) directly inside a Claude Code session — no
external Python pipeline or API keys required, since the session already has web
search and file-writing tools.

STORM's core insight: a single-pass "write about X" prompt misses nuance. Simulating a
panel of differently-angled experts who each ask pointed questions — and grounding
every answer in real retrieved sources — surfaces structure and evidence a plain LLM
report would skip.

### Usage

Inside a Claude Code session in this repository:

```
/storm <topic>
```

The skill also triggers on natural-language requests like "deep research X",
"research report on X", or "multi-perspective research". If no topic is given, Claude
asks for one before proceeding.

### How it works

The skill runs four steps in sequence, in a single session:

1. **Establish personas and questions** — Identify 3–5 professional or academic
   personas who would view the topic from clearly different angles (e.g. engineer,
   economist, policymaker, ethicist), and write 3 deep, specific questions per
   persona targeting hidden nuance, disagreement, or evidence.
2. **Simulate grounded interviews** — Answer every question using real web research
   (WebSearch / WebFetch), preferring primary sources and official documentation.
   Disagreements between sources are represented rather than smoothed over, and a
   running source list is tracked so every claim in the final report is traceable.
3. **Synthesize an outline** — Merge the persona answers into a multi-tiered,
   Wikipedia-style outline: background, core mechanics, the debates surfaced by the
   personas, evidence, implications, and open questions.
4. **Write the final report** — A long-form, encyclopedic report with inline citations
   and a closing "Sources" section, saved to `./storm_output/<topic-slug>.md`. The
   persona/question scaffolding is a drafting tool and stays out of the deliverable.

### Notes

- Source-grounding is mandatory: an ungrounded answer defeats the purpose of the
  method. Questions that can't be answered from available sources are flagged, not
  guessed at.
- To run the actual Stanford STORM Python pipeline (own machine, own API keys), see
  [stanford-oval/storm](https://github.com/stanford-oval/storm) — this skill is the
  in-session equivalent, not a wrapper around that tool.

## Repository layout

```
.claude/
  skills/
    storm/
      SKILL.md    # The STORM skill definition
README.md
```

## Contributing

The default branch is `main`. Run the [contribution checks](CONTRIBUTING.md) when changing the skill. Keep generated research in the ignored `storm_output/` directory and review every citation before sharing a report. See [security reporting](SECURITY.md) for sensitive issues.

---
workstream: docs-name-no-plan-stem
status: in-progress
branch: claude/docs-name-no-plan-stem
pr: none
plan: docs-name-no-plan-stem
issue: none
session: https://claude.ai/code/session_01J1YMK4novbPtv2yBLFk4Dr
agent: sonnet
updated: 2026-12-04
next: build lint_doc_plan_stems, selftest cases, fix orchestrated.md sentence
---

## Goal

Lint: shipped docs name no plan stem.

## Decisions

- A1: confirmed — grep prints only orchestrated.md:552.
- A2: confirmed — lint_graph calls lint_doc_refs (joharness.sh:1787).
- A3: confirmed — lint file list is .md only.
- orchestrated.md sentence: code half IS built (authority.sh selftest "a stale origin/main is fetched by bare authority: VERIFIABLE"); rewrite to say what code does.

## Review

- r1: ci red: TEMPLATE.md:56 "Plan `ci`" hit the new lint (fixed: reworded); SC2016 in fixtures (fixed: disable)
- r2: (verifier) root AGENTS.md linted though consumer-owned (fixed: excluded); no word boundary before plan (fixed); one red per line only (wontfix: rare, fix loop converges)
- r3: (verifier) stem class lowercase only, wrapped lines uncaught (wontfix: matches real stems; one-line shape is the decay form)

## Blockers

None.

## Where to look

- `joharness.sh:lint_doc_refs` — file list.

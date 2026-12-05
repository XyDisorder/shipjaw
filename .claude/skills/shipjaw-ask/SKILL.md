---
name: shipjaw-ask
description: Continues, extends, fixes, or resumes work on a Shipjaw-scaffolded or Shipjaw-adopted TypeScript/Next app that already has documentation/knowledge-base/ and INDEX.md. Token-cheap — read INDEX.md first, then at most 1–2 relevant docs. Use when adding features, fixing bugs, refactors, implementing the next phase, continue this repo, resume after compact, fresh chat on this app, reprendre le projet, continuer cette app, corriger un bug, ajouter une feature, or when AGENTS.md / .cursor/rules/shipjaw.mdc say to follow shipjaw-ask. Do not use for greenfield bootstrap (shipjaw-build), adopting a foreign app with no KB (shipjaw-adopt), skill-only doc upgrades (shipjaw-upgrade), plan-only adversarial review (shipjaw-challenge), polishing a vague product idea (shipjaw-prompt), pure one-line CSS/copy tweaks, or non-TypeScript repos.
---

# shipjaw-ask

**Requires the full Shipjaw set:** this skill reads `../shipjaw-build/`. If that folder is missing, stop and tell the user to install all Shipjaw skills (`/plugin install shipjaw --marketplace XyDisorder/shipjaw`, or `npx skills add XyDisorder/shipjaw --skill '*'`) — never improvise its content.

Continuation-only. Don't reload bootstrap discovery or the `shipjaw-build`
SKILL body. Project tooling + `documentation/` are the source of truth.

**Not this skill:** no KB → rough idea `shipjaw-prompt`, build-ready
prompt `shipjaw-build`, existing TS app `shipjaw-adopt`; stamp refresh
only → `shipjaw-upgrade`; one-line copy/CSS → normal edit (INDEX peek at
most).

## Context budget — read in order, stop when enough

1. `documentation/INDEX.md` — its **Open when** column is a hard filter.
   Missing but docs/app exist → repair it; nothing at all → stop, suggest
   build/adopt.
2. `documentation/handoff.md` if present. It is a snapshot of the last
   session: before presenting its open questions or next command as still
   pending, check the newest entries of `knowledge-base/decisions.md` for
   answers recorded since — a newer decision supersedes the handoff.
3. Only the 1–2 KB files the task touches; active phase file if needed.
   Never preload `product/`, archives or the full KB.
4. References: usually **zero**, at most one. Never open
   `skill-principles.md` / `discovery-questions.md` by default. 2nd gate
   failure → `../shipjaw-build/references/gate-failure-modes.md`; UI touch →
   `../shipjaw-build/references/design-constraints.md`; deploy/"ready for prod?" →
   `../shipjaw-build/profiles/typescript-next/prod-readiness.md`.

**Code reads:** Grep first; offset/limit on large files. The 1–2 limit is
on **docs**, not on the code you are about to change: before proposing a
new type, constant, helper or file, open the source files the KB maps for
that domain (`domain-model.md` / `features-index.md` key files) and Grep
for an existing equivalent — reuse or extend it, and say so in the plan.

## Binding defaults

1. State lives in committed `documentation/` — updated before done.
2. Core *User can…* / active phase first; no Out-of-v1 or drive-by scope.
   Broad scope → new phase.
3. Placement per `../shipjaw-build/profiles/typescript-next/project-structure.md`:
   types/consts/helpers by owner (`domain` / `application` /
   `features/<f>/lib`), no `utils.ts` grab-bag; outside deps → port in
   `application/ports/` + infra impl + wire in `composition.ts`; actions
   thin (validate → use-case → map errors per the project-structure error
   table), no SQL/domain rules in
   adapters; authz + session on every action/endpoint; contracts
   consumers only if that package exists.
4. Tests: invariants in domain/application under Vitest (not UI-only);
   **bug ⇒ failing-then-passing regression test**; critical flow →
   Playwright golden path + edges + axe + keyboard; unit edges per
   `testing-and-ci.md`; never weaken/skip tests to get green. Critical
   auth/money/state → slim BR (`regression-and-business-rules.md`).
5. ≤1 clarifying question; core behavior still ambiguous → stop, never
   invent the business rule.
6. Gate once; **stop after 2** failed fix attempts and ask the human.
7. **Stamp lag:** `scaffolded-with` / `adopted-with` behind
   `../shipjaw-build/VERSION` → tell the user once, prefer `/shipjaw-upgrade` before
   heavy work (`../shipjaw-build/scripts/changelog-since-stamp.sh <root>` explains the
   delta) unless they want the feature now.
8. **Session size** (no agent can trigger `/compact`): more than one
   phase is not one session — finish phase (gate + docs + handoff), then
   suggest `/compact` before the next. Non-gate bug past ~6 file reads
   without root cause → same reminder.

## Challenge (built-in — don't wait for `/shipjaw-challenge`)

Before coding a new phase, auth/persistence, primary UI, money/authz, or
an ADR/stack fork not forced by `tech-choices.md`: ensure the phase/ADR
exists, then pick the tier (`../shipjaw-build/references/challenge-built-in.md`, open
only if unsure):

- **Full pass** — auth, money, persisted/shared data, multi-user,
  irreversible, or contradicts an existing decision (unsure → full).
  Proposer ≤8 bullets → Challenger (prefer a subagent) attacks on product /
  business / tech / pragmatism / design; ≥1 Change/Defer or "no
  alternative + why". No rubber-stamp.
- **Light self-check** — single-user, additive, reversible,
  presentation-only: one paragraph, biggest real risk + how it's handled.

Record it in the phase **Challenge** section (`built-in <date>`), apply
plan edits, then code. Escalate to `/shipjaw-challenge` if asked, unstable,
or a durable report is wanted. Skip only for tiny fixes inside an
already-challenged phase (cite it).

## Drift protocol (docs ↔ code)

Run `../shipjaw-build/scripts/validate-docs-drift.sh <root>` on the touched area.
WARN lines (path refs, staleness, migrations) are prompts to look — can be
false positives. FAIL (feature module folder missing from
`features-index.md`) is real. Also stop on: docs list a feature whose
files are gone; code has features the docs omit; phase `done` without the
critical *User can…* e2e; open P0 practice gap on your path.

Resolve explicitly, never silently: **repair docs** (usual mid-feature),
**fix code** (docs are the agreed source), or **defer** with a
changelog/roadmap note + handoff command. Never leave INDEX /
features-index lying after a path change.

## Checklist

```
- [ ] INDEX → handoff (repair if needed); stamp lag → nudge /shipjaw-upgrade
- [ ] Drift check on touched area; resolve before coding
- [ ] Read the code you'll change; reuse existing types/helpers
- [ ] Non-trivial → built-in challenge (tier first), recorded in phase
- [ ] Implement per binding defaults 2–5 (journey-first, tests with code)
- [ ] Docs BEFORE the gate: features-index.md row + product/feature-<slug>.md
      (new feature: from ../shipjaw-build/templates/product-feature.md)
- [ ] ../shipjaw-build/scripts/run-gate.sh <root> [--with-e2e] — also hard-fails on a
      feature module missing from features-index.md: fix the docs, never
      bypass the gate. 2nd fail → gate-failure-modes.md, then ask human
- [ ] Overwrite documentation/handoff.md (../shipjaw-build/templates/handoff.md) with
      the next slash command
- [ ] Suggest /compact or a fresh chat; point at INDEX + handoff
```

Act; don't dump docs into chat.

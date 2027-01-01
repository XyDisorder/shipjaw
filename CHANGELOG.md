# skill-my-website changelog

## 2027-01-01

- **The dependency rule is now compiled into the scaffold ESLint config.**
  "`domain` never imports the other layers" was prose only, while the
  README promised compiled rules: lint stayed green on a Drizzle import in
  `domain/`. Two blocks in `templates/scaffold/eslint.config.mjs`
  (`shipjaw/domain-boundary`, `shipjaw/application-boundary`) use ESLint's
  built-in `no-restricted-imports` / `no-restricted-globals`, no new
  dependency. Tests are exempt; zod stays allowed in domain and Nest
  decorators in application, both common in real projects. Not caught:
  dynamic `import()`.
- `scripts/smoke-eslint-boundaries.sh` (new CI step) runs the real template
  on 13 forbidden and 9 allowed imports. Also run read-only on the real
  projects on disk: no false positives, and no existing violations either.
- Existing apps: `migration.md` says how to merge the blocks.
- Rejected: a dedicated rules engine (DSL/runtime), which would redo ESLint.

## 2026-12-05b

- **Fix: `npx skills add` silently skipped `shipjaw-ask` and
  `shipjaw-adopt`.** Found by actually running the install from GitHub
  after the 2026.12.05 release: both descriptions contained an unquoted
  `: ` ("Token-cheap: read…", "with Shipjaw: surveys…"), which strict
  YAML parsers reject. Claude Code's own loader tolerates it, so every
  existing check passed. Replaced with an em dash; `smoke-check.sh` now
  fails on an unquoted `: ` in any description.

## 2026-12-05

- **Claude Code plugin + marketplace packaging.** `.claude-plugin/plugin.json`
  (`"skills": "./.claude/skills/"`, same tree as before — nothing moved) and
  `.claude-plugin/marketplace.json` (`source: "./"`) make Shipjaw installable
  in one step: `/plugin install shipjaw --marketplace XyDisorder/shipjaw`.
  Triggered by a GitHub benchmark of the most-adopted skill packs
  (Superpowers, mattpocock/skills, Spec Kit, OpenSpec, BMAD, GSD, Agent OS):
  every one installs in one command; Shipjaw needed clone + `install.sh` +
  "keep the skills as siblings". Passes
  `claude plugin validate . --strict --profile directory`. Plugin skills are
  namespaced (`/shipjaw:shipjaw-ask`); `install.sh` stays for Cursor and
  un-namespaced slashes. `smoke-check.sh` now fails if `plugin.json` /
  `marketplace.json` versions drift from `VERSION` (a set version pins
  plugin users until bumped).
- **SessionStart hook (plugin installs only)** — `hooks/session-start.sh`
  prints 3–4 factual lines only when the session opens in a Shipjaw project
  (`documentation/INDEX.md` + `knowledge-base/`): use shipjaw-ask, INDEX
  first, handoff next, and a one-time `/shipjaw:shipjaw-upgrade` mention if
  the project stamp is older than the installed VERSION. Silent elsewhere.
  Wires in what `AGENTS.md` previously only *asked* for in prose.
- **Full-set guard for `npx skills add`** — the skills.sh CLI discovers
  `.claude/skills/` and plugin manifests, but a partial install
  (`--skill shipjaw-ask` alone) breaks all 47 `../shipjaw-build/`
  references. The six dependent skills now say to stop and install the full
  set instead of improvising; asserted by `smoke-check.sh`.
- **First behavioural benchmark: `claude plugin eval`, with vs. without
  Shipjaw** (`evals/<case>/`, golden-todo copied in by a scaffold script).
  3 cases × 3 runs × 2 arms. Honest first result: unrelated request — skill
  never fires (good), always-on overhead ≈ +$0.007/session; bug ⇒
  regression test — with 3/3, without 2/3; **feature-plan continuation —
  with 1/3, without 3/3.** Root cause (read in the transcripts, not
  guessed): the "INDEX + 1–2 docs" budget made the agent skip the code it
  was about to change, so it reinvented the existing `TodoListFilter`
  constant the KB pointed at. Fixed in `shipjaw-ask`'s Code reads rule (the
  doc budget doesn't limit reading the code you'll change; check KB-mapped
  files + Grep before proposing new types). Re-run: with 2/3 (remaining
  fail: judge strictness on an otherwise complete plan), reuses the
  constant 3/3. Shipjaw runs take ~25% fewer turns but still cost ~20% more
  than baseline on a fixture this small — the "tokens kept low" claim is
  **not** demonstrated yet, and the README now says so.

- **`shipjaw-ask` deduplicated: ~4.5k → ~2.5k tokens on invoke** (its
  most-fired skill and the biggest cost line in `claude plugin details`).
  Binding defaults, Checklist and Workflow restated the same rules three
  times; merged into one context budget, one set of defaults (workflow's
  implementation rules folded in), one checklist. No rule dropped. Re-ran
  the benchmark: both continuation cases now 3/3 with and without;
  Shipjaw ~15–25% fewer turns, still ~15–30% more $ on golden-todo.

- **Real-repo benchmark + stale-handoff check.** Same with/without
  `claude plugin eval` setup on a snapshot (git archive — committed files
  only, no `.env*`) of a real private Shipjaw-adopted app, cases in the
  gitignored `evals-local/`. Orientation question ("where is this project
  at?"): Shipjaw ~$0.11 / 3–4 turns vs ~$0.31 / 7–8 — the first evidence
  the token-saving promise holds on a real-size repo. Plan task: comparable
  cost, both pass when they finish (Shipjaw 6/6; baseline 2/2 completed,
  4 aborted on timeouts/usage limit) — no quality difference shown.
  Found a real gap both arms fell into: the project's handoff still listed
  3 questions the owner had answered in `decisions.md` the same day.
  Fixed two ways: `hooks/session-start.sh` flags `decisions.md` committed
  after `handoff.md` (git-only; verified on the real repo), and
  `shipjaw-ask` says the handoff is a snapshot — check the newest
  decisions before treating its questions as open. Rule alone (snapshot
  has no git, so no hook): caught it 2 of 4 runs vs 0 of 6 baseline.

## 2026-10-07

- **Added `profiles/typescript-next/prod-readiness.md`** — an on-demand,
  stakes-tiered "is this app actually ready" checklist, triggered by
  real conference feedback the user brought back and asked to capitalize
  on. Real gap: prod concerns already existed scattered across
  `security.md`, `modern-extras.md`'s Deploy/Observability sections, and
  per-phase Acceptance criteria, but nothing answered "is this app ready"
  holistically once a project moves past its first phase into real
  deployed use — both current real Shipjaw projects (`tcg-collection`,
  `mtg-deck-optimizer`) already are. Three tiers (every deployed app /
  auth+data app / real-users-or-money app), each item checkable without
  ambiguity (no "feels solid" criteria); Tier 3 deliberately left as
  candidates only — not yet dogfooded on a real project, written when one
  actually needs it rather than speculatively. Explicitly **not** a
  mandatory gate — opt-in on deploy/launch intent, scaled to real stakes,
  same spirit as the 2026-09-09 challenge-tiering fix. Wired as an
  on-demand reference from `shipjaw-build/SKILL.md`, `shipjaw-ask/SKILL.md`'s
  context budget, and `modern-extras.md`'s Deploy section.
  Triaged the rest of the conference notes the same way RFC 0001 and the
  agnostic-profile roadmap were triaged: several points were already
  covered by existing Shipjaw mechanisms (progressive disclosure already
  answers the "pointers not copies" / context-bloat concern; `shipjaw-prompt`
  already answers "reformulate before designing"; `DECISIONS.md` already
  answers "legacy docs aren't the real doc, ADRs are"; the 2026-09-09
  challenge-tiering fix was independently corroborated by a talk calling
  out multi-agent review teams as slow) — recorded as validation, not
  rebuilt. A multi-team "golden source" architecture point was judged out
  of scope (Shipjaw targets solo/small personal projects, not
  multi-team orgs, same reasoning as the parked hosted-product idea).

## 2026-09-16

- **Real-dogfood catch (mtg-deck-optimizer, first real page load in a
  browser): the scaffold's CSP blocks `eval()`, which Turbopack/React need
  in dev mode.** `templates/scaffold/next.config.ts`'s `script-src 'self'
  'unsafe-inline'` (no `'unsafe-eval'`) throws a blocking console error —
  "eval() is not supported in this environment" — on every page in dev,
  even though `smoke-check.sh`, `run-gate.sh`'s e2e run, and even manually
  reading the e2e logs of a previous project (tcg-collection) all missed
  it: Playwright's own log line for this ("[browser] eval() is not
  supported...") reads like a harmless warning, not a page-blocking error,
  until actually opened in a real browser. Fixed: `script-src` now
  conditionally includes `'unsafe-eval'` only when
  `process.env.NODE_ENV === "development"` — production keeps the
  stricter policy unchanged. Applied to the shared scaffold template and
  backported to `tcg-collection` (both had the identical bug, unnoticed
  until now). **How to apply:** a dev-server log line and a real browser
  console error are not the same signal — this one hid in the former for
  two real projects until someone actually looked at the page.

## 2026-09-12

- **Added `DECISIONS.md`** — a short-form ADR log for this repo itself,
  in the same Context/Decision/Alternatives/Challenge/Status shape as
  the `decisions.md` template Shipjaw hands to every scaffolded app, one
  level up (decisions about Shipjaw, not about an app built with it).
  Real gap found: Shipjaw enforces ADR discipline on every project it
  scaffolds but had never practiced it on itself — several standing
  decisions (RFC 0001 treated as backlog not spec, no hosted product for
  non-devs, the 2026-09-07 profile split stopping at Phase 1, the
  Documentation Resolver gated on a real trigger, the 2026-09-09
  challenge-tiering fix, the "agentic OS" idea parked) existed only in
  session memory outside the repo — invisible to a fresh session or a
  contributor reading `CONTRIBUTING.md`, which directly contradicts
  Shipjaw's own principle 2 ("state lives in the repo, not the
  transcript"). Backfilled all of the above into `DECISIONS.md` from
  that memory, linked it from `README.md`'s doc-links line and added it
  as `CONTRIBUTING.md`'s new first checklist item (check it before
  re-litigating something already decided).

## 2026-09-09

- **Scaled the built-in challenge ritual to actual stakes** —
  `references/challenge-built-in.md`, `shipjaw-ask/SKILL.md`, and
  `skill-principles.md` principle 1. Real-dogfood catch (tcg-collection,
  same day): proposing a purely decorative 3D addition to a single-user
  personal tool (no auth, no persisted data, no other users) triggered
  the full 5-axis subagent challenge pass and a wall of output before any
  code existed — the same ceremony a production auth/payment change would
  get. The trigger list (`ADR or stack fork`, `primary UI`) fires on
  shape, not on actual risk. Added a second, lighter tier: a one-paragraph
  self-check (biggest real risk + how it's handled, no subagent, no axis
  table) for changes that are single-user, purely additive, reversible,
  and presentation-only; kept the full pass mandatory for anything
  touching auth, money, persisted/shared data, multi-user/authz, an
  irreversible action, or that removes/contradicts an existing documented
  decision. When unsure which tier applies, the full pass stays the
  default — this adds a faster path for clear-cut low-stakes work, it
  doesn't lower the bar for everything else.

## 2026-09-07

- **New Core principle 19 — don't trust cached API shape past the exact
  installed version — plus 3 real version-drift fixes to the
  TypeScript/Next scaffold templates that motivated it**, found across
  earlier sessions but left undocumented until now: ESLint 9 flat-config
  `projectService` needing `{ allowDefaultProject: [...] }` instead of
  `true` once a plain-JS config file needs type-aware linting;
  `next.config.ts` needing `allowedDevOrigins: ["127.0.0.1", "localhost"]`
  once the dedicated Playwright e2e port hits the dev server
  cross-origin; `exactOptionalPropertyTypes` rejecting an explicit
  `workers: undefined` in `playwright.config.ts` (omit the key instead)
  and a `pnpm <script> -- --port N` double-dash sometimes reaching Next's
  CLI as a positional arg instead of a flag (call `pnpm exec next
  dev/start --port N` directly). All three are the same failure shape —
  a framework's actual current-version behavior differs from what a
  chat model would recall by default — so `skill-principles.md` now
  states the discipline explicitly instead of leaving each catch as a
  one-off template patch with no durable rule behind it.
- **Phase 1 of the agnostic-core roadmap: split `shipjaw-build`'s
  TypeScript/Next-specific rules into a technology profile.** Classified
  every `shipjaw-build` reference file as either stack-agnostic Core
  (`skill-principles.md`, `discovery-questions.md`, `security.md`,
  `gate-failure-modes.md`, `design-constraints.md`, `doc-structure.md`,
  `workflow.md`, `migration.md`, `regression-and-business-rules.md`) or
  fully TypeScript/Next/Nest-specific implementation, and moved the
  latter — `tech-choices.md`, `stack-shape.md`, `code-standards.md`,
  `testing-and-ci.md`, `monorepo-and-nestjs.md`, `project-structure.md`,
  `modern-extras.md` — into a new `profiles/typescript-next/` folder
  (see its `README.md`), Shipjaw's first (and so far only) technology
  profile. Content unchanged — this is a structural move, not a rewrite,
  so it carries no behavior risk on its own.
  Updated every cross-reference across `shipjaw-adopt`, `shipjaw-ask`,
  `shipjaw-challenge`, `shipjaw-build`'s own `SKILL.md`/`workflow.md`/
  `discovery-questions.md`, and `scripts/smoke-check.sh`'s file-existence
  assertions (~10 files) to the new paths; verified with a repo-wide grep
  that zero stale `references/<moved-file>.md` mentions remain outside
  this changelog's own history, then a full green
  `./scripts/smoke-check.sh` (fixture + routing eval).
  This is Phase 1 of 9 from a roadmap sketch evaluating whether Shipjaw
  should generalize beyond TS/Next (see `profiles/README.md` "Adding a
  second profile") — deliberately stopping here: the later phases
  (technology discovery, a documentation-JIT-retrieval resolver, a
  stack-agnostic regression engine) need a real second dogfooded
  ecosystem to validate against, which doesn't exist yet. Doing them
  without one would mean generalizing Core from a single data point
  (Next.js) — exactly the premature-abstraction risk the roadmap itself
  flags for its own Phase 9.

## 2026-08-17

- **Added `install.sh`** — a one-command install (`git clone ... && cd
  shipjaw && ./install.sh`) replacing the 20-line copy-paste symlink block
  as the primary path in the README (kept as a `<details>` fallback).
  Idempotent, non-destructive: verified with three real runs in an
  isolated fake `$HOME` — fresh install (14/14 linked), re-run
  (0 linked / 14 already up to date, no errors), and a pre-existing
  non-symlink file at a target path (left untouched, warned instead of
  overwritten). Motivated by launch-prep: a 20-line block to copy before
  even trying the tool is real friction for a first-time reader coming
  from a Reddit/HN link.
- **Disabled the `Co-Authored-By: Claude` commit trailer for this repo**
  (`.claude/settings.json`, `attribution.commit`/`pr` set to `""`) — it was
  showing up as a second GitHub-recognized author on every commit now that
  the repo is public. Applies to future commits only; existing history is
  unchanged (rewriting it would mean a force-push on an already-public
  repo, not done without a separate explicit decision).

## 2026-08-16

- **Public-launch prep: anonymized real-project references throughout this
  file.** Every entry naming a real dogfooded project (one of which is a
  real wedding site) now uses a neutral label (`project-a`…`project-d`,
  consistently per project) instead of its real name — the lesson/evidence
  stays, the identifying name doesn't. Checked first that no secrets,
  emails, or `.env` files were ever committed anywhere in history (clean);
  this was the one real privacy gap found before considering the repo for
  public visibility.
- **Added a real demo GIF** (`assets/demo.gif`, generated from
  `assets/demo.tape` via `vhs` — regenerate with `vhs assets/demo.tape`
  from repo root): a terminal walkthrough of `fixtures/golden-todo/` (the
  structural test fixture, kept honest by `smoke-fixture.sh`, not staged
  content) — file tree, `documentation/INDEX.md`, then the fixture's own
  gate passing. Embedded at the top of the README, above "The problem."
- **Added `CONTRIBUTING.md`**, and set the GitHub repo's description +
  topics (`claude-code`, `cursor`, `ai-agents`, `developer-tools`,
  `agents-md`, `nextjs`, `typescript`) + enabled Discussions — all ahead of
  making the repo public.

## 2026-08-11b

- **Automated tagging/releases — the manual process didn't survive one
  session.** The `v2026.08.08` tag/release (added earlier this cycle) was
  already 3 commits and 2 VERSION bumps stale by the time this was
  checked — same "mechanism exists, nothing keeps it current" pattern as
  every other catch this cycle. Added a `release` job to
  `.github/workflows/smoke.yml`: runs after `smoke-check` passes on every
  push to `main`, and if `.claude/skills/shipjaw-build/VERSION` names a tag
  that doesn't exist yet, creates it (annotated) and publishes a GitHub
  release via `gh release create --generate-notes`. Gated on the same
  green build as everything else — never tags a broken state. Needs the
  repo's default `GITHUB_TOKEN` to have `contents: write` for this job,
  which the explicit `permissions:` block in the workflow requests
  regardless of the repo-wide default (currently "read") — flagging this
  in case the first automated release run needs that confirmed on the
  GitHub side.

## 2026-08-11

- **Fifteenth real-dogfood catch: the v1 scope trim gate (2026-08-09) wasn't
  enough on its own — Core action and Success criteria can re-lock the exact
  scope it cuts.** Auditing `project-d`'s real `decisions.md` for why
  `shipjaw-build`'s built-in challenger (`challenge-built-in.md`, which
  explicitly must challenge "phase scope / *User can…* / Out of v1") didn't
  catch the bloated v1 found in the prior catch: it actually **did** —
  the phase-1 challenger proposed deferring the onboarding/skill-placement
  quiz out of v1 — but was **overridden**, because the source prompt's own
  Success criteria #1 had already chained "sign up → onboarding quiz →
  submit → review" into one end-to-end bullet, and Core action already said
  the review was "tailored to skill level." The trim gate only checks v1
  scope bullets; it had no way to touch scope smuggled in one layer up.
  Fixed: `prompt-craft.md`'s Core action rule now forbids
  personalization/adaptation qualifiers (describe the mechanical action
  only), Success criteria now forbids chaining more than one feature into a
  single end-to-end checkbox, and the trim gate (renamed "Scope trim gate")
  now checks all three — Core action, v1 scope, Success criteria — in that
  order, since each can re-lock what the next one tries to cut. Dry-run
  verification: applying the new gate to project-d's original wording
  strips exactly the clauses that let the challenger's already-correct
  proposal get overridden. `smoke-check.sh` asserts both new guards are
  present, not just the original v1-scope gate.

- **Fourteenth real-dogfood catch: `shipjaw-prompt` states the ruthless-MVP
  rule but never enforced it, and two real outputs prove it.** User feedback
  ("the prompt skill doesn't create good prompts") led to reading the actual
  `source-prompt.md` outputs on two real projects. Both violate
  `prompt-craft.md`'s own anti-pattern list ("'v1 scope' that is really a
  roadmap"): `project-c`'s v1 bundles a lesson path, two exercise types,
  gamification (badges/streaks/XP), a cheat-sheet page, and a landing page
  around one core exercise-and-feedback loop; `project-d`'s v1 is worse
  — six separate systems (skill-placement quiz, hand-submission form, the AI
  review itself, an adaptive lesson-recommendation engine, a gamified
  dashboard, and a full poker knowledge-base content system) stacked as
  "v1". Strongest evidence it's a process gap, not a one-off: the
  project-d prompt contains an ad-hoc "Suggested v1 scope note" section
  — not one of `prompt-craft.md`'s 10 required headings — where the
  generating agent admits the true MVP is much smaller, but appends it as a
  hedge instead of actually trimming before persisting. Root cause:
  `discovery-questions.md` offers "a smaller MVP subset" as one of three
  scope options with nothing forcing it, and no step in the workflow ever
  re-checks a drafted v1 scope against the one core action before writing
  the file. Fixed: added a mandatory "v1 scope trim gate" to
  `prompt-craft.md` (for every v1 bullet: does the core action literally
  break without it? if not, cut to Out of v1) and wired it into
  `shipjaw-prompt/SKILL.md`'s checklist and workflow step 3. Dry-run
  verification: applying the new gate to `project-d`'s existing bullets
  by hand converges on almost exactly what its own hedge note already called
  the "true MVP" — the gate now produces that result directly instead of
  leaving it as an afterthought. `smoke-check.sh` asserts the gate is wired
  in both files, not just that the ruthless-MVP rule is stated somewhere.

- **Thirteenth real-dogfood-style catch: `changelog-since-stamp.sh` told an
  in-progress `/shipjaw-upgrade` run to recommend itself.** Prompted by the
  user asking "shouldn't upgrade just add the stamp if there's no doc yet,"
  reproduced with a project that has `documentation/knowledge-base/` but no
  `scaffolded-with` line yet (legacy/partial docs): the script printed "No
  scaffolded-with stamp found... Recommend: /shipjaw-upgrade then re-run
  this script" — but this script is only ever invoked from *inside*
  `/shipjaw-upgrade` itself (`shipjaw-upgrade/SKILL.md` step 1), so the
  message told the agent to run the very skill already running. The
  underlying mechanism was already correct — `stamp-provenance.sh` (step 3
  of the same workflow) already knows how to add a missing `scaffolded-with`
  line — only the step-1 diagnostic message was wrong. Fixed by replacing
  the circular recommendation with a description of the pre-version-stamp
  state (`migration.md` era table already covers it), which reads correctly
  both from `/shipjaw-upgrade` and from `shipjaw-ask`'s stamp-lag nudge (the
  script's other call site). New `smoke-check.sh` regression test: a project
  with `knowledge-base/` but no stamp must not get the old self-referential
  message.

- **Added LICENSE (MIT).** The README already reads as public-distribution
  material (install-via-`git clone` instructions, a positioning table vs
  Cursor Rules/`AGENTS.md`/Copilot instructions) but the repo had no license
  file — legally "all rights reserved" by default despite the public
  install instructions. Added MIT (permissive default, matches the "layers
  on top, doesn't replace your files" positioning already in the README)
  and linked it from a new `## License` section. Not dogfooded — a legal
  default, not a behavior change; open to revisiting if a different license
  is actually wanted.

- **Added CI.** `smoke-check.sh` (which already chains `smoke-fixture.sh` and
  `eval-skill-routing.sh`) ran manually before every commit but nothing
  enforced it — a push could ship a broken skill undetected. Added
  `.github/workflows/smoke.yml`: runs the existing suite on every push/PR to
  `main`. No `npm install` step needed — the golden fixture's
  typecheck/lint/test/e2e scripts are echo stubs (structural checks only),
  and `rg` has a `grep` fallback already in `smoke-check.sh`, so the runner's
  stock toolchain (bash/git/node) is enough. `eval-skill-routing-llm.sh`
  deliberately stays out of CI — it costs a real `claude -p` API call and is
  documented as a pre-release check, not a per-commit one.

- **Reference-size self-audit: two `SKILL.md` files pointed at
  `skill-principles.md` without the "on conflict only" qualifier used
  everywhere else.** Following up on the token-cost investigation above, audited
  every skill's reference-file pointers for anything that reads as
  unconditional. `shipjaw-build`, `shipjaw-ask`, and `shipjaw-prompt` all
  explicitly gate `skill-principles.md` (149 lines) behind "open only on
  conflict"; `shipjaw-upgrade/SKILL.md` and `shipjaw/SKILL.md` stated the same
  pointer bare, with `shipjaw-upgrade` additionally listing it right next to
  `migration.md`/`VERSION`, both of which genuinely are read unconditionally
  in that workflow — making the unqualified phrasing read as a same-tier
  mandatory load. Fixed by adding "(on conflict only)" to both, matching the
  established pattern. No behavior change confirmed needed beyond wording;
  `smoke-check.sh` and `smoke-fixture.sh` stay green since neither script
  parses this prose.

- **Twelfth real-dogfood catch: the session-size `/compact` budget never
  reached real projects, and a real `/usage` report proved it.** A pasted
  session report for a `shipjaw-build` run on `project-a` ($4.26,
  108.2k output tokens, 5.3M cache read vs only 199.7k cache write — a ~26x
  resend ratio) showed the session never checkpointed. Root cause, found by
  tracing where the "session-size budget" instruction (added in a prior
  session) actually lives: only in `shipjaw-ask/SKILL.md` /
  `skill-principles.md`, loaded solely when Claude Code explicitly invokes
  `shipjaw-ask`. The **portable continuation contract** actually shipped
  into every real project — `AGENTS.md` + `.cursor/rules/shipjaw.mdc`, the
  only thing Cursor ever reads and Claude Code's own fallback — never
  mentioned it. Compounding bug: `copy-continuation-contract.sh` was
  skip-if-exists only, so `/shipjaw-upgrade`'s own checklist promise
  ("refresh AGENTS/rule if missing/stale") silently no-op'd on every
  already-scaffolded project — the reminder could never have propagated even
  via upgrade. Fixed: added the session-budget line to both
  `templates/scaffold/AGENTS.md` and `shipjaw.cursor-rule.mdc`; added a
  `--refresh` flag to `copy-continuation-contract.sh` (force-overwrite,
  opt-in) and wired `shipjaw-upgrade` to pass it — verified with a new
  `smoke-check.sh` assertion and a real `--refresh` run against
  `project-a` (clean, minimal diff, only the intended lines added).
  Separately, `shipjaw-build` itself only ever suggested `/compact` at the
  very end of a build — never mid-build before the phase-implementation gate
  loop, the most context-heavy part and the likely direct cause of the
  measured session. Added a checkpoint in `workflow.md` (after scaffold+kit,
  before phase-01) and mirrored it in `shipjaw-build/SKILL.md`'s checklist.

## 2026-07-31

- **Eleventh real-dogfood catch: the mirror-image of the RLS
  client-context lesson — auditing can false-positive a route that's
  already RLS-protected.** Continuing the `project-b` `auth.getUser()`
  route audit (the last ~20-route slice, 2026-07-29f), two routes
  (`interview-notes/route.ts` GET, `interview-notes/[noteId]/route.ts`
  PUT) looked exactly like the shape of already-fixed IDOR bugs from the
  same audit theme: no app-level `user.id` comparison in the route code.
  Reading the actual migration SQL first (per this repo's own
  "verify, don't assume" discipline) found `interview_notes` has RLS
  enabled with an equivalent ownership policy, and the route's Supabase
  client is the real session client (not admin) — so a cross-account
  request already 404s at the DB layer; there was nothing to fix.
  `project-structure.md`'s "Infra client context" section only covered
  the opposite direction (RLS silently no-oping for a session-*less*
  caller, 2026-07-28) — it had no guidance for the audit-time mistake of
  flagging an already-RLS-protected route as a bug. Added a new
  "mirror-image mistake" block to the same section: before flagging a
  missing app-level ownership check, verify the table's RLS policy and
  the route's client, and document a verified non-finding explicitly so
  a future audit pass doesn't re-derive the same investigation from
  scratch. `smoke-check.sh` now asserts this block exists.

## 2026-07-28

- **Tenth real-dogfood catch: RLS-protected Supabase writes silently
  no-op for session-less callers (webhooks, cron), and this bit the same
  project twice in one session.** While extracting `checkout/webhook`'s
  `packId` branch on `project-b` (phase-01 slice 3), found
  `updateLetterPackPaymentStatus` used the session-based Supabase client
  unconditionally — `letter_packs`' RLS policy requires `auth.uid() =
  user_id` for UPDATE, and a webhook has no session, so the write
  silently matched zero rows while still reporting `{success: true}`.
  Fixed with an optional trailing `client` param (default unchanged for
  the function's other, genuinely-authenticated caller). Then, extracting
  the `cv` branch (slice 4), the **identical bug** turned up in
  `updateCvPaymentStatus` — same file family, same shape — initially
  assumed fine by analogy to the first fix rather than re-verified.
  `project-structure.md`'s Ports/Composition section had no guidance
  about this at all. Added a new "Infra client context (RLS-aware
  backends: Supabase, etc.)" section: check every real caller's auth
  context before wiring a Supabase-backed function into a port, pass an
  admin/service-role client explicitly for session-less callers (never
  switch the function to always use it — that would bypass RLS for
  callers that legitimately have a session), and — the second-instance
  lesson — don't assume a sibling function with the same shape already
  got this right; verify each one. `smoke-check.sh` now asserts this
  section exists (and initially caught its own line-wrap bug: a markdown
  line break split "admin / service-role client" across two lines,
  breaking a naive single-line grep — the assertion was adjusted to match
  a substring that survives the wrap, not the source reworded to avoid
  the wrap).

## 2026-07-27b

- **Eighth and ninth real-dogfood catches, found by actually executing a
  P0 converge-arch slice on `project-b` (not just proposing one).**
  1. Reading the real code before implementing caught the previous
     entry's own audit error: `admin/add-credits` had matched the
     `supabase.` grep because its business logic is entirely commented
     out (dead code, 403-only) — not because it's live. A grep-based
     audit can't tell commented code from live code; corrected in
     `project-b`'s docs, noted here so future audits stay skeptical of
     their own grep hits.
  2. `technical-plan-phase.md` has a `## Challenge` section template with
     the exact `**Verdict:** proceed | revise-then-proceed | defer |
     split-phase` line `validate-docs.sh` checks for —
     `technical-plan-converge-arch.md` (the template actually used for
     converge phases, which are P0-by-definition since they target
     money/authz paths) had no such section at all. Freehanded the
     Challenge section on `project-b`'s phase file, got the format wrong
     on the first attempt (no `**Verdict:**` line), and only found the
     right shape by reading `validate-docs.sh`'s source — exactly the
     "mechanism exists but isn't where you need it" pattern from
     2026-07-23i. Fixed: added the same Challenge block to
     `technical-plan-converge-arch.md`.
  3. `run-gate.sh` stops at the first non-zero package.json script
     (`set -euo pipefail`) with no way to distinguish "this session
     introduced a lint error" from "the codebase already had 166."
     Discovered only by actually running the gate on `project-b` after
     the P0 slice was done — `pnpm lint` failed with 166 pre-existing
     errors unrelated to the change, `tsc --noEmit` was clean. Fixed:
     `survey-adopt-state.sh` now runs `typecheck`/`lint` (if scripted) as
     a **gate baseline** check during adopt itself — read-only in effect
     (no `--fix`, no writes) but does execute project scripts, unlike the
     rest of that survey. `shipjaw-adopt/SKILL.md` now instructs recording
     a pre-existing baseline failure in `architecture.md` as its own line,
     not a P0/P1 architecture row, so it's never mistaken for a
     regression later.
  Both template/script fixes covered by new `smoke-check.sh` assertions
  (Challenge section present with a real Verdict line; gate-baseline
  check wired and running clean against the golden fixture).

## 2026-07-27

- **Seventh real-dogfood catch (on `project-b`, a third real project, and
  the first full `shipjaw-adopt` run on a large pre-existing app — 50 API
  routes, no prior Shipjaw KB): a target repo's own `.gitignore` can
  blanket-ignore `.cursor/`, silently swallowing `.cursor/rules/shipjaw.mdc`
  from git.** `copy-continuation-contract.sh` "wrote" the file
  successfully, but it would never reach a clone or CI — exactly the
  "gitignored docs → amnesiac clones" failure this project's README
  claims to prevent, now reproduced on its own contract file. Found
  because `project-b`'s `.gitignore` has a plain `.cursor` entry under
  an "ide" section (meant for local editor state, not the shared rule).
  Fixed two ways:
  1. `copy-continuation-contract.sh` now runs `git check-ignore` on
     `AGENTS.md` and `.cursor/rules/shipjaw.mdc` after writing them and
     prints a WARN with the exact unignore pattern needed
     (`!.cursor/rules/` + `!.cursor/rules/shipjaw.mdc`) if either is
     gitignored. Does **not** auto-edit the target's `.gitignore` — the
     right exception is project-specific and a script has no basis to
     guess it safely.
  2. Fixed it for real in `project-b`: `.gitignore`'s `.cursor` entry
     became `.cursor/*` + explicit `!.cursor/rules/` +
     `!.cursor/rules/shipjaw.mdc` — confirmed via `git check-ignore`
     that the rule file is trackable while the rest of `.cursor/`
     (local settings) stays ignored. Note for future adopts: a bare
     `!nested/file` negation under an excluded parent does **not** work
     in git (parent directories must be explicitly unignored too,
     documented and tested the hard way here) — `.cursor/*` +
     `!.cursor/rules/` + `!.cursor/rules/shipjaw.mdc` is the pattern
     that actually works.
  Regression test added to `smoke-check.sh`: a temp git repo with a
  blanket `.cursor/*` ignore asserts the WARN fires, then asserts it goes
  silent once the documented unignore pattern is added.
- **Also on `project-b`: `validate-docs-drift.sh`'s `$DOC/` fallback
  (2026-07-26 fix) verified on a third real project** — 18/18 path refs in
  `features-index.md` and 41/41 in `api-reference.md` resolved cleanly,
  no regression from the prior day's fix.
- Full architecture-practice audit run (read-only) against a real,
  revenue-model app for the first time (dev-only so far, not yet in
  production — corrected same day, see below): 35 of 50 API routes call
  Supabase directly with no port/composition root, including the
  Stripe/credits money-moving routes — the highest-stakes real-world case
  this audit has hit so far. `documentation/` + a scoped
  `technical-plan/phase-01-converge-clean-arch.md` (plan only, not
  executed) were written into `project-b`; no product code changed.

## 2026-07-26

- **Sixth real-dogfood catch (on `timzio`, a second real project beyond
  `project-a`): `validate-docs-drift.sh`'s path-reference check
  never resolved paths relative to `documentation/` — only relative to the
  repo root or `root/src/`.** The check's own `features-index.md` template
  (`templates/knowledge-base/features-index.md`) instructs a "Product doc"
  column with entries like `product/feature-<slug>.md` — paths that only
  exist under `documentation/`. Running the script against `timzio`
  produced 7 WARNs, one for every single row in its features-index.md,
  none of them real drift: `product/design-brief.md`,
  `product/features/freshness-dial.md`, etc. all existed on disk. This
  wasn't the already-known abbreviation/route-group false-positive class —
  it was a straight gap in the resolution logic that the golden fixture
  never exercised, because its own `features-index.md` lacked a "Product
  doc" column (unlike the real template). Fixed: added a third resolution
  fallback, `$DOC/<path>`, after root and `root/src/`. Also brought the
  golden fixture's `features-index.md` in line with its own template (adds
  the "Product doc" column, referencing the already-present
  `product/feature-create-todo.md` / `product/feature-list-todos.md`) so
  `smoke-fixture.sh` now actually exercises this resolution path — it
  would have caught this bug before it ever reached a real project.
  Verified: `smoke-check.sh` still green, and a second run of
  `validate-docs-drift.sh` against `timzio` shows all 14 path refs in its
  `features-index.md` resolving cleanly, zero false positives. **How this
  was found:** not a synthetic repro — asked to test against `timzio`
  specifically, which is exactly the "run it against a real project on
  disk" practice from the `project-a` triage; a second real
  project surfaced a bug the first one's docs never happened to trigger.

## 2026-07-23k

- **Proactive `/compact` reminder — not just at clean task end.** A real
  session (`project-a`) burned most of its usage at >150k
  context; the only existing reminder was step 9's "suggest /compact",
  reached only at a clean end that an exploratory debugging session may
  never hit. Added a session-size budget (`skill-principles.md` 7,
  inlined into `shipjaw-ask`'s binding defaults since ask never preloads
  principles): a non-gate runtime bug chased past ~6 file reads, or a
  request needing more than one phase, should each get an early
  `/compact` suggestion — before continuing, not after finishing. No tool
  lets an agent trigger `/compact` itself; saying it early enough is the
  only lever available. `gate-failure-modes.md` also reminds at the point
  it's already opened (2nd gate failure). **Caveat, stated plainly: this
  is prose guidance, not a script — unlike today's other fixes, there's no
  way to dogfood-test that an agent actually follows it under pressure.**

## 2026-07-23j

- **`product/features/<slug>.md` was documented but never actually
  instructed — and the convention itself was wrong.** Asked "is that file
  still always written?" — checked: `doc-structure.md` specified a
  `features/` subfolder, with a template ready
  (`templates/product-feature.md`), but `workflow.md`'s actual steps never
  told the agent to create one. Proof: the golden fixture had zero
  product/features files despite 2 shipped features. Initially kept the
  subfolder convention for consistency with `product/business-rules/` — but
  while implementing, the real `project-a`'s own agent
  independently converged on a **flat** naming
  (`product/feature-<slug>.md`, no subfolder) and committed to it as an
  ongoing practice, unprompted. Live evidence beats the abstract
  consistency argument: switched to flat naming everywhere (it also
  self-groups alphabetically via the shared `feature-` prefix, so the
  subfolder's main benefit was never actually needed). Fixed the real gap:
  `workflow.md`, `shipjaw-build/SKILL.md`, and `shipjaw-ask/SKILL.md` now
  explicitly instruct writing `product/feature-<slug>.md` in the same
  "before the gate" step as the `features-index.md` flip. Dogfooded: golden
  fixture now has `product/feature-create-todo.md` and
  `feature-list-todos.md` (`templates/product-feature.md` shape),
  `smoke-fixture.sh` checks for both, `INDEX.md` template and fixture both
  updated.

## 2026-07-23i

- **Closed the loop: the feature-module doc check now runs inside the
  already-mandatory `run-gate.sh`, not as a skippable "optional" step at
  session end.** Asked directly "does the doc actually update better now"
  — answer was no: the hard-fail check from 2026-07-23g only ran at
  session *start* (catching old drift) and was explicitly optional at
  session *end* (exactly where the original incident happened). Fixed by
  calling `validate-docs-drift.sh` from inside `run-gate.sh` itself, so a
  new feature module undocumented in `features-index.md` now fails the
  gate the same run that would otherwise go green. Found and fixed a
  second issue this surfaced: `shipjaw-build`/`shipjaw-ask` ran the gate
  *before* the KB-update step, which would have made every legitimate
  first-time feature fail its own gate — reordered both workflows so
  `features-index.md` is updated before the gate, not after. Tested: golden
  fixture still passes; a synthetic new module now fails the whole
  `run-gate.sh` run (previously only `validate-docs-drift.sh` alone would
  have failed).

## 2026-07-23h

- **VERSION was never bumped across today's 7 changelog entries (a-g) —
  caught via a real project running `/shipjaw-upgrade` and being told "you
  are already current."** `changelog-since-stamp.sh` compares a project's
  stamp against `shipjaw-build/VERSION`; since VERSION was still
  `2026.07.22w`, every real project would have silently missed all of
  today's changes, including the migration-gate fix motivated by this
  exact real project's incident. Bumped VERSION — twice: the first bump
  to `2026.07.23g` was itself already stale by the time this very entry
  was written, since adding it moved the CHANGELOG header again; landed on
  `2026.07.23h` to match. Added a `smoke-check.sh` assertion that VERSION
  always matches the latest CHANGELOG.md header — tested that it correctly
  fails when they diverge — so this specific mistake can't happen silently
  again.

## 2026-07-23g

- **Feature-module check, hard fail this time — validated against a real
  project first.** Following up on 2026-07-23f (where the path-reference
  check turned out too ambiguous to gate on): a top-level folder name
  under `src/modules/`, `src/features/`, or `features/` is a short,
  distinctive word — far less prone to the abbreviation/route-group issues
  that forced the path check to stay informational. Tested against
  `project-a` (the real project from the incident, now fixed on
  its own): 0 false positives across all 8 real feature modules. Tested
  against a synthetic new module folder: correctly fails. This is the
  check that would have actually caught the original incident (a shipped
  `seating` module absent from `features-index.md`). `validate-docs-drift.sh`
  now mixes severities on purpose: checks #1-3 informational, #4 hard fail.

## 2026-07-23f

- **Correction after real-project verification, not just synthetic tests.**
  Ran `validate-docs-drift.sh` against an actual in-progress project
  (not the golden fixture) before committing anything from this week's
  work. Findings and fixes:
  - The dangling-path check produced real false positives on organically
    written docs: abbreviated paths (dropped `shared/` segment, dropped
    Next.js route-group folders like `(protected)`), extension omission,
    and a path mentioned only as a negative/comparison example. Fixed
    what's fixable (fallback resolution under `src/`, skip ellipsis
    abbreviations, skip extensionless `api/...` route shorthand) but real
    noise remained. **Downgraded the whole check from hard-fail to
    informational-only** — a false-positive gate teaches people to ignore
    gates, which is the exact failure mode this project exists to prevent.
  - `MIGRATION_DIRS` in the pending-migration check previously included
    two directories I invented without basis (`migrations`,
    `src/server/infrastructure/migrations`). Trimmed to verified tool
    defaults only: `drizzle` (confirmed against the real project's
    `drizzle.config.ts`), `prisma/migrations`, `supabase/migrations`.
  - Reverted gap #3 (`glossary.md` / `tech-debt.md` / `risks.md`
    templates, 2026-07-23e below) entirely: zero real usage, purely
    speculative, and this session's own lesson is that unvalidated
    process additions don't survive contact with a real project. Deferred
    back to backlog — revisit only if a real project actually needs one.
  - `run-gate.sh`'s `db:migrate` step and the pending-migration WARN logic
    held up: the real project's `package.json` has `"db:migrate":
    "drizzle-kit migrate"` and its migrations live at `./drizzle` (from
    `drizzle.config.ts`'s `out`), matching what was assumed. Kept as-is.

## 2026-07-23e

- **On-demand KB files (gap #3):** `glossary.md` / `tech-debt.md` /
  `risks.md` templates added — created only when actually needed (same
  tiering logic as `product/business-rules/`), not scaffolded by default.
  Documented in `doc-structure.md`, optional rows noted in the `INDEX.md`
  template. `tech-debt.md` and `risks.md` are also checked by
  `validate-docs-drift.sh` when present; `glossary.md` is excluded (term
  definitions, not path references).

## 2026-07-23d

- **Positioning (gap #2):** README now states what Shipjaw actually is —
  "a methodology encoded as skills," not a framework/OS/platform — and
  compares against the real analogues (Cursor Rules, `AGENTS.md`, Copilot
  custom instructions) instead of unrelated product tools. Shipjaw writes
  `AGENTS.md` + `.cursor/rules/shipjaw.mdc` as output rather than competing
  with them.

## 2026-07-23c

- **Real-dogfood fix (gap #4):** a live project's `/shipjaw-ask` run shipped
  a Drizzle migration + feature code without applying the migration locally
  and without updating `features-index.md` — the gate stayed green because
  `run-gate.sh` had no notion of pending migrations, and the
  code-ahead-of-docs direction of drift was manual-only. Two fixes:
  `run-gate.sh` now runs a `db:migrate` script (if present) before tests, so
  an unapplied migration fails the gate instead of shipping silently.
  `validate-docs-drift.sh` gained a third check — migration files changed
  since `features-index.md`'s last update — warning to verify apply +
  documentation. New `db:migrate` convention documented in
  `tech-choices.md`; new triage row in `gate-failure-modes.md`.

## 2026-07-23b

- **KB drift detection:** `validate-docs-drift.sh` closes the gap between
  "the KB describes reality" (stated in `doc-structure.md`) and actually
  verifying it. Two checks: dangling path references in
  architecture/domain-model/api-reference/features-index/BR-*.md (hard
  fail — doc points at a file that no longer exists) and staleness vs git
  history (soft warn — code changed under src/app/packages since a KB
  file's last commit). Wired into build, adopt, upgrade, and ask's Drift
  protocol; dogfooded against `fixtures/golden-todo` in `smoke-fixture.sh`;
  checked for presence in `smoke-check.sh`.

## 2026-07-23a

- **LLM routing eval:** `eval-skill-routing-llm.sh` calls a real model
  (`claude -p`, haiku by default) with the skill catalog + a paraphrased
  `prompt` per case (added to `evals/routing-cases.yml`) that avoids the
  literal trigger words — tests semantic routing, not substring matching.
  Kept separate from the static eval: slower, costs a real call, run
  pre-release rather than per-commit.

## 2026-07-22w

- README: “Keeping an existing project current” (upgrade delta +
  Challenge `validate-docs` guard).

## 2026-07-22v

- **Diff-aware upgrade:** `changelog-since-stamp.sh` shows skill CHANGELOG
  since the project’s `scaffolded-with` stamp; wired into `/shipjaw-upgrade`
  + ask stamp-lag nudge.
- **`validate-docs` Challenge guard:** `in-progress` phases must have a
  filled Challenge section (todo/draft → WARN only).

## 2026-07-22u

- Challenge is **built-in** for plans/choices in ask/build (prefer a
  second agent) — `/shipjaw-challenge` is the optional full report ritual,
  not the only gate. New `challenge-built-in.md`.

## 2026-07-22t

- Smoke: frontmatter + FR discovery loops cover all **7** skills
  (including `shipjaw-challenge` / `contester`).

## 2026-07-22s

- **`shipjaw-challenge`**: real proposer vs challenger split (prefer a
  separate subagent) on phase/ADR plans before non-trivial implement.
  Challenge report template + phase Challenge section; wired into ask,
  build workflow, entrypoint, principles, eval, and smoke.

## 2026-07-22r

- Complete high-ROI skill loop: **gate-failure-modes** (open on 2nd gate
  fail), **drift protocol** in shipjaw-ask, **design-constraints** (anti
  AI-slop), and new **`shipjaw-upgrade`** skill for stamp/docs/contract
  refresh without product rewrite. Wired into entrypoint, principles,
  migration, eval routing, and smoke.

## 2026-07-22q

- Product-quality loop for the skills themselves: **golden fixture**
  (`fixtures/golden-todo` + `smoke-fixture.sh`), mandatory
  `documentation/handoff.md` (template + wired into prompt/build/adopt/ask),
  and static **skill routing eval** (`evals/routing-cases.yml` +
  `eval-skill-routing.sh`).

## 2026-07-22p

- `shipjaw-adopt` now runs a **read-only architecture practice audit**,
  records gaps in `architecture.md`, and **proposes** a converge-clean-arch
  phase (`technical-plan-converge-arch.md`) — execution stays opt-in via
  `shipjaw-ask`. Survey script emits arch practice signals.

## 2026-07-22o

- Architecture deepening: **ports** (one file each), **composition root**
  (`server/composition.ts`), **thin Server Actions/Route Handlers**, and
  an **error → HTTP/UI** mapping table — plus anti-barrel. Wired into
  project-structure, code-standards, build/ask, migration, Cursor rule.

## 2026-07-22n

- Explicit **types / constants / helpers placement** in clean arch
  (`project-structure.md` + `code-standards.md`): domain-owned types &
  `*.constants.ts`, zod in application/contracts, feature `lib/` for
  UI-only helpers, ban grab-bag `lib/utils.ts`. Wired into build/ask +
  migration.

## 2026-07-22m

- `shipjaw-adopt` now **surveys** existing docs/plans/phases before
  writing anything (`survey-adopt-state.sh`): NO_DOCS / PARTIAL_DOCS /
  FULL_SHIPJAW_KB routing, absorb foreign roadmaps into Shipjaw homes,
  required **where we are** status snapshot at handoff.

## 2026-07-22l

- Raise agent robustness + auto-discovery: richer bilingual descriptions
  (500–1024 chars, Use when + FR cues); scripts `init-docs-skeleton`,
  `validate-docs`, `run-gate` with feedback-loop wiring in build/adopt/ask
  checklists; smoke enforces description floor and executable scripts.

## 2026-07-22k

- Skill hygiene: `disable-model-invocation` on `/shipjaw` + `/shipjaw-build`;
  copiable checklists; richer third-person descriptions; `shipjaw-ask`
  inlines binding defaults (no principles preload); utility scripts
  `copy-continuation-contract.sh` + `stamp-provenance.sh`.

## 2026-07-22j

- New **`shipjaw-adopt`**: bring an existing TS/Next app under the
  Shipjaw contract (docs + AGENTS/Cursor rule + idempotent tooling gaps,
  no rewrite). Wired into entrypoint, principles, migration, build/ask
  anti-triggers, README, and install symlinks.

## 2026-07-22i

- Less slash friction on scaffolded apps: always copy `AGENTS.md` +
  `.cursor/rules/shipjaw.mdc` (continuation contract without requiring
  `/shipjaw-ask`); INDEX template banner; wider `shipjaw-ask` description;
  README “When to slash” table.

## 2026-07-22h

- Explicit **TU vs e2e edge-case matrices** in `testing-and-ci.md`
  (validation/authz/boundaries in unit; empty/form error/unauthorized
  golden-path companions in e2e; no duplicate coverage). Wired into phase
  + feature templates and `shipjaw-ask`.

## 2026-07-22g

- Principle **18 — Ship the core journey first**: *User can…* DoD on
  phases, journey-first feature template, ruthless single core action in
  `prompt-craft` / source-prompt; golden-path e2e before polish; stop on
  ambiguous product behavior after one question.

## 2026-07-22f

- Entrypoint **`/shipjaw`**: create a named project folder, switch into
  it, explain `shipjaw-prompt` → `shipjaw-build` → `shipjaw-ask`.
  Principle 1 updated; README install lists four skills.

## 2026-07-22e

- Three-skill pipeline: **`shipjaw-prompt`** (expression →
  `product/source-prompt.md`) → **`shipjaw-build`** (scaffold) →
  **`shipjaw-ask`** (continue). Principle 1 updated; README/install
  refreshed.

## 2026-07-22d

- Principle **17** (tiered regression / business-rule safety): always
  pre-change bullets, domain-owned invariants, bug⇒regression test, never
  weaken tests to green, characterization on fuzzy legacy; critical paths
  get slim `BR-XXX` docs.
- New `references/regression-and-business-rules.md` +
  `templates/business-rule.md`; wired into testing, technical-plan,
  doc-structure, INDEX, shipjaw-build / shipjaw-ask.
- Rebrand to **Shipjaw** (`shipjaw-build` / `shipjaw-ask`), new wordmark, README
  marketing copy updated.

## 2026-07-22b

- Dogfood fixes: docs vs `create-next-app` (temp-dir merge); data-layer
  native-install fallback (`node:sqlite`); Playwright e2e port **3005**;
  `force-dynamic` for local-DB routes; `turbopack.root` /
  `outputFileTracingRoot` in scaffold `next.config.ts`; CI build-before-e2e.
- `references/tech-choices.md` — prompt/discovery signal → stack/library
  decision tables (how the skill chooses tech from the product prompt).

## 2026-07-22

- Meta principles 9–16: dogfood/`smoke-check.sh`, migration.md,
  anti-triggers in descriptions, no framework-doc dumps, idempotent
  scaffold copy, narration budget, `VERSION` + `scaffolded-with` stamp,
  project owns conventions after bootstrap.
- Encoded operating principles 1–8 as binding skill behavior
  (`references/skill-principles.md`).
- Docs committed by default; Cursor + Claude dual install; host fallbacks.
- Token hygiene: rotations, slim SKILL bodies, Open-when, Grep/offset.
- Canonical Next-only tree + API surface matrix; scaffold kit; App Router
  security; modern-extras on demand; gate stop after 2 failures; INDEX
  repair; conditional contracts; Nest checklist.

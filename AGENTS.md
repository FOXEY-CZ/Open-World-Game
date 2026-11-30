# Greywater — mandatory development handoff

Repository: FOXEY-CZ/Open-World-Game. This is the durable source of truth for resuming development across conversations, agents and devices.

## Before doing ANY development (including "Pokračuj" / "Pokračujeme")

1. Read this file from the default branch and read the current main HEAD and its DEVELOPMENT_STATUS.md.
2. Enumerate ALL open pull requests (paginate if needed), including stacked changes. Inspect their head/base SHA, branch, dependency notes, latest commits and exact-head Android/Windows workflow results. Do not equate latest main with latest development; do not assume the highest PR number or version is canonical.
3. Compare commit ancestry and inspect the development log on the intended feature head. Identify the latest coherent development lineage, last verified baseline, unfinished work, conflicting/obsolete branches and failing or pending checks. Re-read current GitHub state rather than treating the snapshot below as permanently current.
4. Resume from the newest coherent head in the intended lineage. If checks failed, diagnose and repair them first. If a newer branch already implements a feature, do not implement it again from main or create a duplicate version. Preserve unrelated work and do not silently discard branches.
5. Check version uniqueness across main and active PRs before assigning a new version. Use a feature branch based on the verified intended SHA, not an assumed branch. Keep changes focused, preserve backward save compatibility, PC/Android controls and performance.
6. Merge only after required Windows and Android CI passes for the relevant head, ancestry is reconciled, and no known regression is left unresolved. Never report a test, APK, EXE, merge or device playtest as successful without evidence. A failed or pending build is not a verified release.
7. At the end of EACH development increment, update DEVELOPMENT_STATUS.md on the actual working branch with version, features, changed behavior, tests, limitations, dependencies and the precise next action. Update the handoff snapshot in this file on main when canonical lineage or blockers change; reconcile this doc-only change when merging branches. Include the current branch/PR/head SHA and verified vs pending CI in the user-facing report. If GitHub access fails, say so and do not pretend to have progressed.

## Handoff snapshot (2026-11-30 local)

This snapshot is a starting point, not a substitute for checking GitHub live.

- Last verified baseline: 0.6.12, head ff913ed3435c329fd7d38e7e7c38ccaf6310ea47, #241 merged at f5cf6d32a900c3008893775c0aeb7fa3c2ef2dbe. Windows 46413008340 and Android 46413008484 both passed on synthetic checkout 048408de7d7ca59897e7785708335fb67cbd5d3b; only AGENTS.md differs from candidate. Actual merged tree differs from candidate only in maintenance documentation. Both shrub assertions passed, 263 captures, race and smoke zero failures, Windows checksum/launch passed. Profile 46413008226 passed on exact head: nine comparator tests, 24 samples, 27.5–116 fewer draw calls; mixed FPS, not physical-device performance. Artifacts in TESTING_GUIDE.md.
- Canonical development: infrastructure-only PR #242, branch maintenance/ci-reliability-0612, head 713924017a50c6cb63727c2c6956994bd902da13, based on verified main f9656264b0a80b63f57d23263eeb8b9a7c45239a. Version stays 0.6.12/162. Five workflow checkouts hardened, platform PR gates unconditional, exact build head verification, shared 263-frame manifest and six checker tests, manual visual workflow timeout/error/diagnostics repaired, main smoke asset/preset paths, local credential ignores. No game code/save/signing changes. CI: Windows prototype build 46415069496: in_progress; Render profile comparison 46415069490: in_progress; Godot visual capture 46415069612: in_progress; Android prototype APK 46415069530: success; Godot smoke test 46415069712: success. Not merged.
- Historical #190–192 selectively recovered in merged #223–226; #183 testing guide refreshed on main. Closed these four superseded PRs without merging historical branches; original heads retained for audit. See BRANCH_AUDIT.md.
- TESTING_GUIDE.md contains artifact links and save/signing cautions; update links when baseline changes. Artifacts expire.
- #219 was an accidental duplicate from older main and closed without merging; its branch and commits are retained for audit. Canonical GPS is already in main.
- Additional branch inventory: read BRANCH_AUDIT.md before recovering any older parallel feature. All 11 remaining historical PRs (#166, #165, #164, #163, #138, #129, #101, #48, #47, #29, #28) are open drafts for selective recovery only, with unchanged heads. #241 is merged; historical drafts are not active candidates. Never mark historical PRs ready or merge wholesale without a new coverage review.
- Maintenance: read REPOSITORY_MAINTENANCE.md and SECURITY.md. CI hardening in docs/staged-ci-maintenance.md implemented in #242; do not apply twice. Main settings and release publication not available through connector.
- NEXT: inspect #242 exact-head Windows/Android, visual, smoke and profile workflow results; require six checker tests and 263 frames, full gameplay/race checks, checksums and Windows launch. Reconcile main doc-only ancestry; repair failures before merge. No new gameplay or device FPS claim. After merge apply verified action SHA pins from docs/staged-supply-chain-hardening.md; official archive hash contents still unavailable, do not guess. Branch protection/release setup remains blocked by connector.

## Product guardrails

Godot fictional open-world game, Windows and Android, eventual crossplay. Keep gameplay approachable (not an excessive life simulator), fictional English place and brand names, and prioritize actual in-engine visuals and performance rather than concept images. Do not confuse this repository with Milovice RP / Crossvex or FOXEY Arcade.

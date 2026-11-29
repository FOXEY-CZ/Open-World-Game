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

## Handoff snapshot (2026-11-29 local)

This snapshot is a starting point, not a substitute for checking GitHub live.

- Last verified baseline: 0.6.6, head 805d08ce66ddecc5278e651220ca5bd6050aa8a6. Android 46302665745 and Windows 46302665762 passed, including exported launch and 256 captures. PR #234 merged at b04ae714ec00aadf016b5ebf83488f9e25d3f729. All 33 dedicated checks passed. Synchronized mixed laps dry 27.37 s, snow 54.38 s, lead car 28.30 s; no production traffic changes needed in those scenarios. Physical-device testing pending.
- Canonical development head: #235 (0.6.7 Street Names), branch feature/street-names-067, head 924d7f2508d81cbce87cae8402a55ad9e5cf0e10. Graph-backed fictional names and six junction street posts, twelve double-sided boards; no driving colliders or road changes. Five additional smoke checks (1105 expected), 33 dedicated race checks and 257 required captures. Selective recovery from #165/#166, historical PRs retained. DEVELOPMENT_STATUS.md and TESTING_GUIDE.md updated on actual feature branch.
- Exact-head CI latest observed: Android 46304811562 passed; Windows 46304811574 smoke and full-lap steps passed; Capture actual game frames in progress. Candidate not verified or merged.
- Historical #190–192 selectively recovered in merged #223–226; #183 testing guide refreshed on main. Closed these four superseded PRs without merging historical branches; original heads retained for audit. See BRANCH_AUDIT.md.
- TESTING_GUIDE.md contains artifact links and save/signing cautions; update links when baseline changes. Artifacts expire.
- #219 was an accidental duplicate from older main and closed without merging; its branch and commits are retained for audit. Canonical GPS is already in main.
- Additional branch inventory: read BRANCH_AUDIT.md before recovering any older parallel feature. It records historical heads, divergence, CI and selective-port priorities; no old branch is authorized for wholesale merge.
- NEXT: inspect #235 exact-head Windows and Android runs, resolve failures, verify required capture 257 and inspect rendered street-name readability and placement if artifact available; then apply the concrete staged crossing-warning patch in docs/staged-crossing-warnings.md (based on exact #235 source; verify context and assign unused version only after merge), then selectively add map street names and suitable residential infill using Urban signage and infill placement audit in BRANCH_AUDIT.md; old crossing coordinates and full-length house walkways must not be blindly copied. Keep road and race behavior intact. Verified 0.6.6 artifact links updated in candidate TESTING_GUIDE.md. Retain signing/save cautions.

## Product guardrails

Godot fictional open-world game, Windows and Android, eventual crossplay. Keep gameplay approachable (not an excessive life simulator), fictional English place and brand names, and prioritize actual in-engine visuals and performance rather than concept images. Do not confuse this repository with Milovice RP / Crossvex or FOXEY Arcade.

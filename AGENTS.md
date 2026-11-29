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

- Last verified baseline: 0.6.5, head 4f365dd332a658ce44945611b7396ea1b16e4cd5. Android 46265472880 and Windows 46265472886 passed, including exported launch and 256 captures. PR #233 merged at ed5a49da5cb1cb544cb12674c6bd4e3038f4b551. City duel 85 s cap, 1100 smoke and 21 dedicated assertions passed. Mixed moving traffic and physical-device balance remain unverified.
- Canonical development head: #234 (0.6.6 Moving Traffic Lap Validation), branch feature/moving-traffic-066, head 280ab721589ef847d1525174d7243be5dd985480. Three deterministic mixed urban traffic cases with original routes, dry/max snow/lead car, nine new assertions, 30 dedicated total; retain 1100 smoke and 256 captures. No gameplay or timer changes. DEVELOPMENT_STATUS.md updated on actual feature branch.
- Exact-head CI latest observed: Android prototype APK 46267284820 in_progress; Windows prototype build 46267284799 in_progress. Candidate not verified or merged.
- Historical #190–192 selectively recovered in merged #223–226; #183 testing guide refreshed on main. Closed these four superseded PRs without merging historical branches; original heads retained for audit. See BRANCH_AUDIT.md.
- TESTING_GUIDE.md contains artifact links and save/signing cautions; update links when baseline changes. Artifacts expire.
- #219 was an accidental duplicate from older main and closed without merging; its branch and commits are retained for audit. Canonical GPS is already in main.
- Additional branch inventory: read BRANCH_AUDIT.md before recovering any older parallel feature. It records historical heads, divergence, CI and selective-port priorities; no old branch is authorized for wholesale merge.
- NEXT: inspect exact-head #234 Windows/Android workflows and /tmp/rival-lap.log for mixed traffic timings and longest-stop diagnostics; diagnose stalls or fixture problems, repair before merge. Do not remove collision or force completion. If measurements justify it, add minimal junction coordination. Then selectively recover street/map features reviewed in BRANCH_AUDIT.md. Refresh TESTING_GUIDE.md links for latest verified build, retain signing/save cautions.

## Product guardrails

Godot fictional open-world game, Windows and Android, eventual crossplay. Keep gameplay approachable (not an excessive life simulator), fictional English place and brand names, and prioritize actual in-engine visuals and performance rather than concept images. Do not confuse this repository with Milovice RP / Crossvex or FOXEY Arcade.

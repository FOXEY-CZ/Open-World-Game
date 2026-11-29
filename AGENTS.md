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

- Last observed stable gameplay baseline: 0.6.2, verified head 92e4e745ec0b688c0ffaea20971583eba04c714e, Windows 46259682587 and Android 46259682470 both passed, including Windows launch and 256 required frames. PR #230 merged at 059730ae93353701bca1adde33b3d68110a5e49f.
- Canonical development head: #231 (0.6.3 Rival Full Lap Validation), branch feature/rival-full-lap-063, head d0d2fce88883efb1c6a3a911bed684a1a05fa8ac. Dedicated runtime test nine combinations dry/wet/snow and easy/normal/hard, actual advance_rival at fixed 60 Hz, static collision retained, unrelated CharacterBody3D isolated. Checks completion, monotonic route progress, endpoint, path error, zero final speed and timing order. 15 dedicated assertions expected, 1095 existing smoke assertions and 256 required captures retained. No gameplay/timer/reward/save/visual changes.
- Exact-head CI latest observed: Android 46261799972 passed. Windows 46261799980 export job 141342937086 passed Import and test game and Test full city rival laps (strict zero-failure gate); rendering 256 required frames is in progress, Windows export/launch pending. Actual measured lap times not yet retrieved (job log endpoint returned BlobNotFound while running). Static-world nine-lap test passed; dynamic traffic and physical-device tests remain unverified. Keep the candidate head unchanged while CI is in progress to avoid cancelling or invalidating its exact-head checks.
- Historical #190–192 selectively recovered in merged #223–226; #183 testing guide refreshed on main. Closed these four superseded PRs without merging historical branches; original heads retained for audit. See BRANCH_AUDIT.md.
- TESTING_GUIDE.md contains artifact links and save/signing cautions; update links when baseline changes. Artifacts expire.
- #219 was an accidental duplicate from older main and closed without merging; its branch and commits are retained for audit. Canonical GPS is already in main.
- Additional branch inventory: read BRANCH_AUDIT.md before recovering any older parallel feature. It records historical heads, divergence, CI and selective-port priorities; no old branch is authorized for wholesale merge.
- NEXT: retrieve exact-head #231 completed Windows job logs and /tmp/rival-lap.log for nine measured times; verify remaining captures, export and launch before merging. Record results in DEVELOPMENT_STATUS.md once CI is complete (avoid triggering cancellation with a PR doc-only push while CI runs). Use actual measured times to decide weather-aware duel limits while preserving solo record validation. Review confirmed asymmetric collision masks (traffic mask 3 excludes deployed rival layer 8; police deploy also uses mask 3). See Race traffic collision audit in BRANCH_AUDIT.md for proposed reciprocal obstruction/resume regression tests; actual overlap/deadlock not reproduced. Address the interaction in the next focused validated increment before calling traffic safe. Then selectively recover street/map features reviewed in BRANCH_AUDIT.md.

## Product guardrails

Godot fictional open-world game, Windows and Android, eventual crossplay. Keep gameplay approachable (not an excessive life simulator), fictional English place and brand names, and prioritize actual in-engine visuals and performance rather than concept images. Do not confuse this repository with Milovice RP / Crossvex or FOXEY Arcade.

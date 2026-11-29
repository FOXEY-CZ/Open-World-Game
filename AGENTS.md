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

- Last verified baseline: 0.6.3, head d0d2fce88883efb1c6a3a911bed684a1a05fa8ac. Windows 46261799980 and Android 46261799972 passed, all 256 captures and exported EXE launch. PR #231 merged at f289a3002c7d1e163a3918bb95cd835aeb9cf784. Nine isolated 259.89 m laps passed: dry easy/normal/hard 34.67/27.37/21.55 s; wet 45.50/36.50/27.83 s; snow 67.37/54.38/43.47 s. All 15 dedicated checks passed. Mixed traffic and physical-device tests remain unverified.
- Canonical development head: #232 (0.6.4 Rival Traffic Collision), branch feature/rival-traffic-064, head 28754e2017389e81480a41361786e3c95ab13dcf. Traffic and police dispatch masks include rival layer 8 (mask 11); inactive masks unchanged. Five additional deterministic reciprocal stop/resume and lap recovery assertions; expected 20 dedicated checks, existing 1095 smoke assertions and 256 captures retained. No timer/reward/save/route changes. DEVELOPMENT_STATUS.md updated on feature branch.
- Exact-head CI latest observed: Android prototype APK 46263345703 in_progress; Windows prototype build 46263345734 in_progress. Candidate not verified or merged.
- Historical #190–192 selectively recovered in merged #223–226; #183 testing guide refreshed on main. Closed these four superseded PRs without merging historical branches; original heads retained for audit. See BRANCH_AUDIT.md.
- TESTING_GUIDE.md contains artifact links and save/signing cautions; update links when baseline changes. Artifacts expire.
- #219 was an accidental duplicate from older main and closed without merging; its branch and commits are retained for audit. Canonical GPS is already in main.
- Additional branch inventory: read BRANCH_AUDIT.md before recovering any older parallel feature. It records historical heads, divergence, CI and selective-port priorities; no old branch is authorized for wholesale merge.
- NEXT: inspect exact-head #232 Windows/Android workflows and /tmp/rival-lap.log; fix any obstruction fixture failures before merge. Retain all nine isolated laps and existing captures. Then assess mixed moving traffic and choose conservative city-duel-only time cap based on measured snow 67.37 s, preserving solo 50 s and rural 20 s records, rewards and save schema. Consider junction coordination only after measuring stalls. Refresh TESTING_GUIDE.md artifact links for verified 0.6.3 or newer baseline. Then selectively recover street/map features reviewed in BRANCH_AUDIT.md.

## Product guardrails

Godot fictional open-world game, Windows and Android, eventual crossplay. Keep gameplay approachable (not an excessive life simulator), fictional English place and brand names, and prioritize actual in-engine visuals and performance rather than concept images. Do not confuse this repository with Milovice RP / Crossvex or FOXEY Arcade.

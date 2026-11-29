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

- Last verified baseline: 0.6.9, head b57dbda3fed76cbd08001dd1faba8e1770108df4. Android 46307780122 and Windows 46307780161 passed, including exported launch and 259 captures. PR #237 merged at b296888619ad870e8f65ed351ab29fba9e161285. Six-label fit at 400×280 and 680×460 and 33 dedicated race checks passed. Actual image readability and physical-device performance not manually verified.
- Canonical development head: #238 (0.6.10 Residential Infill), branch feature/residential-infill-0610, head 39a679264e2a1a4f08de401566d7a886afa4fa1b. Applied all fourteen staged replacements: four homes with 1.5 m walkways, weather-aware plaster materials, shared roof/gable meshes and five new checks (1113 expected), 33 dedicated race checks, 261 required captures. Expected actual infill count 272 meshes / 4 static bodies / 36 windows; 36 city roof panels use two resources and 36 gables use twelve resources. Capture timeout 900 s / Windows job 35 min, all prior frames retained. DEVELOPMENT_STATUS.md and TESTING_GUIDE.md updated; staged residential patch marked applied on branch.
- Exact-head CI latest observed: Windows prototype build 46311570585 in_progress; Android prototype APK 46311570604 in_progress. Candidate not verified or merged.
- Historical #190–192 selectively recovered in merged #223–226; #183 testing guide refreshed on main. Closed these four superseded PRs without merging historical branches; original heads retained for audit. See BRANCH_AUDIT.md.
- TESTING_GUIDE.md contains artifact links and save/signing cautions; update links when baseline changes. Artifacts expire.
- #219 was an accidental duplicate from older main and closed without merging; its branch and commits are retained for audit. Canonical GPS is already in main.
- Additional branch inventory: read BRANCH_AUDIT.md before recovering any older parallel feature. It records historical heads, divergence, CI and selective-port priorities; no old branch is authorized for wholesale merge.
- NEXT: inspect #238 exact-head Android/Windows workflows, diagnose any actual geometry count or clearance failures without weakening checks, verify frames 260/261 and inspect if accessible. Do not apply staged residential patch again. Once verified and merged, assess further streetscape/yard detail and measure actual performance before expanding population or map. Shared mesh resources do not demonstrate fewer draw calls or verified device FPS. Verified 0.6.9 artifact links updated in candidate TESTING_GUIDE.md; retain signing/save cautions.

## Product guardrails

Godot fictional open-world game, Windows and Android, eventual crossplay. Keep gameplay approachable (not an excessive life simulator), fictional English place and brand names, and prioritize actual in-engine visuals and performance rather than concept images. Do not confuse this repository with Milovice RP / Crossvex or FOXEY Arcade.

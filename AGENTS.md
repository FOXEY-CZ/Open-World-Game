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

- Last observed stable gameplay baseline: 0.5.9, verified corrected head 747dc41d7cdf8681778aea40dd71f2805d53a884, Windows 46255454713 and Android 46255454756 both passed, including Windows launch and 253 required frames. PR #227 merged at 996cc36cccec6390f39446daf19ca1ee6194afdb. Original duplicate capture variable repaired; city duel first-turn smoke passed, not full-lap real-device gameplay.
- Canonical development head: #228 (0.6.0 Race Navigation), branch feature/race-navigation-060, head 02c359d704070bba41daa4ce35cf1c7480d106cf. Localized next-checkpoint counter, relative arrow/distance in existing navigation panel, gold remaining ordered checkpoint polyline and next gate on minimap, race priority without consuming manual waypoint, no duplicate world navigation marker. Existing minimap extent unchanged; full public map still uses ordinary navigation. Five new smoke assertions (1084 expected), required capture 254. No save schema changes.
- Exact-head CI latest observed: Windows prototype build 46256928489: in_progress; Android prototype APK 46256928485: success. Windows import and gameplay smoke passed. Physical playtest and complete AI lap with traffic remain unverified.
- Historical #190–192 selectively recovered in merged #223–226. Preserve source branches.
- TESTING_GUIDE.md contains artifact links and save/signing cautions; update links when baseline changes. Artifacts expire.
- #219 was an accidental duplicate from older main and closed without merging; its branch and commits are retained for audit. Canonical GPS is already in main.
- Additional branch inventory: read BRANCH_AUDIT.md before recovering any older parallel feature. It records historical heads, divergence, CI and selective-port priorities; no old branch is authorized for wholesale merge.
- NEXT: check both exact-head workflows of #228, diagnose failures before new gameplay, verify frame 254. Merge only after both pass and ancestry reconciled. Then implement full-map race route/start discoverability using reviewed BRANCH_AUDIT.md notes: existing map ends at z=145, rural finish at z=153; extend actual mapped asphalt coverage and public router consistently, preserve manual waypoints and existing destination IDs, verify hit-testing and locked city start. AI reliability remains separate.

## Product guardrails

Godot fictional open-world game, Windows and Android, eventual crossplay. Keep gameplay approachable (not an excessive life simulator), fictional English place and brand names, and prioritize actual in-engine visuals and performance rather than concept images. Do not confuse this repository with Milovice RP / Crossvex or FOXEY Arcade.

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

## Handoff snapshot (2026-11-28, UTC)

This snapshot is a starting point, not a substitute for checking GitHub live.

- Last observed stable gameplay baseline: 0.4.6, PR #213, main merge a5c7d5e76e616e85664138c46203ecb3971a08a3; Windows 46197938867 and Android 46197938869 passed.
- Canonical development chain: #214 (0.4.7 route selection, 7a66be559e3d55a3ffb34ee3f4032bb2031b4c76) → #215 (0.4.8 taxi GPS and variants, 4c9e7b03f96042ec624d133250e97f0c792ebf07) → #216 (0.4.9 boarding transitions, 4441ced0330cb356142f56bb683bb7448ac72f18) → #217 (0.5.0 ride ratings, 4924e080afdde58954c4778b9b915bb9e2be5b8b) → #218 (0.5.1 contextual civilian dialogue, branch feature/civilian-dialogue-051, head 313af84172a44177678550de0d4ef6dbfc949451). Each later head contains its predecessor; ancestry checked.
- #214 and #215: both Windows and Android passed. #216 and #217: Android passed, Windows in progress at observation. #218: Android 46199048798 passed; Windows 46199048801 failed.
- #219 (feature/taxi-gps-047, head eb5a35dd69d2b91f0b567cd2d7dbf9d4cecf2ecd) is an accidental duplicate from older main; the intended lineage already includes GPS in #215 and later. Do not merge #219 or develop from it. Retain its branch for audit.
- NEXT: inspect failed Windows job 46199048801 for #218, identify root cause, fix on canonical head while preserving #214–#217 changes. Recheck predecessor CI and reconcile verified PRs in dependency order. Do not start new gameplay features until the failing check is understood. Device testing remains unverified.

## Product guardrails

Godot fictional open-world game, Windows and Android, eventual crossplay. Keep gameplay approachable (not an excessive life simulator), fictional English place and brand names, and prioritize actual in-engine visuals and performance rather than concept images. Do not confuse this repository with Milovice RP / Crossvex or FOXEY Arcade.

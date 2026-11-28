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

## Handoff snapshot (2026-11-28 UTC / 2026-11-29 local)

This snapshot is a starting point, not a substitute for checking GitHub live.

- Last observed stable gameplay baseline: 0.5.0, PR #217 merged at c89db642bb74aba758a22955ef441f396de2aabd; Windows 46198857138 and Android 46198857106 passed. #214 (0.4.7), #215 (0.4.8), #216 (0.4.9) also passed both platforms and were merged in dependency order. Their main merge SHAs: 59f0531daed0ec49d55f9ff3a2c46406f48cc232, 1c41b6fe05a90d21b91af1a8ba146886dd60cdbc, 8ad7c9f5ceee3bc92d9ce2d3213b611401c0f3f5.
- Canonical development head: #218 (0.5.1 contextual civilian dialogue), branch feature/civilian-dialogue-051, head baf8aae4b1c12bde431329fdd64be9a864d86796. Contains #214–#217 changes; ancestry checked.
- Original #218 Windows 46199048801 failed exactly one assertion because the Czech UI fixture expected an English market greeting. Android passed. Corrected smoke fixture asserts both complete localized greetings and restores Czech; production code unchanged. Corrected head Android 46199875150 passed; Windows 46199875154 completed the import and gameplay smoke step successfully, with visual capture still running at latest observation; final export and Windows launch are not yet verified. 1022 expected smoke checks, 247 mandatory captures.
- #219 (feature/taxi-gps-047, head eb5a35dd69d2b91f0b567cd2d7dbf9d4cecf2ecd) is an accidental duplicate from older main; the intended lineage already includes GPS in #215 and later. Closed #219 without merging after confirming canonical GPS is already in main. Do not develop from this alternative; its branch and commits are retained for audit.
- NEXT: check both corrected #218 workflows on the exact head; diagnose any remaining failure before new features. Merge #218 only after both pass and ancestry is reconciled. Proposed next focused increment (0.5.2, not started): separate localized NPC dialogue from the crowded HUD into a readable dedicated subtitle panel, with speaker name, mobile-safe positioning, existing proximity/cooldown retained and regression/visual checks. Recheck version and actual code on verified main first. Device testing remains unverified.

## Product guardrails

Godot fictional open-world game, Windows and Android, eventual crossplay. Keep gameplay approachable (not an excessive life simulator), fictional English place and brand names, and prioritize actual in-engine visuals and performance rather than concept images. Do not confuse this repository with Milovice RP / Crossvex or FOXEY Arcade.

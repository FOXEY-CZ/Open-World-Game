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

- Last observed stable gameplay baseline: 0.5.1, corrected head baf8aae4b1c12bde431329fdd64be9a864d86796, Windows 46199875154 and Android 46199875150 both passed. PR #218 merged at 902949d579226357734121fefe67fa9b31637978. Versions 0.4.7–0.5.0 also passed both platforms and were merged in dependency order.
- Canonical development head: #220 (0.5.2 NPC Dialogue Subtitles), branch feature/dialogue-subtitles-052, head 432cb0744fa74d01a7af97ac3a04d9b7832fc175. Based on merged 0.5.1. Dedicated localized subtitle panel includes speaker name, avoids navigation and touch buttons, does not intercept input, clears on successful load and separates dialogue from ordinary HUD notices. Three additional smoke assertions (1025 expected), existing 247 mandatory captures retained; frame 247 checks panel visibility.
- Exact-head CI latest observed: Windows prototype build 46200935368: in_progress; Android prototype APK 46200935400: success. Windows import, gameplay smoke, all required frame captures and visual artifact upload passed. Windows export/launch still require final verification. Physical phone readability not tested.
- #219 was an accidental duplicate from older main and closed without merging; its branch and commits are retained for audit. Canonical GPS is already in main.
- Preserved parallel racing work (audit, not part of canonical head): #190 rural timed checkpoint race (2934aab15d538c1a3714b9a12d6316904036756e), #191 AI duel (48e3728ba2e19a1849725f7e5c9bcb34351e88be), #192 city circuit and duel difficulty (8bf3be184c07493645074b91e0f2711465829533). All three exact historical heads passed Windows and Android (respectively 46181368147/46181368174, 46181654114/46181654096, 46181954149/46181954257). The branches diverged from current main and were 307 commits behind at audit; cannot merge directly. Canonical economy/prototype currently lacks race logic. Preserve branches; when developing races, port and reconcile with current economy/save schema/UI/version/capture numbering, re-run both platforms. Do not duplicate or claim racing is already playable in main.
- Additional branch inventory: read BRANCH_AUDIT.md before recovering any older parallel feature. It records historical heads, divergence, CI and selective-port priorities; no old branch is authorized for wholesale merge.
- NEXT: check both #220 workflows on the exact head, diagnose any failure and verify capture 247. Merge only after both pass and ancestry is reconciled. Next planned 0.5.3 (not started): add role-specific, localized local tips about existing public services and jobs to repeat NPC dialogue; keep the first greeting, current cooldown, weather/time and occupation topics and do not automatically change active navigation. Reviewed pedestrian.gd conversation_topic and prototype.gd PUBLIC_DESTINATIONS; validate actual job/service behavior before writing tips. Check version uniqueness and active branches first.

## Product guardrails

Godot fictional open-world game, Windows and Android, eventual crossplay. Keep gameplay approachable (not an excessive life simulator), fictional English place and brand names, and prioritize actual in-engine visuals and performance rather than concept images. Do not confuse this repository with Milovice RP / Crossvex or FOXEY Arcade.

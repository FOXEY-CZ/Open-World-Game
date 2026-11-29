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

- Last observed stable gameplay baseline: 0.5.5, verified head 44fe2e2b8febe0847d0c134cb940d6011d6595e4, Windows 46204680995 and Android 46204680992 both passed, including Windows launch. PR #223 merged at 808d039518edaa47daf06e5da56e73e8c03b2977. Historical #190 time trial is integrated; no wholesale old branch merge.
- Canonical development head: #224 (0.5.6 Pineway Duel Recovery), branch feature/pineway-duel-056, head 27bb392cbc04a753be6a36201c7708b134f91234. Selectively ports #191 physical straight-road rival, three-second countdown, weather response, lead/behind HUD, $50 win reward and result menu. Preserves solo record, job exclusivity and one-time payout. Twelve additional smoke assertions (1055 expected) and mandatory frame 250. No persistent duel statistics, overtaking or curved routes yet.
- Exact-head CI latest observed: Windows prototype build 46250836535: in_progress; Android prototype APK 46250836501: success. Windows import and gameplay smoke passed; full visual/export/launch verification pending unless completed. Physical device and actual driving playtest remain unverified, balance provisional.
- Historical #191 (48e3728ba2e19a1849725f7e5c9bcb34351e88be) selectively ported in candidate, not wholesale merged; #192 city circuit/difficulty (8bf3be184c07493645074b91e0f2711465829533) remains separate. Historical CI passed, not evidence for current port. Keep branches for comparison.
- #219 was an accidental duplicate from older main and closed without merging; its branch and commits are retained for audit. Canonical GPS is already in main.
- Additional branch inventory: read BRANCH_AUDIT.md before recovering any older parallel feature. It records historical heads, divergence, CI and selective-port priorities; no old branch is authorized for wholesale merge.
- NEXT: check both exact-head workflows of #224, diagnose failures before new gameplay, verify frame 250. Merge only after both pass and ancestry is reconciled. Then selectively port #192 using the source-verified migration requirements now recorded in BRANCH_AUDIT.md (three rural difficulty settings and separate nine-gate city solo circuit; preserve current race/job guards, save validation and mobile UI). Prefer focused increments; review live code and version uniqueness first. Actual route accessibility and race balance still need human driving tests.

## Product guardrails

Godot fictional open-world game, Windows and Android, eventual crossplay. Keep gameplay approachable (not an excessive life simulator), fictional English place and brand names, and prioritize actual in-engine visuals and performance rather than concept images. Do not confuse this repository with Milovice RP / Crossvex or FOXEY Arcade.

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

- Last observed stable gameplay baseline: 0.5.3, verified head 045835ff6552390c25a7f799e8e8bbb56c718a23, Windows 46202176491 and Android 46202176439 both passed, including gameplay smoke, 248 required captures, export and Windows launch. PR #221 merged at 59384a0a6a9948467adb54d3656a1019cc0782b0.
- Canonical development head: #222 (0.5.4 NPC Directions), branch feature/npc-directions-054, head ef49fddd9c80abd4986956822afc25722c38dd6b. Based on merged 0.5.3. Four mapped local tips provide direction and distance and highlight the latest actionable recommendation in the existing navigation menu; player selection required for GPS. No automatic navigation replacement, no new save fields or touch controls; successful load clears suggestion. Cleanup and taxi tips remain informational. Four new smoke assertions (1032 expected); frame 248 enhanced.
- Exact-head CI latest observed: Windows prototype build 46203219126: in_progress; Android prototype APK 46203219090: in_progress. Physical phone readability remains unverified.
- #219 was an accidental duplicate from older main and closed without merging; its branch and commits are retained for audit. Canonical GPS is already in main.
- Preserved parallel racing work (audit, not part of canonical head): #190 rural timed checkpoint race (2934aab15d538c1a3714b9a12d6316904036756e), #191 AI duel (48e3728ba2e19a1849725f7e5c9bcb34351e88be), #192 city circuit and duel difficulty (8bf3be184c07493645074b91e0f2711465829533). All three exact historical heads passed Windows and Android (respectively 46181368147/46181368174, 46181654114/46181654096, 46181954149/46181954257). The branches diverged from current main and were 307 commits behind at audit; cannot merge directly. Canonical economy/prototype currently lacks race logic. Preserve branches; when developing races, port and reconcile with current economy/save schema/UI/version/capture numbering, re-run both platforms. Do not duplicate or claim racing is already playable in main.
- Additional branch inventory: read BRANCH_AUDIT.md before recovering any older parallel feature. It records historical heads, divergence, CI and selective-port priorities; no old branch is authorized for wholesale merge.
- NEXT: verify both #222 exact-head workflows, diagnose any failure and check frame 248. Merge only after both pass and ancestry is reconciled. Then consider selective port of rural time trial #190 using BRANCH_AUDIT.md, reconciling current economy, save, UI and version; check actual code and active branches first.

## Product guardrails

Godot fictional open-world game, Windows and Android, eventual crossplay. Keep gameplay approachable (not an excessive life simulator), fictional English place and brand names, and prioritize actual in-engine visuals and performance rather than concept images. Do not confuse this repository with Milovice RP / Crossvex or FOXEY Arcade.

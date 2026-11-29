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

- Last observed stable gameplay baseline: 0.5.8, verified head 0030ddac8c5a4887031a17c4f7fae50e5164c655, Windows 46253317496 and Android 46253317488 both passed, including Windows launch and 252 required frames. PR #226 merged at 5b2d5df0b5381134e646255f5217e37038221247.
- Canonical development head: #227 (0.5.9 City Duel), branch feature/city-duel-059, head 747dc41d7cdf8681778aea40dd71f2805d53a884. City duels unlock after solo city completion, reuse three rural difficulty/reward tiers, 50-second limit, course-normalized lead/behind and separate result title. Finite rounded existing lane loop, swept collision, rotation checks, corner braking, wet/snow limits. Solo records and save schema unchanged; no overtaking. Six new smoke assertions (1079 expected), required frame 253.
- Original head 7014fea1efe539f0aa0d73baabfb0f81a94c6bfa failed both imports (Windows 46254702766, Android 46254702775): duplicate traffic_car local in tests/visual_capture.gd:1697. Renamed fixture loop variable to city_duel_traffic in c9c9b44d60049cff294c5caddfadb015a86c9892; development log updated on current head. No gameplay changes. Exact-head CI latest observed: Windows prototype build 46255454713: pending; Android prototype APK 46255454756: queued. Physical device and actual driving playtest remain unverified; deterministic turn test isolates unrelated traffic, not a full real-world lap.
- Historical #190–192 selectively recovered in merged #223–226. Preserve historical branches; do not duplicate recovered features.
- TESTING_GUIDE.md contains artifact links and save/signing cautions; update links when baseline changes. Artifacts expire.
- #219 was an accidental duplicate from older main and closed without merging; its branch and commits are retained for audit. Canonical GPS is already in main.
- Additional branch inventory: read BRANCH_AUDIT.md before recovering any older parallel feature. It records historical heads, divergence, CI and selective-port priorities; no old branch is authorized for wholesale merge.
- NEXT: check both corrected exact-head workflows of #227, confirm import regression repaired, diagnose any subsequent failures before new gameplay, verify frame 253. Check actual full AI lap and traffic interaction/balance separately; merge only after both pass and ancestry reconciled. Then consider race guidance or other missing world features against live repository and BRANCH_AUDIT.md.

## Product guardrails

Godot fictional open-world game, Windows and Android, eventual crossplay. Keep gameplay approachable (not an excessive life simulator), fictional English place and brand names, and prioritize actual in-engine visuals and performance rather than concept images. Do not confuse this repository with Milovice RP / Crossvex or FOXEY Arcade.

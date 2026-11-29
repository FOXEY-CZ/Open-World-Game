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

- Last observed stable gameplay baseline: 0.5.7, verified head 53f877f12da6915539de8f6afedd13eab2a79456, Windows 46251856857 and Android 46251856838 both passed, including Windows launch and 251 required frames. PR #225 merged at 06bf1e15a3e4703b00c57761e217a6c0a98d6d42.
- Canonical development head: #226 (0.5.8 City Circuit Recovery), branch feature/city-circuit-058, head 0030ddac8c5a4887031a17c4f7fae50e5164c655. Ports remaining #192 city solo route, nine gates, nominal 232 m, 50 seconds, $65, unlock after rural solo, separate count and record, optional validated save fields, localized menu/HUD/touch and work overview. Shared race engine preserves rural difficulty and single payout/job lock. Twelve additional smoke assertions (1073 expected), required frame 252. No city AI yet.
- Exact-head CI latest observed: runs not yet returned by GitHub. Physical device and actual driving playtest remain unverified, balance provisional.
- Historical #190 and #191 selectively recovered in merged #223–224. #192 historical head 8bf3be184c07493645074b91e0f2711465829533: difficulty merged in #225; city solo circuit recovered in current candidate, not yet validated. Preserve historical branches.
- TESTING_GUIDE.md contains artifact links and save/signing cautions; update links when baseline changes. Artifacts expire.
- #219 was an accidental duplicate from older main and closed without merging; its branch and commits are retained for audit. Canonical GPS is already in main.
- Additional branch inventory: read BRANCH_AUDIT.md before recovering any older parallel feature. It records historical heads, divergence, CI and selective-port priorities; no old branch is authorized for wholesale merge.
- NEXT: check both exact-head workflows of #226, diagnose failures before new gameplay, verify frame 252. Merge only after both pass and ancestry reconciled. Then evaluate city navigation/AI or other missing world features against live repository and BRANCH_AUDIT.md. Human driving balance and turning clearance remain unverified.

## Product guardrails

Godot fictional open-world game, Windows and Android, eventual crossplay. Keep gameplay approachable (not an excessive life simulator), fictional English place and brand names, and prioritize actual in-engine visuals and performance rather than concept images. Do not confuse this repository with Milovice RP / Crossvex or FOXEY Arcade.

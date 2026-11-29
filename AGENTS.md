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

- Last verified baseline: 0.6.7, head 924d7f2508d81cbce87cae8402a55ad9e5cf0e10. Android 46304811562 and Windows 46304811574 passed, including exported launch and 257 captures. PR #235 merged at 8f58b54f051410dc1796fe90e0834e93228a299d. All five new street-name checks and all 33 dedicated race checks passed. Actual frame 257 saved; visual readability not manually inspected, physical-device tests pending.
- Canonical development head: #236 (0.6.8 Crossing Warning Signs), branch feature/crossing-warnings-068, head 68e2276af6038cbfbd195adba03d8bf1ac14cb7a. Applied staged patch, two yellow PED XING warning signs 8 m before existing zebra crossings, no colliders or pedestrian-priority change. Two new smoke checks (1107 expected), 33 dedicated race checks and 258 required captures. DEVELOPMENT_STATUS.md and TESTING_GUIDE.md updated; staged patch marked applied on branch.
- Exact-head CI latest observed: Android 46306289618 passed; Windows 46306289631 smoke and dedicated race steps passed; Capture actual game frames in progress. Candidate not verified or merged.
- Historical #190–192 selectively recovered in merged #223–226; #183 testing guide refreshed on main. Closed these four superseded PRs without merging historical branches; original heads retained for audit. See BRANCH_AUDIT.md.
- TESTING_GUIDE.md contains artifact links and save/signing cautions; update links when baseline changes. Artifacts expire.
- #219 was an accidental duplicate from older main and closed without merging; its branch and commits are retained for audit. Canonical GPS is already in main.
- Additional branch inventory: read BRANCH_AUDIT.md before recovering any older parallel feature. It records historical heads, divergence, CI and selective-port priorities; no old branch is authorized for wholesale merge.
- NEXT: inspect #236 exact-head Windows/Android workflows, repair any failures and verify frame 258, inspect actual signage readability/placement if artifact access permits. Do not apply staged crossing patch again. Then apply guarded replacements in docs/staged-map-street-labels.md, staged against #236 exact source; verify actual Godot font fit at 400×280 and 680×460 and capture 259; staged layout revised after approximate geometry preflight showed South Street was omitted on compact map (prioritize south and connect displaced labels to road with leaders), assign unused version only after verified merge, followed by guarded residential infill implementation staged in docs/staged-residential-infill.md (four houses, 1.5 m entrance paths, three new smoke checks and two frames); recheck contexts after map candidate merge, see Urban signage and infill placement audit in BRANCH_AUDIT.md. Preserve roads, waypoint and race behavior. Verified 0.6.7 build links updated in candidate TESTING_GUIDE.md; retain signing/save cautions.

## Product guardrails

Godot fictional open-world game, Windows and Android, eventual crossplay. Keep gameplay approachable (not an excessive life simulator), fictional English place and brand names, and prioritize actual in-engine visuals and performance rather than concept images. Do not confuse this repository with Milovice RP / Crossvex or FOXEY Arcade.

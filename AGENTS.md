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

- Last verified baseline: 0.6.8, head 68e2276af6038cbfbd195adba03d8bf1ac14cb7a. Android 46306289618 and Windows 46306289631 passed, including exported launch and 258 captures. PR #236 merged at aa2fd233eebb757d5f203d3f1ee36fc78dcaae49. Crossing warning tests and 33 dedicated race checks passed. Actual image readability and physical-device performance not manually verified.
- Canonical development head: #237 (0.6.9 Public Map Street Names), branch feature/map-street-labels-069, head b57dbda3fed76cbd08001dd1faba8e1770108df4. Applied staged map patch; six graph-backed names, 11px measured font layout with collision-aware placement and leader lines; preserve GPS, marker picking and bounds. One new layout assertion (1108 expected), 33 dedicated race checks, 259 captures. DEVELOPMENT_STATUS.md and TESTING_GUIDE.md updated; staged map patch marked applied on branch.
- Exact-head CI latest observed: Android 46307780122 passed; Windows 46307780161 smoke (including six-label layout) and dedicated race steps passed; Capture actual game frames in progress. Candidate not verified or merged.
- Historical #190–192 selectively recovered in merged #223–226; #183 testing guide refreshed on main. Closed these four superseded PRs without merging historical branches; original heads retained for audit. See BRANCH_AUDIT.md.
- TESTING_GUIDE.md contains artifact links and save/signing cautions; update links when baseline changes. Artifacts expire.
- #219 was an accidental duplicate from older main and closed without merging; its branch and commits are retained for audit. Canonical GPS is already in main.
- Additional branch inventory: read BRANCH_AUDIT.md before recovering any older parallel feature. It records historical heads, divergence, CI and selective-port priorities; no old branch is authorized for wholesale merge.
- NEXT: inspect #237 exact-head Android/Windows workflows, repair any actual Godot font/layout failure without weakening the six-label test; verify frame 259 and inspect visual readability if possible. Do not apply staged map patch again. Once verified and merged, apply guarded residential infill implementation in docs/staged-residential-infill.md, four houses with shortened walkways, masonry shader palette, roof/gutter envelope clearance preflight and full-width static sidewalk overlap check, five new checks and two frames; actual constructed 272 mesh / 4 static body / 36 window budget assertion, staged shared roof/gable mesh caches (36 roof panels use two resources and 36 gables use twelve resources, no claim of reduced draw calls or verified FPS), staged workflow also includes required 260/261 captures and 900s command / 35min job timeouts; recheck all contexts after merge and verify version uniqueness. See Visual capture duration audit in BRANCH_AUDIT.md: previous 258 frames took 537 s of a 600 s command budget; consider a larger timeout or validated suite partition as world grows. See BRANCH_AUDIT.md. Verified 0.6.8 artifact links updated in candidate TESTING_GUIDE.md; retain signing/save cautions.

## Product guardrails

Godot fictional open-world game, Windows and Android, eventual crossplay. Keep gameplay approachable (not an excessive life simulator), fictional English place and brand names, and prioritize actual in-engine visuals and performance rather than concept images. Do not confuse this repository with Milovice RP / Crossvex or FOXEY Arcade.

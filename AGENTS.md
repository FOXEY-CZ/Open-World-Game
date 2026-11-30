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

- Last verified baseline: 0.6.11, head 6d38901c50655c8b905c58c194cbaba52167c70e. Windows 46397870745 and Android 46397870615 passed, including exported launch and 262 captures, three garden checks and 33 dedicated race checks. PR #239 merged at 9efdfe993a34685fe224d6808c4d9d3267739129. Physical-device FPS and manual visual appearance unverified.
- Canonical development head: #240 (Render profile diagnostics, game remains 0.6.11), branch feature/render-profile-diagnostics, head 8246057bf93cce62209b299c0a4a7f2d44caf879. Applied staged diagnostic scripts and standalone workflow; exact 0.6.10 and 0.6.11 compared on same host with 24 samples total, isolated worktrees/XDG paths, explicit Compatibility user argument and startup log check. No production source, save or release version changes. DEVELOPMENT_STATUS.md and TESTING_GUIDE.md updated.
- Exact-head CI latest observed: Android 46410593984 passed; Windows 46410593489 in_progress (Capture actual game frames); Render profile comparison 46410593471 in_progress (Compare verified revisions on the same host). Diagnostic candidate not verified or merged.
- Historical #190–192 selectively recovered in merged #223–226; #183 testing guide refreshed on main. Closed these four superseded PRs without merging historical branches; original heads retained for audit. See BRANCH_AUDIT.md.
- TESTING_GUIDE.md contains artifact links and save/signing cautions; update links when baseline changes. Artifacts expire.
- #219 was an accidental duplicate from older main and closed without merging; its branch and commits are retained for audit. Canonical GPS is already in main.
- Additional branch inventory: read BRANCH_AUDIT.md before recovering any older parallel feature. It records historical heads, divergence, CI and selective-port priorities; no old branch is authorized for wholesale merge.
- NEXT: inspect #240 exact-head Windows/Android and Render profile comparison workflows. Repair any actual Godot 4.3 API/metric/sample failures; include staged comparator hardening and nine unit tests in docs/staged-render-comparison-tests.md (local synthetic preflight 8/9 before boolean fix, 9/9 after; no real metrics). preserve 24 samples, exact verified source revisions and gameplay gates. Read actual comparative metrics from diagnostic logs/reports before expanding population or map. After #240 verification, evaluate staged Main Street shrub batching in docs/staged-main-street-shrub-batching.md: preserve all 48 original transforms and materials, four side/color batches, share two sphere meshes with 24 infill shrubs, two new checks and frame 263. This is a guarded proposed optimization, not applied; benchmark actual culling/draw calls and inspect appearance before claims. Shared-runner software renderer FPS is not device FPS; no absolute threshold. Staged render-profile, comparison and workflow docs already applied; do not duplicate. Verified 0.6.11 build links updated in candidate TESTING_GUIDE.md; retain signing/save cautions.

## Product guardrails

Godot fictional open-world game, Windows and Android, eventual crossplay. Keep gameplay approachable (not an excessive life simulator), fictional English place and brand names, and prioritize actual in-engine visuals and performance rather than concept images. Do not confuse this repository with Milovice RP / Crossvex or FOXEY Arcade.

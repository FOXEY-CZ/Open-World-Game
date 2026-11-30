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

## Handoff snapshot (2026-11-30 local)

This snapshot is a starting point, not a substitute for checking GitHub live.

- Last verified baseline: 0.6.11, head 6d38901c50655c8b905c58c194cbaba52167c70e, #239 merged. Diagnostic-only #240 head 8246057bf93cce62209b299c0a4a7f2d44caf879 passed Windows 46410593489 (including launch), Android 46410593984 and profile 46410593471, merged at bbd64e192d2ba721e437ac0de0429e5c53561fa9. All 24 samples passed; live city low/balanced/high FPS 13.46->13.44, 6.26->6.26, 5.66->5.66 on Mesa llvmpipe 960x540, not device FPS. Reports artifact 15375775346. 262 captures, 33 race checks retained.
- Canonical development head: #241 (0.6.12 Main Street Shrub Batching), branch feature/main-street-shrub-batching-0612, head ff913ed3435c329fd7d38e7e7c38ccaf6310ea47. Applied eight guarded replacements, preserve original 48 shrub transforms/colors, four side/color batches, share two sphere meshes across 72 shrubs. 44 fewer individual render nodes, 48 fewer sphere resources by construction; actual renderer counts pending. Two new smoke checks (1118 expected), 33 race checks, 263 captures. Comparator Boolean rejection and nine synthetic tests integrated; independent diagnostic compares verified 0.6.11 to exact PR head via checkout ref. DEVELOPMENT_STATUS.md updated, existing verified artifact links retained.
- Initial candidate head aa5e9dbede2665ca1382f518ca4b23444b833d7a failed Windows 46412566873 and Android 46412566633 on two inferred Boolean declarations in tests/prototype_smoke.gd. Repaired both with explicit bool types without weakening tests. Canonical corrected head ff913ed3435c329fd7d38e7e7c38ccaf6310ea47 (same PR #241 and version 0.6.12). Corrected exact-head Android 46413008484 passed; Windows 46413008340 and render profile 46413008226 in progress at review. Candidate not verified or merged. Main smoke at diagnostic merge bbd64e192d2ba721e437ac0de0429e5c53561fa9 passed (46412288980).
- Historical #190–192 selectively recovered in merged #223–226; #183 testing guide refreshed on main. Closed these four superseded PRs without merging historical branches; original heads retained for audit. See BRANCH_AUDIT.md.
- TESTING_GUIDE.md contains artifact links and save/signing cautions; update links when baseline changes. Artifacts expire.
- #219 was an accidental duplicate from older main and closed without merging; its branch and commits are retained for audit. Canonical GPS is already in main.
- Additional branch inventory: read BRANCH_AUDIT.md before recovering any older parallel feature. It records historical heads, divergence, CI and selective-port priorities; no old branch is authorized for wholesale merge.
- NEXT: inspect corrected #241 exact-head Windows/profile results and reconfirm Android, repair any actual transform/material/resource or validation failures. Verify nine comparator tests, 24 actual sample rows, frame 263 and all previous captures; compare measured draw calls/FPS and check culling/visual appearance before claiming performance improvement. No production changes beyond shrub batching, no device FPS claim. Staged original shrub patch applied; do not duplicate. Verified 0.6.11 links remain in TESTING_GUIDE.md, retain signing/save cautions.

## Product guardrails

Godot fictional open-world game, Windows and Android, eventual crossplay. Keep gameplay approachable (not an excessive life simulator), fictional English place and brand names, and prioritize actual in-engine visuals and performance rather than concept images. Do not confuse this repository with Milovice RP / Crossvex or FOXEY Arcade.

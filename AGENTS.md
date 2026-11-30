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

- Last verified baseline: 0.6.10, head ea3e25d75ec411d79327b87b1b9caf23cd3f955a. Android 46333516629 and Windows 46333516633 passed, including exported launch and 261 captures. PR #238 merged at 2179ffd017463d8f7bca2935d22fcc6e638281cf. Five infill checks, 272/4/36 geometry, exact 36+8 roof/gable panels with 2/12 resources and 33 dedicated race checks passed. Actual image appearance and physical-device FPS not manually verified.
- Canonical development head: #239 (0.6.11 Residential Gardens), branch feature/residential-gardens-0611, head 6d38901c50655c8b905c58c194cbaba52167c70e. Applied six guarded replacements for eight soil beds, 24 seasonal shrubs in two MultiMesh batches, shared soil/foliage resources. Three new smoke checks (1116 expected), 33 dedicated race checks, 262 captures. No new colliders or gameplay/save changes. DEVELOPMENT_STATUS.md and TESTING_GUIDE.md updated; staged garden patch marked applied on branch.
- Exact-head CI latest observed: Android 46397870615 passed; Windows 46397870745 in_progress (Capture actual game frames). Candidate not verified or merged.
- Historical #190–192 selectively recovered in merged #223–226; #183 testing guide refreshed on main. Closed these four superseded PRs without merging historical branches; original heads retained for audit. See BRANCH_AUDIT.md.
- TESTING_GUIDE.md contains artifact links and save/signing cautions; update links when baseline changes. Artifacts expire.
- #219 was an accidental duplicate from older main and closed without merging; its branch and commits are retained for audit. Canonical GPS is already in main.
- Additional branch inventory: read BRANCH_AUDIT.md before recovering any older parallel feature. It records historical heads, divergence, CI and selective-port priorities; no old branch is authorized for wholesale merge.
- NEXT: inspect #239 exact-head Android/Windows workflows, repair any actual garden count/clearance/material failures, verify frame 262 and inspect visual appearance if accessible. Do not apply staged garden patch again. Once verified and merged, apply and validate independent performance diagnostic in docs/staged-render-profile.md (real frame intervals, renderer counters, three quality levels and two camera views, distinct frozen/live modes and fresh world per sample; 12 samples, no device FPS claim or absolute shared-runner threshold) and staged comparison utility docs/staged-render-comparison.md (same host/renderer/resolution, strict 12-key sample matrix, exact baseline/candidate, descriptive metrics only) ; fixed Godot 4.3 renderer metadata (no get_current_rendering_method API; explicit Compatibility CLI plus RD check), compare adapter API and engine too. Independent paired CI workflow staged in docs/staged-render-profile-workflow.md, only apply after #239 verified and reconcile candidate SHA. Run and validate actual profiles before expanding population or map. Shared mesh resources do not demonstrate fewer draw calls or verified device FPS. Verified 0.6.10 artifact links updated in candidate TESTING_GUIDE.md; retain signing/save cautions.

## Product guardrails

Godot fictional open-world game, Windows and Android, eventual crossplay. Keep gameplay approachable (not an excessive life simulator), fictional English place and brand names, and prioritize actual in-engine visuals and performance rather than concept images. Do not confuse this repository with Milovice RP / Crossvex or FOXEY Arcade.

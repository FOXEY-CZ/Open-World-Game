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

- Last observed stable gameplay baseline: 0.6.0, verified head 02c359d704070bba41daa4ce35cf1c7480d106cf, Windows 46256928489 and Android 46256928485 both passed, including Windows launch and 254 required frames. PR #228 merged at 72018fcfdc41fe7bd2f6d32ddcb758905ecee567.
- Canonical development head: #229 (0.6.1 Race Map), branch feature/race-map-061, head 370f60af06a5c933686eae572d35c7f6fb94d88f. Public map south edge z=165 (exclusive, includes asphalt endpoint z=164), public router south endpoint z=164; minimap shares map bounds. Adds Pineway and City Circuit destinations without renumbering original five, locked city hint, gold active race polyline and next gate on public map, blocks map/navigation destination edits during race. No NPC graph or save schema changes. Seven additional smoke assertions (1091 expected), required capture 255.
- Original candidate c2ea4e1efa0c791a6f7951eb0b983cd0c3450186 passed Android 46258100221 but Windows 46258100292 failed three outdated smoke assertions (two menu button counts and old map boundary). Repair c1269f64073f6b26517f4949566b088276a2bb44 updates counts 8 to 10 and tests minimap visible at z156, hidden at z166. No production code change; no removed assertions. Exact-head CI latest observed: Android prototype APK 46258522434: success; Windows prototype build 46258522430: in_progress. Physical playtest and complete AI lap with traffic remain unverified.
- Historical #190–192 selectively recovered in merged #223–226; #183 testing guide refreshed on main. Closed these four superseded PRs without merging historical branches; original heads retained for audit. See BRANCH_AUDIT.md. Do not duplicate their features.
- TESTING_GUIDE.md contains artifact links and save/signing cautions; update links when baseline changes. Artifacts expire.
- #219 was an accidental duplicate from older main and closed without merging; its branch and commits are retained for audit. Canonical GPS is already in main.
- Additional branch inventory: read BRANCH_AUDIT.md before recovering any older parallel feature. It records historical heads, divergence, CI and selective-port priorities; no old branch is authorized for wholesale merge.
- NEXT: check both repaired exact-head workflows of #229, diagnose failures before new gameplay, verify frame 255. Merge only after both pass and ancestry reconciled. Then close pre-existing race navigation bypass in My vehicles (select_tracked_vehicle / clear_vehicle_tracking can change manual tracking during a race; unchanged since 0.6.0; guard UI and mutation entrypoints, test restore). Also consider dedicated full-lap Godot AI tests and weather-aware duel balancing (numerical review in BRANCH_AUDIT.md; keep solo record validation unchanged). Review live repository before changes.

## Product guardrails

Godot fictional open-world game, Windows and Android, eventual crossplay. Keep gameplay approachable (not an excessive life simulator), fictional English place and brand names, and prioritize actual in-engine visuals and performance rather than concept images. Do not confuse this repository with Milovice RP / Crossvex or FOXEY Arcade.

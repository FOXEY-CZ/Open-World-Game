# Repository maintenance — 2026-11-30

## Current state
- Canonical candidate #241, `feature/main-street-shrub-batching-0612`, head ff913ed3435c329fd7d38e7e7c38ccaf6310ea47, 0.6.12. Last fully verified baseline remains 0.6.11. Android 46413008484 passed. Windows 46413008340 completed import/smoke and rival tests and was capturing; independent profile 46413008226 pending. Do not merge until final gates pass and runtime tree provenance is checked.
- All 11 historical open PRs are now drafts, no changes to their heads or branch deletion. Only #241 is non-draft. See BRANCH_AUDIT.md; selective recovery remains possible.
- Current repository is public. Main is unprotected; ruleset enumeration empty; branch-protection endpoint returned 403. Connector has no repository settings write or release-publishing operation. Do not claim protection or releases were configured.

## Evidence and concrete defects
1. Windows and Android checkout default to the PR synthetic merge ref. Android successful run 46413008484, job 141828471078, checked out 048408de7d7ca59897e7785708335fb67cbd5d3b, not PR head ff913ed3435c329fd7d38e7e7c38ccaf6310ea47. GitHub comparison head...checkout shows only AGENTS.md changed; runtime/test code identical. APK manifest and signature verified. The render profile workflow explicitly checks out PR head. For Windows verify the actual logged checkout and compare runtime tree before merging. Distinguish event head SHA and actual build SHA in records.
2. Both platform PR path filters omit assets/**, so asset-only changes can skip mandatory builds. Changes to other workflow files also do not necessarily trigger both. Main smoke push filter omits assets/** and export_presets.cfg. Required checks with path filtering can remain pending indefinitely.
3. Manual visual-capture workflow has a 120-second capture timeout and 10-minute job timeout, and asserts only frames 01–03. Earlier 258-frame full captures took about 537 seconds. The candidate has 263 required frame names; the exact set in Windows workflow matches all 263 literal PNG filenames in tests/visual_capture.gd. Do not remove any.
4. All five workflows use read-only contents permissions but checkout does not disable credential persistence. Action tags are mutable; downloads pin Godot version but do not validate upstream archive checksums. Harden with validated upstream hashes/commit pins in a focused later increment, not guessed values.
5. Scanned all 68 tracked text files at ff913ed3435c329fd7d38e7e7c38ccaf6310ea47 for common private-key PEM markers, GitHub token formats, AWS access keys, Google API keys, JWT-like strings and credential URLs; no pattern matches. No obvious key/archive/executable filenames found. This is a limited snapshot regex/filename scan, not a full secret scan of history, forks, artifacts, account settings or all token formats. Stable signing secret configuration and device behavior not verified.
6. No GitHub releases exist; baseline artifacts expire December 7, 2026. APK signing uses ephemeral dev keys by default; do not silently change signing or ask users to uninstall before backup. No paid services enabled.

## Maintenance order
- Finish and reconcile #241. Do not cancel long-running checks for documentation changes.
- Apply the guarded workflow changes in docs/staged-ci-maintenance.md on a focused infrastructure branch from the verified canonical baseline, with no gameplay version bump. Require both platform checks, 263 captures (or current larger manifest), 1118 smoke assertions (or current larger suite), all dedicated race checks and profile checks when relevant.
- Set a main ruleset in GitHub Settings > Rules > Rulesets after confirming the actual check names and making PR gates unconditional. Require PRs and both final platform checks, block force pushes/deletion; preserve a deliberate owner recovery path and adapt AGENTS.md doc-only handoffs to the policy. Do not enable a rule that traps documentation PRs or prevents legitimate maintenance. Settings changes require owner/admin access unavailable here.
- Enable secret scanning/push protection and Dependabot where supported; verify availability and review full reachable history before declaring the repo clean. Never paste secrets into chat or public issues.
- Publish deliberate verified development releases only with source revision, checksums, installation and save/signing cautions. Release assets require actual upload; links to expiring Actions artifacts are not permanent downloads.
- Improve visual-suite duration using actual timing data without reducing checks or capture settling. Keep Android/Windows compatibility and eventual crossplay in mind.

No new gameplay code, branches, release, signing changes, billing changes or repository settings modifications were made by this maintenance audit.

### Updated CI observation

Profile 46413008226 completed successfully (job 141828469999); nine comparator tests and 24 actual sample rows, exact checkout baseline 6d38901c50655c8b905c58c194cbaba52167c70e and candidate ff913ed3435c329fd7d38e7e7c38ccaf6310ea47. All 12 paired rows show lower mean draw calls (approximately 27.5–116 fewer). Live city FPS low 12.64→13.16, balanced 6.17→6.21, high 5.57→5.62; live residential FPS mixed/slightly lower. No general FPS improvement or device claim from a single software-rendered pair. Artifact https://github.com/FOXEY-CZ/Open-World-Game/actions/runs/46413008226/artifacts/15376053078 expires Dec 7. Windows capture stage passed and export in progress at review, launch not confirmed. Preserve current candidate, finish final checks before merging or implementing staged maintenance.

### Verified baseline advanced

#241 merged at f5cf6d32a900c3008893775c0aeb7fa3c2ef2dbe after both platform workflows and profile passed. Both actual platform checkouts 048408de7d7ca59897e7785708335fb67cbd5d3b differ from PR head only in AGENTS.md; merged tree differs only in maintenance documentation. Windows logs confirm both shrub assertions, zero smoke/race failures and 263 successful captures; exported EXE checksum/launch passed. TESTING_GUIDE.md refreshed. Next apply CI maintenance; no gameplay version bump.

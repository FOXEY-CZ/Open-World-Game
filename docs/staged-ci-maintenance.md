# CI maintenance specification — implemented on candidate, verification pending

Reviewed against candidate ff913ed3435c329fd7d38e7e7c38ccaf6310ea47. Apply only once #241 passes and is merged/reconciled; re-read actual workflow source and guard every edit. No gameplay version bump. The specification is retained for audit. The maintenance PR implements the shared manifest and adds a targeted visual PR trigger for migration validation. Do not apply twice.

## A. Build provenance and complete PR coverage

In .github/workflows/windows-build.yml and android-build.yml replace the single checkout step with:

```yaml
      - uses: actions/checkout@v4
        with:
          ref: ${{ github.event.pull_request.head.sha || github.sha }}
          persist-credentials: false
      - name: Verify source revision
        env:
          EXPECTED_SHA: ${{ github.event.pull_request.head.sha || github.sha }}
        shell: bash
        run: |
          set -euo pipefail
          test "$(git rev-parse HEAD)" = "$EXPECTED_SHA"
          git rev-parse HEAD
```

Remove only the pull_request paths filters from these two workflows (preserve branches: [main], workflow_dispatch inputs, existing push filters and concurrency). Both gates then run for all PRs targeting main, including documentation-only PRs, which is intentionally more work but supports future mandatory status checks. Keep smoke push checks for actual main integration and add assets/** and export_presets.cfg there. Require base currency or separately validate merged runtime tree before merging; exact-head testing alone does not certify conflicting base changes.

Set persist-credentials: false on checkout in godot-smoke.yml, visual-capture.yml, and render-profile.yml (preserve render-profile fetch-depth/ref). Verify no later step pushes or uses authenticated git operations; render-profile uses local worktrees and full checkout.

## B. Repair manual visual capture workflow

Match one occurrence each: timeout-minutes: 10 -> 25; timeout 120s -> timeout 900s. Add explicit shell: bash, set -euo pipefail and strict SCRIPT ERROR/Parse Error/ERROR checks to import (tee /tmp/import.log), and use --audio-driver Dummy for actual capture. Add a failure-only diagnostic artifact for /tmp/import.log and /tmp/capture.log, retention 7 days. Maintain actual rendered resolution 1280x720.

After rendering, require the entire current named frame set, not just 01–03. Use the existing Windows workflow checks as the starting manifest (all 263 paths exactly matched to literal PNG names in tests/visual_capture.gd at reviewed head). Prefer extracting the common explicit manifest to tests/visual_frames.txt and validating nonempty expected files with a shared script in both workflows. The migration test must compare old explicit Windows list, new manifest and source literals exactly, reject duplicates/missing names and require at least the existing count; add missing-frame negative test. Never lower the 263-frame requirement to speed CI. Use current suite count if #241 is superseded.

## C. Local repository hygiene

Append ignore entries for *.keystore, *.jks, *.p12, *.pfx, *.pem, *.key, .env, .env.*, !.env.example, __pycache__/, *.py[cod], /render-reports/ and *.apk. These are preventive only, not a way to remove already tracked secrets; inspect legitimate asset needs first. Retain all current ignore entries.

## Verification gates

- Validate YAML parsing and GitHub workflow semantics; confirm five read-only permissions blocks, checkout provenance and no secret-bearing logs. No new secret values.
- Validate path-only assets and workflow PR changes trigger both build checks; documentation-only PR behavior is intentional. Confirm current push triggers and manual stable signing input unchanged.
- Windows/Android exact SHA checkout, source manifest and checksum; compare base and merge tree, full smoke and race suites, all visual frames and Windows launch. Manually run repaired visual workflow and verify complete artifact. If dispatch unavailable, record that limitation rather than claiming success.
- Profile comparator and exact revision checks still pass; no changes to release version, runtime or saved data.
- Action SHA and engine archive checksum pinning require fetching verified official values first. Do not invent digests.

This is a reviewed change specification, not an already applied workflow patch.

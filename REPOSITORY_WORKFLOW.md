# Repository workflow — 2026-11-28

The repository is private. **develop** is the canonical active development branch, starting at the complete 0.4.8 candidate (78791460577e3ce3cfb6003f37bcaf699181cc32). **main** is the previous baseline, intentionally unchanged until exact-revision testing and approval. Do not use a previous feature branch as a base for ordinary development. Commit small cohesive changes to develop with an expected-head lease; update DEVELOPMENT_STATUS.md. Use a single rolling integration pull request against main. Keep all old branches and commits; close old PRs only when their exact head is proven to be an ancestor of develop. Divergent work remains open for individual review.

## Build scheduling
- Android prototype APK: one automatic attempt when the integration PR to main opens or reopens, or manual dispatch with branch develop. Ordinary pushes/synchronizations do not start a build.
- Windows prototype build: manual, select develop; full_visual and windows_launch enabled for release evidence.
- Godot smoke test: manual rendered smoke, no export template download.
- Godot visual capture: manual full 270-frame validation; do not duplicate if Windows full_visual is already running.
- Do not retry failed runner admission in a loop. The admission checkpoint precedes checkout or downloads. If the run has no worker and no checkpoint, inspect annotations in the GitHub UI, account usage and budgets, and repository Actions settings. The current connector cannot read those endpoints. An explicit ubuntu-24.04 runner replaces the moving ubuntu-latest label; this is a controlled diagnostic, not a confirmed infrastructure repair.
- Maintain signature, manifest, ABI, import, smoke, and Windows launch checks. No disabled release gates. Local alternative: BUILD_RECOVERY.md.

## Current state
Before cleanup: 140 branches, 73 open pull requests; current main 0981cd5af6dff8879b08f429799eee6b64c3be03 is in the candidate ancestry. Latest 0.4.8 Android run 46140385794 and Windows run 46140385858 failed without runner assignment or steps. Last successful APK 0.3.5 artifact 15260422592. No billing, visibility, default branch or production signing changes. No new binary until a build succeeds.

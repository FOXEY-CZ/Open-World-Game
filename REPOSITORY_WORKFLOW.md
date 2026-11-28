# Repository workflow — 2026-11-28

The repository is public as of 2026-11-28 (owner decision). Public source visibility is not release approval. **develop** is the canonical active development branch, starting at the complete 0.4.8 candidate (78791460577e3ce3cfb6003f37bcaf699181cc32). **main** is the previous baseline, intentionally unchanged until exact-revision testing and approval. Do not use a previous feature branch as a base for ordinary development. Commit small cohesive changes to develop with an expected-head lease; update DEVELOPMENT_STATUS.md. Use a single rolling integration pull request against main. Keep all old branches and commits; close old PRs only when their exact head is proven to be an ancestor of develop. Divergent work remains open for individual review.

## Build scheduling
- Android prototype APK: one automatic attempt when the integration PR to main opens or reopens, or manual dispatch with branch develop. Ordinary pushes/synchronizations do not start a build.
- Windows prototype build: manual, select develop; full_visual and windows_launch enabled for release evidence.
- Godot smoke test: manual rendered smoke, no export template download.
- Godot visual capture: manual full 270-frame validation; do not duplicate if Windows full_visual is already running.
- Do not retry failed runner admission in a loop. The admission checkpoint precedes checkout or downloads. If the run has no worker and no checkpoint, inspect annotations in the GitHub UI, account usage and budgets, and repository Actions settings. The current connector cannot read those endpoints. An explicit ubuntu-24.04 runner replaces the moving ubuntu-latest label; this is a controlled diagnostic, not a confirmed infrastructure repair.
- Maintain signature, manifest, ABI, import, smoke, and Windows launch checks. No disabled release gates. Local alternative: BUILD_RECOVERY.md.

## Current state
Before cleanup: 140 branches, 73 open pull requests; current main 0981cd5af6dff8879b08f429799eee6b64c3be03 is in the candidate ancestry. Latest 0.4.8 Android run 46140385794 and Windows run 46140385858 failed without runner assignment or steps. Last successful APK 0.3.5 artifact 15260422592. At the time of consolidation no billing, visibility, default branch or production signing changes were made. No new binary until a build succeeds.

## Consolidation result
67 exact-ancestor PRs closed after ancestry verification; all original branches preserved. Seven PRs remain open: #138 (rolling integration) and six divergent heads #129, #101, #48, #47, #29, #28 (do not merge automatically). Android admission diagnostic run [46143659443](https://github.com/FOXEY-CZ/Open-World-Game/actions/runs/46143659443), job 140974901130, failed on ubuntu-24.04 with no runner name and no steps; logs returned 404 BlobNotFound. Explicit runner label did not fix the upstream admission issue. Inspect run annotation and billing/usage in the owner UI before dispatching again. No spending changes. The default branch remains main; active source is develop.

## Public repository transition
Owner changed visibility to public after the account billing screen confirmed included compute was exhausted ($12 of $12). Repository metadata now confirms public. Standard hosted runner admission must be verified by a new run; no spending changes. Keep on-demand build policy, read-only workflow permissions and development release gates. Do not add credentials or private assets to public history.

- Public standard runner recovered on Android run 46145001774 (0.4.8 export passed). Continue on-demand CI; no paid runners or billing changes.

## 0.5.6 checkpoint policy
Rendered Godot smoke also runs on explicit opening/reopening of the same-repository develop integration PR into main, using the exact PR head with read-only permissions and no persisted checkout credentials. No automatic smoke on each push; Windows and full captures remain manual. Standard public runner only. Do not equate APK export with gameplay smoke success.

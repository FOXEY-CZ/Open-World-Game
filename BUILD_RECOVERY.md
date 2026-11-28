# Build recovery — 0.4.4

## Observed failure
0.4.3 Android run [46139468752](https://github.com/FOXEY-CZ/Open-World-Game/actions/runs/46139468752) and Windows run [46139468775](https://github.com/FOXEY-CZ/Open-World-Game/actions/runs/46139468775) failed within 3–4 seconds. Both Linux jobs have an empty runner name and no recorded steps. Job log requests returned 404 BlobNotFound. Windows launch was skipped. This is evidence of a pre-step failure, not proof of an exhausted quota, a Godot parse error or a GitHub outage. The API connection cannot read check-run annotations, account billing or runner admission diagnostics.

Repository owner: open the failed run in the browser and inspect the job annotation; check GitHub Settings → Billing and licensing → Usage and Budgets, and repository Settings → Actions → General. No spending limit, billing, repository visibility or runner configuration has been changed. Do not retry repeatedly until the reason is known.

## Independent local export (Windows or Linux)
Use a fresh private clone on the current candidate branch; keep the worktree clean. Install Python 3.9+, Git, Godot 4.3 stable (editor) and its matching official export templates. On Windows use the Godot console executable where available. Android also needs JDK 17, Android SDK platform 34, platform-tools and build-tools 34.0.0. In Godot Editor Settings → Export → Android set Java SDK path, Android SDK path and a development-only debug keystore. Keep signing keys outside the repository; use a stable local development key for upgrades, never a production key. No credentials in the script.

From the repository root (example Windows PowerShell, adjust paths):

    python tools/build_local.py --godot "C:/Godot/Godot_v4.3-stable_win64_console.exe" --target windows --smoke
    python tools/build_local.py --godot "C:/Godot/Godot_v4.3-stable_win64_console.exe" --target android --android-sdk "C:/Android/sdk" --java "C:/Java/jdk-17/bin/java.exe" --smoke

Linux uses the equivalent Godot Linux binary, Java executable and SDK path. Rendered smoke requires a graphics display; on headless Linux supply a working Xvfb/Mesa environment. Omitting --smoke permits an export-only check but is not gameplay validation. The script checks source version and clean Git state, imports with strict error checks, optionally runs the full smoke suite, exports to a new isolated build/local directory, verifies the APK signature/manifest/ABI or Windows PE machine header, and writes checksum/source/build-status evidence only after validation. It does not install dependencies, configure editor signing, run the exported Windows game, install the APK, or run the 270-frame capture. A failed build may leave diagnostic files or an unverified binary; do not distribute it without BUILD_STATUS.txt and matching checksum.

## Latest verified older Android binary
[0.3.5 APK archive](https://github.com/FOXEY-CZ/Open-World-Game/actions/runs/46137682964/artifacts/15260422592), expires 2026-12-05 11:00 UTC. Different debug keys may require uninstalling the old version and losing local save data. Not the current candidate.

## Status
No local Godot binary or Android SDK available in this assistant execution environment. GitHub download fails DNS resolution. Local build script is not yet executed with real dependencies; no new APK or EXE, and no claim that hosted CI is fixed. Keep all existing release gates.

## 0.4.5 structural validator
Run `python tools/test_build_validation.py -v` without Godot or the Android SDK. Twelve synthetic fixture tests passed locally. The export helper now checks PE32+ headers, section-table bounds and executable flags; APK archive manifest and native library presence, ZIP integrity, duplicate entries and ABI consistency. These are structural checks only; actual signature and aapt manifest verification remain mandatory and actual exported game execution is still required.

## Repository consolidation
Select develop for all current local or manually dispatched builds. See REPOSITORY_WORKFLOW.md for the reduced CI schedule. The automatic Android attempt on opening the integration PR serves as an admission diagnostic and still performs all APK checks if admitted. Do not repeatedly retry failed admission.

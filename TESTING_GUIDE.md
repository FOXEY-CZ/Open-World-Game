# Development build testing

Last checked: 2026-11-28.

## Verified baseline: 0.1.7

- Windows x64: [ZIP artifact](https://github.com/FOXEY-CZ/Open-World-Game/actions/runs/46178254379/artifacts/15275894615). Export, smoke suite, rendered captures and Windows headless launch passed.
- Android ARM64: [ZIP artifact](https://github.com/FOXEY-CZ/Open-World-Game/actions/runs/46178254409/artifacts/15276761846). Export and package verification passed; physical phone gameplay remains unverified.
- Extract the ZIP before launching the EXE or installing the APK. GitHub login may be required; artifacts are retained for seven days.

## Candidate 0.2.0

- [Android candidate artifact](https://github.com/FOXEY-CZ/Open-World-Game/actions/runs/46178910220/artifacts/15276877065).
- [Windows validation](https://github.com/FOXEY-CZ/Open-World-Game/actions/runs/46178910218).
- [Candidate pull request](https://github.com/FOXEY-CZ/Open-World-Game/pull/182).
- Do not interpret an APK export as gameplay validation. 0.1.8 failed five smoke checks, 0.1.9 failed two. 0.2.0 contains additional navigation corrections; do not merge failed intermediate versions unchanged.

## Android signing and saved games

The current development workflow generates a fresh debug keystore per run. Android may refuse to install a new APK over an existing installation signed by another key. Do not uninstall a previous build if its save matters: uninstalling can delete local app data. A persistent signing identity stored in protected CI secrets (not in the repository) and a verified save backup/restore flow are prerequisites for reliable in-place updates. Do not publish private signing keys.

## Manual acceptance checklist

Record version, source commit, device/OS, graphics setting, FPS cap, and actual FPS range. Use the same location and conditions for comparisons. Report failures with reproduction steps.

- New game, movement, camera switching, vehicle entry and exit, touch controls.
- Save, return to title, load; verify wallet, owned vehicle and story state.
- Watch a civilian walking on a sidewalk, greet them, then verify route resumes.
- Observe obstacle detours, verify NPC does not fall through ground, repeatedly reverse direction or stop permanently.
- Trigger a fictional in-game vehicle theft and verify police response, foot pursuit, surrender and fine.
- Check low/high graphics and nearby/distant NPC animation; compare frame rate without treating expected pose cadence as measured FPS.
- Run for at least 15 minutes on a physical Android device and Windows PC; note crashes, thermal throttling, input issues and battery impact.

No real-device performance claim is made until a measurement is recorded.

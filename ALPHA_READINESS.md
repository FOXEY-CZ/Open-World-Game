# Roads Yet Unknown — 0.6.1 alpha readiness
Date: 2026-11-28. Development candidate in a public source repository; not a public game release.

## Scope
- 115200 m² authored world, 33 named landmarks, 21 story clues, 17 discovery-gated map markers.
- Single-player only; Windows x64 and Android arm64 intended exports.
- Navigation, exploration and statistics included at source level, with optional schema-1 save fields.

## Evidence and blockers
| Gate | State |
| --- | --- |
| Android 0.3.5 export and signature | Passed run 46137682964; artifact 15260422592, expires 2026-12-05 11:00 UTC |
| Windows 0.3.5 import and smoke | Passed; full captures still running at last observation |
| Android and Windows 0.3.6–0.3.9 | Failed before any job steps (3–4 s); no usable logs |
| Android 0.3.8 retry | Failed, attempt 2 |
| Android and Windows 0.4.0 | Failed runs 46138605183 / 46138605345 |
| Android and Windows 0.4.1 | Failed before any job steps (46139192851 / 46139192833) |
| Android and Windows 0.4.2 | Failed before any job steps (46139299169 / 46139299173) |
| Android and Windows 0.4.3 | Failed before any job steps (46139468752 / 46139468775) |
| Android and Windows 0.4.4 | Failed before any job steps (46139626892 / 46139626905) |
| Local artifact validator synthetic tests | 12 passed; not actual exports |
| Android and Windows 0.4.5 | Failed before any job steps (46139794536 / 46139794551) |
| Android and Windows 0.4.6 | Failed (46139887836 / 46139887860) |
| Android and Windows 0.4.7 | Failed before any job steps (46140129716 / 46140129822) |
| Android and Windows 0.4.8 | Failed before any job steps (46140385794 / 46140385858) |
| develop Android admission attempt | Failed before any job steps (46143659443, ubuntu-24.04) |
| Android 0.4.8 public runner export | Passed (46145001774; artifact 15263307066; checksum verified) |
| 0.4.9 Android export | success (46145475220) |
| 0.5.0 Android export | Passed (46145617017; artifact 15263168768) |
| 0.5.1 Android export | Passed (46146035115; artifact 15264235104) |
| 0.5.2 Android export | Passed (46146299707; artifact 15264375158) |
| 0.5.3 Android export | Passed (46146973085; artifact 15263742512) |
| 0.5.4 Android export | Passed (46147208092; artifact 15264406498) |
| 0.5.5 Android export | Passed (46147369701; artifact 15264436628) |
| 0.5.6 Android export | Passed (46147988673; artifact 15263999955) |
| 0.5.6 rendered smoke | Failed: 3 contextual label fixture assertions; 926 PASS entries (46147988667) |
| 0.5.7 Android export | Passed (46148450039; artifact 15264852089) |
| 0.5.7 rendered smoke | Passed: 935 PASS entries, 0 failures (46148450025) |
| 0.5.8 intermediate revision | Not built separately; included in 0.5.9 |
| 0.5.9 Android export | success (46148895278) |
| 0.5.9 rendered smoke | in_progress (46148895268) |
| 0.6.0 Android export | Passed (46149190437; artifact 15264718876) |
| 0.6.0 rendered smoke | Passed: 955 PASS entries, zero failures (46149190454) |
| 0.6.1 exact head import, smoke, export, launch and full reference capture | Pending |
| Real desktop rendering/input/performance | Pending |
| Real Android installation, touch, resume and performance | Pending |
| Audio listening and actual latest map appearance | Pending |

Previous runner admission failure resolved after owner made repository public; standard hosted Android run succeeded. Earlier account included compute was exhausted. Do not mark the candidate verified on the basis of an older binary. No billing changes made.

## Source and build procedure
Use this branch, not main or an arbitrary older branch. Godot 4.3 is the pinned baseline. Import project.godot and run F5. The source revision and binary SHA256 must match the expected build metadata. Manual Windows workflow should run with full_visual=true and windows_launch=true for release validation. All 270 expected reference images must exist, with the completion marker and zero smoke failures. Development APK signing is per-run; preserve local saves before uninstalling any previous build.

## Manual acceptance checklist
- Start a new personal world; save and continue; verify protected saves and backup recovery.
- Walk, sprint, jump, change camera, drive, brake, exit; verify controls on desktop and actual touch hardware.
- Check time/weather, graphics settings, text localization and pause/resume.
- Open map with M or menu; zoom/pan, tap to choose a destination, drag without changing destination, clear destination.
- Follow route across town and rural segments; verify no false shortcuts, especially mountain connections; check direct fallback.
- Explore and revisit land; save, load and verify grid/statistics. Verify F9 and Continue clear temporary route. Ensure old saves load.
- Inspect actual screenshots and listen to procedural audio; measure FPS on target devices.
- Verify story journal and current Meridian milestone without revealing future content.

No public release or merge to main until an explicit release decision and current-revision evidence.

Independent local export instructions: BUILD_RECOVERY.md. A locally validated export structure is not full release approval.

Save recovery manual gate: validate primary/backup/temp priority, protect temp-only snapshots, interrupt backup staging and save replacement on each target filesystem; never use the player's actual slot for destructive tests.

Mobile lifecycle gate: test home/app switching, focus loss while driving or touching map, pending load interruption and explicit resume on a real Android device.

Canonical active development: develop. See REPOSITORY_WORKFLOW.md. Manual full release gates are mandatory; no merge to main solely to trigger CI.

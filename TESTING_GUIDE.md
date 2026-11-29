# Development build testing

Last checked: 2026-11-29. Selectively refreshed the documentation from historical PR #183, not merged wholesale. These links are time-limited, not permanent releases.

## Verified baseline: 0.5.9

Source head: 747dc41d7cdf8681778aea40dd71f2805d53a884. Windows 46255454713 and Android 46255454756 passed, including Windows headless launch.

- [Windows x64 ZIP](https://github.com/FOXEY-CZ/Open-World-Game/actions/runs/46255454713/artifacts/15307713477).
- [Android ARM64 ZIP](https://github.com/FOXEY-CZ/Open-World-Game/actions/runs/46255454756/artifacts/15307389270).
- [Rendered frames ZIP](https://github.com/FOXEY-CZ/Open-World-Game/actions/runs/46255454713/artifacts/15307543762).

## Candidate: 0.6.0

Source head: 02c359d704070bba41daa4ce35cf1c7480d106cf; PR #228. Android package and Windows gameplay smoke passed; Windows capture/export/launch still pending when checked.

- [Android ARM64 ZIP](https://github.com/FOXEY-CZ/Open-World-Game/actions/runs/46256928485/artifacts/15308421953).
- [Windows workflow status](https://github.com/FOXEY-CZ/Open-World-Game/actions/runs/46256928489).

Artifacts were present and unexpired when checked and expire on December 6, 2026. GitHub login may be necessary. Extract ZIP first, then launch EXE or install APK. These are development builds, not store releases. Android export/signature verification is not a physical-device playtest.

## Android signing and saved games

PR builds use temporary debug keys, so a newer APK may not install over an existing app signed with another key. Do not uninstall until you have a verified save backup. Save your progress, use Save transfer > Export save code, and store the complete code privately. After installing, use Save transfer > Import save code from the title menu and confirm replacement only after validation. Do not share save codes publicly.

Current Android workflow also supports optional main-only manually dispatched persistent signing. It requires protected signing secrets and certificate fingerprint verification; no evidence here establishes that these secrets have been configured. Never commit signing keys. The first transition from temporary to persistent signing cannot update an app signed with a different certificate in place.

## Manual acceptance checklist

Record version, commit, OS/device, graphics preset, FPS cap, actual FPS range and reproduction steps. Use the same location and weather for comparisons.

- Walk, run, switch camera, enter/exit vehicle and check keyboard/touch controls.
- Save, return to title, load; verify wallet, owned vehicle, story, and saved race record.
- Greet a civilian, verify localized subtitles, local tip and manual navigation selection.
- Check traffic, pedestrian avoidance and police behavior in the fictional game.
- In 0.5.5, drive to Pineway Time Trial sign, stop in owned fueled car, start solo race; traverse four gates in order, verify countdown, $35 payout once and personal record. Repeat; timeout/exit should not pay. Load should cancel active race.
- In 0.5.6, choose duel, check locked three-second countdown, rival movement, lead/behind HUD, collisions, weather grip, win/loss results and $50 win payout only once. Solo record should not change. Check that taxi/delivery/farm/cleanup cannot start during race.
- In 0.5.7+, verify three rural difficulty choices and matching $35/$50/$75 rewards; cancellation should reset the rival.
- In 0.5.8+, unlock City Circuit after a rural solo completion, pass nine gates, check $65 payout, separate records, 50-second limit and save/load compatibility.
- In 0.5.9+, finish a city solo circuit, then enter a city duel. Verify all four turns and complete AI lap without unrelated traffic first, then repeat with traffic and wet/snow conditions; report stalled AI, collisions, false lead/behind, countdown, rewards and whether each difficulty is achievable. An isolated first-turn smoke test is not a full lap.
- In candidate 0.6.0, select a manual waypoint, enter either race, verify the next gate counter, arrow, distance and gold minimap route. Progress through gates; finish or cancel and check restoration of the previous waypoint. Existing map coverage ends before the rural finish; this is a known limitation, not a new navigation regression.
- Test actual route driving and whether the time limit is approachable, not only sampled checkpoint positions. Check low/high graphics and at least 15 minutes on physical PC/Android for frame rate, heat, input and crashes.

No physical-device performance claim is made until measured. CI status and canonical lineage are maintained in AGENTS.md; historical branch inventory is in BRANCH_AUDIT.md.

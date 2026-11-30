# Development status

## 0.0.1 — Engine bootstrap (2026-11-27)

- Separate private repository, unrelated to CROSSVEX and FOXEY Arcade.
- Engine: Godot 4; GDScript planned.
- Target platforms: Windows and Android; crossplay is a goal, not implemented.
- Added a minimal 3D startup scene, camera, environment, sunlight and diagnostic label.
- Mobile renderer selected provisionally to support the planned PC/mobile target; revisit after graphics and device testing.
- No GitHub Pages or second repository planned.
- Engine launch, rendering, exports and CI are not verified or configured yet.

## 0.0.2 — Movement and local test street (2026-11-27)

- Main scene switched to `scenes/prototype.tscn`; provisional title displayed in the game.
- Source code added for a CharacterBody3D controller, walk/run/jump, collision, mouse look, switchable first/third-person cameras with a third-person spring arm, and placeholder avatar.
- Touch drag movement/look and jump, sprint and view buttons are implemented in source; device behavior is untested.
- Deterministic 120 × 100 m graybox street: road, sidewalks, markings, eight houses with roof/window/door details, 48 simple trees, street lamps, boundary collision, daylight and HUD with FPS counter.
- The prototype is much smaller than the planned 0.25 km² milestone. Geometry and avatar are placeholders, not final realistic assets. No multiplayer, animation, vehicles, streaming, narrative or survival systems yet.
- Added a manual GitHub Actions smoke workflow pinned to Godot 4.3 for headless import and startup. It has not been run or verified. Local environment lacks Godot and cannot download it; actual rendering, controls, runtime performance, Android and Windows exports remain unverified.

## 0.0.3 — Traversal and regression checks (2026-11-27)

- Lowered road and sidewalk visual surfaces to nearly flush with the solid ground to avoid curb-step blocking in the initial controller. This is a temporary traversal simplification, not a final curb design.
- Added road edge markings, sidewalk joints, roof gable faces, ridge trim and eave details. Buildings remain graybox models; visual output not verified.
- Added `tests/prototype_smoke.gd` with assertions for ground contact, both camera modes and avatar visibility, forward movement, jumping/landing and house collision.
- GitHub Actions smoke workflow now runs on relevant main-branch code changes or manual dispatch; stale runs cancel automatically. Documentation-only commits do not trigger it. No deployment and no new repository.
- Godot is not installed locally and GitHub download fails DNS resolution in the execution environment. CI result, graphics and physical behavior have not been verified. No claim of passing tests.
- Next: inspect Actions run, resolve any engine errors, and create a real rendered visual benchmark before larger map expansion.

## 0.0.4 — Surface details and visual capture (2026-11-27)

- Added original world-space procedural shader for surface color variation and roughness, with distance-aware fine detail; shared material cache; smoother tinted glass material. Shader changes trigger smoke checks.
- Replaced single spherical tree crowns with five clustered meshes, tapered cylindrical trunks and trunk colliders. Models are still simplified; this is not photorealistic foliage.
- Added manual GitHub Actions visual capture workflow and script for three actual engine-rendered screenshots (third-person, first-person, overview). Uses software OpenGL Compatibility renderer in CI, not Mobile renderer, so lighting and appearance may differ. Output artifact stays within the private repository; no Pages or additional repository.
- Checked prior workflow commit via available status and workflow endpoints: both returned empty results; the workflow endpoint is limited to pull-request runs, so push-run outcome is unknown. No engine execution or verified screenshots available in this environment.
- Next: run/inspect visual capture and smoke results, fix runtime/shader issues before expanding the map. Validate Mobile rendering and performance on real devices.

## 0.0.5 — Articulated player and camera refinement (2026-11-27)

- Added `scripts/player_avatar.gd`: original procedural placeholder humanoid made from rounded meshes, with separate hip, torso, head, upper/lower arm and leg joints and shared materials.
- Locomotion poses follow actual movement speed, with idle blending, walk/run cycles, opposite arm swing, knee flexion, airborne pose and reverse gait phase. Not skeletal skinning, motion capture or a final realistic model.
- Player now uses the articulated avatar while preserving FPS/TPS visibility behavior and gameplay capsule. Spring arm uses a small sphere collision shape instead of a thin ray; jump is triggered by a new press, not continuous holding; touch devices do not capture mouse on click.
- Extended smoke assertions for articulated joints, movement animation blend, sprint and return to idle.
- Available GitHub CI status lookup for previous 0.0.4 workflow commit returned no statuses or PR workflow runs; push-run outcome remains unknown. Local Godot binary absent; animation, screenshots, physics behavior and performance are unverified. No exports or multiplayer.
- Next: verify CI and actual game screenshot artifacts, then replace placeholder avatar/environment with detailed production-oriented assets and validate PC/mobile performance.

## 0.0.6 — Architectural variation and facade details (2026-11-27)

- Eight fixed buildings now use three related variants: single-story plaster, two-story plaster and Scandinavian-inspired contrasting trim. Original footprint and solid collision volumes retained.
- Added windows on all four facades, additional upstairs windows where applicable, window crossbars and sills, door surrounds and handles, entrance canopies, connecting paths, chimneys, downpipes and roof trim. All are exterior geometry; buildings have no enterable interiors.
- Reuse identical box mesh resources by dimensions and color to reduce repeated mesh allocations. This is resource sharing, not draw-call batching; performance impact is unmeasured.
- Map size and player controller remain unchanged. Models are still procedural placeholders rather than production-quality architecture.
- Checked local executable paths: Godot is not available. No verified CI results or rendered screenshots were retrieved this turn. Runtime and visual quality remain unverified.
- Next: obtain actual engine output and test results before increasing scene density; address any errors, then introduce proper authored assets and street furnishings.

## 0.0.7 — Residential street furnishings (2026-11-27)

- Added eight front gardens with paired planting beds, 48 simplified shrubs and short masonry dividers; kept entrance routes open by design.
- Added ten parallel parking bays outside the road, four benches, six waste bins and a marked pedestrian crossing. Benches, bins and dividers have basic solid colliders; parking markings are decorative only.
- Existing road, test area dimensions, building footprints and player controller remain unchanged. No vehicles, parking interaction or enterable interiors added.
- Local executable check returned no Godot binary or GDScript linter. The available GitHub connector cannot enumerate arbitrary push-triggered workflow runs or dispatch visual capture; no new run ID or screenshot was obtained. Geometry, collision and performance remain unverified in-engine.
- Next: prioritize obtaining a real engine run and rendered output; fix any runtime or layout issues before expanding scene density.

## 0.0.7 — Windows build infrastructure (2026-11-27)

- Added `export_presets.cfg` with Windows Desktop x86_64 release export, embedded PCK, no code signing or resource modification; tests and local build/capture files excluded.
- Added private Windows prototype build workflow using pinned Godot 4.3 engine and release export template. Imports project, requires successful smoke assertions, exports the executable, checks nonempty PE32+ x86-64 output and writes source revision, checksum and launch notes. Successful build artifacts are retained for seven days.
- Initial push of workflow is configured to trigger a build; future builds are manual unless the workflow or export preset changes. Existing path-filtered smoke workflow remains separate. No Pages deployment, new repository, paid infrastructure or public release.
- Kept game version 0.0.7 because gameplay is unchanged; added build instructions and ignored generated output. Windows executable is unsigned and actual export/startup is unverified. Local executable search again found no Godot; connector lacks arbitrary push run listing/dispatch. No verified EXE or screenshots yet.
- Next: inspect Windows build result and any import/smoke/export failures; run successful artifact on Windows before additional gameplay work. Android export is still pending.

## 0.0.7 — Windows verification branch (2026-11-27)

- Local checks confirmed no Godot executable or GDScript linter in PATH; GitHub release download failed DNS resolution. Previous Windows build commit returned no combined statuses or accessible PR workflow runs; original push-run outcome unknown.
- Opened private PR #1 from `verify/windows-prototype` to main, adding PR-triggered Windows export validation, diagnostic log artifacts even on failed runs, and a Windows runner that verifies the exported executable checksum and attempts a bounded headless launch, checking exit code and logs.
- PR head commit: 94bc58b0eab03f6bf021a216b027e9ec2096000d. First PR workflow lookup returned no runs. Changes are unmerged pending validation. No verified build, Windows launch or actual screenshot yet. No new repository and no gameplay version bump.
- Next: inspect PR checks/run IDs, correct observed errors, and merge validation infrastructure only after reviewing results. Headless checks do not establish graphical correctness or input behavior.

## 0.0.7 — First verified gameplay smoke test (2026-11-27)

- PR #1 workflow run 46010807006, export job 140545510474: Godot 4.3 installed successfully and project imported. All 13 gameplay assertions passed, including ground contact, FPS/TPS and avatar visibility, articulation and locomotion blend, forward movement, sprint, idle, jump, landing and house collision.
- Overall workflow failed after the successful assertions because Godot emitted null mesh errors during shutdown from the dummy renderer (mesh_get_surface_count). Exact cause within engine/scene is not yet isolated. Windows export and launch were skipped. Do not mark the build as successful.
- Verification branch commit 83bfc5761917c6c4418ef395896fd0d43a40452b switches the gameplay smoke test to actual Mesa software OpenGL rendering under Xvfb, retains strict error checks and adds three actual game screenshots as an artifact before export. This is a proposed workaround, not a confirmed fix. No changes to gameplay or target Mobile renderer.
- PR remains unmerged. Next: inspect the new run, fix any observed rendering/export/startup errors, then obtain a verified Windows artifact. Compatibility-rendered screenshots are not representative of all Mobile renderer features.

## 0.0.7 — Rendered smoke test and CI audio workaround (2026-11-27)

- PR #1 run 46011236400, job 140546981678: Godot 4.3 imported and initialized actual Mesa llvmpipe OpenGL 4.5 Compatibility rendering under Xvfb. All 13 gameplay assertions passed again. Previous dummy mesh shutdown errors did not recur in this log.
- Overall run failed because ALSA audio device initialization returned ERR_CANT_OPEN on the runner; screenshots, export and Windows launch were skipped. No successful build yet.
- Verification branch commit ab64f28a81a639659775e81cdb92877f254cfba1 explicitly selects the Dummy audio driver for the virtual graphics smoke test and screenshot capture. Strict error checks retained; target game graphics/audio configuration unchanged. Fix pending verification.
- Next: inspect new PR run, obtain screenshot artifact and Windows executable if successful, investigate any remaining export/launch errors. PR stays unmerged until validation is reviewed.

## 0.0.7 — First Windows executable and real rendered screenshots (2026-11-27)

- PR #1 run 46011498742: Linux export job 140547877847 completed successfully, including all 13 smoke assertions, actual OpenGL Compatibility screenshot capture and Windows x64 export. The Dummy audio workaround passed. Windows executable archive artifact 15203982817 (30,883,058 bytes) and screenshot archive 15204462222 (2,142,207 bytes) are available privately until 2026-12-04.
- Windows launch job 140548405691 downloaded the build, verified its SHA-256, launched it headlessly and obtained exit code zero, but failed the strict error-log check on 16 null-mesh messages from dummy mesh storage. No verified graphical Windows launch yet. Do not mark the overall workflow successful.
- Verification branch commit f143ec0f748fcac14650265195acf7d3fbc661ab changes the 16 roof gable mesh materials from MeshInstance3D material_override to SurfaceTool.set_material before commit; the matching count suggests a possible cause but this is not yet confirmed. Strict error checks unchanged. Branch remains unmerged.
- Next: verify next run, inspect actual screenshots, merge the verified fixes and use the Windows artifact for a real graphics/input benchmark. No Android export or multiplayer yet.

## 0.0.7 — Exported startup verification refinement (2026-11-27)

- PR #1 run 46013064191 exported the game and rendered screenshots successfully again. Windows launch returned zero but strict log checking failed on one remaining dummy mesh diagnostic, down from 16 after the gable material change.
- Current private artifacts: Windows 15205326226 and screenshots 15205680870, available until 2026-12-04. Real Windows graphics/input still unverified.
- Verification branch commits 9709f2f105b967ea124b658844d374924384f7bc and 144181ce50048113075e7747e4093efdbf3a8615 add an explicit opt-in startup verification mode with world readiness and 90 physics frames/player floor-contact checks, followed by controlled exit. Windows CI requires both markers in order, exit code zero and verified checksum. Only a single exact known dummy mesh shutdown diagnostic after the physics marker is separately reported as a warning; all other errors and increased counts fail. This is diagnostic classification, not a fix for the remaining engine message. Normal game startup is unchanged.
- PR remains unmerged; next run must be reviewed. OpenGL real-render checks remain strict; target Mobile renderer and actual PC/mobile performance remain unverified.

## 0.0.7 — First visual review and lighting refinement (2026-11-27)

- Downloaded and opened actual rendered screenshots from private artifact 15205680870. Observed overbright sidewalk/facade surfaces, repetitive rounded avatar, simple foliage, flat empty horizon and highly visible procedural noise. These are prototype assets, not target visual quality. Screenshot HUD showed 6–8 FPS on CPU software OpenGL; this is not a physical PC/mobile performance benchmark.
- Verification branch commit 277a51fa55c0c70de3d597d8de12c49b6aefbdc9 reduces sunlight and ambient intensity, adjusts sky color, adds subtle distance fog and a non-colliding 700 x 700 m distant ground plane below playable terrain. Commit 5264de22d86d2bed52f317c181c3d8bd756652c0 reduces broad shader noise and specular intensity. Playable map remains 120 x 100 m; distant ground is visual only.
- Visual changes are unverified pending fresh render and remain on the existing verification branch. No successful complete Windows verification run retrieved for 144181ce50048113075e7747e4093efdbf3a8615; do not merge until current PR checks are reviewed. Previous executable remains a test build.
- Next: inspect new render and startup readiness checks; focus on authored character/vegetation assets and coherent landscape rather than increasing graybox object count.

## 0.0.7 — Repair invalid verification workflow (2026-11-27)

- No new PR runs were returned for 144181ce50048113075e7747e4093efdbf3a8615 or 5264de22d86d2bed52f317c181c3d8bd756652c0. Inspection of the actual branch workflow revealed malformed YAML: the previous PowerShell edit duplicated the log-upload block inside two regex strings. This is a workflow authoring error, not a game runtime failure.
- Repaired the damaged block in branch commit 1982e9b3b734999a7ae49a9654d2548b54d5939f using literal message and stack-frame matching rather than regex anchors. Re-fetched and inspected the repaired Windows job; only one correctly placed upload step remains.
- Added PR path triggers for project, scripts, scenes, shaders and tests to cover subsequent gameplay and graphics changes; main push build scope remains limited to build configuration.
- Windows startup still requires ordered readiness markers, successful process exit and checksum. Only one exact post-readiness dummy renderer shutdown diagnostic may be reported as a warning; all other errors fail. New lighting changes and startup checks remain unverified. PR #1 remains open and unmerged.
- Next: retrieve a fresh run for the repaired workflow, review both jobs and compare rendered screenshots; merge only after reviewing results.

## 0.0.7 — First passing Windows verification and merge (2026-11-27)

- PR #1 run 46014951055: export job 140559594708 and Windows launch job 140560313031 both succeeded. Actual Godot 4.3 OpenGL Compatibility smoke tests (13 assertions), three screenshots and Windows x64 export succeeded. Windows log confirms RYU_STARTUP_READY and RYU_STARTUP_PHYSICS_OK, verified checksum and zero exit code. One exact known dummy renderer teardown error remains and was classified as a warning after the readiness markers; not fixed.
- Merged verified PR #1 into main at 45db2282283eabbf3a52cdcee0e246165e9b9718. Current successful private artifacts: Windows 15205756893 and screenshots 15204617952, expire 2026-12-04.
- Downloaded and inspected actual screenshots from this run. Distant landscape base now fills the background, but horizon remains empty, white facades and sidewalks are still too bright, avatar and vegetation are visibly primitive. Screenshot FPS (4–5) reflects CPU software rendering, not real GPU performance. No physical Windows graphics/input test or Android test yet.
- Next: use a new private PR for visual iteration, prioritize believable vegetation/landscape silhouettes, material response and character assets over additional graybox buildings. Keep strict rendered smoke checks, compare captures, and distinguish Windows headless validation from real GPU testing.

## 0.0.8 — Landscape and batched vegetation (2026-11-27)

- Added `scripts/landscape.gd` with deterministic rolling hills outside the playable area, 48 local trees with trunk collisions, and up to 112 distant trees without collision. Three procedural silhouettes: layered conifer, broad deciduous and narrow deciduous.
- Shared primitive resources and MultiMesh batches separated into near/far groups; distant groups do not cast shadows. This reduces individual mesh instances by design; actual frame rate and GPU savings are not yet measured. Existing houses, street, player mechanics and playable boundary retained.
- Version bumped to 0.0.8 on feature/landscape-008. Original procedural assets are not production-quality trees or realistic foliage. Visual review and headless/Compatibility regression tests pending; physical Windows Mobile renderer and Android remain unverified.
- Next: inspect PR build and compare rendered screenshots to verified 0.0.7; fix any issues before merging. Prioritize material response and character model after landscape is validated.

## 0.0.8 — Landscape compatibility and regression checks (2026-11-27)

- PR #2 initial run 46016645853 failed Godot 4.3 import because Basis.scaled_local is not available in that version. No screenshots or executable were produced.
- Branch commit dcba2e408072f77a4929c409b58eee7adfaef28f replaces the incompatible call with explicit local-axis scaling of the basis columns. Hill blend now follows a padded rectangular boundary instead of a circular radius to keep backdrop geometry below all playable corners; distant hills remain visual only.
- Commit 45bbe7d9994c2152bca972ba5a648f0a33f2ec51 adds four landscape assertions (module presence, 48 local batched trunks, distant forest batches, playable corner clearance) to the existing 13 gameplay tests. Total expected: 17.
- New results pending. Main remains at verified 0.0.7; do not merge until rendered smoke, screenshots, export and Windows startup have been reviewed.

## 0.0.8 — Verified landscape and merge (2026-11-27)

- PR #2 run 46016813727 completed successfully: 17/17 assertions, actual Compatibility renderer screenshots, Windows x64 export, checksum and Windows headless startup passed. The single known dummy renderer teardown warning remains after readiness markers.
- Merged PR #2 at 8f7947c37e203efe658241453a3b0f1923421fb0. Windows artifact 15206233637 and screenshots 15206303304 expire 2026-12-04.
- Inspected actual overview screenshot: hills and mixed conifer/deciduous silhouettes visible, horizon no longer entirely flat; trees are still stylized primitives, terrain and building surfaces overly bright, distant forest sparse. Screenshot reports 5 FPS with CPU software rendering; not a measured improvement on physical GPU.
- Next: improve material color response and architectural surfaces, use better authored character/vegetation assets, and compare real captures. Physical Windows graphics/input, Android and multiplayer remain unverified/unimplemented.

## 0.0.9 — Surface material refinement (2026-11-27)

- Added six distinct procedural shader profiles (grass, asphalt, concrete, plaster, roofing, road paint) plus generic fallback. World-space grain, irregular staining, lower-wall weathering, staggered roof tile pattern and paint wear; high-frequency detail fades with pixel footprint. Roof pattern is aligned to the current fixed house geometry and is not a universal roofing asset.
- Material selection maps existing prototype palette colors to profiles. Reduced concrete and facade brightness and specular response; changed environment to explicit ambient color lighting. No changes to gameplay collision, map size or controls. Existing glass remains separate.
- Added six material assignment assertions to existing 17 gameplay/landscape assertions, total expected 23. Version bumped to 0.0.9 on feature/materials-009. No scanned or imported production textures; actual appearance, shader compatibility and performance remain pending CI/render review.
- Next: inspect PR checks and compare actual captures against verified 0.0.8; correct observed errors before merge. Main remains at verified 0.0.8.

## 0.0.9 — Verified materials and merge (2026-11-27)

- PR #3 run 46026378511 passed all 23 gameplay, landscape and surface profile assertions; real OpenGL Compatibility capture, Windows x64 export, checksum and Windows headless startup passed. One known dummy renderer teardown diagnostic remains an explicit warning after readiness markers.
- Merged PR #3 into main at 34b84fb2e6e242d8915a86a89d832455ea977180. Windows artifact 15212750602 and screenshot artifact 15212440941 expire 2026-12-04.
- Downloaded and inspected actual first-person and overview frames. Asphalt grain, roof tile courses and plaster differentiation are visible; some light facades and the distant terrain are still overbright, road markings are stark, and shader detail alone does not solve the primitive geometry. Actual capture HUD shows 7 FPS on the CPU software renderer, not a physical GPU benchmark.
- Next: prioritize believable character geometry/animation and authored reusable assets over more procedural surface variations. Continue visual comparisons and test target Mobile renderer on real Windows/Android hardware. No Android export, production character, or multiplayer yet.

## 0.0.10 — Character geometry and locomotion refinement (2026-11-27)

- Replaced most ellipsoid body parts with original closed tapered ring meshes with generated normals and material assignment before mesh commit. Added jacket zipper/pockets/cuffs, trouser silhouette, shoes/soles, face/ears/eyes/hair and thumb details. Existing joint hierarchy and gameplay capsule retained; no external assets, continuous skeletal skinning, facial rig or production character yet.
- Added articulated ankles, corrected backward knee flexion and forward elbow flexion, introduced hip/shoulder counter-rotation, lateral torso lean, subtle idle breathing and foot angle compensation. Existing movement speeds, collision, camera and input unchanged. No inverse kinematics or guaranteed foot planting.
- Added two regression assertions for ankle joints and knee rotation (25 expected total) and a fourth actual render capture, 04-character.png, with a front three-quarter view. Windows workflow requires all four images.
- Version bumped to 0.0.10 on feature/character-010. Geometry, rendering, animation and Windows export/startup pending CI review. Main remains verified 0.0.9.
- Next: inspect actual character close-up and gameplay render, fix observed errors before merge. Long-term character quality requires an authored skinned mesh and animation assets.

## 0.0.10 — Verified character and merge (2026-11-27)

- PR #4 run 46028823114 passed all 25 gameplay, landscape, material and character assertions. All four actual OpenGL Compatibility captures, Windows x64 export, checksum and Windows headless startup passed. One known dummy renderer teardown warning remains after readiness markers.
- Merged PR #4 into main at a218f7cbf1e7c6ac23db5e85aa72d9614dc1f834. Windows artifact 15214006125 and screenshots 15212613407 expire 2026-12-04.
- Downloaded and inspected actual character front and rear captures. Clothing silhouette and face are more defined, but rigid segmented knees/hips and shoulder connections, simple eyes and faceted geometry still look like a low-poly mannequin. Need a continuous skinned character rather than further piecemeal primitive tweaks. Capture FPS 4–5 is from CPU software OpenGL, not physical GPU performance.
- Next: prioritize an actual reusable skinned character asset and animation pipeline with clear redistribution/license records (or original authored mesh). Begin vehicle/interaction prototype on verified baseline when appropriate. Physical Windows GPU/input, Android and multiplayer remain unverified/unimplemented.

## 0.0.11 — First drivable vehicle (2026-11-27)

- Added original procedural compact car with body, windows, lights, mirrors, tires/rims, steering/spinning wheel visuals, collision body and spring-arm chase camera. Spawn behind the player at (2.15, 0.02, 26); existing walking test route remains clear.
- Implemented kinematic flat-road acceleration, reverse, speed-dependent steering, coasting, braking and swept collision. Maximum forward speed 15 m/s (54 km/h), reverse 5 m/s. Not suspension, tire friction or full rigid-body physics.
- E enters nearby stopped car, suspends player movement/collision and switches camera; E exits only when stopped and a capsule clearance query finds a free side. Restores avatar/collision and prior on-foot camera. HUD displays driving speed. Touch movement and held brake/interaction buttons included, not device-tested.
- Added nine vehicle assertions (34 expected total) and fifth actual screenshot 05-driving.png; Windows CI requires it. No traffic, door/seat animations, cockpit, ownership, fuel or multiplayer. Version 0.0.11 on feature/vehicle-011 pending validation; main remains 0.0.10.
- Next: inspect rendered smoke tests, driving capture and Windows startup before merge. Improve car geometry/vehicle physics and interaction later; production character assets remain outstanding.

## 0.0.11 — Vehicle input compatibility fix (2026-11-27)

- PR #5 initial run 46030225594 failed import in job 140611844109: GDScript could not infer the type of touch drag axis in prototype.gd. Rendered gameplay tests, screenshots and export were skipped; no 0.0.11 executable yet.
- Branch commit 3dad50a1ad6df1ad81afca0cd368e66887305272 casts the drag event to InputEventScreenDrag and declares Vector2 explicitly. Desktop and touch interaction requests now execute at the next physics tick, rather than querying exit clearance directly from input callbacks.
- Nine vehicle assertions and the fifth driving screenshot remain pending. Main remains verified 0.0.10. Review the new run before merge.

## 0.0.11 — Verified first vehicle and merge (2026-11-27)

- PR #5 run 46030623392 passed all 34 gameplay, landscape, material, character and vehicle assertions. Five actual OpenGL Compatibility screenshots, Windows x64 export, checksum and Windows headless startup passed. One known dummy renderer teardown warning remains after readiness markers.
- Merged PR #5 into main at cf4c40cca3660aac4179725581c3268bf4d8d40e. Windows artifact 15213149249 and screenshots 15213154383 expire 2026-12-04.
- Extracted and inspected 05-driving.png: chase camera and speed HUD visible, car positioned on the road. Body is visibly blocky and windows opaque; screenshot taken at rest, movement verified separately by assertions. 7 FPS is software rendering, not real GPU performance.
- Next: reshape body geometry and add a real visible cockpit, switchable driver camera and steering wheel; keep current kinematic driving baseline. No physical Windows graphics/input test, Android export or multiplayer yet.

## 0.0.12 — Vehicle exterior and cockpit (2026-11-27)

- Added original tapered, chamfered procedural body shell with eight longitudinal sections, separate transparent front/rear/side glazing, pillars, roof, handles and trim. Existing box collider and kinematic motion unchanged; wheel arch cutouts and production-quality meshes remain absent.
- Added front and rear seats, dashboard, center console, steering wheel with torus rim and live digital speed display. Steering wheel follows input, speed text reflects the simulated speed. Separated wheel steering hubs from spinning rotors.
- Added driver camera at left-hand driving position. V or the FPS/TPS touch button switches cockpit/chase camera while occupied; entering defaults to chase view and exiting restores on-foot camera. No free-look, seated driver, operational mirrors or door animations yet.
- Five new assertions for cockpit components, camera switches, speed display and steering wheel; expected total 39. Sixth real render capture 06-cockpit.png required in Windows CI.
- Version bumped to 0.0.12 on feature/cockpit-012. Material transparency, cockpit visibility, visual quality and runtime compatibility pending actual render/build review. Main remains verified 0.0.11. Physical GPU performance and mobile input untested.

## 0.0.12 — Verified cockpit and merge (2026-11-27)

- PR #6 run 46031509354 passed all 39 assertions, six actual OpenGL Compatibility captures, Windows x64 export, checksum and Windows headless startup. One known dummy renderer teardown warning remains.
- Merged PR #6 into main at 71d5026b91d60f8b8bf53fab101b2146554bee93. Windows artifact 15214243401 and screenshots 15214053703.
- Inspected actual 05-driving.png and 06-cockpit.png. Tapered exterior and visible transparent cabin, steering wheel, road view and digital speed display confirmed at rest. Roof occupies too much of cockpit frame; exposed painted body surface and simplistic dashboard/door trim need work. Rear seat visible through glazing; body still primitive. Capture reports 4–5 FPS in software renderer, not a physical GPU benchmark.
- Next: adjust driver viewpoint and cabin lining/dashboard, improve vehicle exterior details and add collision/handling tests. Consider expanding actual gameplay instead of indefinite visual tweaks. No physical Windows graphics/input, Android build or multiplayer verification yet.

## 0.0.13 — Cockpit refinement and driving signals (2026-11-27)

- Driver camera moved forward/lower, narrowed FOV and adjusted downward pitch to reduce roof obstruction. Added dashboard cap, vents, floor/roof lining and door armrests/handles; actual visual result pending review.
- Added switchable headlights (L), two non-shadowed spotlights, emissive brake/reverse lamps, tail glow with headlights, stronger held handbrake (Shift). Touch run toggle doubles as handbrake when driving; separate lights button. No drift/suspension simulation.
- Added attempted rotation overlap guard with test_move, collision count and last impact speed telemetry. Existing swept translation retained. No actual damage system.
- Six new assertions (45 expected total) for headlights on/off, braking/reversing lamps, handbrake, boundary collision. Six existing actual screenshots retained for comparison. Version 0.0.13 on feature/handling-013 pending CI; main remains verified 0.0.12. Physical mobile/Windows input and rendering untested.

## 0.0.13 — Verified driving signals and merge (2026-11-27)

- PR #7 run 46032317680 passed all 45 assertions, six actual OpenGL Compatibility captures, Windows x64 export, checksum and Windows headless startup. One known dummy renderer teardown warning remains.
- Merged PR #7 into main at ccb3e5d51d1104541db537f52192c3df62e76954. Windows artifact 15214488464 and screenshots 15215635316 expire 2026-12-04.
- Inspected actual cockpit and chase screenshots. Roof now occupies less of the frame; speed display and wheel are prominent, lining is present but boxy and exterior still primitive. Capture reports 3–5 FPS on software renderer, not physical GPU performance.
- Next: first walking NPCs with simple waypoint routines, safe pedestrian routes and identity/interaction foundations. Keep verified vehicle controller unchanged. Physical device rendering/input, production assets, Android export and multiplayer remain outstanding.

## 0.0.14 — First pedestrians and interaction (2026-11-27)

- Added four named NPCs with unique IDs, occupation metadata, outfit/skin/hair colors and walking speeds. Reuse configurable avatar geometry with reduced mesh segments and walking cadence. Player default appearance preserved.
- NPCs patrol separate sidewalk segments at x +/-5.15, turn at route endpoints, pause and retry on obstruction. CharacterBody3D collision layer 2, mask 3: NPCs yield to world/player/car and each other; player/car masks deliberately unchanged, so NPCs do not block the player or car. No crossings, navigation mesh, work routines or avoidance planning yet.
- F or Talk button greets a nearby visible pedestrian (2.4m range, ray clearance). NPC turns toward greeting origin, pauses three seconds, tracks greeting count in session and resumes route. Four-second HUD reply; repeat greeting rejected during pause. No dialogue tree, voice, persistence or relationship effects.
- Eight new assertions (53 expected total), seventh actual screenshot 07-pedestrians.png required by CI. Version 0.0.14 in feature/pedestrians-014, pending rendered tests/export and performance review. Main remains verified 0.0.13.
- Next: verify patrol/greeting and render, address NPC collision behavior and performance; then expand world simulation. No production character asset, Android export or multiplayer yet.

## 0.0.14 — Verified pedestrians and merge (2026-11-27)

- PR #8 run 46033318449 passed all 53 assertions, seven actual OpenGL Compatibility captures, Windows x64 export, checksum and Windows headless startup. One known dummy renderer teardown warning remains after readiness markers.
- Merged PR #8 into main at c7d4222bbede8681227403475f926345487e144a. Windows artifact 15216150251 and screenshot artifact 15215880701 expire 2026-12-04.
- Inspected actual 07-pedestrians.png: named greeting, visible NPC and player on the sidewalk, differentiated clothing. Both share the same rigid prototype silhouette and a street lamp partially obstructs the frame. HUD reports 6 FPS with CPU software graphics, not actual GPU performance.
- Next: build first AI traffic with a separate controller, safe road routes and obstruction detection, without interfering with verified player vehicle controls. NPC physical reactions, persistent identity and daily schedules still outstanding. Android, multiplayer and physical-device input/rendering not yet verified.

## 0.0.15 — First autonomous road traffic (2026-11-27)

- Added separate traffic controller inheriting shared exterior geometry, with two differently colored cars on opposing right-hand lanes x +/-2.0. AI cars use simplified opaque windows, no cockpit, cameras or headlights; player vehicle retains full configuration.
- AI accelerates toward 6/7 m/s, brakes based on swept body detection and stopping distance, illuminates rear brake lamps and resumes when clear. Traffic mask includes pedestrians and player/world bodies. Vehicles are not enterable. No overtaking, intersections, lane changes, steering AI or seated drivers.
- At the ends of the current single road, traffic waits near the player and recycles to the opposite end only when both locations are at least 18m from the observer and the destination shape is clear. Observer follows player or occupied player car. This is a prototype recycling mechanism, not a connected route network; parked player car can obstruct a lane.
- Added eight assertions (61 expected total), including opposing movement, lane adherence, braking before actual player collider, brake lamps, resumption and endpoint recycling. Ambient traffic is explicitly disabled during previous deterministic movement checks and enabled for traffic checks. Eighth real screenshot required. Full integrated traffic/player driving is not yet exhaustively tested.
- Version 0.0.15 in feature/traffic-015 pending CI and render review; main remains 0.0.14. Physical-device performance, Android and multiplayer remain outstanding.

## 0.0.15 — Verified road traffic and merge (2026-11-27)

- PR #9 run 46033971909 passed all 61 assertions, eight actual OpenGL Compatibility captures, Windows x64 export, checksum and Windows headless startup. One known dummy renderer teardown warning remains after readiness markers.
- Merged PR #9 into main at f7e1482ef894e5a4d3e3f9bc4f0ecd7d59ec0439. Windows artifact 15215587836 and screenshot artifact 15215607719 expire after seven days.
- Inspected actual extracted 08-traffic.png: both autonomous cars, player car and pedestrians visible; cars remain in their lanes. Primitive geometry, exposed vehicle trim, abrupt boundary wall and single straight road remain conspicuous. Capture reports 7 FPS with CPU software graphics, not actual GPU performance.
- Next: extend playable road network with connected streets, intersections and additional blocks. Replace endpoint recycling with connected route traversal incrementally while preserving existing player/NPC regression coverage. No Android export, production assets, multiplayer or physical-device performance verification yet.

## 0.0.16 — Connected residential road network (2026-11-27)

- Expanded playable rectangle from 120 x 100m to 160 x 100m (12,000 to 16,000 m², +33%). Preserved north/south boundaries and existing eight houses, player spawn, NPC routes and vehicle tests. Added six houses (14 total), three on each outer side street.
- New road_network.gd defines six junction nodes, seven connected bidirectional edges, two residential loops and short main road approaches. Generates segmented asphalt, sidewalks, corner tiles, lane markings and road-surface query; connected() performs graph reachability. Existing crossings moved ahead of junctions; moved furniture/trees away from new road space. Terrain backdrop adjusted for wider map.
- Eight new assertions (69 expected total) validate graph, road coverage, residential exclusion and actual player vehicle entry/drive/exit on cross street. Ninth real screenshot from elevated camera required in CI.
- Existing straight-road AI traffic is deliberately unchanged, still recycles at endpoints; connected road graph is the basis for future route traversal, turning and right-of-way. No traffic signs, new pedestrian routes, building interiors, streaming or actual town-scale map yet.
- Version 0.0.16 on feature/road-network-016 pending rendered tests/export and visual review; main remains verified 0.0.15. Physical-device performance, Android and multiplayer remain outstanding.

## 0.0.16 — Road geometry import fix (2026-11-27)

- Initial PR #10 run 46035265991 failed during GDScript import: road_network.gd could not infer types of curb and line from untyped loop values. Gameplay tests, visual captures and Windows export were skipped.
- Commit 4a92de28589549169aa25fe5d715ab282de4d346 explicitly declares Vector2 and converts side to float in both calculations. No map layout or test expectations changed.
- Review new CI run before merge. Main remains verified 0.0.15; 69 assertions, ninth capture and Windows launch remain pending.

## 0.0.16 — Verified road network and merge (2026-11-27)

- PR #10 run 46035481422 passed all 69 assertions, nine actual OpenGL Compatibility captures, Windows x64 export, checksum and Windows headless startup. One known dummy renderer teardown warning remains after readiness markers.
- Merged PR #10 into main at c60c88c53b3153c7ecf9fc6178b51ce51011c990. Windows artifact 15216587201 and screenshot artifact 15216736402 expire after seven days.
- New road graph, asphalt coverage, wider backdrop and actual player driving across the new east-west street verified. Ninth rendered screenshot generated; detailed visual inspection remains pending.
- Next: use connected road graph for continuous AI traffic routes and turns rather than endpoint recycling, preserving swept obstacle detection and verified player controls. Intersection priority, actual device performance, Android, production assets and multiplayer remain outstanding.

## 0.0.17 — Continuous autonomous district loops (2026-11-27)

- Added lane_loop(ids) to road_network.gd: validates connected graph edges, builds closed right-hand lane curves with quadratic rounded corners. Both AI cars now drive independent east/west loops on the expanded map, rather than teleporting between straight-road endpoints.
- Traffic controller samples distance along each baked curve, slows to 2.8 m/s approaching corners, predicts obstacles with a swept body test, checks rotation clearance, advances by collision-aware motion, animates wheels and front steering. Loop progress wraps continuously; initial/test placement only uses reset_route_position. Existing player vehicle controller untouched.
- Moved parked player car to x7.25 z18 to clear main traffic lane; existing isolated vehicle regression test retains its original driving fixture.
- Replaced old recycling assertion with route seam continuity test; added five checks (74 expected total) for closed curves, asphalt coverage, parking clearance, turn speed and actual turn onto cross street. Tenth actual screenshot 10-traffic-turn.png uses a deterministic initial placement and live physics. CI and visual review pending.
- No intersection priority, lane changes, dynamic route choice, general steering physics, exhaustive traffic interaction tests or real device benchmark yet. Curves currently support the approved rectangular right-turn loops; not a general lane-routing algorithm.
- Version 0.0.17 on feature/traffic-loops-017; main remains verified 0.0.16. Android, production assets and multiplayer outstanding.

## 0.0.17 — Typed route initialization fix (2026-11-27)

- Initial PR #11 run 46036749750 failed at runtime when assigning a ternary untyped Array to Array[String]; traffic population was not spawned, and the smoke test attempted an invalid index.
- Commit 3e40df09c0b7ec05c72cabc3ee7a1f58a41fbdf2 explicitly initializes the typed array and uses assign() in each branch. Commit 670b9263b440445eacd31a46ea9654572e77d32d makes the smoke test exit cleanly if the traffic population is missing.
- New CI run required; curve traversal, 74 assertions, tenth screenshot and Windows export/startup are not yet verified. Main remains 0.0.16.

## 0.0.17 — Verified continuous traffic and merge (2026-11-27)

- PR #11 run 46037387008 passed all 74 assertions, ten actual OpenGL Compatibility captures, Windows x64 export, checksum and Windows headless startup. One known dummy renderer teardown warning remains after readiness markers.
- Merged PR #11 into main at 58cad55d62f1fb8da192fd5f79e1f587559817fd. Windows artifact 15219545822 and screenshot artifact 15219475774 expire after seven days.
- Verified closed lane curves, asphalt coverage, obstacle braking/resumption, turning onto east-west street, corner speed control and continuous loop seam. Full simultaneous traffic interaction and real-device performance remain unverified. Detailed visual inspection of tenth capture pending.
- Next: traffic signs, intersection priority and turn indicators. Android, production assets and multiplayer outstanding.

## 0.0.18 — Signs, turn indicators and shared-junction priority (2026-11-27)

- Added original 3D geometric traffic signs at north/south shared junctions: two give-way triangles and two priority diamonds. Signs are visual, non-colliding. No traffic lights or legal enforcement.
- Player and NPC car models now have separate amber front/rear indicator materials, one-second blink cycle, left/right/hazard states. Player Q/R/H toggle and touch buttons; no auto-cancel. NPC signals upcoming curve based on tangent change, independent of steering visuals.
- junction_control.gd reserves each shared junction for one active NPC at a time; requests within 12m of nearest route offset, releases after 8m of route clearance. Simultaneous requests prioritize main-road approach, then stable iteration order; an existing reservation is retained. Cars already clearing do not receive yield stops. Yield state brakes car and lights rear lamps. Rules specifically tied to the two existing route identities; not full intersection geometry/traffic law, no player reservation or deadlock recovery.
- Nine new assertions (83 expected total): signs, independent flashing lights/off phase/hazards/off, automatic right signal, simultaneous main-road priority, stationary yielding and resumption after clearance. Eleventh actual render captures live shared junction. CI and visual review pending.
- Version 0.0.18 in feature/traffic-rules-018; main remains verified 0.0.17. Physical touch/device rendering, actual performance, Android, production assets and multiplayer outstanding.

## 0.0.18 — Pedestrian regression test adjustment (2026-11-27)

- Initial PR #12 run 46043566040 passed 82/83 assertions, including all nine new traffic rules checks. The existing pedestrian resume-after-greeting assertion failed at a fixed observation frame. Render/export skipped.
- Likely timing sensitivity: changed test duration can bring the pedestrian to an ordinary waypoint pause when the fixed frame is sampled. This explanation is not yet confirmed by a successful rerun.
- Commit 67ab760bd733fcb440a105d9e5baaab664b10c3a observes actual resumed motion and walking animation within a bounded 330-frame window, including normal waypoint pause allowance. Requires cumulative movement >0.45m after greeting/pause, not merely a state flag. No gameplay changes and no test removed.
- Recheck CI before merge; main remains verified 0.0.17.

## 0.0.18 — Approved US-inspired signage revision (2026-11-27)

- User approved American-inspired road signs and future traffic signals, English lettering, and metric speeds in km/h within the original fictional country. Existing mixed American/European/Scandinavian architecture and nature direction retained. This is a fictional hybrid, not a claim of US regulatory compliance.
- Replaced both European priority diamonds with rectangular black/white SPEED LIMIT 30 km/h signs and added English YIELD lettering to red/white triangles. Four original geometric signs remain at the existing locations; signs are visual and non-colliding. Existing junction reservation policy unchanged. Existing yellow centerline and white edge markings retained. No physical player speed-limit enforcement.
- Added two assertions for sign type counts and actual Label3D English/metric lettering, 85 expected total. Existing tests retained, including bounded pedestrian motion verification. New CI run required. Main remains verified 0.0.17.

## 0.0.18 — Verified traffic rules and merge (2026-11-27)

- PR #12 run 46044961206 passed all 85 assertions, eleven actual rendered captures, Windows x64 export and headless startup. Known dummy renderer teardown warning remains. Merged at 6e82c519883991572d9484bf099d931d8f7e4d83.
- Bounded pedestrian resume check, US-inspired metric sign text, indicators and live shared-junction yielding passed. Actual visual inspection and physical-device performance remain unverified.
- Next: 0.0.19 day/night cycle, sunlight, sky, ambient lighting and automatic street lights. Approved 120 real minutes per game day.

## 0.0.19 — Day/night cycle and street lighting (2026-11-27)

- New world_clock.gd advances simulation time at 24/7200 hours per active second, wraps midnight and increments day counter. Starts 10:00 on day 1; HUD displays HH:MM. Public set_hour() for tests and future time controls; no player time skip or save persistence.
- Continuous analytic solar elevation and azimuth, directional light intensity/color, procedural sky and ground colors, ambient intensity/color and fog tint. Lighting applied at 0.5s intervals to limit sky updates. Stylized fixed day length, no seasonal/latitude model, moon or stars.
- Five existing street lamps now have emissive lenses and downward SpotLight3D with smooth dusk/dawn intensity; no lamp shadows for performance. No automatic vehicle lights yet.
- Nine new checks (94 expected total): lamp registration, noon/midnight/twilight states, clock speed, midnight rollover and full day. Three new actual renders (12 sunset, 13 night, 14 sunrise). CI pending.
- Version 0.0.19 in feature/day-night-019. Main remains verified 0.0.18. Physical GPU/mobile rendering and night visual quality not yet verified.

## 0.0.19 — Verified day/night cycle (2026-11-27)

- PR #13 run 46045429678 passed all 94 assertions, fourteen actual OpenGL Compatibility captures, Windows x64 export and headless startup. Merged at f78dec55eb4933ef6ed3d50df32970b85f518452. Windows artifact 15222081248, screenshot artifact 15222365735.
- Extracted and inspected actual screenshots 12 sunset, 13 night, 14 sunrise. Sunset warm horizon, midnight navy sky and five visible warm street-light pools, morning bright surfaces and long shadows confirmed. Night streets outside the five lamps remain dark; no illuminated house interiors, stars or moon. Morning still has harsh flat lighting. CPU software rendering 2–4 FPS is not a GPU benchmark.
- Next: improve nocturnal visuals with lit windows, moon/stars, more street lights and automatic NPC headlights. Physical-device performance, Android, production assets and multiplayer outstanding.

## 0.0.20 — Night atmosphere and light budgets (2026-11-27)

- Added stylized camera-relative moon and deterministic 180-star MultiMesh field; visibility follows night twilight. No astronomical position/phase simulation, real sky shader or cloud occlusion.
- Window glass uses three shared materials selected deterministically by position: always-night glow, evening-only glow, dark windows. Emission only, no interior rooms or actual indoor light.
- Ten additional lamps along both side streets, 15 total. Eight nearest street SpotLight3D instances active at most, all night lenses glow. Distance selection follows active camera; no shadows. Not a real measured mobile performance guarantee.
- NPC vehicles gain one centered low-cost headlight beam each, automatic switch-on using twilight level, beams culled beyond 35m from camera, glowing head/tail lenses remain at distance. Player manual lights unchanged.
- Eight new assertions (102 expected total) verify sky visibility, window schedules, lamp budget, near/far NPC beams and daylight switching. Original lamp count test updated to 15. Two extra actual captures 15-night-windows.png and 16-night-traffic.png required. CI pending.
- Version 0.0.20 in feature/night-atmosphere-020; main remains 0.0.19. Actual visual quality and physical device performance, Android, assets and multiplayer outstanding.

## 0.0.20 — Verified night atmosphere (2026-11-27)

- PR #14 run 46046180005 passed all 102 assertions, sixteen actual OpenGL Compatibility captures, Windows x64 export and headless startup. Merged at 424b353c22867c9bbe1adcdb5a5971491a5339a1. Windows artifact 15222841693 and screenshot artifact 15221793834.
- Downloaded and extracted screenshot archive and inspected actual 15-night-windows.png and 16-night-traffic.png. Visible emissive windows, sparse stars, small moon, warm street light pools and night traffic. Window glow remains flat/overbright, roads and silhouettes remain dark, car/house geometry still visibly prototype-quality. Screenshots do not establish realistic graphics or performance; 1–9 FPS shown on software-rendered test server is not a GPU benchmark. Headlamp behavior verified by tests, beam is subtle in captured scene.
- Known single dummy renderer shutdown diagnostic remains. Physical GPU/mobile and Android unverified.
- Next: dynamic weather foundation (clear/overcast/fog/rain, smooth transitions, shared surface wetness, weather-dependent lighting and bounded rain rendering). Seasons, snow, temperature and traction remain future milestones. Production asset quality still a major outstanding task.

## 0.0.21 — Dynamic weather foundation (2026-11-27)

- Added weather.gd with seeded automatic Clear/Overcast/Rain/Fog profiles, 180–360 active-second intervals and continuous component transitions at one unit per 20 seconds. HUD shows requested profile, not an instantaneous physical classification.
- Weather modifies existing clock sun intensity, ambient light, sky colors, fog density, night sky visibility and NPC headlight conditions. Overcast is a color/lighting effect, not volumetric or moving cloud geometry.
- Camera-following CPUParticles3D rain emitter with 320 maximum drops and short lifetime, no shadows or collision/splashes. No real-device budget validated.
- Wetness rises toward rain intensity at 1/35 per second and decays at 1/120 per second. Shared surface shader darkens wet asphalt/concrete/markings with irregular patches, reduces roughness and increases specular; grass/plaster/roof have milder effect. Wet appearance persists after clearing. No real standing puddles, reflections, traction or water simulation.
- Eleven new checks (113 expected total), four actual render captures (17 overcast, 18 rain, 19 fog, 20 after rain), new version 0.0.21 in feature/weather-021. CI pending. Main remains verified 0.0.20.
- Next: verify all tests and inspect weather captures before merge. Weather audio, wind, seasonal climate, temperature, snow accumulation, actual puddles and traction remain open; Android and multiplayer unimplemented.

## 0.0.21 — Verified weather baseline (2026-11-27)

- PR #15 run 46047010698 passed all 113 assertions, twenty actual OpenGL Compatibility captures, Windows x64 export and headless startup. Merged at 27c159254fb7efbe754f1db33d1004c696822bbc. Windows artifact 15222147962 and screenshot artifact 15221719966.
- Downloaded and extracted screenshot archive and visually inspected 17-overcast.png, 18-rain.png, 19-fog.png, 20-after-rain.png. Clear visual differentiation, visible sparse straight rain streaks, fog distance attenuation and wet-road specular response to headlights. Rain remains simplistic; overcast sky is flat, houses/cars/terrain remain prototype geometry. No actual puddles or cloud structures. 4 FPS shown on software renderer is not a GPU benchmark.
- Known single dummy renderer shutdown diagnostic remains. Physical GPU and mobile performance unverified.
- Next: weather-dependent vehicle handling and NPC speed, wind and improved rain presentation; then seasonal calendar, temperature and snow. Production assets remain a major outstanding task.

## 0.0.22 — Wet driving and wind (2026-11-27)

- Player and NPC car receive wetness/visibility from weather each physics frame. Grip interpolates 1.0 to 0.58 across dry/full wetness; player braking, handbrake, reverse braking, acceleration and steering response reduced while dry baseline unchanged. No lateral slip, ABS, hydroplaning, tire or suspension physics; global wetness applies equally on/off paved surfaces.
- NPC target speed scales by wetness and visibility loss (full wet 0.75; full fog 0.55), including corner speed; braking acceleration scales with grip and forward stopping-look distance extends on wet roads. Existing swept collision and junction controller retained.
- Weather wind varies smoothly with elapsed time, gusts, precipitation and cloud cover; rain direction follows wind plus downward velocity, streaks align to motion, emitter narrowed to 18x18m and drop mesh thinner/longer. Existing 320-particle budget retained. No wind vegetation, splash or sound yet.
- Eight additional checks (121 expected total), actual dry/wet stop distance at 10m/s, grip, NPC look distance, live dry/fog speed comparison, gusts and return to dry baseline; capture 21-windy-rain.png. CI and actual visual review pending.
- Version 0.0.22 in feature/wet-driving-022; main remains 0.0.21. Physical device performance, production assets, Android and multiplayer outstanding.

## 0.0.23 — Wind-responsive vegetation foundation (2026-11-27)

- Added foliage.gdshader with world-space wind displacement, spatially varied oscillation and rooted grass blade weighting. Existing batched foliage and shared shrub materials use this shader; trunks and their collision shapes remain static. Crowns move approximately rather than deform as anatomically connected branches.
- Added 480 batched, non-colliding three-blade grass clumps along outer residential verges at x +/-58–62m. Six shared foliage materials receive weather wind vector and phase. A shared tint control supports future seasonal visuals, but no automatic seasonal calendar, leaf shedding or snow is implemented.
- Five additional checks (126 expected total) cover grass batch, shared material count, shader parameter updates, seasonal tint and live weather integration. Two additional required captures 22-verge-grass.png and 23-wind-vegetation.png. Motion requires real-time testing beyond static screenshots; physical GPU/device performance unknown.
- Branch feature/vegetation-023 based on 0.0.22 feature head c47b5483979765f855e42b388b26fc3364e7f7ba while its Windows startup check was pending. 0.0.22 export run 46047909719 passed all 121 tests and generated 21 frames; measured stop distances at 36 km/h 3.2500m dry / 5.2760m wet. No 0.0.23 CI results yet. Merge only after dependency 0.0.22 is verified.

## 0.0.24 — Regional seasonal calendar and temperature (2026-11-27)

- Added climate.gd. Provisional fictional year of 360 days and four 90-day seasons, initially midsummer (summer day 46), preserving 7200-second game days. Year and season roll over with existing game clock, no real-world date coupling or persistence. Profile applies only to first temperate region, not all future geography.
- Continuous interpolation between seasonal midpoint palettes for deciduous foliage, evergreens and grass, with distinct material weighting; playable grass ground receives its own color blend. No geometry change or leaf shedding, snow or season-dependent vegetation density yet.
- Temperature is a simplified regional seasonal mean (12/23/10/-2 C), daily cosine with afternoon peak, cloud moderation and rainfall cooling. Display season/day and temperature in HUD. No cold/heat survival effects, snow/rain conversion, weather season weights or seasonal sun path yet.
- Ten new assertions (136 expected total): initial date, daily temperature, weather cooling, season/annual rollover, continuous boundary colors, autumn color, separate evergreen and grass materials, ground palette, freezing winter night. Four comparable actual screenshots 24-spring.png through 27-winter.png required. CI pending.
- Branch feature/climate-024 based on 0.0.23 feature head 7d2a7b229b244ee97ee0406c59647d56cbb3e756 while vegetation build was pending; do not merge until dependency and current CI verified. Physical GPU/mobile, production assets, Android and multiplayer outstanding.

## Verified 0.0.22–0.0.24 milestones (2026-11-27)

- 0.0.22 PR #16 run 46047909719: 121 assertions, 21 real frames, Windows export and headless startup passed; merged 0dc7215825a3d835e89997e9433c2346248e9ab0. Measured in-game stopping distance at 36 km/h: 3.2500m dry / 5.2760m at 90% wetness. Windows artifact 15222068938.
- 0.0.23 PR #17 run 46048419910: 126 assertions, 23 real frames, Windows export and headless startup passed; merged 2035f0eb84dadf65d6784bb52ff71b65db4ed8e2. Windows artifact 15223283552. Shader parameters and live weather integration verified, motion quality not independently verified.
- 0.0.24 PR #18 run 46048846102: 136 assertions, 27 real frames, Windows export and headless startup passed; merged 9d7887b7951a0ad1c9544c03c50b18a95360af3c. Windows artifact 15223717028; screenshot artifact 15222064910. Downloaded/extracted screenshots and inspected a labeled comparison of frames 24–27. Same location shows brighter spring greens, darker summer greens, yellow/orange autumn and desaturated winter; evergreens remain green. At 15:00 clear, HUD temperatures 18, 29, 16, 4 C respectively. Ground and foliage still look low-poly, harshly lit and sparse, winter lacks snow and bare branches. 4–5 FPS shown is software renderer, not hardware benchmark.
- Known single dummy renderer shutdown diagnostic remains. Physical GPU/mobile, Android, production assets and multiplayer outstanding.
- Next: temperature-dependent snow/rain conversion, accumulating/melting surface snow, season-aware appearance and winter driving grip. Avoid claiming actual snow depth or realistic graphics until implemented and tested.

## 0.0.25 — Winter precipitation and snow cover (2026-11-27)

- Temperature propagated from regional climate into weather. Precipitation smoothly changes between snow below -1 C, mixed sleet near freezing, and rain above 2 C. Bounded separate 180-flake local emitter with wind drift; 320-drop rain budget retained.
- Global normalized surface snow cover accumulates below 0.5 C during snowfall and persists when freezing and clear. Warmer temperatures melt cover gradually, contributing to wetness. This is coverage (0..1), not physical depth, spatial snowpack or an ice simulation.
- Shared surface shader snow masks upward-facing roofs, roads, ground and horizontal trim; vertical plaster excluded, asphalt/markings partially retained. Foliage shader coats upward faces, grass receives limited whitening, distant hills receive simple snow tint. No actual mesh snow, bare branches, tracks or plowing.
- Snow reduces kinematic vehicle grip to minimum 0.36, steering to 0.52, NPC speed factor to 0.50 at full cover. Wetness and snow use the more restrictive factor; no physical tire slip/ice model. HUD shows snow/sleet and snowy road indicator.
- Thirteen new assertions (149 expected total) for snow/rain conversion, bounds, accumulation, material propagation, persistence, winter handling, actual braking, sleet and thaw. Three additional real renders 28-snowfall.png through 30-thaw.png. Smoke/capture subprocess timeouts extended to 180/240s because growing suite is nearing existing limits; job timeout unchanged. CI pending.
- Version 0.0.25 in feature/snow-025; main remains 0.0.24. Physical GPU/mobile, production assets, Android and multiplayer outstanding.

## 0.0.25 — Verified winter weather (2026-11-27)

- PR #19 run 46050087465 passed 149 assertions, all 30 actual rendered frames, Windows x64 export and headless startup. Merged at aa491ea81d52897518d08193c3590d682475fa20. Windows artifact 15224042258; screenshot artifact 15224122216.
- Measured in-engine braking from 36 km/h: 3.25m dry, 5.276m at 90% wetness, 9.176m on full snow cover, no collisions. Snow accumulation, persistence, mixed precipitation, thaw and dry grip restoration passed.
- Downloaded and inspected actual screenshots 28–30. Visible flakes and white roofs/ground, snowy crowns and distant hills, partly retained asphalt and irregular thaw patches. Snow is overly white in sunlight, trees remain low-poly, melt pattern is broad and artificial, flakes sparse. Cars and pedestrians lack winter appearance. No physical snow depth, tracks or ice. Software-rendered 5–7 FPS not representative of device performance.
- Known single dummy renderer shutdown diagnostic remains. Physical GPU/mobile, Android, production assets and multiplayer outstanding.
- Next: seasonal daylight and basic player temperature/comfort gameplay, then persistence and larger playable-world foundations. Visual asset quality remains a major unfinished area.

## 0.0.26 — Seasonal daylight and player thermal condition (2026-11-27)

- Regional calendar now drives continuously varying 8.5–15.5-hour daylight and noon sun altitude 28–70 degrees; summer sunrise 04:15/sunset 19:45, winter 07:45/16:15. Symmetric simplified sun path, not astronomical latitude model. Existing time length unchanged; lamps follow solar elevation.
- Lightweight signed exposure meter (-1 cold, +1 hot), wind/rain cooling, three freely selectable insulation presets (Light/Everyday/Winter) via O or touch Outfit. Prolonged discomfort reduces movement speed by at most 22%, brief exposure no penalty, comfortable conditions recover quickly. Vehicle cabin is provisionally idealized 20 C shelter, no actual HVAC. No health damage, death, wardrobe visuals/inventory, medical model or enterable building shelter. Tuning choices provisional; consistent with streamlined action-focused survival.
- Fourteen additional checks (163 expected total) covering seasonal daylight, sunlight/lamp response, cold/heat protection, comfort recovery, actual walking-speed effect, clothing validation. Legacy fixed-daylight assertions explicitly use 12-hour baseline; render captures 31/32 compare 19:00 in summer and winter. CI pending.
- Version 0.0.26 feature/seasonal-daylight-026; main stays verified 0.0.25. Device performance, actual clothing meshes, production assets, Android and multiplayer remain outstanding.

## 0.0.27 — Local personal-world save foundation (2026-11-27)

- Manual save/load via F5/F9 or touch Save/Load, queued for physics ticks. Single local slot user://personal_world.json, no automatic save or restore yet. Save only while on foot on solid ground and with car stopped. Load restores stopped on-foot state.
- Versioned JSON captures player position/yaw/pitch/camera/outfit/exposure, car position/yaw/headlights, game day/time, weather profile/transition, wetness/snow, timer/wind phase and RNG state as exact decimal string. Climate and visual state recalculated, motion reset. No NPC/mission/economy persistence yet.
- Strict numeric/schema and bounded position checks, 64KB file limit, physics collision queries for both restored positions before mutation. Reject unsupported schema, obstructed destination and invalid fields. Temporary file read-back validation, previous valid snapshot backup and recovery from missing/corrupt primary; filesystem replacement not independently crash-tested.
- Eleven new checks (174 expected total) exercise real isolated save files, roundtrip, exact RNG, backup recovery, invalid version, blocked position and missing save. Existing 32 captures retained. Local save is untrusted offline data and must never become public-server authoritative progression.
- Branch feature/local-save-027 is based on 0.0.26 feature head 66c4242383107f7fd91e6794e84c5c08d4d63026 while its Windows build was running. CI pending; do not merge until both builds verified. Android touch layout, hardware performance, production assets and multiplayer outstanding.

## Verified 0.0.26–0.0.27 milestones (2026-11-27)

- PR #20 run 46051004686: all 163 assertions, 32 required OpenGL Compatibility frames, Windows export and headless startup passed; merged c35e7d0fc2388611273e457095acbedfe60bc797. Windows artifact 15224143377. Seasonal day/night, comfort, outfit selection and actual movement effect passed.
- PR #21 run 46051445101: all 174 assertions, 32 required frames, Windows export and headless startup passed; merged 126950f00d4c1ed8071834248453db1e75939831. Windows artifact 15224832463 and screenshot artifact 15224877247. All eleven added real file-I/O and state checks passed including corrupt-primary recovery and blocked position rejection. These are isolated single-session tests, not crash/power-loss or cross-device validation.
- Latest screenshots have not been independently visually reviewed. Known single dummy renderer shutdown diagnostic remains. Physical GPU/mobile, Android, production assets and multiplayer outstanding.
- Next: a proper main menu and persistent-session flow (new game, continue, pause, explicit save/load feedback and cautious autosaving). Keep local offline saves separate from future public-server progression. Do not silently overwrite an existing personal world when starting a new game.

## 0.0.28 — Session menu and protected autosave (2026-11-27)

- Main scene is now scenes/session.tscn, with an always-processing session controller and pausable prototype world. Title menu Continue/New game/Quit, actual pause using Esc or touch Menu, save/load, autosave toggle, return-to-title confirmation. New game starts the fresh title world; return to title reloads scene. Headless startup verification bypasses title without modifying save files. Existing direct prototype tests remain unaffected.
- Existing slot or backup is protected when starting a new session. Explicit replacement consent is required through pause menu, F5 guarded, automatic saves disabled until authorized or existing world successfully loaded. Continue checks actual saved position after physics initialization; loading failure leaves a paused session with message. No file deletion when choosing New game.
- Autosave every 120 active seconds, only on foot, on floor, car stopped, validated positions; retry after 10 seconds on failure. No autosave while paused or during startup verification. Toggle is session-local, not persisted. No separate save slots, cloud sync, save on exit, or NPC persistence.
- Menu uses original Godot UI controls and dimmed live 3D world, not a generated image. Eleven new checks (185 expected total), 33-main-menu.png and 34-pause-menu.png required; smoke/capture timeout raised to 240/300s. UI is provisional English only; actual touch layout and rendering on devices unverified.
- Feature/session-menu-028 pending CI; main remains verified 0.0.27. Actual menu appearance, input focus, hardware performance, production assets, Android and multiplayer remain outstanding.

## 0.0.29 — Czech and English interface foundation (2026-11-27)

- Added interface_language.gd with English presentation keys and Czech dictionary; independent ConfigFile user://interface.cfg stores selected language, default English, unsupported values rejected, fallback to source string. No save-schema or gameplay state changes.
- Settings reachable from title and pause; immediate switching, returns to originating menu, selection persists between launches. Main/pause/confirmation/loading menus, HUD season/weather/temperature, comfort/outfit labels, input hints, touch controls and save/interaction feedback localized. Existing bilingual greetings, names and in-world English signage unchanged. No full dialogue/subtitle/voice localization yet.
- Eight new checks (194 expected total, including corrected 186 baseline) cover English title, live Czech settings/title/HUD, independent preference reload, invalid-language rejection/fallback and return to pause. Two actual renders 35-czech-menu.png and 36-language-settings.png required. Tests use isolated preference file; actual device layout and Czech text clipping not yet visually verified.
- Branch feature/localization-029 based on 0.0.28 feature head a60504132fc7233cc230a8187f032c7ce04bb41a while menu CI was running. Do not merge until both builds verified. Default English selected provisionally. First CI run 46052846674 failed one HUD localization check; explicit HUD refresh now occurs on language change and resume, with immediate and rendered-frame assertions. Retest required.

## Verified 0.0.28 / 0.0.29 follow-up (2026-11-27)

- PR #22 run 46052444266: 186 checks (12 new, correcting previous estimate), 34 required frames, Windows export and headless startup passed; merged 629ab2ab3a33d3519bbc9d07c0e5f4085d60a369. Windows artifact 15225471456, screenshots 15225615516. Actual frames 33 and 34 downloaded, extracted and inspected: centered readable original Godot menus; title camera initially clips into avatar overhead and gameplay HUD shows behind pause. 
- 0.0.29 first run 46052846674: 192 passed, 1 failed (live Czech HUD). Not merged. Added explicit immediate HUD refresh on language change and resume; additional rendered-frame assertion, total expected 194. Added independent elevated title camera, restored appropriate player/vehicle camera on resume, hidden gameplay HUD/touch controls during menu. Retest and visual review pending. 
- Known dummy renderer shutdown diagnostic remains. Physical device rendering and touch controls not yet verified.

## Verified 0.0.29 and 0.0.30 graphics settings (2026-11-27)

- PR #23 run 46053433327 passed 194 checks, 36 required frames, Windows x64 export and headless startup; merged add6f8e861a928c28e973294837c4f15f195a260. Windows artifact 15226290033, screenshots 15224929758. Downloaded/extracted and inspected frames 35/36: readable Czech text and diacritics, but title view intersects a roof and footer remained English in capture. Corrected camera to center above street and refresh footer in 0.0.30; pending render verification.
- 0.0.30 adds independent user://device_settings.cfg with validated quality, frame cap and look sensitivity. Low/Balanced/High grass 120/280/480, rain 100/200/320, snow 60/120/180, visible street lamps 3/5/8; sun shadows disabled on Low, 55/85m distance on higher tiers. Defaults High, unlimited FPS, normal sensitivity preserve prior appearance and behavior. Cap options 30/60/unlimited; look multipliers 0.65/1/1.5. No change to world simulation, no measured performance claim or renderer switch.
- Settings reachable from title/pause language settings; apply immediately, restore defaults, localized labels, persistent independent preferences. Nine new checks (203 expected total); three additional actual frames 37–39. CI pending. Actual device performance, touch layout, Android, production assets and multiplayer outstanding.

## 0.0.31 — Responsive touch controls (2026-11-27)

- 0.0.30 initial CI run 46054322608 failed script import due to duplicate day_before variable in tests; fixed in commit a1b726552a5f677b3f81e094aa01972f54605a89. Recheck run 46054544839 passed game test step and was capturing actual frames when next branch was created. Full CI still required.
- Replaced fixed-coordinate standard gameplay Buttons with custom Control overlay drawn in Godot (localized captions, contextual actions, dynamic joystick). Rectangles scale and anchor against viewport dimensions, with independent ownership of movement, look and action fingers via raw screen events. Walking actions jump/sprint/view/enter/talk/outfit; driving actions brake/handbrake/view/exit/lights/indicators/hazards; common Menu opens pause. Save/load through pause rather than dedicated buttons. Hold sprint/handbrake, release and cancellation semantics; reset on mode switch, pause and focus loss. No vehicle free-look, haptics, customizable control placement or native phone verification yet.
- Twelve extra checks (215 expected total) cover five viewport sizes, non-overlap, contextual actions, synthetic independent touch events including three-finger driving/braking, cancellation and menu reset. Actual engine captures 40-mobile-walking.png and 41-mobile-driving.png use a forced overlay on desktop renderer, not an Android device. Existing desktop behavior retained. 
- feature/mobile-touch-031 based on fixed 0.0.30 branch; requires both successful builds before merge. Physical Android export, production assets, GPU performance and multiplayer still outstanding.

## 0.0.32 — Native Android development export (2026-11-27)

- PR #24 run 46054544839 passed all 203 checks, 39 rendered frames, Windows export and headless startup; merged 1258db92045b47d121c090097da43dd7a3283576. Windows artifact 15226008060 and screenshots 15225653167. Latest screenshots not independently reviewed.
- PR #25 run 46054928316 has passed the game test step and is capturing frames. Full CI still required.
- Android Dev preset: separate com.foxeygames.roadsyetunknown.dev package, ARM64 only, signed development APK, version 0.0.32/code32, no explicit network or location permission, no Gradle custom build. Android workflow uses official Godot 4.3 Android debug template, Temurin JDK17, SDK 34 and verifies ZIP integrity, signature, manifest package/version, launchable activity, ARM64-only native libraries and SHA256. Fresh temporary debug key per run (not production signing; later APK may need uninstall/reinstall, risking local progress). No production credentials stored. 
- Android renderer provisionally OpenGL Compatibility instead of Vulkan Mobile, landscape orientation, forced touch overlay on Android, new mobile preferences default Low and 30 FPS while respecting saved choices; system Back toggles pause/navigation and app backgrounding pauses gameplay. Desktop defaults preserved. Five additional smoke assertions (220 expected total) for mobile defaults, overrides and back action. No actual Android runtime verification, store compliance or emulator startup yet.
- Branch feature/android-apk-032 based on feature/mobile-touch-031; both dependencies and Windows/Android jobs must pass before merge. Physical device rendering, touch behavior and performance, asset quality and multiplayer remain outstanding.

## Android export follow-up (2026-11-27)

- PR #25 run 46054928316 passed all 215 checks, all 41 required renders, Windows export and headless startup; merged 2a221245484f7e461279cc291cdd8ce3c0752c6e. Windows artifact 15226102100 and screenshot artifact 15226681723. Downloaded/extracted and visually inspected actual frames 40–41: readable Czech touch labels, no overlaps at 1280x720, distinct walking/driving controls. The car/character/scene remain simple prototype art. 4 FPS in CPU software-rendered capture is not a device benchmark.
- Android CI run 46055359513 failed because sdkmanager was absent on runner. Commit 93cfe940a0136709d4e28a7042f226102dc4294c bootstraps pinned command-line tools from Google, accepts SDK licenses and installs build-tools/platforms; run 46055611651 completed SDK installation and project import, but export failed with a blank configuration error. Godot 4.3 issue #123504 identifies disabled ETC2/ASTC import as a cause of that exact diagnostic. Enabled textures/vram_compression/import_etc2_astc and installed all three Android templates plus verbose export diagnostics. Retest pending; APK not yet available.
- Actual Android runtime, stable signing, device performance and crossplay still unverified.

## Verified 0.0.32 and 0.0.33 countryside extension (2026-11-27)

- PR #26 final head 1fc1d84d9507844c0e7c9f8b66eab9185ad27dac: Android run 46056338426 succeeded after adding project icon (earlier export signed APK but failed strict missing-icon check); artifact 15226072869, signed ARM64 package com.foxeygames.roadsyetunknown.dev version 0.0.32, min SDK21/target34. Windows run 46056338414 succeeded all 220 checks, 41 captures, export and headless startup; artifact 15226448837. Merged 53e94ae47bba84047efe328ba95859785f565c44. Physical Android launch not checked; temporary debug signing remains.
- 0.0.33 adds country_district.gd, 160 x 90m flat solid south extension (30,400 m² combined with 160 x 100m residential rectangle, +90% area); central road connection through 12m gap in former south fence, new outer fences, continued asphalt markings and sidewalks, modified visual hills and distant-tree exclusions. Existing residential geometry and NPC routes unchanged.
- Original fictional landmarks Pineway Service (forecourt, canopy, pump props, exterior storefront), Alder Farm (barn, cultivated rows, fencing) and Pineway Rest Area (parking/picnic furniture). 24 extra trees use shared existing landscape meshes in two MultiMesh batches with solid trunks, weather foliage material reused. No actual refueling, business/farm mechanics, interiors or NPC traffic extension. Landmarks authored as provisional simple geometry, not production art.
- Local save upper z bound extended to 138m; v1 data/schema and prior positions compatible, collision validation preserved. Nine new checks (229 expected total) for actual walk/drive across former boundary, ground collision, new landmarks and save roundtrip/out-of-bounds rejection. Three extra captures 42–44. Both Android and Windows version metadata now 0.0.33. CI pending, no verified visual review or hardware performance yet. World still small, flat, non-streamed and enclosed. Next: improve world density and terrain/asset pipeline while preserving playable continuity.

## 0.0.34 — Countryside landmark detail (2026-11-27)

- Verified previous 0.0.33 Android and Windows PR runs 46057383424 and 46057383696 both succeeded; main merge 219bdf3a5a5f9fa1b6499c825a1a703ed684a7eb.
- 0.0.34 adds roadside service signage, canopy and facade details, protective pump bollards, a solid farm equipment shed, 240 decorative crops in one MultiMesh, a picnic shelter and rest-area parking markings. World size unchanged. Two new assertions (231 expected total) for crop count and shed collision; existing countryside captures reused. New solid props may invalidate older saves at their precise locations; existing roads and schema unchanged. No refueling, farming, interiors or measured device performance. CI and visual review pending.
- Reviewed real 0.0.33 captures 42–44 from artifact 15226784466: road/landmarks visible, but distant terrain is overbright and sparse, roofs and trees remain primitive. 0.0.34 Android run 46058585078 exported APK with versionName 0.0.34 and versionCode 34 but failed manifest verification because workflow hard-coded 0.0.33. Replace hard-coded version with project/preset-derived version and code checks; retest pending. Windows run 46058585162 was still in progress at review.
- Next: inspect fresh CI and actual countryside frames, then improve appearance and terrain/asset pipeline.

## 0.0.35 — Horizon landscape (2026-11-27)

- 0.0.35 adds 240 distant tree silhouettes in two shadow-free MultiMesh batches with deterministic placement beyond the playable rectangle; Low/Balanced/High render 80/160/240 additional trees. Refined rolling backdrop heights and vertex color variation, while retaining flat playable ground and existing collisions. Three additional assertions (234 expected total); existing countryside renders cover the horizon. No new playable land, no authored final vegetation assets, and no measured device performance. Branch depends on unmerged 0.0.34 and is not yet validated.
- Android 0.0.34 retest 46058761416 succeeded, signed development APK artifact 15227044162. Windows run 46058761287 still pending at review.
- Added required captures 45–46 from the same southern viewpoint for low/high horizon density comparison. CI will require both PNGs. Open a separate PR for 0.0.35 against main so CI can run without interrupting 0.0.34; merge only after its prerequisite and checks are verified.

## 0.0.36 — Tree silhouettes (2026-11-27)

- 0.0.36 adds 96 visible branch forks to 32 nearby deciduous trees in one MultiMesh using the existing trunk mesh; conifer tier crowns have deterministic slight offsets, rotations and oval widths. Existing tree locations, trunk collision, random sequence, material count and distant tree density retained. One new assertion (235 expected total). No final authored art or measured GPU performance; unverified branch depends on 0.0.35. No PR until prerequisite checks are reviewed.
- Extended 0.0.36 with 444 non-colliding meadow details (360 grass clumps, 48 shrubs, 36 stones) in two rural greenbelts, using three MultiMesh batches, shared seasonal foliage materials and preset-dependent counts 118/266/444. Three additional assertions (238 expected total) and required meadow capture 47. Android 0.0.35 run 46059040694 passed, artifact 15226934640; preceding Windows builds pending. No new land or physical-device performance measurement. All 0.0.36 changes remain unverified.
- Extended 0.0.36 with dedicated procedural cultivated soil and gravel material profiles (distance-filtered clods/aggregate, moisture darkening and roughness, existing snow response). Two connected gravel lane surfaces with decorative wheel tracks north of Alder Farm field; underlying flat collider unchanged. No surface-specific tire friction or physical mud/ruts. Two new assertions (240 expected total) and required actual frame 48. Visual quality and runtime remain unverified.
- Extended 0.0.36 with a 12×12 m pedestrian meadow mound, 1.206 m peak elevation, generated mesh and matching static triangle collider. Meadow decoration positions follow sampled height. Local v1 saves now restore player height using a ray on a dedicated terrain layer, retaining shape clearance checks and the original flat-road car save limits. Existing roads/flat ground retained. Two additional checks (242 expected) and mandatory frame 49. Vehicle slope motion is not supported; mound is an off-road obstacle for existing car controller. Visuals, actual foot contact and elevated save roundtrip await CI.
- Added two continuous on-foot uphill/downhill traversal assertions, and four-wheel terrain sampling at the actual wheel offsets (2.60m wheelbase, 1.74m track). Computes average ground elevation, pitch and roll from the dedicated terrain collision layer; two checks cover level ground and uphill geometry. Not yet connected to the driving controller; no suspension or slope driving claim. 246 expected checks, 49 required captures. Open separate PR to run 0.0.36 verification without interrupting PR #31. Both predecessor and this PR must pass before merge.
- Next: verify preceding PRs and compare actual near-tree, meadow, farm track and elevated terrain renders before integrating.

## 0.0.37 — Gentle slope driving (2026-11-27)

- 0.0.37 connects four-wheel terrain sampling to player vehicle kinematic height and visual pitch/roll. Uses dedicated gentle-terrain collision layer 4, included in pedestrian and camera masks; upright vehicle obstacle hull still uses swept collision against existing objects. Player exit and local save positions follow sampled ground. Three additional assertions for vehicle ascent/descent and parked save roundtrip (249 expected checks); 49 existing required captures. Not a suspension, gravity, wheel contact or general steep terrain simulation; hull ignores dedicated meadow terrain and visual tilt is separate. This approach is limited to the small smooth mound and must be validated before expanding. No physical-device performance measurement. Depends on PR #32, not yet tested.
- Verified previous 0.0.35 Windows 46059963723 and Android 46059963679; merged PR #31 at c12bc4f01a71d641039155fe5fad8235e275151a. 0.0.36 Android 46060508572 passed; Windows 46060508593 pending at review.

- Extended 0.0.37 with authored rural surface rectangles (asphalt, concrete, gravel, soil, grass), classified at the player car centre each physics tick. Dry grip factors 1.00/0.95/0.78/0.72/0.64 multiply existing wetness/snow grip; steering uses square-root surface factor. Legacy urban handling and NPC traffic retained. Two added assertions (251 expected) covering surface mapping and actual 36 km/h braking on dry grass versus asphalt. Factors are provisional game tuning, not measured tire coefficients; no mud deformation, four-wheel split grip or full suspension. Previous 0.0.36 Windows 46060508593 and Android 46060508572 succeeded; merged PR #32 at e2a58eb24af70d3406889598403342d15aeb178b. 0.0.37 remains unverified.

## 0.0.38 — Woodland silhouettes and daylight (2026-11-27)

- 0.0.38 replaces horizon cone/sphere silhouettes with two deterministic custom low-poly crown profiles (180 and 140 triangles per instance), shared existing foliage materials and unchanged 240-instance budget and quality limits. Daytime ambient energy reduced from 0.40 to 0.30; cooler subdued ambient palette, deeper sky and reduced clear-weather fog (0.0025 to 0.0016), retaining existing night and dense fog endpoints. Two new assertions (253 expected total), existing fixed horizon captures 45–46 enable comparison. No measured visual improvement or GPU performance until rendering/CI passes. Separate branch from corrected 0.0.37 head, pending prerequisite verification.
- 0.0.37 Android retest 46062057989 succeeded; Windows 46062057980 pending at review.

- Extended 0.0.38 with one shared procedural bark shader for trunks and branches, distance-filtered grain and color variation; existing foliage shader distinguishes needle and broadleaf detail and fades high-frequency patterns by pixel footprint, retaining grass/wind/season/snow behavior and material count. One additional assertion (254 expected) and mandatory frame 50 close-up at deterministic nearby tree. No authored leaf geometry, texture assets or performance benchmark; shader and visual result await CI. Verified 0.0.37 Android 46062057989 and Windows 46062057980; merged PR #33 at b48101054f4e07f723834a610605c76778fc864e.

## 0.0.39 — Woodland floor (2026-11-27)

- 0.0.39 adds 336 decorative woodland-floor instances around the 48 existing local trees: 144 exposed roots, 48 fallen branches and 144 six-frond procedural ferns. Three shadow-free MultiMesh batches; roots and branches reuse the bark mesh, ferns reuse the existing seasonal leaf material. Low/Balanced/High show 112/224/336 details. Four additional assertions (258 expected total) and mandatory actual capture 51. Existing tree locations, RNG sequence and collisions retained. Decorative geometry only, no interaction or measured physical-device performance. Separate branch depends on PR #34; not yet tested.

- Extended 0.0.39 with procedural woodland-edge moss and litter coloration in existing ground shader, 24 decorative stumps and 144 two-surface mushrooms in two additional MultiMesh nodes. Total woodland detail count 504, Low/Balanced/High budgets 168/336/504. One additional assertion (259 expected total), mandatory actual capture 52. Mushroom mesh has two material surfaces, so the five nodes are not necessarily five draw calls. No physical interaction, foraging, edible species identification, or measured runtime performance. Existing terrain physics unchanged. Shader ground blending applies only to original local forest strip, not all future biomes.

- Extended 0.0.39 with an approximately 9m wide irregular decorative meadow pond at (51,126), 48-segment water fan and bank ring, a lightweight animated ripple shader with shore coloration, and relocated nearby ground-cover instances. Original ground and collision remain flat; there is no real basin, depth, swimming, buoyancy, reflection capture, or water gameplay yet. One additional assertion (260 expected total) and mandatory frame 53. Visual result awaits CI. 0.0.38 Android 46063493235 and Windows 46063493328 succeeded; PR #34 merged at c7ba3903e4d237709aead54da54b29699e82973c. 0.0.39 ready for independent verification.

## 0.0.40 — Pond shore (2026-11-27)

- 0.0.40 adds 72 procedural reed clumps and 36 shore stones in two MultiMesh nodes around the existing pond; quality prefixes distribute 36/72/108 details. Water mesh generates tangents; animated normal map uses correctly encoded RGB and a cheap Fresnel-like sky tint, not real reflections. Three additional assertions (263 expected total) and mandatory capture 54. No new terrain collision, true depth or swimming. Separate branch from 0.0.39 compatibility fix ee801425220205c4773bee15ee0335132934dd31. Initial 0.0.39 Windows run 46064313266 failed because Godot 4.3 lacks Basis.scaled_local(); replaced with explicit scaled basis columns. Retest pending; do not merge until verified.

- Extended 0.0.40 with a genuine shallow pond basin: replaces a 14x14 m patch of flat ground with connected radial terrain mesh and matching static collider, bottom -0.65 m and surface +0.09 m (0.74 m maximum water depth). Player detects local immersion and movement slows to 50% in deeper water. Local saves allow and restore shallow bottom positions; four vehicle-only boundary colliders and save checks prevent cars entering the reserved patch. Three additional assertions (266 expected total) for actual bottom contact/depth, save roundtrip and invalid vehicle position. Still opaque water and simplified wading, not swimming, underwater rendering, buoyancy or full water simulation. Vehicle boundary is invisible and provisional. All 0.0.40 changes unverified.

- Extended 0.0.40 with shallow-water alpha blending, two bounded procedural step ripple slots with entry/movement triggers and fade, backdrop cutout and lower distant base to avoid hiding basin geometry, and dynamic HUD version metadata. Two added assertions (268 expected total) and mandatory frame 55. Water remains a simplified alpha-blended surface, not refraction or real reflections; no splash particles, swimming or underwater camera. Verified 0.0.39 Android 46064443685 and Windows 46064443705; merged PR #35 at 396f2fce97b51b11b6e3cd27d8fabae8c33bdc79. 0.0.40 pending verification.

## 0.0.41 — Splash and wading audio (2026-11-27)

- 0.0.41 adds a bounded 24-instance droplet pool (two 12-drop slots linked to existing step ripples), deterministic ballistic splash motion, quality-dependent 4/8/12 droplets per event, and original 0.2-second synthesized mono 22.05 kHz splash sound through a spatial AudioStreamPlayer3D. Droplets hidden when expired; no new physics bodies or particle simulation. Four additional assertions (272 expected) and mandatory capture 56. Audio is procedural noise, not recorded water; subjective sound quality, visual appearance and real-device runtime are unverified. Separate branch from 0.0.40 head; do not merge until prerequisites and CI succeed.
- 0.0.40 Android 46065420356 succeeded; Windows 46065420320 was in progress at initial review.

- Actual 0.0.39 captures 42,46,50–53 reviewed from artifact 15229972300. Close trees have repetitive checkerboard foliage, regular bark stripes, primitive cones/spheres; horizon sparse, pond still decorative in this build. Replaced periodic sine products with filtered 3D value noise for foliage and anisotropic warped noise for bark in 0.0.41. No additional mesh geometry or materials; shader cost and improvement require rendering and profiling. Swimming deferred pending basin verification.

- Extended 0.0.41 after actual 0.0.39 render review: three nearby crown batches now use irregular 14-sided custom mesh profiles rather than smooth primitive cones/spheres, retaining material count, existing instance placement, branch/trunk meshes, colliders and distant geometry. One additional assertion (273 expected total), existing frame 50 permits visual comparison; no new capture count (56 required). Filtered value noise replaces periodic foliage/bark patterns. Visual improvement and performance unverified. 0.0.40 Windows 46065420320 and Android 46065420356 succeeded; merged PR #36 at 9b5d82ff98eebe44301c0e9f6207bcdc6924e7ae. 0.0.41 pending CI.

## 0.0.42 — Fine canopy detail (2026-11-27)

- 0.0.42 adds 288 fine twigs and 288 leaf sprays anchored to 96 existing nearby branch tips. Each spray comprises seven folded leaves (28 triangles, 2,016 leaves at High); two additional MultiMesh nodes reuse bark and seasonal foliage materials, shadows disabled, no collision changes. Low/Balanced/High show 0/288/576 combined instances. Four new assertions (277 expected total), mandatory actual capture 57. Fine geometry may be partly hidden by existing opaque crown clusters; no true leaf translucency, performance profiling or verified render yet. Separate branch from 0.0.41 exact PR #37 head.

- Extended 0.0.42 with 18% smaller nearby broadleaf crown cluster dimensions to create gaps, longer branch-tip twigs to expose folded leaf sprays, High-only leaf spray shadow casting, and a daylight-driven underside emission approximation (reduced for conifers and snow, disabled at night). Shared materials and colliders retained. Two additional assertions (279 expected total), existing 57 required captures. Not physical leaf transmission, no measured visual improvement or performance. Low quality retains smaller crown clusters without sprays, so density needs visual review.

- Extended 0.0.42 with layered nearby conifer profiles (238 triangles per crown mesh), irregular horizon tree offsets and heights within unchanged 240-instance budget, and two additional distant ridge harmonics outside the playable area. One additional assertion (280 expected total), mandatory frame 58. Existing materials, collision shapes and terrain inside playable map unchanged. Visual quality and runtime performance await CI and actual frame review. Verified 0.0.41 Windows 46066536588 and Android 46066536592, merged PR #37 at d66e6a90451a67a25495eb1928efdd4878a1f4f2.

## 0.0.43 — Atmospheric cloud dome (2026-11-27)

- 0.0.43 adds a camera-following 250 m cloud dome with three procedural noise layers and optional fourth fine layer, simulated wind drift, weather coverage, daylight and twilight shading and horizon fade. Low disables the dome; Balanced uses basic layers; High enables fine detail. Existing sky, fog, day/night and seasonal systems remain; warmer twilight horizon. Five new assertions (285 expected total), mandatory captures 59–60. Clouds are a shaded transparent dome, not volumetric clouds, and do not cast real ground shadows. Cloud drift is cosmetic and not saved. Rendering and GPU cost unverified. Separate branch from exact 0.0.42 PR #38 head.

- Extended 0.0.43 with solar halo in cloud dome, low-cost drifting cloud shade in shared surface material (not actual projected cloud shadows, disabled on Low), and a seasonal sunrise-relative morning fog bump that dissipates by midmorning and preserves dense-weather fog. Four added assertions (289 expected total), mandatory frame 61 and explicitly centered cloud dome in paused captures. Cloud shading affects surface shader users only, not every object; solar glow is approximate and no volumetric lighting. Visual appearance and runtime performance unverified.

- Extended 0.0.43 with a stylized 29.53-game-day lunar cycle derived from saved day/hour, shader-based lunar terminator and procedural surface coloration, slow star-field rotation and weak phase/weather-dependent shadow-free moonlight. Three additional assertions (292 expected total), mandatory captures 62–63. Lunar orbit and star field are artistic approximations, not astronomical ephemerides; no real lunar imagery or measured performance. Visual appearance still unverified.

- Verified 0.0.42 Android 46067170104 and Windows 46067170099; merged PR #38 at 9e721d9bcf5a9abfd262de91e2cee0ffb8811cf9. 0.0.43 ready for CI.

## 0.0.44 — Storm weather (2026-11-27)

- 0.0.44 adds Storm to weather profiles and automatic selection (full rain, fog 0.55), higher wind strength and gusts. Warm storms trigger a single subdued shadow-free directional flash every 14–22 active simulation seconds, decaying over 0.65 s; synthesized spatial thunder follows after 2–3.4 s. No actual bolt mesh, impact/damage, strobe, real recordings or measured visual/audio quality yet. Existing rain particle budgets retained. Storm profile saved by existing save format; transient flash and thunder state not saved. Three new assertions (295 expected total), mandatory capture 64. Separate branch from exact 0.0.43 PR #39 head, pending prerequisite CI.

- Extended 0.0.44 with a single fading 19-segment branching lightning mesh (10 main and 9 fork segments, crossed ribbons) placed in the horizontal viewing direction, no physical impact, and synchronized with the existing subdued flash. Wet asphalt and concrete use world-space procedural puddle masks driven by wetness and snow cover, darkened tint, reduced roughness and subtle animated ripple approximation. Not real pooled water, reflections, rain impact particles or collision. Two new assertions (297 expected total), mandatory captures 65–66. Visual and audio quality and GPU cost unverified.

- Verified 0.0.43 Windows 46067737263 and Android 46067737190; merged PR #39 at 76f09c6ca39088431dbb2933ea2b5aa96ede1cb7. 0.0.44 ready for CI.

## 0.0.45 — Vehicle rain visuals (2026-11-27)

- 0.0.45 adds player rear tire spray using two CPUParticles3D emitters (disabled/24/48 particles per emitter on Low/Balanced/High; low retains an inactive allocation of 8). Emission responds to wet pavement, absolute speed and snow coverage, without altering physics. Player and NPC paint wetness approaches rain intensity over 8 seconds and dries over 90 seconds; shared per-car paint roughness and color change. Four new assertions (301 expected total), mandatory frame 67 for wet vehicle appearance; paused capture may not show live particles. No actual puddle contact, reflections, NPC spray, windshield droplets or wipers yet. Runtime appearance/performance unverified. Separate branch from exact 0.0.44 PR #40 head.

- Extended 0.0.45 with a dedicated UV-mapped front windshield shader for player car: procedural downward-moving drops and trails, gradual water accumulation/drying, tint and opacity for reduced visibility, two geometry wipers that automatically sweep faster in heavier rain and park when dry, and synchronized approximate swept clear bands. Four additional assertions (305 expected total), mandatory frame 68 from driver camera. No true refraction, fluid simulation, individual droplet persistence, manual wiper controls or NPC windshield effects. Visual correctness and runtime cost unverified.


- Verified 0.0.44 Windows 46068361097 and Android 46068361147; merged PR #40 at d5afc5e885d4a6e8d7dda5382210308f24955e6d. 0.0.45 ready for CI.

- Creative direction update (user decision, 2026-11-27): Roads Yet Unknown is an accessible open-world action/adventure with story, exploration, driving and optional light survival, not a detailed vehicle or life simulator. Preserve atmospheric rain, wet paint, tire spray and automatic wipers as visual details. Remove manual wiper modes, washer commands and related HUD/touch controls. Abandon the unmerged cabin climate 0.0.46 experiment; no cabin temperature management, manual heating, AC or defog controls. Keep the existing outdoor weather/season and basic comfort systems for now, without adding management chores. 305 expected assertions and 68 required frames; revised 0.0.45 must pass CI before merge. Prior 308-assertion build is superseded.

## 0.0.46 — Old Pine Ranger Station (2026-11-27)

- 0.0.46 (replacement for abandoned cabin-climate experiment) adds Old Pine Ranger Station, a 10 x 8 m explorable cabin with 12 collision-bearing wall segments, open entrance and window apertures, pitched roof, gables, sign, desk, shelves and supply crates. Connected gravel approach from Pineway Service. Meadow props displaced away from building and path. First on-foot arrival triggers localized five-second discovery notification once per loaded scene; discovery not persisted, no loot, quest or interiors beyond this cabin. Five new assertions (310 expected total), including entrance/wall ray checks; required actual captures 69–70. No map bounds or physics changes. Runtime and visual quality unverified; separate branch from revised 0.0.45 PR #41 exact head.

- Extended 0.0.46 with an original ranger log on the station desk, proximity-gated interaction via existing E/mobile interaction action and localized 12-second clue text pointing to an old relay on a ridge. Relay destination not built yet. Optional exploration dictionary in schema v1 stores discovery and note-read flags, validates boolean types and consistency, defaults missing legacy fields to false and restores without replaying notifications. Six additional assertions (316 expected total), mandatory frame 71. Note remains readable, no inventory, XP or quest reward yet. No runtime or visual verification until CI.

- Extended 0.0.46 with Old Pine Relay: a 20 x 14 m walkable raised terrain patch, 1.608 m plateau, dedicated terrain collision, gravel approach, a six-meter four-legged mast and an inspectable console. Second localized story clue, independent discovery and inspected flags saved with backward-compatible validation. Seven additional assertions (323 expected total), mandatory captures 72–73. Existing playable map bounds unchanged; this is a small local ridge, not a mountain-region expansion. No new inventory or simulation chores. Visual appearance, actual pedestrian traversal and device performance await verification. Revised 0.0.45 Windows 46069340267 and Android 46069340270 passed and PR #41 merged at add5b2dca5803bb1df857574a568a9a91492a307.

- Windows run 46070398539 failed four original meadow traversal checks (walking/vehicle ascent and descent); Android export passed. Relay ridge relocated 8 m north (z=74–88), leaving the old meadow approach clear, with corresponding interaction and capture coordinates updated. No tests removed or relaxed. Revised head requires fresh Windows and Android verification.


## 0.0.47 — Southwood expansion (2026-11-27)

- 0.0.47 extends the playable southern boundary from z=140 to z=200 (160 x 60 m, +9,600 m², total authored area 40,000 m²). Continuous 2 m triangulated terrain with physical collision, flat main-road connection, gravel approach, winding terrain-following footpath, 48 collidable tree trunks with batched crowns and 36 decorative rocks framing a clearing. Moves distant hill/forest boundaries south, extends local save bounds and raises terrain sampling ray origins. Four additional assertions (327 expected total), mandatory captures 74–75. Clearing is reserved for the signal source, which is not yet built. Rock meshes are noncolliding; path and hills are approximate, no actual traversal or visual/device performance verification yet. Based on exact 0.0.46 PR #42 head.

- Extended 0.0.47 with Southwood Listening Post: an 8 x 6 m concrete station with six collision-bearing wall pieces, an open entrance, receiver console, roof antenna and third localized story clue. Flattened clearing footprint; trail terminates at entrance. Same E/touch interaction and optional save flags for discovery/receiver inspection. Seven additional assertions (334 expected total), captures 76–77. The story points toward a missing transmitter; no final source yet. Inherited 0.0.46 Windows run 46070398539 failed four original meadow traversal tests; relay ridge moved 8 m north in both branches, without relaxing tests. Await fresh predecessor CI and 0.0.47 verification; no visual/device review.

- Extended 0.0.47 with a 10 x 14 m earth-covered surface shelter (Shelter 07), nine collision-bearing wall/roof pieces, offset baffles, accessible entrance, gravel approach and crates. Flat ground floor: not yet a true underground or multi-level system. Added player look-direction SpotLight3D flashlight (L or touch), usable on foot in both camera modes, automatically hidden in vehicle, shadows on High only, no battery management. Five additional assertions (339 expected total), mandatory captures 78–80 including same interior with light off/on. Southwood terrain collision corrected to dedicated layer 4 to avoid vehicle hull obstruction. No real traversal or visual/device verification yet.

- User requested L (Light) for flashlight; L is contextual: toggles flashlight on foot, existing headlights while driving. Touch control unchanged.

- Extended 0.0.47 with a real below-grade cellar adjacent to Shelter 07: 10 x 18 m terrain opening, continuous eight-meter ramp descending three meters, 10 x 10 m underground chamber, solid walls/roof and vehicle-only barriers. Removed overlapping backdrop triangles and lowered decorative base plane. Underground player saves allowed only within the cutout with a height consistency check; car saves there rejected. Five additional assertions (344 expected total), including actual ramp descent/ascent and save roundtrip; required captures 81–82. Ramp rather than stairs, no opening doors or underground quest yet. Current roof saves above chamber rejected to prevent loading onto lower floor. Runtime, visuals and physical device performance unverified. Verified revised 0.0.46 Windows 46070840828 and Android 46070840762; merged PR #42 at b3fcc6f721b5b26dd434f2c119ec38cff19b8631.

- Release reconciliation: transplant 0.0.47 onto verified 0.0.46 main b3fcc6f; original branches retained. Relay relocation present in code and fixtures. Fresh CI required.

## Approved creative direction

- Approved expanded natural-world direction (2026-11-27): do not restrict the fictional country's nature to Scandinavia. Draw from diverse North American, European, Scandinavian and Mediterranean landscapes and other world regions when appropriate. Potential biomes include temperate and conifer forests, grasslands and farmland, rivers and lakes, mountain ranges, canyons, arid/desert areas, fjords, snowy regions, beaches and sunny dry coasts. Each region should have coherent climate, vegetation, geography, architecture and atmosphere, with believable transitions and seasonal behavior. These are long-term creative options, not a requirement to include every biome in the initial map. Preserve the approved first coastal region scope; exact biome distribution and map geography remain open. No terrain assets or biome systems added by this design approval. (2026-11-27)
- A fictional modern open world combining civilization, wilderness, survival, action and story adventures.
- Both singleplayer and multiplayer in the same game, with shared gameplay foundations.
- PC/mobile crossplay is a target.
- Approved progression direction: one main character across solo and multiplayer, a persistent personal world playable alone or with invited friends, and the ability to join public servers. Shared identity and progression are intended; private/offline assets must not transfer unchecked into public economies. Server-authoritative validation, separate trust domains for offline/public progress, and explicit transfer rules are proposed safeguards. Exact hosting, player counts, persistence, synchronization and transfer rules remain undecided.
- Suggested environments: towns, rural settlements, forests, mountains, lakes and mysterious locations. Specific map layout and mechanics are not approved yet.
- Approved camera perspective: switchable first-person and third-person views in the same game, in both singleplayer and multiplayer. Camera controls, animations and mobile UI remain to be designed.
- Approved gameplay direction: combine life simulation and career progression (jobs, business, crime, property, vehicles, reputation), a substantial story (main and side missions, relationships, choices and possible endings), survival (hunger, thirst, fatigue, health, crafting and property customization), action, and freeform sandbox play. These are design goals, not implemented systems; exact rules, difficulty and priorities remain open.
- Approved visual direction: realistic 3D, natural proportions, physically based materials, believable lighting, detailed environments and vegetation; scalable PC/mobile quality settings. Visual fidelity is a goal, not a verified result. Actual renderer and device budgets must be validated with a playable prototype.
- Approved world direction: an original fictional country with varied regions, architecture, cultures and climates, designed for gradual expansion. Proposed first milestone: one dense, detailed region rather than a full country at launch. Map dimensions, geography, names and expansion schedule remain undecided.
- Approved protagonist: a customizable player character with a selectable personal background/lifepath influencing the opening, relationships and opportunities. Shared character design for solo and multiplayer; exact lifepaths, customization options, dialogue and progression rules remain undecided.
- Approved gameplay realism: balanced, approachable realism rather than arcade or hardcore simulation. Design targets include accessible believable driving, natural human needs, injuries and healing, dynamic economy, police witnesses and pursuits, visual and mechanical vehicle damage, consequences for death and weight-limited inventory. Exact balancing remains open; multiple realism presets are not required.
- Approved world simulation: a full in-game day lasts two real-time hours during active simulation; continuous day/night cycle, dynamic weather, four seasons, temperature affecting character and clothing, accumulating snow, wet surfaces and puddles with reduced traction, wind affecting vegetation, NPC daily schedules and shop opening hours. Season duration, offline time progression and multiplayer clock synchronization remain undecided. All are design goals, not implemented features.
- Approved narrative direction: interwoven crime, everyday life, mystery and action-thriller storylines, emphasizing emotional storytelling, romantic relationships, unexpected twists and meaningful choices that affect relationships, reputation and endings. Exact plot, characters and co-op narrative rules remain undecided.
- Approved living-world NPC direction: named individuals with appearance and personality, daily routines, memory of significant player interactions, relationships, dialogue choices, emotional reactions, crime witnesses and police calls, economic participation, emergent events, potential permanent death of important NPCs, reputation, and family life including marriage and children. Proposed performance approach: detailed simulation near players and simplified simulation farther away; story continuity, persistence and multiplayer synchronization require design. These are goals, not implemented systems.
- Approved transport direction: cars, motorcycles, vans, bicycles, buses, trains, trams, taxis, trucks, tractors, construction and emergency vehicles, aircraft, helicopters and watercraft; driver and passenger roles, interactive interiors and instruments, fuel and EV charging, visual and mechanical damage, purchase/sale/rental/theft, licensing/registration/insurance, traffic rules and fines, scheduled transit, garages/parking, manual and automatic transmissions, tuning and repairs. Original fictional brands and models. Proposed implementation order: personal cars first, then additional transport modes. Exact rules and vehicle roster remain open; no vehicle system implemented yet.
- Approved economy and careers: ordinary jobs, public services, business ownership, fictional criminal activities, self-employment (farming, fishing, hunting, extraction, production), and investments. Cash, banking, cards, loans, mortgages, taxes, insurance, recurring expenses, supply/demand prices, NPC/player employment, career and education progression, player trade, inheritance, asset transfers and bankruptcy/recovery. Public online economies must be server-authoritative; detailed balance, scope and implementation order remain open. No economy system implemented yet.
- Property design decision: use fixed, pre-authored buildings and locations rather than free placement of houses or wilderness cabins. Existing cabins may be authored as fixed world locations; whether to include them remains open. Approved property mechanics: buying, selling and renting fixed properties, furnishing and interior customization, renovation and repairs, functional appliances and electronics, gardens, garages and commercial spaces. Earlier proposed housing features (seamless entry as a target, utilities and bills, locks/alarms/cameras, shared housing, pets, gardening, storage, multiple properties and temporary accommodation) are retained. Exact rules and technical feasibility remain to be validated. Earlier crafting/building goals should be interpreted subject to this fixed-property constraint; free-form structural construction is not planned at present.
- Approved justice direction: no mandatory prison waiting. Minor offenses may lead to fines or confiscation; serious offenses may result in arrest, financial penalties and a solo time skip, followed by release at a police station or prison. Criminal records may affect reputation and access to jobs; bail may be available. Multiplayer penalties must not advance the global server clock. Prisons can serve as fixed world locations and story settings. Other proposed combat and policing rules are pending confirmation; all systems remain unimplemented.
- Selected PvP direction (provisional): designated safe zones where player-versus-player attacks are disabled, with PvP possible outside. Exact zone boundaries, anti-griefing safeguards, penalties and private-server overrides remain undecided; no PvP implemented yet.
- Approved death direction: balanced consequences, hospital respawn, medical costs and possible partial equipment loss. Reviving by a teammate or medic before definitive death and preservation of character, properties and long-term story progress are proposed details. Exact costs, item-loss rules and revival mechanics remain open; not implemented.
- Design constraint: avoid turning the game into a Sims-style life micromanagement simulator. Human needs should support action, exploration and survival without repetitive domestic chores. Approved needs: health, hunger, thirst, stamina and body temperature; sleep as optional recovery, basic illnesses only. Exclude hygiene, toilet, mental/mood meters and body-weight management. Housing, relationships and jobs should enrich action, story and exploration, not impose repetitive chores. Exact balance remains open; none of these systems are implemented.
- Approved staged map direction: indicative 0.25 km² prototype, 4 km² first playable region, 16 km² alpha, 64 km² beta, and 100+ km² long-term expansion. These are flexible planning targets, not release promises. Prioritize density and visual quality over size; seamless chunk streaming, authored landmarks, procedural vegetation and distance-based optimization are technical goals requiring validation on PC and mobile.
- Approved first-region direction: a small coastal town as the central settlement, two villages, farms and countryside, extensive forest and hills, coast, lake and river, industrial zone and abandoned/mysterious locations, road and rail network, hospital/police/fire services, shops, restaurants and fuel stations. Exact geography, settlement names and density remain open; scale and content are subject to performance and prototyping. This is a design goal, not an implemented map.
- Approved architectural direction: a coherent original blend of American, European and Scandinavian architecture, adapted to the fictional country rather than copying a real country. American-inspired original road signage and future traffic signals with English lettering, right-hand traffic and metric speeds (km/h); original commercial brands and currency. Do not use European priority diamonds. Detailed regional style guide and names remain open.
- Approved world and language identity: original English-sounding fictional settlement/street names, fictional businesses and vehicle brands, original currency and symbol, consistent road signage, original country name, flag and history. Czech and English game localization from the start, selectable subtitle language, English voice acting as a long-term goal. Localization-ready code from the first gameplay implementation; exact names, symbols, lore and localization workflow remain open.
- Working game title selected by assistant at user's discretion: Roads Yet Unknown. Proposed tagline: Your world. Your choices. Your story. Preliminary public web search did not surface an exact game-title match; official trademark clearance, similar marks and domain availability remain unverified. Keep repository name unchanged for now.
- Final map geography and precise scope remain open.
- No networking or advanced gameplay implemented yet; basic player movement and camera prototype source exists.

## Next milestone
1. Inspect automatic headless smoke workflow results and fix any failures; confirm the local Godot version.
2. Test movement, cameras and actual rendering on Windows and later Android.
3. Replace placeholder geometry with a small realistic visual benchmark; validate graphics budgets and performance.
4. Add native build automation and multiplayer-ready architecture before expanding gameplay.

## Workflow
Read this file and relevant source files before each development change. Update this file after each completed milestone. Distinguish implemented features from plans and verified test results from assumptions.

## 0.0.34 verified / 0.0.35 regression follow-up (2026-11-27)

- 0.0.34 Android run 46058761416 and Windows run 46058761287 completed successfully; merged PR #30 at 1db30fa58586dd33079b5527000b5ecee49afc9b. Windows artifact 15227717390, Android artifact 15227044162. Physical device rendering and input remain unverified.
- 0.0.35 Android run 46059040694 succeeded; Windows run 46059040612 failed exactly one dry-thaw assertion. Horizon geometry and density checks passed. Suspected idle/physics frame synchronization under software rendering. Test now awaits two idle frames and three physics frames, logs grip/wetness/snow values and retains original assertion. Applied to 0.0.35 and 0.0.36. Retest pending; do not merge 0.0.35 yet.

## 0.0.48 — The missing transmitter (2026-11-27)

- Dressed the below-grade chamber with a workbench, original radio transmitter, controls, antenna, cable and equipment shelving. Fourth localized story clue via existing E/touch interaction; proximity, on-foot and underground height gates; backward-compatible boolean save flag; re-readable with no inventory or battery chores. Six additional assertions (350 expected total), mandatory capture 83. No door or new chamber yet; ramp remains unobstructed by design. Based on reconciled 0.0.47 exact head; Windows verification pending at branch creation. New features and visuals unverified until CI.

## Cellar ascent regression (2026-11-27)

- Windows 0.0.47 run 46073246358 and 0.0.48 run 46073462641 each failed exactly the ramp-ascent assertion; descent and underground save checks passed. 0.0.47 Android 46073246357 passed. 0.0.48 Android 46073462636 exported an APK but manifest verification failed because export preset remained 0.0.47 (code 47). Flattened terrain around upper ramp lip with a four-meter blend to remove the suspected height discontinuity, moved decorative signpost aside and added position/velocity/floor diagnostic. No assertions relaxed or removed. Synchronized Android export preset to 0.0.48 / code 48. Fresh CI required; ascent fix is a hypothesis, not verified. Further underground expansion deferred until safe egress is confirmed.

## 0.0.49 — Radio room security door (2026-11-27)

- Android corrected 0.0.47 run 46073948570 and 0.0.48 run 46073963848 passed; Windows runs 46073948552 and 46073963915 were still in progress at branch preparation. Keep 0.0.49 isolated until preceding builds verified.
- Split the existing underground chamber into access corridor and radio room with collision-bearing partition and sliding security door. E/touch opens it permanently for this save, from either side; immediate slide into wall pocket, no closing, lock/key or animation yet. Save records boolean and validates target door state before moving player. Legacy saves default to closed; previously valid positions intersecting new wall/door can be rejected. Seven added assertions (357 expected total), captures 84–85; Android project and export versions synchronized. No new terrain footprint or secret passage yet, no engine/visual verification.

## 0.0.50 — Underground atmosphere (2026-11-27)

- Corrected 0.0.47 and 0.0.48 Windows jobs 140757168272 and 140757215955 advanced past gameplay test step into actual screenshot capture; full exports/startup still pending at observation. Both corrected Android exports passed. 0.0.49 CI pending. Keep branch separate until dependencies verified.
- Added 1.15-second eased security door slide with moving existing collision body and original synthesized spatial metal/latch audio. Open state restores instantly and silently; no closing or power management. Save collision check ignores current leaf and uses saved closed-state footprint; three additional assertions (360 expected total). Two static warm emergency fixtures, shadow-free local lights; mandatory captures 86 (mid-slide) and 87 (emergency light without flashlight). No secret passage yet, no new terrain; actual motion, audio, appearance and device performance unverified. Project and Android versions synchronized.

## 0.0.51 — Underground archive (2026-11-27)

- Corrected 0.0.47 Windows 46073948552 and Android 46073948570 passed; merged PR #44 at 03b466297537bbff1c9c71869f29c5f5b619cffa. Corrected 0.0.48 Windows 46073963915 and Android 46073963848 passed; merge conflict resolved on PR #45 with identical verified tree at 36ef3c3491211afb604700cff1fda92826e25c8a, fresh CI pending. Android 0.0.49 and 0.0.50 passed; Windows had advanced to captures, overall results pending at observation.
- Added 128 m² below-grade annex footprint including six-meter unmarked corridor and archive chamber, continuous physical floor, walls, roof, vehicle-only perimeter, document desk, shelving and emergency light. Existing radio room aperture connects without teleport. Fifth localized story clue, optional persistent save flag, extended cutout/depth validation and backdrop exclusion. Six new assertions (366 expected total), mandatory captures 88–89. No locked secret panel, no new exterior map bounds, no new inventory or simulation chores. Roof save limitations retained; physical traversal, visuals and device performance unverified. Project and Android versions synchronized. Keep isolated pending predecessor CI and release reconciliation.

## 0.0.52 — Secret panel and story journal (2026-11-27)

- Added concealed collision-bearing concrete panel at archive corridor entrance, E/touch proximity mechanism operable from both sides, permanent open state in local save. Instant slide, no key or power management; legacy archives with clue default to open; existing positions overlapping a newly closed panel may be rejected. Save validation checks target panel state. Added journal in pause menu for desktop and Android, one localized discovered clue per page with previous/next navigation, derived from existing persisted discovery flags, no spoilers for unfound clues. Corrected contextual touch interaction labels for underground and stale version footer. Eight additional assertions (374 expected total), mandatory captures 90–91. No new ambient audio or exterior expansion in this revision. Exact-head engine, visual and device validation pending. Keep branch separate until dependencies reconciled and verified.

## 0.0.53 — Southwood Ridge (2026-11-27)

- Expanded southern world boundary from z=200 to z=260 (+9,600 m²; country extension 33,600 m²; combined authored rectangular footprint 49,600 m²). Continuous collidable two-meter grid terrain matches former edge, hills up to approximately three meters, 72 new collidable tree trunks with batched meshes, 82 m four-meter gravel trail from existing service track around archive to new forest. Moved local trees out of trail and shifted southern backdrop and save bounds; no new paved road or NPC route yet. Five additional assertions (379 expected total), mandatory captures 92–93; updated original boundary assertions to new actual limits. No new landmark or story clue yet. Windows/Android versions synchronized. Earlier 0.0.51/0.0.52 have no confirmed CI runs at branch creation; keep separate until reconciliation, actual traversal and visual checks. No physical device benchmark.

## 0.0.54 — Southwood Lookout (2026-11-27)

- Verified reconciled 0.0.48 Windows 46074794955 and Android 46074794982; merged PR #45 at 5a62b7da4a3533606f0c546037b6f63b0142af11. 0.0.50 cumulative tested tree reconciled with current main at ed2b230e9e5c36ff2b5981fc54568c1134345b66; fresh CI pending. 0.0.51 checks in progress. 0.0.54 includes main ancestry to avoid the inherited merge conflict; no claim of CI success.
- Added eight-by-six-meter enterable ground-level timber lookout with ten wall pieces, open entrance, south-facing observation apertures, roof, shelf and crate; flattened plateau smoothly blended into existing ridge; 14-meter path linked to gravel trail; 28 decorative batched rocks and six fallen logs (noncolliding), tree relocations and localized first-visit discovery (not persistent yet). Four additional assertions (383 expected total), mandatory captures 94–95. Corrected duplicated ridge_ray/ridge_hit test names inherited from 0.0.53. No map expansion, raised tower or new quest. Actual traversal, render and device performance unverified; Android version synchronized.

## 0.0.55 — Mixed ridge woodland (2026-11-27)

- Replaced uniform ridge crowns with 48 conifers and 24 broadleaf trees, wider deterministic jitter, varied heights/widths, matching trunk collisions. Added 384 noncolliding understory instances (240 grass, 96 shrubs, 48 fungi) in three batches, quality budgets 128/256/384 and path/lookout exclusion. Shared seasonal materials. Added one distance-limited spatial emitter for original synthesized intermittent bird-like chirps on foot in ridge, not field-recorded sound. Lookout discovery now included in optional save boolean, restored silently. Seven additional assertions (390 expected total), mandatory captures 96–97. No new land or story clue. Actual render, audio quality and device performance unverified; 0.0.54 CI still running at preparation. Project and Android versions synchronized.

## 0.0.56 — Ridge Creek (2026-11-27)

- Added 44 m shallow sloping creek, approximately 3.12 m water width, terrain-grid channel and banks, animated directional water shader (visual flow only), eight-meter wooden bridge with layer-4 deck collision and railings, 36 m connecting gravel footpath, 64 batched decorative bank stones, vegetation exclusions and relocated logs. Shallow movement uses existing wading speed; no swimming, current physics, pond splash effects or dedicated vehicle rules. Bridge uses highest ground ray for save restoration; no standing under deck. One distance-limited looping synthesized water-noise emitter, not a field recording. Six new assertions (396 expected total), mandatory captures 98–99. Android 0.0.54 and 0.0.55 passed; Windows 0.0.54 reached capture, 0.0.55 gameplay test in progress at observation. New bridge traversal, shader rendering, audio and mobile performance unverified. No new map footprint. Versions synchronized.

## 0.0.57 — Ridge Cascade (2026-11-27)

- Added downstream 0.48 m extra drop over two meters (low sloped cascade, not vertical waterfall), animated foam on cascade and pool, downstream widened pool roughly 6.6 m across and 0.55 m maximum bed depth, continuous terrain-layer collision and existing wading logic. Added 20 m west-bank trail with bridge landing connection, 24 decorative rocks and 24 moss overlays in two batches, vegetation exclusions and louder existing spatial flow near cascade. No fluid dynamics, diving, new story clue or new map footprint. Five additional assertions (401 expected total), including physical bridge walking test, mandatory captures 100–101. Windows 0.0.51, 0.0.54 and reconciled 0.0.50 reached capture at observation; 0.0.55 and 0.0.56 gameplay tests running; no claim of completion. Android 0.0.55 passed and 0.0.56 pending at observation. New cascade appearance, path, bridge traversal, save behavior near water and device FPS unverified. Versions synchronized.

## 0.0.58 — Southwood Rock Shelter (2026-11-27)

- Added 12 m long ground-level natural rock arch tunnel with irregular inner/outer mesh and physical walls/roof, both ends open, level floor blended into ridge, pedestrian-only vehicle blockers, short connection to shore path, stone ledge and sixth localized story clue pointing toward future quarry. Added existing journal integration, optional save boolean, target cave floor and vehicle validation; no roof saving. Tree/understory/log exclusion. Six new assertions (407 expected total) including real walking through both openings and interior save/restore; mandatory captures 102–103. This is a surface rock tunnel, not new below-ground terrain; no new quarry yet. Android 0.0.56 passed; 0.0.57 Windows/Android pending at observation. New mesh appearance, physical crossing, save and device FPS unverified. Project and Android versions synchronized.

## 0.0.59 — Abandoned Quarry (2026-11-27)

- Expanded southern map from z=260 to z=320, +9,600 m², country area 43,200 m² and combined authored rectangular footprint 59,200 m². Continuous physical quarry floor, stepped side rock banks around 3.3 m high, extended forest gravel trail and 52 m haul road (8 m mesh width), 64 batched decorative rubble rocks, abandoned weigh station shell and sign. Localized on-foot quarry discovery saved as optional boolean. Six additional assertions (413 expected total), mandatory captures 104–105. No mining machinery, new story document or NPC route yet. Android/Windows 0.0.54–0.0.56 passed; Android 0.0.57/0.0.58 passed; Windows 0.0.57/0.0.58 reached capture at observation. Older 0.0.51 capture failed exit 124 after image 88; increased capture timeout from 300 to 600 seconds and job limit from 20 to 25 minutes, no captures skipped. Legacy headless smoke on main still reports null mesh parameter; not fixed by this revision. New quarry traversal, terrain visuals and mobile FPS unverified. Project and Android versions synchronized.

## 0.0.60 — Quarry Processing Hall (2026-11-27)

- Verified cumulative 0.0.56 Windows 46075940757 and Android 46075941497; merged PR #53 at a2ddc77a661ca6040bed2e1e863ce51f99b652b3. 0.0.57/0.0.58 Windows capture pending, Android through 0.0.59 passed. Added 12 x 16 m enterable processing hall with open loading bay and side opening, physical steel/concrete shell and roof, cladding ribs, rust-colored framework, crusher and control cabinet, inclined static conveyor with 16 modeled roller bars, two closed storage containers, graded equipment pad and existing haul-road connection. Six additional assertions (419 expected total), mandatory captures 106–108. No new map footprint, machine operation, interaction or story clue. Rust is geometry/color approximation, not a bespoke weathered texture. Actual collision traversal, visuals and FPS unverified. Project and Android versions synchronized. Standalone legacy main headless smoke issue remains unresolved.

- Static review removed the frame post from the east loading opening and explicitly typed the tilted conveyor parent before CI.

## 0.0.61 — Quarry Service Yard (2026-11-27)

- Added graded service-yard pads, static tracked excavator with modeled boom, bucket and track wheels, static dump truck with cab, bed and six wheels, enterable crew cabin with lockers and bench, four fence sections with real barriers and three irregular aggregate mounds with terrain-layer collision. Repositioned old decorative rubble away from yard. Five additional assertions (424 expected total), mandatory captures 109–111. No driving/digging/repair mechanics, new clue or map expansion; machinery uses simple procedural geometry and colored materials, not scanned models. Android 0.0.60 passed and Windows reached capture; 0.0.59 passed Windows and Android. Older 0.0.57/0.0.58 Windows failures were capture timeouts (exit 124), not failed gameplay tests; 0.0.59 longer timeout worked. Exact-head tests, visual fidelity, device FPS and pile traversal/save behavior pending. Project and Android versions synchronized.

- CI 0.0.61 failed import on both platforms because GDScript could not infer pa/pb types for aggregate geometry. Explicit Vector2 types added; rerun pending.

## 0.0.62 — Quarry Office (2026-11-27)

- Added accessible 8 x 6 m supervisor office, desk, report, cabinet, chair, passive damaged receiver, low fill lighting and road access on leveled terrain. Seventh localized story clue points to future old pumping station, with E/touch interaction, journal and optional save flag. Five added assertions (429 expected total), mandatory captures 112–113. Includes 0.0.61 type fix (pa/pb), whose corrected CI is pending; Android 0.0.60 passed, Windows reached capture; 0.0.59 merged and passed both builds. No new land, functioning receiver or pumping station yet. Actual engine behavior, save restore, visual fidelity and device FPS pending. Versions synchronized; main ancestry reconciled.

## 0.0.63 — Old Pumping Station (2026-11-27)

- Added accessible 12 x 8 m ground-level station, two static pump units and rust-colored piping, dry aisle and shallow flooded 4.8 x 7.6 m bay (0.32 m nominal depth) with animated visual water and existing wading slowdown, receiver and cabinet, low fill lighting, 16 m gravel connection to haul road. Localized on-foot discovery and eighth clue about sealed lower quarry access, E/touch and journal integration, optional save flags; flooded vehicle save positions rejected. Six added assertions (435 expected total), mandatory captures 114–116. Android 0.0.61 fixed and 0.0.62 passed; Windows 0.0.60 passed, later runs pending at observation. No new land, functioning pumps, water physics, underground access or actual lower quarry chamber yet. Existing water shader reused, new performance/visuals/traversal unverified. Versions synchronized.

## 0.0.64 — Lower Quarry Access (2026-11-27)

- Added continuous 10 m ramp descending from y=1 to y=-2, 10 x 10 m covered passage, physical terrain cutout and matching surface lip, concrete retaining walls, roof, vehicle-only barriers, gravel approach, utility conduits, cabinet and two shadow-free amber lights. Backdrop cutout and existing underground save detection extended to quarry; local save uses existing depth validation and ground ray. Added landmark name, no new discovery flag or story clue; entrance is open, not locked or hidden behind a puzzle. Six additional assertions (441 expected total), including actual descent, save/restore and ascent, mandatory captures 117–119. Windows 0.0.60 and merged 0.0.59 passed, Android 0.0.61 corrected and 0.0.62 passed; later checks running at observation. New traversal, saves, rendering and device FPS pending. Roof saves rejected by existing underground height check. No new map footprint or expanded deep tunnel network yet. Versions synchronized.

## 0.0.65 — Old Mine Gallery (2026-11-27)

- Expanded lower quarry with 16 x 10 m east gallery and 8 x 10 m northern technical branch (240 m² additional interior), aligned floor y=-2, connected physical openings, terrain/backdrop cutouts, roof, structural supports, 32 decorative angular rock instances, two rails and 26 visual sleepers, one static ore cart, three shadow-free lights and inspection console. Ninth localized story clue points to the sealed signal chamber, with E/touch, journal and optional save flag. Existing underground safety/ground ray covers annexes. Seven added assertions (448 expected total), mandatory captures 120–122. Corrected 0.0.61 passed Windows and Android; Android 0.0.63 passed; newer Windows and 0.0.64 builds pending at observation. No new surface footprint, moving cart, locked door or signal chamber yet. New traversal, saves, rendering and device FPS pending; roofs retain underground save restriction. Versions synchronized.

## 0.0.66 — Sealed Signal Chamber (2026-11-27)

- Added 10 x 12 m underground chamber north of mine technical room, physical floor/roof/walls and sliding-position door requiring ninth inspection clue. E/touch interaction, blocked-before-open and saved-door-state validation, tenth localized record in journal, original static receiver core with emissive rings, bounded blue pulse light and synthesized looping hum. Nine added assertions (457 expected total), mandatory captures 123–125. Door shifts instantly, no animation, no combination puzzle; device not a working radio simulation. 0.0.62 Windows 46077861716 and Android 46077861718 passed; merged PR #59 at 4e9ede7260cce142f7a1a3c8323196ede8520b14; new branch includes that main ancestry. Android 0.0.64 passed, later runs pending at observation. New traversal, save compatibility, audio/visual and device FPS pending; no new surface footprint. Versions synchronized.

## 0.0.67 — Signal Event (2026-11-28)

- Signal door now animates with 1.15 s eased travel and existing synthesized mechanical sound. New console after chamber record triggers six-second original rising tone and gradual core emission/light envelope, without flashing, camera lock or forced movement. Completion reveals Northstar Observatory in localized HUD and journal (11th entry); location is named only, not physically built or pinned on a map yet. Optional saved completion flag prevents replay, save temporarily blocked during six-second event, restore snaps door open and resets transient effects. Nine added assertions (466 expected total), mandatory captures 126–127. All 0.0.63–0.0.66 Windows/Android workflows passed; merged PR #63 at 15fdec09c6607e1bce4596cdf9fae112d78e320c. Current branch includes main ancestry. New event playback, interaction, save and device FPS pending exact-head CI. Legacy independent headless smoke on main still fails. No new land. Versions synchronized.

## 0.0.68 — Northstar Highlands (2026-11-28)

- Expanded south by 80 m x 160 m (+12,800 m², total authored surface footprint 72,000 m²; country 56,000 m²). Continuous physical highland terrain, smoothly winding graded gravel road with shared vertex coloring, elevation around 8.4 m on road and higher rocky slopes, 96 batched decorative rocks, extended quarry road, updated backdrop/perimeter, level observatory foundation and localized persisted highlands discovery. Raised player and vehicle terrain ray and save bound only in highland region, preserving older height checks. Seven added assertions (473 expected total), mandatory captures 128–130. Android 0.0.67 passed; Windows pending at observation. No new observatory building, dedicated access spur, NPC routes or new story clue. Rocks are non-colliding decorative instances; road visual uses blended vertex color. Actual driving, saves, rendering and device FPS pending. Versions synchronized.

## 0.0.69 — Northstar Observatory (2026-11-28)

- Added accessible 12 x 10 m main building with physical shell/roof, original procedural 7.2 m astronomy dome with shutter seam, static 8 m concave radio dish with pedestal/feed/supports, graded gravel access and marked parking, minimal reception and 30 batched conifers with trunk collision. Persisted on-foot discovery, localized location. Six added assertions (479 expected total), mandatory captures 131–133. Android 0.0.68 passed, Windows 0.0.67/0.0.68 pending at observation. No new land, functioning telescope, detailed scientific interior, dedicated viewing terrace or new clue. Window panels are opaque decorative material; dome/dish visual geometry has no separate collider (roof/pedestal do). New visual fidelity, movement, save behavior and device FPS pending exact-head CI. Versions synchronized.

## 0.0.70 — Observatory Interior (2026-11-28)

- Added control room with three modeled monitors and consoles, laboratory partition and open doorway, workbench, optical instrument, storage cabinet, lab light, east opening and level 8 x 8 m viewing terrace with rail collisions and bench. Observatory terminal analyzes the decoded quarry signal; localized twelfth journal entry points to an unregistered western ridge relay, with E/touch and persisted result/screen color. Seven added assertions (486 expected total), mandatory captures 134–136. All 0.0.67–0.0.69 Windows and Android builds passed; PR #66 merged at c55b9e1069287b20ac8f5dffb67b9384248f7033, main ancestry included. No new land, functioning telescope or real scientific simulation, second relay not physically built yet. Monitors use fixed material colors, not interactive desktop screens. New traversal, saves, rendering and device FPS pending exact-head CI. Independent main headless smoke issue remains. Versions synchronized.

- Fixed 0.0.70 CI parse error in observatory dependency validation and missing final restore argument; corrected build pending.

## 0.0.71 — Western Ridge (2026-11-28)

- Expanded west from x=-80 to -140 over z=320..400 (+4,800 m², authored surface 76,800 m², country 60,800 m²). Physical terrain and matching seam, graded winding gravel route and rock exclusion, 48 decorative rock instances, stationary 14.2 m lattice relay tower, open service cabin, interactive console gated by observatory analysis, persistent localized thirteenth journal entry and indicator color. Updated L-shaped save bounds and backdrop, seven added assertions (493 expected total), mandatory captures 137–139. Includes 0.0.70 save parse/restore fix, corrected CI pending. 0.0.69 passed both platforms and merged; new traversal, rendering, performance and saves pending exact-head CI. No northern valley built, separate cutscene, climbable tower or actual radio simulation. Versions synchronized.

### 0.0.71 — Build verification and standalone smoke repair

- Exact 0.0.71 feature commit a2579395ed2a429f425d8b4c5237bce61c2dcfae passed Android run 46090418006 and Windows run 46090418040; merged into main at 0981cd5af6dff8879b08f429799eee6b64c3be03. Android artifact 15240648721 available at verification time. No physical device FPS test.
- Standalone smoke workflow now uses Mesa software OpenGL under Xvfb with Dummy audio for startup and gameplay regression, matching the successful Windows export test environment instead of the headless dummy renderer. Increased test timeout to 240 seconds, strict error/exit checks retained, failure logs uploaded for seven days. PR trigger limited to smoke-workflow changes; no gameplay/version change. Exact-head standalone check pending; do not claim the old failure fixed until it passes.

- Standalone smoke run 46150314929 passed; merged PR #139 at 97590a857ff213ae15bb4bc5180afa9aaafbdade.

## 0.0.72 — Northern Valley (2026-11-28)

- Expanded the western extension northward (z=260..320, x=-140..-80), adding 3,600 m² for total authored surface 80,400 m² and country area 64,400 m². Continuous physical terrain joins western ridge, gravel maintenance track, 40 batched conifers with physical trunks, original direction sign, updated save bounds and elevated raycasts. Kept quarry-side barrier and northern dead end until future connections. Five new assertions (498 expected), mandatory captures 140–141. No new clue, NPC route or multiplayer. Version and Android export synchronized. 0.0.71 Windows and Android verified; standalone smoke repair #139 was still running when inspected. New driving, traversal, saved positions, rendering and device FPS pending CI.

## 0.0.73 — Valley Quarry Link (2026-11-28)

- Added 126 m gravel connector from the valley maintenance track to quarry haul road, with terrain grade blending, matching seam, removed former perimeter wall section, relocated one aggregate pile and roadside forest details, two directional signs. No new land; authored area remains 80,400 m². Four added assertions (502 expected) and mandatory captures 142–143. Existing 0.0.72 Android run 46150526407 passed; Windows run 46150526573 reached capture at observation. Reconciled verified smoke repair main ancestry. New traversal, driving, appearance and FPS are not yet verified; no NPC routes or multiplayer. Windows/Android versions synchronized.

## 0.0.74 — Valley Forest Cabin (2026-11-28)

- Added accessible 8 x 8 m timber cabin with level terrain foundation, physical nine-piece wall shell, open doorway, fixed window, structural ceiling and decorative pitched roof, bed, bench, table, crate, outdoor woodpile and 22 m gravel access. Original landmark name localized in the dictionary; no discovery flag or story interaction. Added 192 noncolliding grass/shrub instances in two batches, 64/128/192 quality budgets; relocated trees out of cabin and access. Five additional assertions (507 expected), mandatory captures 144–146. 0.0.72 Windows and Android passed; 0.0.73 Android passed, Windows gameplay test in progress at observation. New traversal, interior appearance, rendering and actual mobile FPS unverified. No new land, sleeping mechanic or multiplayer. Windows/Android versions synchronized.

## 0.0.75 — Valley Field Camp (2026-11-28)

- Verified 0.0.73 Windows 46151039929 and Android 46151039877, merged PR #141 at 225b599a49f53a7782eaea65156d5e4963519abf. 0.0.74 Android 46151201577 passed, Windows pending. Added leveled 12 x 12 m camp clearing, two static canvas tents, bedding, cold fire ring, logs, table, crate, bench and 12 m gravel approach, relocated vegetation. Fourteenth localized story clue leads toward future old waterworks, gated by western relay, one-time E/touch collection, journal and optional save flag with dependency validation. Six additional assertions (513 expected), mandatory captures 147–148. No new land, functioning fire, sleeping, waterworks building or multiplayer. Tent canvas is decorative noncolliding geometry; furniture has basic collision. Versions synchronized. Exact-head tests, appearance and device FPS pending.

- 0.0.75 initial Windows/Android import failed because a valley foliage exclusion was accidentally inserted into meadow generation (undeclared z). Corrected placement in commit 579efc389ba186a5d387232e129dc09e0480eabe; rerun pending.

## 0.0.76 — Old Waterworks (2026-11-28)

- Verified 0.0.74 Windows 46151201601 and Android 46151201577; merged PR #142 at 50a49b42368ce59e647f300ca98e45d8c018b013. Includes corrected 0.0.75 source; no claim of its passing CI yet. Added 60 x 60 m district north of valley (3,600 m²; total authored surface 84,000 m², country 68,000 m²), continuous physical terrain, maintenance track, leveled waterworks pad, 12 x 10 m closed building shell, static exterior pipes, 32 batched decorative rocks, updated save bounds, elevated raycasts and backdrop. Four new assertions (517 expected), mandatory captures 149–150. No enterable interior, new clue, NPC road or multiplayer. Versions synchronized; exact-head engine, traversal, visual and device validation pending.

## 0.0.77 — Waterworks Interior (2026-11-28)

- 0.0.76 Android run 46152240305 passed; Windows run 46152240277 reached screenshot capture at observation. Opened service doorway, built two static pump assemblies, fixed pipes, electrical cabinets, receiver cabinet with status light, two non-shadowing ceiling lights, preserved clear aisle. Fifteenth localized story clue leads toward future reservoir; gated by camp log, once-only interaction on PC/touch and backward-compatible save flag. Six additional assertions (523 expected), mandatory captures 151–152. No new land, functioning pumps, reservoir or multiplayer. Versions synchronized; exact-head tests and device FPS pending.

## 0.0.78 — Northstar Reservoir (2026-11-28)

- Verified 0.0.76 Windows 46152240277 and Android 46152240305, 0.0.77 Windows 46152576133 and Android 46152576053; merged PR #145 at e7a6fa6692e7067a7df96bdf9dbc0ca8be07d43b. Expanded playable district footprint 60 x 60 m (3,600 m²; total 87,600 m², country 71,600 m²). Added physical reservoir basin, animated 24 x 30 m water plane using existing pond shader, concrete dam, shore barriers, 64 batched reeds, winding gravel access, localized landmark name, save bounds and unsafe basin position rejection. Five new assertions (528 expected), mandatory captures 153–154. Water is fenced scenery, no swimming or underwater station yet; no new clue or multiplayer. Versions synchronized; exact-head tests, appearance and device FPS pending.

## 0.0.79 — Reservoir Pier and Service Station (2026-11-28)

- Verified 0.0.78 Android 46153799996 and Windows 46153799991; merged PR #146 at d9a70a4a67df0e32cc0ebfa12784fba78943c99e. Added 13 x 4 m pedestrian viewing pier, terrain-layer physical deck, shore ramp, three rail sides, vehicle-blocking bollards, safe player save exception on deck and vehicle save rejection. Opened only the pier-facing shore fence section. Added accessible 8 x 6 m service shelter with cabinet and workbench, localized landmark name, 128 batched grass/shrub details and quality limits. Six new assertions (534 expected), mandatory captures 155–156. No new land, water traversal, new clue or multiplayer. Versions synchronized; exact-head tests, graphics and device FPS pending.

- 0.0.79 Android export succeeded (46154549040) but Windows smoke 46154549043 failed: typed Array[Vector2] assigned untyped conditional array in fence generation, aborting shore construction and reed generation. Corrected with typed append operations in bf45e31f31efd295e41e0f70e5162ec841c62021. Exact-head rerun not yet verified.

## 0.0.80 — Reservoir Control Archive (2026-11-28)

- Added illuminated service console, two static switchgear cabinets, two dam-side decorative valve assemblies, low-cost ceiling light, sixteenth localized story clue pointing to a future dry inspection passage. One-time PC/touch interaction gated by waterworks clue, save validation and backward-compatible flag. Six new assertions (540 expected), mandatory captures 157–158. Includes 0.0.79 fence runtime fix. No new land, functioning valves, tunnel or multiplayer. Versions synchronized; exact-head testing and device FPS pending.

- 0.0.80 Android/Windows initial imports failed due to duplicate archive_saved variable in smoke script. Fixed in d5fe3fab53a29a32c2d9012f39dfb6abe38ef8fb; corrected rerun pending. 0.0.79 corrected Android 46156132553 passed, Windows 46156132487 in progress at observation.

## 0.0.81 — Dam Inspection Passage (2026-11-28)

- Added 60 x 40 m dry-side district (2,400 m²; total footprint 90,000 m², country 74,000 m²), gravel access road, 22 m covered inspection gallery recessed between raised banks, six structural bays, fixed conduit, three low-cost lights, sealed continuation and pedestrian bollards. Roof collision on obstacle layer, terrain floor restoration and vehicle save rejection. Five additional checks (545 expected), mandatory captures 159–160. No underwater station yet, new clue or multiplayer; passage physically covered and recessed, not beneath the reservoir itself. Includes corrected 0.0.80 test. Versions synchronized; exact-head testing and device FPS pending.

## 0.0.82 — Dam Access Chamber (2026-11-28)

- Corrected 0.0.79 Android and Windows passed, merged PR #147 at 09c05cd30c15172aa06918e4693bb4f40754648f. Corrected 0.0.80 Android and 0.0.81 Android passed; Windows runs 46156352870 and 46156444266 reached capture at observation. Added 8 x 10 m dry access chamber, physical gate with reservoir archive prerequisite, equipment racks, two lights and seventeenth localized archive clue. Separate persistent gate and clue flags; saved gate state validated during restore, locked-room player saves and vehicle saves rejected. Seven additional assertions (552 expected), mandatory captures 161–162. No new land, actual submerged station, shaft, animation or multiplayer. Versions synchronized; exact-head tests and device FPS pending.

## 0.0.83 — Northstar Research Station (2026-11-28)

- Verified corrected 0.0.80 Windows/Android, 0.0.81 Windows/Android, 0.0.82 Windows 46157170912 and Android 46157170918; merged PR #150 at 99a18acb1a6b16b1ff7f422347ab2755bc5442d4. Added 12 m descending covered ramp, 80 m² subterranean dry research room at y=-1.5 (3.8 m below access chamber), terrain grid cutout and physical floor/roof layers, four equipment racks, five low-cost lights, old chamber side opening. Save positions allow underground floor, reject vehicles and closed dam gate. Five new assertions (557 expected), mandatory captures 163–164. No additional land, interactive research clue, water traversal or literal underwater geometry: room is on dry side of dam. Versions synchronized; exact-head engine, actual traversal, appearance and FPS pending.

## 0.0.84 — Research Beacon Analysis (2026-11-28)

- 0.0.83 Android 46158204072 passed; Windows 46158204115 reached capture at observation. Added two original low-poly laboratory instruments, status display, keyboard and fixed cable runs. Five-second analysis requires chamber archive, on-foot proximity; leaving cancels and allows retry. Orange/blue/green display, localized PC/touch prompt and countdown, eighteenth journal clue and backward-compatible completion-only save. Nine additional assertions (566 expected), mandatory captures 165–166. No additional land, audio, actual second array or multiplayer. Exact-head tests, appearance and FPS pending; versions synchronized.

## 0.0.85 — Northstar Meadows (2026-11-28)

- Verified 0.0.83 Windows/Android, merged PR #151 at 42daf07e349c950999f66a3673c3bf4cf80fa22a. 0.0.84 Android 46158837684 passed; Windows 46158837620 reached capture at observation. Expanded north by 60 x 50 m (3,000 m²; total footprint 93,000 m², country 77,000 m²); continuous rolling physical terrain, winding gravel road and picnic viewpoint with table, benches, timber fence and sign. Three quality-scaled MultiMesh batches (160 grass, 48 shrubs, 24 decorative stones), save bounds and backdrop updated. Six new assertions (572 expected), mandatory captures 167–168. No new clue, NPC road, tree forest or multiplayer. Versions synchronized; exact-head tests, appearance and device FPS pending.

## 0.0.86 — Cedar Glen (2026-11-28)

- 0.0.85 Android 46159190823 passed, Windows 46159190779 still in progress at observation. Expanded west strip toward town by 60 x 50 m (3,000 m²; total footprint 96,000 m², country 80,000 m²). Added four original residential exteriors with roof variants, windows/doors, four mailboxes, parking pads, low fences, village sign, six-meter asphalt route and gravel driveways linked to Northstar Meadows. Corrected shared elevated house facade placement and excluded random backdrop trees from western playable strip. Updated save bounds/vehicle terrain ray. Five additional checks (577 expected), mandatory captures 169–170. Houses are closed exteriors, no town shortcut, NPC traffic, new clue or multiplayer. Exact-head tests and device FPS pending; versions synchronized.

## 0.0.87 — Cedar Town Link (2026-11-28)

- Verified 0.0.84, 0.0.85 and 0.0.86 Windows/Android, merged PR #154 at fc433fe4da00297d9ff8d75ee1785ca89308ed24. Added 66 m west-to-town asphalt connection at z=43: 24 m graded Cedar Glen overlay plus city road approach to southwest junction. Opened matching west/east boundary sections, retained meadow seam, added signs, moved western roadside tree positions and horizon tree batch outside playable land. Player-driven loop connection; six-node/seven-edge NPC graph unchanged. Six additional assertions (583 expected), mandatory captures 171–172. No added map area, NPC route, or story clue; end-to-end loop traversal and exact-head tests pending.

## 0.0.88 — Cedar Glen Traffic (2026-11-28)

- Verified 0.0.87 Windows 46160504174 and Android 46160504175; merged PR #155 at 6f7a0b131992f48754a495a83609395d815ec8bd. Added third ambient vehicle (t003), independent paved Cedar-to-town shuttle loop with graded route samples, rounded corners and broad turnarounds, slope-aligned vehicle visuals, original obstacle braking, weather grip and lights. Kept shared city junction reservation limited to the two original cars and city graph unchanged. Updated existing route sample test, three new assertions (586 expected), mandatory captures 173–174. No extra land or story, no full western circuit or NPC pedestrian expansion; exact-head tests and full loop traversal pending.

## 0.0.89 — Cedar Glen Residents (2026-11-28)

- 0.0.88 Android 46161234306 passed; Windows 46161234318 reached capture at observation. Added two Cedar Glen residents (p005 Casey Brooks, p006 Taylor Bennett), two separate pedestrian strips, two benches, terrain-layer collision and floor snapping. Daytime walks and nighttime return to outdoor home-side anchor, no teleports or interior simulation; existing greeting/animation and city walkers preserved. Five new assertions (591 expected), updated identity and waypoint checks, mandatory captures 175–176. No new land, clue, indoor AI, NPC persistence or multiplayer. Exact-head tests and device FPS pending; versions synchronized.

## 0.0.90 — Cedar Glen Market (2026-11-28)

- 0.0.89 Android 46161937862 passed; Windows 46161937870 reached capture at observation. 0.0.88 Windows 46161234318 still capturing. Added original 8 x 8 m walk-in corner store, six wall segments, four shelf units and 48 decorative products, counter, two lights, sign, one paved parking bay and pedestrian entrance. Added seventh NPC Jordan Ellis, stationary clerk with bilingual greeting using existing interaction; no economy, purchases, opening hours, product inventory or persistence yet. Five additional checks (596 expected), mandatory captures 177–178. Existing map area, story and city routes unchanged. Exact-head tests and device FPS pending; versions synchronized.

### 0.0.90 build repair
- Windows 0.0.88 and 0.0.89 smoke tests completed with zero failures, but visual capture used the original freed world at frame 173. Rebound late traffic/resident captures to session.world. Both initial 0.0.90 imports failed on inferred item_x type; made float explicit. Corrected exact-head builds pending. Do not merge superseded PR #156 or #157 until corrected combined PR #158 passes.

## 0.0.91 — Local Economy (2026-11-28)

- Corrected 0.0.90 Android 46163742338 passed; Windows 46163742340 reached capture at observation. Added local wallet with $100 initial cash, fixed three-item catalog (water $3, snack $5, batteries $12), bounded inventory stacks of 20, guarded purchases at Cedar Market counter, localized paused shop and pause-menu inventory, PC E/touch interaction and HUD balance. Save validates bounds and known items and restores legacy defaults when absent. Twelve additional assertions (608 expected), captures 179–180. No consumption, earning, sale, real-money payment, stock or server authority; exact-head tests pending.

## 0.0.92 — Market Delivery & Supplies (2026-11-28)

- 0.0.91 Android 46164212896 passed; Windows 46164212910 still testing at observation. Added repeatable local parcel delivery from Cedar Market to Northstar Meadows ($25 payout, one active contract, persisted completion count), drop box and localized HUD/menu/touch interaction. Inventory use grants optional 15% sprint bonus (water 20s, snack 40s) or flashlight range 25 m (batteries 90s), no hunger/thirst or mandatory depletion. Timers persist with bounded validation, old saves default safely. Twelve additional assertions (620 expected), captures 181–182. No new land, server authority, physical carried parcel, delivery vehicle requirement or other jobs. Exact-head tests pending.

## 0.0.93 — Parcel Cargo (2026-11-28)

- Verified corrected 0.0.90 and 0.0.91 Windows/Android, merged PR #159 at ebadff7b90e80baa115c952eef301e40a5335049. 0.0.92 Android 46164432822 passed, Windows 46164432870 reached captures. Added visible cardboard parcel in TPS/FPS, carrying arm pose, stopped-car rear interaction, automatic stow on entering player vehicle, explicit retrieval and delivery rejection while stored. Persisted trunk flag with legacy active contracts defaulting to carried, invalid orphan cargo rejected; localized HUD, inventory and touch prompt. Eleven additional assertions (631 expected), captures 183–184. No separate rigid body, opening trunk animation, multiple parcels or other vehicles. Exact-head tests and visual fit pending.

## 0.0.94 — Delivery Destinations (2026-11-28)

- 0.0.92 Windows and Android completed successfully. 0.0.93 Android 46165385276 passed; Windows 46165385263 still testing at observation. Added two selectable delivery destinations: Old Waterworks ($45) and Valley Forest Cabin ($60), retaining Northstar Meadows ($25), two drop boxes, localized selection menu, relative eight-direction HUD arrow and straight-line distance from player/car. Destination-specific reward and proximity validation, save compatibility default to meadows, unknown destination rejected. Nine additional assertions (640 expected), captures 185–186. No new land, full road routing, minimap or new job category. Exact-head tests pending.

## 0.0.95 — Delivery Cancellation (2026-11-28)

- Verified 0.0.94 Android 46165664624 and Windows 46165664631 completed successfully; PR #162 is merged. Added pause-menu Inventory > Abandon delivery with explicit localized confirmation, PC Escape/Android Back returns to inventory without changes. Confirming clears active destination and carried/trunk cargo without payout, fee, or completion credit; next job remains available at market. No new save schema fields, land, job types or multiplayer. Nine additional smoke assertions (649 expected); existing 186 render requirements unchanged. Windows/Android versions synchronized. Exact-head tests and physical-device behavior pending.

## 0.0.96 — Alder Farm Work (2026-11-28)

- Added a repeatable $40 farm inspection shift: start at a physical board, visit three marked checkpoints in order and return to the board. On-foot PC/touch interaction, localized HUD target distance and inventory progress, confirmed abandonment without payout. Delivery and farm jobs are mutually exclusive. Persisted bounded shift progress and completion count, older saves default to idle. Thirteen additional checks (662 expected) and mandatory capture 187. No new land, crop harvesting simulation, wages per hour or multiplayer. Versions synchronized; exact-head tests and physical-device behavior pending. Branch depends on unmerged 0.0.95; do not merge until both are validated.

## 0.0.97 — Pineway Fuel Service (2026-11-28)

- 0.0.95 Android 46174843063 and 0.0.96 Android 46174970644 succeeded; both Windows runs still active at observation. Added percentage fuel for the player car (0.012 percentage points per horizontal metre actually travelled while occupied), low-fuel HUD, and emergency speed of 2.2 m/s at zero to avoid stranding. Marked two fuel bays; stopped drivers can open localized fuel menu via E/touch, purchase up to 25% or a full tank at $0.40 per percentage point rounded up, resume or exit the car. Guarded purchases, persisted car fuel (old saves default to full). Fourteen added assertions (676 expected), mandatory capture 188. No real fuel units, engine idling consumption, NPC fuel, refueling animation, multiplayer or new land. Provisional arcade balance; exact-head tests and physical-device behavior pending. Depends on unmerged 0.0.96.

## 0.0.98 — Vehicle Condition & Repair (2026-11-28)

- Android 0.0.95–0.0.97 exports passed; Windows 0.0.95 and 0.0.96 reached captures, 0.0.97 testing at observation. Added player-car condition (0–100), speed-dependent collision damage above 3 m/s, speed reduction below 50% condition, emergency mobility at 0%, subtle paint darkening and localized HUD. Pineway service menu offers full repair at $0.60 per missing percentage point rounded up, guarded by stopped vehicle proximity, menu and wallet. Condition persists; old saves default to 100. Eleven new assertions (687 expected), mandatory capture 189. No mesh deformation, broken parts, NPC damage, insurance, new land or multiplayer. Arcade values provisional. Exact-head tests and physical-device behavior pending; depends on unmerged 0.0.97.

## 0.0.99 — Vehicle Variants (2026-11-28)

- Android 0.0.95–0.0.98 exports passed; Windows runs still active at observation. Added three selectable player-car chassis variants: Classic (54 km/h), Sprint (68.4 km/h, higher acceleration and fuel use, reduced loose-surface grip), Trail (46.8 km/h, improved loose-surface grip). Shared original collision and cabin, distinct colors, sport stripes and trail rack/trim. Free selection from a separate Pineway Service submenu retains fuel, condition, cash and cargo; profile is persisted and older saves default to Classic. Twelve added assertions (699 expected), mandatory captures 190–192. No independent parked vehicles, vehicle ownership, purchases, distinct body meshes or multiplayer. Provisional handling values, exact-head and physical-device tests pending; depends on unmerged 0.0.98.

## 0.1.0 — Owned Vehicle Fleet (2026-11-28)

- 0.0.97 Windows and Android verified and merged; 0.0.98/0.0.99 Android exports succeeded, Windows pending at start. Three independent owned cars, starter plus sport and trail at Pineway, nearest eligible car selection using existing E/touch interaction and cameras. Separate fuel, condition, profile, position and lights. Retain active-car reference for existing input, HUD, service and cargo. A parcel in the active trunk blocks switching until retrieved. Fleet save includes active ID and two parked snapshots, validates each car and rejects overlapping saved hulls; legacy saves default additional cars to Pineway (legacy positions overlapping new bays may require relocation). Graphics quality and weather applied to all three. Thirteen new assertions (712 expected), capture 193. All cars free and owned initially; no buying, theft, NPC-car entry, independent cargo slots or multiplayer yet. Shared body mesh; physical device performance and exact-head CI pending. Depends on 0.0.99.

## 0.1.1 — Pineway Auto Sales (2026-11-28)

- 0.0.98 Windows/Android verified and merged; 0.0.99 and 0.1.0 Android passed and Windows pending at start. New worlds own the starter only; Sprint $180 and Trail $240 are displayed at Pineway and locked until purchased on foot at the physical sales board. Purchases require funds, proximity and dealership menu, unlock vehicle plus corresponding tuning profile, cannot double-charge. Ownership saved with strict keys and booleans; old fleet saves grandfather all three, earlier single-car saves only starter. Localized menu and HUD, 11 additional assertions (723 expected), required capture 194. All prices provisional; no resale, financing, theft, online ownership, distinct car bodies or performance measurements yet. Exact-head tests pending; depends on 0.1.0.

## 0.1.2 — Vehicle Crime Foundation (2026-11-28)

- 0.0.99 both platforms verified and merged; 0.1.0/0.1.1 Android passed, Windows pending at start. Explicit confirmation to take unowned Pineway sale car, without granting ownership or spending cash. Wanted level 1–3, 45 seconds per level; cooldown pauses when driving stolen car and resumes after exit. Stolen flags and wanted state persist and validate; legitimate purchase clears stolen flag but not current wanted level. Stolen cars cannot use service, delivery trunk or be taken during active jobs. Localized HUD/menu, 12 new assertions (735 expected), mandatory captures 195–196. No police AI, arrest, fines, NPC-car theft, witnesses or multiplayer yet. Arcade timings provisional; exact-head tests pending. Depends on 0.1.1.

## 0.1.3 — Pineway Police (2026-11-28)

- 0.1.1 and 0.1.2 Android exports passed, Windows pending at start. Added a separate collision-bearing police NPC with navy/white livery, alternating emissive red/blue roof bar, generated spatial looping siren. Dispatch only on wanted status within the Pineway main-road coverage; chooses clear spawn away from target, follows a closed 200 m two-lane route using traffic obstacle handling and projected target with variable speed, retires at wanted clear. Localized HUD response. Ten new assertions (745 expected), mandatory captures 197–198. Prototype route-based response only: no open-world pathfinding, arrests, police stations, off-road or multi-unit pursuit; tight turnaround geometry and device audio/performance need verification. Police state transient and reconstructed from wanted state. Exact-head tests pending; depends on 0.1.2.

## 0.1.4 — Police Surrender (2026-11-28)

- Added explicit voluntary surrender near a stopped police unit (10 m, line of sight, player car stopped). Confirmation quotes $50 per wanted level capped at wallet; safe vehicle exit required; accepted surrender clears wanted, retires unit, revokes stolen access and returns stolen cars to original sales bays only when clear, otherwise locks them in place. Owned cars and active legitimate cargo preserved; no imprisonment, debt, automatic arrest or officer animation. Localized UI, 12 additional assertions (757 expected), mandatory capture 199. Transient police state reset on load. Exact-head tests pending; depends on 0.1.3. Physical device behavior not verified.

## 0.1.5 — Police Pursuit and Search (2026-11-28)

- Police differentiates pursuit and search using 32 m range and world geometry ray, retains last seen position, searches it then slow road sweep, reacquires visible target; wanted cooldown suspended during contact. A stopped suspect within 8 m of stopped visible police has four-second automatic detention countdown; movement/lost contact interrupts; automatic resolution reuses safe exit and bounded fine/confiscation, resets transient progress on load. Localized HUD, nine added assertions (766 expected), mandatory captures 200–201. Still single patrol constrained to Pineway road; no global pathfinding, multiple officers, animated arrest or device performance verification. Exact-head tests pending; depends on 0.1.4.

## 0.1.6 — Police Districts (2026-11-28)

- 0.1.1 and 0.1.2 exact-head Windows/Android verified and merged. Added compact exterior Pineway police outpost and second independent city police unit using existing eastern city lane loop; separate dispatch points and coverage, reinforcement in shared boundary at wanted 2+, aggregate contact and nearest valid detention unit, all patrols retire on arrest/clear/load. HUD shows responding count. Six new assertions (772 expected), required captures 202–203. Station exterior only; no interior, foot patrol, continuous cross-district routes, global pathfinding or multiplayer. Station placement and mobile performance provisional; exact-head CI pending, depends on 0.1.5.

## 0.1.7 — Foot Officers (2026-11-28)

- One independent lightweight officer per patrol, navy uniform/cap/badge and procedural walking animation. Safe side-of-car deployment after stopped patrol sees nearby on-foot target, geometry visibility, last-known position search, collision-aware local movement, return to patrol when suspect drives or leaves range, common surrender/detention and wanted contact, cleanup on retirement/load. Eight new assertions (780 expected) and mandatory capture 204. No navmesh/path planning around obstacles, combat, door-opening or boarding animation; car remains parked while officer is out. Police tuning and device performance provisional. 0.1.5 both platform runs passed at start but merge waits on earlier 0.1.3/0.1.4 exact-head checks. 0.1.6 Android passed, Windows pending. Exact-head tests pending; depends on 0.1.6.

## 0.1.8 — Shared NPC Local Navigation (2026-11-28)

- 0.1.4 and 0.1.5 Windows/Android verified and merged. Shared local pedestrian/officer navigation: shape motion check, walkable ground ray, alternate headings, 0.16 s cached steering, short side commitment, stuck-side retry, reset on pauses/deploy/return. Eight new assertions (788 expected) including physical obstacle traversal; capture 205 is a temporary QA obstacle fixture, not a new map object. Existing routes and greetings retained; no global navmesh, no guarantee of navigating mazes or large buildings, mobile performance unmeasured. Exact-head tests pending; depends on 0.1.7.

## 0.1.9 — Living Population (2026-11-28)

- Six additional named urban civilians on outer street sidewalks: gardener, student, postal worker, resident, jogger and technician. Individual clothing, skin/hair colors, pace, caps/backpacks, role greetings and daytime/home-area schedules. Existing seven NPC identities and order retained, total 13 civilian plus 2 police. Ground probe includes ordinary static terrain mask alongside terrain layer (5 rather than 4). Six additional assertions (794 expected), required captures 206–207. Home means outdoor waypoint, no interior schedule or full daily simulation. Device performance and collision avoidance still need physical testing. Exact-head tests pending; depends on 0.1.8.

## 0.2.0 — NPC Animation Detail and Navigation Corrections (2026-11-28)

- 0.1.8 Windows smoke failed five walking/navigation assertions (ordinary floor omitted from ray mask, plus obstacle fixture placed over terrain layer not included in city civilian collision mask). 0.1.9 already adds ordinary static ground mask; 0.2.0 additionally raises motion probe 6 cm, moves QA fixture onto flat ground at z=110–118 instead of Southwood, retains real obstacle traversal assertions. Civilian pose updates now full rate nearby, ~12 Hz medium, ~4 Hz far; thresholds per graphics quality, recalculated every 0.25 s from player or active car. Physics, collision, schedules, greetings and police remain full-rate; no NPC teleport/culling. Six additional checks (800 expected), 207 required captures unchanged. Actual FPS benefit and navigation fixes not verified until exact-head CI and device tests. 0.1.8 failed; do not merge it unchanged; 0.1.9/0.2.0 include fixes and may supersede it only after successful validation.

## Android build infrastructure — persistent development signing (2026-11-28)

- Added explicit manual main-only signing mode using a private PKCS12 keystore from protected repository secrets, certificate fingerprint pinning, separate stable-dev artifact and signing metadata. Automatic PR exports continue using temporary keys; no private key committed or generated for public distribution. Owner must provision secrets and fingerprint; persistent-signing execution and physical upgrade/save preservation remain unverified. Existing temporary builds require a one-time migration with save backup. No gameplay version bump; based on 0.2.0 candidate, pending its Windows verification.

## 0.2.1 — Portable Save Transfer (2026-11-28)

- Title/pause save transfer menu, copy last valid local save as portable RYU-SAVE-1 text with SHA-256 integrity and Base64 payload, paste/import from title only, explicit replacement confirmation, size/schema/physics position checks before atomic replacement; previous valid primary retained as backup, no live-world mutation until Continue. Czech strings, 13 new assertions (813 expected), mandatory capture 208. Code is not encrypted or authenticated, intended solely for offline personal worlds; no cloud sync or native Android file picker. Copy to private external text file before uninstalling. Existing older APK cannot export via this menu; first migration still requires backup by other means. Device clipboard/upgrade behavior not verified. Depends on 0.2.0 and signing infrastructure; exact-head CI pending.

## 0.2.2 — Pineway Service Shop (2026-11-28)

- Replaced solid service building with accessible 15×8 m shell, narrow pedestrian entrance, collision-bearing walls/roof/counter/shelves, retail products, coffee machine and two unshadowed interior lights. Preserved exterior footprint, pumps, fuel and vehicle services. Separate on-foot counter UI sells shared supplies; $4 coffee activates existing 20-second sprint bonus, cannot stack while any sprint bonus is active. No new save schema, delivery contracts remain exclusive to Cedar Market. Czech localization, ten new smoke assertions (823 expected), required captures 209–210. No clerk yet, no extra simulation or world area expansion; procedural interior and phone performance unverified. Depends on 0.2.1; prior Windows tests still running at start. Do not merge until exact-head CI validates.

## 0.2.3 — Pineway Workshop (2026-11-28)

- Added stationary service clerk Cameron Blake, separate greeting, total 14 civilians + 2 police. Added accessible 10×9 m garage near service shop with open bay, tools, lighting and collision-bearing shell. Stopped owned vehicles may purchase one of five paint options for $25; each car retains its own paint in local save, legacy defaults factory, invalid values rejected. Existing repairs/fuel remain at service pumps; no mechanic NPC or performance tuning. Ten new assertions (833 expected), required captures 211–212. Geometry, save and device behavior pending exact-head validation; earlier Windows runs still pending. No new land area.

## 0.2.4 — Vehicle Tuning (2026-11-28)

- 0.2.0 exact-head Windows and Android passed and merged. 0.2.2/0.2.3 Windows failed one outdated surface assertion: new shop interior concrete replaced asphalt at (21,80). Retain asphalt test at nearby forecourt (18,80), add concrete interior assertion. No weakening of actual surface checks. Workshop tuning submenu: $90 engine upgrade (+12% top speed, +20% acceleration, +15% fuel use), $35 cosmetic sport rims with visible spokes, $45 trail wheels (+15% off-road grip before clamp, -4% paved grip), $15 factory wheels. Per-car fields in save, legacy defaults, reject invalid values; existing condition/fuel and cargo retained. Ten new assertions (843 expected), capture 213. No wheel geometry collision changes, no engine removal, no device testing yet. Exact-head tests pending; supersedes failed intermediate heads only after validation.

## 0.2.5 — Workshop Mechanic and Body Customization (2026-11-28)

- 0.2.1 and signing infrastructure passed both standard CI workflows and merged; persistent signing credentials still not provisioned. Logan Miller workshop mechanic at side of bay, independent greeting; 15 civilians + 2 police. Optional spoiler ($30), front bumper ($40), side skirts ($25) via workshop body submenu; free removal without refund, reinstallation paid. Independent per-car visual nodes, saved Boolean flags with legacy defaults and strict validation. Cosmetic only; no collider or performance changes. Eleven new assertions (854 expected), mandatory captures 214–215. Prior 0.2.4 Android passed, Windows pending at start; exact-head checks and physical-device tests outstanding. No new land area.

## 0.2.6 — Workshop Refinement (2026-11-28)

- 0.2.5 exact-head Windows run 46180820212 and Android run 46180820259 succeeded and PR #189 merged. The tuning menu now offers free restoration of the factory engine with no refund; reinstalls cost the existing $90. Speed, acceleration and fuel consumption return to the original profile, while wheels, paint and other car state remain intact. Restoration requires a stopped owned car in the workshop tuning menu. Selected paint and wheels display a localized selected marker instead of a purchase price. Five new assertions (859 expected total), existing 215 mandatory captures retained. No save schema changes or extra simulation. New exact-head CI and physical device testing pending.

## 0.2.7 — Workshop Repairs and Paint Shop (2026-11-28)

- 0.2.6 Android export passed (46182976894); Windows 46182976915 pending at start. Workshop now shows car condition, fuel and wallet, provides direct full repairs at the existing service rate ($0.60 per missing condition point, rounded up), and moves the five paint choices into a dedicated localized submenu. Repair requires authorized stopped owned vehicle in workshop or existing fuel service bay; insufficient funds and duplicate charges are rejected, fuel and customization retained. Seven new assertions (866 expected), mandatory captures 216–217 of workshop and paint menus. No additional save fields or simulation chores. Exact-head tests and physical phone UI remain unverified; depends on 0.2.6.

## 0.2.8 — Sport Brakes (2026-11-28)

- 0.2.7 Android export succeeded (46183666710); Windows 46183666645 and predecessor 0.2.6 Windows 46182976915 pending at start. Adds optional $65 sport brakes to workshop tuning, increasing service-brake deceleration by 20% within the existing arcade grip calculation. Handbrake, reverse braking, engine performance and fuel use unchanged. Factory brakes can be restored free without refund. Per-vehicle save flag is backward-compatible and strictly validated. Nine additional smoke assertions (875 expected), including an actual dry-road stopping-distance comparison at 36 km/h; mandatory capture 218 of tuning menu. Exact-head tests and physical device testing pending; depends on 0.2.7. No new brake geometry or maintenance simulation.

### 0.2.8 — CI regression correction (2026-11-28)

- 0.2.6 Windows 46182976915 and Android 46182976894 succeeded; PR #193 merged at a69bd512c6e11e485756daed9a8fdc9638f5dbe9. Windows 0.2.7 (46183666645) and 0.2.8 (46183941222) both reported zero smoke failures, then failed required visual capture with `Workshop menu capture could not open`. Android exports 46183666710 and 46183941169 succeeded. Root cause inferred from capture sequence: prior crime scene leaves active car as unowned sport, so legitimate workshop guard rejects it. Corrected capture fixture selects owned starter before workshop exterior and menu frames, clears wanted state, and reports guard inputs if opening fails again. No production authorization changes, skipped checks or weakened capture requirements. Corrected exact-head CI pending; do not merge failed 0.2.7 independently, allow verified 0.2.8 to supersede it. Physical-device testing still pending.

## 0.2.9 — Vehicle Resale (2026-11-28)

- Corrected 0.2.8 Android export passed (46185695814); Windows 46185695858 pending at start. Pineway Auto Sales accepts owned Sprint and Trail returned within 0.75 m of their original sales bay, stationary and empty. On-foot dealer confirmation binds the selected car, rejects wanted players, active jobs, duplicate sale and cash overflow; starter is never sellable. Payout 30–60% of original price according to condition. Sold vehicle retains position, fuel, condition and modifications for eventual repurchase; ownership and wallet persist with existing schema, active pointer falls back to starter if necessary. Ten additional smoke assertions and mandatory capture 219. Prior 0.2.8 log contained 876 PASS lines; 886 expected for this head. Pricing provisional; exact-head CI and device tests pending. Depends on corrected 0.2.8.

## 0.3.0 — My Vehicles and Vehicle Locator (2026-11-28)

- 0.2.9 Android export succeeded (46186052057); corrected 0.2.8 and 0.2.9 Windows builds still running at observation. Inventory now opens a localized My Vehicles screen listing owned cars, fuel, condition, driving/parked/tracked status and relative direction/distance. Select a parked owned vehicle to resume gameplay with a live HUD direction arrow; clear manually, on entry, sale or successful save load. No tracking of unowned vehicles, teleporting, road routing or additional save data. Shared existing delivery arrow calculation retains original behavior. Ten extra assertions (896 expected), mandatory captures 220–221. UI layout on physical phone and exact-head CI pending; depends on 0.2.9.

## 0.3.1 — Public Destination Navigation (2026-11-28)

- Corrected 0.2.8 Windows 46185695858 and Android 46185695814 passed; PR #195 merged at 94381102dbdfcdaeaf799e3a0ef9a3190d404e0a. 0.3.0 Android 46186237830 passed; 0.2.9 and 0.3.0 Windows pending at start. Inventory offers five public destinations (fuel, dealer, workshop, farm, Cedar Glen market parking). Localized direct bearing/distance uses same helper as deliveries and car tracking, mutually exclusive with manual vehicle marker; independent job hints remain. No spoiler locations, teleportation, road routing or schema change. Clear manually or on load. Ten added smoke assertions (906 expected) and mandatory captures 222–223. Exact-head tests and physical phone usability pending; depends on 0.3.0.

## 0.3.2 — Dedicated Navigation HUD (2026-11-28)

- 0.2.9 Windows 46186052147 / Android 46186052057 and 0.3.0 Windows 46186237881 / Android 46186237830 passed and PRs #196/#197 merged. 0.3.1 Android 46186968754 passed; Windows pending at start. Manual car/place navigation now has a separate translucent bottom-centred panel, hidden when no manual target, scaled to viewport and shifted above mobile action buttons. Panel and label ignore mouse input; delivery and farm HUD unchanged. Three added assertions (909 expected), updated existing HUD assertions, mandatory simulated mobile capture 224. No road routing or actual physical-device validation yet. Depends on 0.3.1.

## 0.3.3 — Nearby World Waypoints (2026-11-28)

- 0.3.2 Android export 46187630013 succeeded; Windows 46187630019 and 0.3.1 Windows 46186968555 pending at start. Adds one camera-facing world-space destination marker above tracked car or public place within 65 m horizontal distance, respecting geometry occlusion and hidden during menus. HUD retains long-range bearing. No story spoilers, navigation route changes, or extra saved data. Six additional assertions (915 expected) including real marker position, occlusion mode, distance and vehicle following; mandatory capture 225. Exact-head tests and physical phone readability pending; depends on 0.3.2.

## 0.3.4 — Public Area Map (2026-11-28)

- 0.3.1 Windows 46186968555 and Android 46186968754 passed; PR #198 merged at ca308f0455b01ab2f47f3c29c7ae4c517d9fa868. 0.3.3 Android 46187886078 passed; Windows 0.3.2 and 0.3.3 pending at start. Adds a north-up schematic map of public town area (x -140..80, z -49..145) with actual authored asphalt/surface geometry, Cedar Glen approach, five numbered public destinations, selected destination color, and current player or driven car heading. Outside-area message instead of misleading clamped position. Menu-only map, not minimap, road router, or complete world atlas. Three additional smoke assertions (918 expected) and mandatory frame 226. Physical phone layout and exact-head CI pending; depends on 0.3.3.

## 0.3.5 — Interactive Public Map (2026-11-28)

- 0.3.2 Windows 46187630019 and Android 46187630013 passed; PR #199 merged at ecb8448641a8f94058758db6b5c6577eb9a804f0. 0.3.4 Android 46188131400 succeeded; 0.3.3/0.3.4 Windows pending at start. Numbered map markers accept mouse and touch selection with nearest marker hit-testing, outside clicks ignored; selection updates existing manual navigation, highlights marker and displays bearing/distance. Start navigation resumes play, back retains selection. Compact map height reserves menu space. Five added smoke assertions (923 expected), mandatory frame 227. No arbitrary waypoint or road routing yet; actual touch/device layout and exact-head CI pending. Depends on 0.3.4.

## 0.3.6 — Custom Map Waypoints (2026-11-28)

- 0.3.3, 0.3.4 and 0.3.5 passed both Windows and Android CI; PRs #200–202 merged into main, latest verified main 2c075417633db659e1ce14c6966969f8fde5a0f2. Tapping/clicking empty public map area converts local coordinates to world X/Z and places amber diamond marker. Named marker hit-test remains higher priority; invalid/nonfinite/out-of-bounds inputs rejected. Custom waypoint uses existing horizontal HUD bearing/distance, can be replaced by named destination or vehicle, cleared from navigation menu, and resets on load. No guessed terrain elevation or world-space marker for arbitrary points; no route finding, no save-schema change. Seven added smoke assertions (930 expected), two mandatory captures 228–229. Exact-head CI and device tests pending.

## 0.3.7 — Live Minimap (2026-11-28)

- 0.3.6 Android 46190349754 succeeded; Windows 46190349751 pending at start. Adds a north-up local map centered on player or driven car, covering 90 x 90 world metres, using cached/clipped existing road surface geometry. Public locations and selected vehicle/place/custom target drawn; distant selected target clamped to map edge. Refresh at 10 Hz with no additional 3D viewport. Top-right HUD layout reserves room for mobile menu and avoids mouse/touch capture. Toggle in Navigation; default on, session-only. Automatically hidden outside public-map bounds, with long-range arrow retained. Six new smoke assertions (936 expected) and mandatory simulated mobile frame 230. Physical phone performance and readability not yet measured; exact-head CI pending. Depends on 0.3.6.

## 0.3.8 — Public Road Routing (2026-11-28)

- Separate weighted routing graph uses existing city junctions, north/south approaches, west link and Cedar Glen connection. Dijkstra with projected segment endpoints and 5 m maximum snapping distance. Named public places route to explicit nearby road approaches; custom targets and vehicles route only near a mapped road. Blue road-only line on map and minimap; direct arrow remains for final approach and unsupported areas. No turn-by-turn guidance, traffic-aware routing or global terrain routing. Four new smoke checks (940 expected) and mandatory frames 231–232. Exact-head tests and physical phone performance pending; depends on 0.3.7.

## 0.3.9 — Driving Route Guidance (2026-11-28)

- 0.3.8 Android export 46190827074 succeeded; Windows 0.3.6–0.3.8 pending at start. Adds next-turn guidance (left/right/straight/route reversal), distance to maneuver and remaining mapped road length while driving. Consecutive duplicate route points ignored, turns below 30 degrees treated as straight. Direct destination arrow remains; road hint suppressed for absent routes or final 4 m of mapped approach. Shared route cache avoids duplicate graph searches for identical endpoints. Maneuvers refer to route direction, not actual vehicle heading; no lane or traffic-aware guidance. Five additional smoke assertions (945 expected), mandatory frame 233. Exact-head tests and physical phone readability pending; depends on 0.3.8.

## 0.4.0 — Heading-aware Navigation (2026-11-28)

- 0.3.6 and 0.3.7 passed both Windows and Android CI; PRs #203/#204 merged, main db711cc5920b000e49d142bbb71f04c428478c0c. 0.3.9 Android 46191297995 succeeded; Windows 0.3.8/0.3.9 pending at start. GPS now compares vehicle global heading with the first 8 m of mapped route. Requests immediate U-turn when normalized dot product is below -0.75, ignores lateral heading and short/degenerate routes, keeps ordinary next-turn instructions otherwise. Immediate instruction omits misleading 0 m. Five new assertions (950 expected) and mandatory frame 234. This checks vehicle facing, not reverse gear or safe/legal U-turn locations. Exact-head tests and physical phone readability pending; depends on 0.3.9.

## 0.4.1 — Destination Arrival (2026-11-28)

- 0.3.8 Windows 46190827108 and Android 46190827074 passed; PR #205 merged at a924e3b212374594c48ffc063144097e56e517ea. 0.4.0 Android 46191669358 succeeded; Windows 0.3.9/0.4.0 pending at start. Named destinations and custom waypoints now finish after one second within 3 m horizontal radius; named places also require matching elevation within 2 m, cars must be moving no faster than 2 m/s. Three-second localized arrival notice replaces route and marker; new selection or save load clears transient notice. Vehicle tracking remains active until entering the car, work objectives unaffected. Nine additional smoke assertions (959 expected) and mandatory frame 235. Thresholds provisional; device testing and exact-head CI pending. Depends on 0.4.0.

## 0.4.2 — Work Overview (2026-11-28)

- 0.3.9 Windows 46191297938 and Android 46191297995 passed; PR #206 merged at 6aec3901c972dc1973442275265d8b91b4df82a5. Android 0.4.0 and 0.4.1 succeeded; corresponding Windows runs pending at start. Inventory now offers a localized work overview with completed delivery and farm shift counters, wallet, active task progress, expected reward and parcel location/direction where relevant. Idle overview points to the existing employers. Read-only display using existing economy state, no reward or save-schema changes. Four new smoke assertions (963 expected), mandatory frame 236. No historical lifetime earnings figure, since delivery reward breakdown is not stored. Exact-head tests and physical phone layout pending; depends on 0.4.1.

## 0.4.3 — Recorded Work Earnings (2026-11-28)

- 0.4.0 Windows 46191669355 and Android 46191669358 passed; PR #207 merged at 692037a2c56e00b67c3b37fae533da451684d402. Android 0.4.1/0.4.2 succeeded; Windows pending at start. Successful deliveries now increment recorded earnings and recorded count exactly at payment, persisted in backward-compatible optional save fields. Legacy completed jobs retain their count but unknown earnings are not fabricated; overview explicitly reports recorded/total count when incomplete. Farm earnings derived from completed shifts and fixed $40 reward. Save validation checks paired fields, integer bounds and reward multiples; cancellation and wallet unchanged. Eight new smoke checks (971 expected), required capture 237. Exact-head tests and mobile layout pending; depends on 0.4.2.

## 0.4.4 — Public Supply Deliveries (2026-11-28)

- 0.4.1 and 0.4.2 passed Windows and Android CI; PRs #208/#209 merged, verified main b394ff8b705afbee30f3755f875bee22d674e66e. Android 0.4.3 run 46193365902 succeeded; Windows pending at start. Adds two contracts to Cedar Glen Market: Alder Farm ($40) and Pineway Rest Area ($35), with physical parcel drop boxes at separate public locations, existing parcel/trunk flow, reward ledger, and save validation. Five total destinations. Seven new smoke assertions (978 expected, including looped checks) and mandatory frame 238. Rewards provisional; no new job type or multiplayer economy yet. Exact-head tests and device playtesting pending; depends on 0.4.3.

## 0.4.5 — Rest Area Cleanup (2026-11-28)

- 0.4.3 Windows 46193365908 and Android 46193365902 passed; PR #210 merged at 74ced8003832a6aabb02d541dfe9de98428616b7. Android 0.4.4 passed, Windows pending at start. New repeatable Pineway Rest Area cleanup shift: start at board, collect three visible litter props in any order, return to board for $30. Collected props hide, progress persists in optional save fields, incompatible concurrent jobs rejected, cancellation requires confirmation and pays nothing. Work overview shows completion count and earnings; keyboard and touch interaction. Ten new smoke checks (988 expected), mandatory frame 239. Reward and simple litter visuals provisional; exact-head CI and actual device playtesting pending. Depends on 0.4.4.

## 0.4.6 — Taxi Prototype (2026-11-28)

- 0.4.4 and 0.4.5 passed Windows and Android CI; PRs #211/#212 merged, verified main c9908a247224a08cc90194719f8730defa517365. Adds repeatable $55 passenger trip accepted in work overview, pickup at Pineway Rest Area and dropoff at western paved turnaround. Two-stage job requires owned stopped vehicle at correct location and no wanted level; dedicated simple passenger model waits and follows rear seat after boarding. Direct direction/distance HUD, localized desktop/touch action, cancellation confirmation, completion counter and optional save fields. Other jobs excluded and switching cars with onboard passenger blocked. Nine smoke checks (997 expected), required captures 240–241. Single fixed route, no animated boarding, no GPS road-route integration or dynamic passenger AI yet. Exact-head tests and device playtesting pending.

## 0.4.7 — Taxi Route Selection (2026-11-28)

- 0.4.6 Android 46197938869 succeeded; Windows 46197938867 pending at start. Three selectable fixed taxi contracts: Pineway Rest Area to West turnaround ($55), West turnaround to Pineway Service ($35), Pineway Service to Pineway Rest Area ($25). Dedicated route selection menu, route-dependent waiting position and destination, localized place names and dynamic fare. Actual cumulative taxi earnings and selected route persist; legacy fixed-fare trips migrate exactly at $55 per completed trip. Save validates known route and bounded earnings. Seven additional smoke checks (1004 expected), required capture 242. Fares and pickup placements provisional, same passenger model; no dynamic demand or animated boarding. Exact-head tests and physical phone testing pending. Depends on 0.4.6.

## 0.4.8 — Taxi GPS and Passenger Variants (2026-11-28)

- Android 0.4.6 and 0.4.7 succeeded; Windows both pending at start. Taxi stage automatically supplies fallback GPS target, HUD guidance, 3D marker, minimap and T pin on public map. Route uses mapped main-road approaches for rest/service and western turnaround directly, never invents forecourt paths. Manual place, vehicle or custom navigation takes precedence; clearing manual target restores taxi guidance. Three route-specific passenger clothing/skin palettes reuse existing meshes/material cache, updated only on route change. Five additional smoke checks (1009 expected) and mandatory frame 243. No new body meshes, animation or full-world routing; exact-head CI and device testing pending. Depends on 0.4.7.

## 0.4.9 — Taxi Boarding Transitions (2026-11-28)

- Android 0.4.6–0.4.8 succeeded; Windows runs were pending at start. Adds a 1.4-second, two-phase procedural passenger transition between waiting point, car side and seat, and reverse transition at dropoff. Existing job state and payout commit once at interaction; transition is visual only, repeat interaction blocked while active. Vehicle movement, turning or exiting ends the transition safely; load, cancellation and new taxi acceptance reset transient animation. Four additional smoke checks (1013 expected) and mandatory captures 244–245. No skeletal walk cycle, opening doors or collision-aware passenger pathfinding yet. Exact-head tests and physical device testing pending; depends on 0.4.8.

## 0.5.0 — Taxi Ride Ratings (2026-11-28)

- 0.4.6 Windows 46197938867 and Android 46197938869 passed; PR #213 merged at a5c7d5e76e616e85664138c46203ecb3971a08a3. Android 0.4.7/0.4.8 passed, Windows pending at start. Taxi now samples accumulated vehicle condition loss after boarding, assigns 1–5 stars, and awards $10 for an undamaged rated trip if wallet capacity permits. Repairs do not erase accumulated damage. Earnings include actual bonus; average rating and potential bonus appear in work overview. New optional save fields preserve rating state; previously unrated trips remain unrated, legacy fares retain their original migration. Four additional smoke checks (1017 expected), required capture 246. Rating thresholds and bonus provisional; not a measure of braking, speeding or passenger comfort. Exact-head tests and device playtesting pending. Depends on 0.4.9.

## 0.5.1 — Contextual Civilian Dialogue (2026-11-28)

- Android 0.4.7–0.4.9 exports passed; corresponding Windows runs and both 0.5.0 runs were pending at start. Civilian conversations now rotate through occupation-specific, rain-aware and time-of-day remarks after the initial greeting. Thirteen new localized lines; initial bilingual greeting is displayed only in the selected language. Existing proximity, visibility and greeting cooldown retained. Four additional smoke checks (1021 expected), required capture 247. Dialogue is deterministic and session-local, not a branching conversation or persistent relationship system. Exact-head tests and device playtesting pending; depends on 0.5.0.

### 0.5.1 — Bilingual greeting regression (2026-11-29 local / 2026-11-28 UTC)

- Exact-head Windows run 46199048801 reported one smoke failure, "Player can greet clerk across counter"; Android 46199048798 passed. The fixture had selected Czech in graphics settings but still expected an English substring. Corrected the test to check the full Czech greeting, reset only the clerk greeting fixture, and check the full English greeting separately before restoring Czech. Production dialogue and proximity/cooldown behavior unchanged. One additional assertion (1022 expected); all 247 mandatory captures retained. New exact-head CI pending; no physical device validation. Predecessors #214–#217 now have successful Windows and Android runs. Next: verify corrected #218 Windows and Android results, inspect any further failure, reconcile verified predecessor merges and then merge #218 only if both pass.

## 0.5.2 — NPC Dialogue Subtitles (2026-11-29 local / 2026-11-28 UTC)

- Corrected 0.5.1 Windows 46199875154 and Android 46199875150 passed; PR #218 merged at 902949d579226357734121fefe67fa9b31637978. NPC speech now has a dedicated centered, wrapped subtitle panel with speaker name, separated from general HUD notices, above navigation and touch buttons. Existing localization, proximity and cooldown retained. Subtitle hidden when expired, driving or HUD hidden; successful save load clears transient dialogue. Three additional smoke assertions (1025 expected), including five viewport layouts and input pass-through. Existing 247 required captures retained; frame 247 now requires subtitle visibility. No new save fields. Exact-head CI and actual physical-phone readability pending. Next: verify both builds and frame 247, fix any failure; then consider NPC interaction variety.

## 0.5.3 — NPC Local Tips (2026-11-29 local / 2026-11-28 UTC)

- 0.5.2 Windows 46200935368 and Android 46200935400 passed; PR #220 merged at daf0b9121bb819f7fb256bce006b8aa72ffd4f91. Repeat conversation now rotates through occupation, weather, time and a role-specific tip pointing to an existing service or job (workshop, deliveries, fuel, farm inspection, cleanup or taxi). Six bilingual tip strings; first greeting, cooldown and navigation unchanged. Three new smoke assertions (1028 expected) and mandatory frame 248. Tips are informational only, not a quest system; no save fields added. Exact-head tests and physical phone testing pending. Next: verify both workflows and frame 248; fix any regression before merging, then evaluate more useful NPC interactions or selectively port older racing work.

## 0.5.4 — NPC Directions (2026-11-29 local / 2026-11-28 UTC)

- 0.5.3 Windows 46202176491 and Android 46202176439 passed; PR #221 merged at 59384a0a6a9948467adb54d3656a1019cc0782b0. Four mapped local-tip destinations (workshop, market, fuel, farm) now provide a direct bearing and distance at the moment of conversation and highlight the latest actionable recommendation in the existing navigation menu. Selecting the ordinary destination button is still required to activate GPS; existing vehicle/route/custom tracking is never overwritten by talking. Cleanup and taxi tips stay informational because no single mapped target is defined for them. Recommendation is session-local and successful load clears it. Four new smoke assertions (1032 expected); frame 248 now verifies actionable recommendation. No extra touch buttons, save schema changes or new map roads. Exact-head tests and physical phone readability pending. Next: verify both builds, capture 248, and then consider porting the previously verified rural time trial (#190) using BRANCH_AUDIT.md.

## 0.5.5 — Pineway Time Trial Recovery (2026-11-29)

- 0.5.4 exact head passed Windows 46203219126 and Android 46203219090; PR #222 merged at 9e78d933d8a50f60047ca9087bb88be3373775ae. Selectively ported historical #190 (2934aab15d538c1a3714b9a12d6316904036756e) four-checkpoint route, non-colliding gates, sign, 20-second limit, $35 reward, start menu and timer. Reconciled current economy with exclusive transient race lock for delivery/farm/cleanup/taxi, ownership checks, discontinuity/timeout cancellation, single payout, optional validated record and count in saves; load cancels active race. Added localized HUD, touch action, work record overview. Eleven new smoke assertions (1043 expected) and mandatory frame 249. No AI rivals or city circuit yet; old branches retained. Exact-head tests and physical playtest pending; 20-second difficulty is provisional. Next: verify both builds, diagnose failure before merge, check actual route accessibility and then selectively port #191 AI duel.

## 0.5.6 — Pineway Duel Recovery (2026-11-29)

- 0.5.5 passed Windows 46204680995 and Android 46204680992; PR #223 merged at 808d039518edaa47daf06e5da56e73e8c03b2977. Selectively recovered historical #191 (48e3728ba2e19a1849725f7e5c9bcb34351e88be) straight-road AI rival with swept collisions and wet/snow speed response, optional duel menu, three-second locked start, lead/behind HUD, $50 win reward and results screen. Solo records remain independent, transient rival and countdown are retired on finish/cancel/load; prior job lock and single-payout guard preserved. Twelve new smoke assertions (1055 expected) and mandatory frame 250. No persistent duel statistics, overtaking or curved routes; balance and actual route accessibility need human driving tests. Exact-head tests pending. Next: verify both workflows and frame 250, fix any failure before merging, then review historical #192 city circuit/difficulty for selective port.

## 0.5.7 — Duel Difficulty (2026-11-29)

- 0.5.6 passed Windows 46250836535 and Android 46250836501; PR #224 merged at e52580d440d6c4aa2c87c83d353cbd431d573f28. Selectively recovered difficulty choices from #192: easy 9 m/s and $35, normal 12 m/s and $50, hard 16 m/s and $75. Default normal preserved. Validated difficulty IDs, localized selection/HUD, selected reward captured before reset, target speed reset on retirement. Existing countdown, weather, swept collisions, job lock, single payout and solo records retained. Six new smoke assertions (1061 expected), required capture 251. No save schema change. City circuit deliberately deferred to next increment. Exact-head tests and physical playtest pending; balance provisional. Next: verify both builds and frame 251, repair any failure, then recover city solo circuit following BRANCH_AUDIT.md.

## 0.5.8 — City Circuit Recovery (2026-11-29)

- 0.5.7 passed Windows 46251856857 and Android 46251856838; PR #225 merged at 06bf1e15a3e4703b00c57761e217a6c0a98d6d42. Recovered remaining historical #192 city solo circuit with nine gates, 232 m nominal route, 50-second limit, $65 reward and unlock after rural solo completion. Shared race engine uses separate route and timer; city gates rotate to incoming direction and hide on reset. Separate city completion count and record, optional validated save fields, localized menu/HUD/touch action and work overview. Preserved three rural duel difficulties, existing job lock, single-payout guard and old saves. Twelve new smoke assertions (1073 expected), mandatory frame 252. No city AI opponent; actual driving balance and turning clearance remain unverified. Next: verify both exact-head builds and frame 252, fix regressions before merging, then evaluate city navigation/AI or other missing world features against live repository.

## 0.5.9 — City Duel (2026-11-29)

- 0.5.8 passed Windows 46253317496 and Android 46253317488; PR #226 merged at 5b2d5df0b5381134e646255f5217e37038221247. City duels unlock after city solo completion, reuse three rural difficulty speed/reward tiers and 50-second limit, and display course-normalized lead/behind and separate result title. Rival uses a finite rounded lane-loop from existing road network, swept motion, rotation collision check, corner braking and wet/snow limits; route resets on finish/cancel/load. Solo records and save schema unchanged; no overtaking logic. Six new smoke assertions (1079 expected), mandatory frame 253. Deterministic turn test isolates unrelated traffic; full real-device lap, traffic interaction and balance remain unverified. Next: verify both builds and frame 253, repair any failure, then improve actual racing feedback/route markers or other world features after reviewing live state.

### 0.5.9 — Import regression repair

- Original candidate 7014fea1efe539f0aa0d73baabfb0f81a94c6bfa failed both Windows 46254702766 and Android 46254702775 before gameplay/export: Godot reported duplicate local variable traffic_car in tests/visual_capture.gd:1697 (already declared at line 86). Renamed the city duel fixture loop variable to city_duel_traffic in c9c9b44d60049cff294c5caddfadb015a86c9892. No gameplay or version changes, no removed tests. First corrected-head workflows 46255415980 and 46255416023 observed in progress. This repair is not yet a verified build. Next: verify current exact-head import, smoke, frame 253, Android export and Windows launch; investigate any further failures and check full AI lap separately before claiming its validation.

## 0.6.0 — Race Navigation (2026-11-29)

- Corrected 0.5.9 passed Windows 46255454713 and Android 46255454756; PR #227 merged at 996cc36cccec6390f39446daf19ca1ee6194afdb. Reuses existing navigation panel for a localized next-checkpoint counter, relative arrow and distance; hides unrelated world navigation marker and suppresses unrelated road directions during race. Minimap uses gold remaining ordered checkpoint polyline and next gate instead of ordinary waypoint, preserving manual selection and pausing automatic arrival consumption until race ends. No change to full public map extent or saved state; existing minimap coverage limits still apply. Five new smoke assertions (1084 expected), required capture 254. Full AI lap and physical playtest still unverified. Next: verify both exact-head builds and capture 254, repair failures, then consider full-map race route/start discoverability and AI reliability.

## 0.6.1 — Race Map (2026-11-29)

- 0.6.0 passed Windows 46256928489 and Android 46256928485; PR #228 merged at 72018fcfdc41fe7bd2f6d32ddcb758905ecee567. Expanded public map south edge from z=145 to z=165 (exclusive, includes actual asphalt endpoint z=164), public router south endpoint to z=164; minimap shares map bounds. Added Pineway and City Circuit start destinations, original five IDs preserved, selectable before city unlock with localized requirement. Public map uses gold remaining ordered race route and next gate, suppresses ordinary selection/taxi overlays during race and rejects destination/waypoint edits in navigation/map menus until race ends. No change to NPC graph or save schema. Six new smoke assertions (1090 expected), required capture 255. Full physical playtest and AI lap balance remain unverified. Next: verify both exact-head workflows and frame 255, repair failures, then consider full AI lap validation and weather balancing.

### 0.6.1 — Navigation regression repair

- Original candidate c2ea4e1efa0c791a6f7951eb0b983cd0c3450186 passed Android 46258100221 but Windows 46258100292 failed smoke with three assertions using outdated navigation expectations. The menu now has seven public destinations plus map, minimap toggle and back (10 buttons, previously 8). Updated both count checks while preserving recommendation and tracked-vehicle checks. The old outside-map fixture was FARM_BOARD + 80 m = z156, now inside expanded map; assert visibility there, then move to z166 and assert hidden. Repair commit c1269f64073f6b26517f4949566b088276a2bb44 adds one assertion (1091 expected), no production-code changes or dropped coverage. Frame 255 still required. Next: verify current exact-head Windows smoke/capture/export/launch and Android export before merging. Full-lap AI validation and weather balancing remain deferred until verified map baseline.

## 0.6.2 — Race Navigation Protection (2026-11-29)

- Corrected 0.6.1 passed Windows 46258522430 and Android 46258522434; PR #229 merged at 0a99e3f49ee7878016badefe4f0dad2ee478f883. Closed a pre-existing navigation bypass from the My vehicles menu: vehicle tracking selection and clearing are disabled/rejected during races, and the world track_vehicle/track_place/track_custom_waypoint mutation entrypoints reject requests while racing. Retain normal can_track_vehicle eligibility for read-only inspection; internal clear/reset remains available for load. Four new smoke assertions (1095 expected), required capture 256. No race speed, reward, physics, or save schema changes. Physical playtest and full AI lap remain unverified. Next: verify both exact-head workflows and capture 256, repair any failure, then add dedicated full-lap Godot AI tests and consider weather-aware duel balancing based on measurements.

## 0.6.3 — Rival Full Lap Validation (2026-11-29)

- Verified 0.6.2 passed Windows 46259682587 and Android 46259682470; PR #230 merged at 059730ae93353701bca1adde33b3d68110a5e49f. Added dedicated tests/rival_full_lap.gd and required Windows workflow step plus diagnostic log. Nine city laps using actual advance_rival() at fixed 60 Hz simulation steps, three difficulty levels and dry/max wet/max snow, no forced finish; retain authored static collision, isolate unrelated CharacterBody3D actors. Check finish, monotonic route progress, endpoint, bounded path error, zero final speed, difficulty ordering and weather slowdown (15 additional dedicated assertions expected; existing 1095 smoke assertions and 256 required captures retained). Test permits up to 120 simulated seconds to measure snow without treating the existing 50-second duel limit as correct. No production gameplay, race timers, rewards, save schema or visual changes. Full-lap runtime results and physical-device/traffic tests pending. Next: inspect actual lap diagnostics, fix any stalls or regression before merge; use measured times to decide weather-aware duel limits while keeping solo records unchanged.

### 0.6.3 — Verified full-lap measurements (2026-11-29)

- PR #231 head d0d2fce88883efb1c6a3a911bed684a1a05fa8ac passed Windows 46261799980 (including 256 captures and exported EXE launch) and Android 46261799972. Merged at f289a3002c7d1e163a3918bb95cd835aeb9cf784. Nine laps of 259.89 m, all 15 dedicated assertions passed, maximum reported path error 0.000 m. Dry easy/normal/hard 34.67/27.37/21.55 s; wet 45.50/36.50/27.83 s; snow 67.37/54.38/43.47 s. Static-world test, not a human or mixed traffic playtest. Current 50-second city limit cannot cover some snow laps.

## 0.6.4 — Rival Traffic Collision (2026-11-29)

- Active traffic and police dispatch now use collision mask 11 rather than 3, including deployed rival layer 8. Inactive police/rival masks remain zero; no changes to route, speed, rewards, timers, junction reservations, controls or saves. Added five dedicated assertions to the existing full-lap test: traffic layer detection, stopping and resuming, reciprocal rival obstruction and full-lap recovery. Test uses one real traffic body on the current city curve, stationary obstruction and manual 60 Hz simulation steps; unrelated actors remain isolated and static world colliders are preserved. No additional capture required, all 256 existing captures and 1095 smoke assertions retained, 20 dedicated checks expected. Version synchronized (Android code 154). Candidate CI and physical device behavior not verified. Next: review both exact-head platform runs; repair any obstruction fixture failures; then assess mixed moving traffic and introduce a conservative city-duel-only limit based on measured snow time, retaining solo records at 50 s. No final time cap selected yet.

### 0.6.4 — Verification (2026-11-29)

- Exact head 28754e2017389e81480a41361786e3c95ab13dcf passed Android 46263345703 and Windows 46263345734 (including launch and 256 captures). All nine original lap times unchanged; five reciprocal obstruction checks passed (20 dedicated total). PR #232 merged at 0032a36880a8e58d141816b3d40fed0b6076635e. Mixed moving traffic and physical-device behavior not verified.

## 0.6.5 — City Duel Time Limit (2026-11-29)

- City duels only now have a fixed 85-second all-weather limit, chosen from measured worst isolated snow lap 67.37 s plus 17.63 s allowance. Stable even if weather changes mid-race; not a guarantee of human or mixed traffic completion. Solo city 50 s and rural 20 s limits, record validation, rewards, unlocks, countdown and save schema unchanged. Existing race_limit() is shared by HUD and timeout. Localized menu displays separate duel limit after unlock. Five additional smoke assertions (1100 expected), one dedicated cap-versus-measured-lap check (21 expected), all prior captures retained. Version synchronized, Android code 155. Exact-head engine, exports and real-device testing pending. Next: check both CI runs, fix failures, measure mixed moving traffic and determine whether junction coordination is needed, then recover street/map features selectively.

### 0.6.5 — Verification (2026-11-29)

- Exact head 4f365dd332a658ce44945611b7396ea1b16e4cd5 passed Android 46265472880 and Windows 46265472886 including exported launch and 256 captures. Logs confirm five new smoke assertions, measured snow-cap check and zero failures in both suites. PR #233 merged at ed5a49da5cb1cb544cb12674c6bd4e3038f4b551.

## 0.6.6 — Moving Traffic Lap Validation (2026-11-29)

- Expanded the actual Godot full-lap gate with three normal-difficulty scenarios: dry and maximum-snow with original urban traffic routes/spawns, plus dry with the west car initially 12 m ahead of rival along the shared approach. Preserve both civilian route objects and masks; reset only before each scenario; static colliders remain and other moving actors are isolated. Fixed 60 Hz simulation advances rival, existing junction reservations, then both real traffic controllers. Measure elapsed time, route progress, path error, longest stop with actor positions and reservation state, and both civilian distances. Nine additional checks expected (30 dedicated total), require rival finish within 85 s, bounded route error and both civilians moving; no forced completion. All 1100 smoke assertions and 256 captures retained. No gameplay, timer, save or junction-policy changes; version 0.6.6/Android code 156. Candidate results and physical-device behavior pending; genuine deadlocks may cause the new gate to fail. Next: review exact-head logs, diagnose any stalls or test-fixture errors and repair before merge; then selectively recover map/street features.

### 0.6.6 — Mixed traffic physics synchronization repair (2026-11-29)

- Candidate 280ab721589ef847d1525174d7243be5dd985480 passed Android 46267284820 and existing smoke, but Windows 46267284799 failed three new deadline assertions; no export/captures on that run. Dry 195.10/259.89 m, stopped 97.42 s; snow 194.83 m, stopped 76.13 s; lead-car 6.24 m, stopped 117.57 s; all ran 120 simulated seconds, route error 0.000. Diagnostic coordinates reveal likely stale physics broadphase poses: in dry/snow rival halts at z~-40 behind the west civilian's original z=-34 spawn while that civilian is at z~19; west stops behind original rival z=25 despite rival having moved. The loop ran thousands of manual callbacks inside one physics frame. This is a test synchronization hypothesis, not proof of a production deadlock. Added await physics_frame per mixed-traffic step and direct-space shape query checks that both civilian colliders move from their initial positions. Dedicated CI uses documented Godot 4.3 --fixed-fps 60 --disable-vsync --disable-render-loop, 300 s wall-clock budget, so physics advances without rendering each frame. Render capture step unchanged. Android PR workflow now also triggers for tests/** so test-only repairs receive exact-head verification. No gameplay, version, collision mask, route, cap or save changes; all prior assertions retained plus three sync checks (33 dedicated expected). Next: inspect new exact-head logs. If synchronization checks pass but deadline still fails, diagnose true moving-traffic behavior at logged positions and fix production code rather than relax tests. Physical device behavior remains unverified.

### 0.6.6 — Verification (2026-11-29)

- Corrected head 805d08ce66ddecc5278e651220ca5bd6050aa8a6 passed Android 46302665745 and Windows 46302665762, including exported launch and 256 captures. Mixed laps finished dry 27.37 s, snow 54.38 s, lead car 28.30 s, all 259.89 m with max error 0.000 m and longest stop 0.02 s. All three moving-body synchronization checks passed; no production traffic change needed for these tested cases. PR #234 merged at b04ae714ec00aadf016b5ebf83488f9e25d3f729. Physical-device tests remain unverified.

## 0.6.7 — Street Names (2026-11-29)

- Selective recovery from historical #165/#166: graph-backed names Main Street, Alder Avenue, Pine Avenue, North Street and South Street; Cedar Road reserved for the western public approach. Added six decorative green street-name posts with twelve double-sided boards at current junction sidewalk corners. Shared pole/plate meshes, 24 labels, no added colliders, existing four regulatory signs unchanged; no road, route, race, save or control changes. Five additional smoke checks (1105 expected) and mandatory frame 257; retain all 33 dedicated race checks and previous captures. Version synchronized, Android code 157. Exact-head engine, capture and exports pending. Next: verify both workflows and inspect actual street-name frame for readability and placement; then selectively add crossing warnings, map street labels and suitable residential infill. Physical-device visual/performance measurements pending.

### 0.6.7 — Verification (2026-11-29)

- Exact head 924d7f2508d81cbce87cae8402a55ad9e5cf0e10 passed Android 46304811562 and Windows 46304811574 including exported launch and 257 captures. Logs confirm five street-name checks, existing smoke and dedicated race suite with zero failures; frame 257 PNG saved. PR #235 merged at 8f58b54f051410dc1796fe90e0834e93228a299d. Actual image readability not visually inspected; physical-device performance remains unverified.

## 0.6.8 — Crossing Warning Signs (2026-11-29)

- Applied staged patch from docs/staged-crossing-warnings.md against verified #235 source. Two US-inspired yellow PED XING warning signs on the central approaches 8 m before the authored zebra crossings, facing approaching traffic. Preserve six street posts/twelve boards, existing yield/speed signs, road geometry, navigation and race behavior. No colliders or pedestrian-priority changes. Two additional smoke checks (1107 expected), total regulatory/warning sign count six, mandatory actual frame 258, retain 33 dedicated race checks and previous captures. Version 0.6.8/Android code 158. Candidate exact-head results pending; visual placement/readability and physical-device performance remain unverified. Next: verify both workflows and frame 258, then add collision-aware public map street labels and suitable residential infill per BRANCH_AUDIT.md.

### 0.6.8 — Verification (2026-11-29)

- Exact head 68e2276af6038cbfbd195adba03d8bf1ac14cb7a passed Android 46306289618 and Windows 46306289631, including exported launch and 258 captures. Logs confirm both crossing warning checks, smoke and dedicated race suite with zero failures, and saved frame 258. PR #236 merged at aa2fd233eebb757d5f203d3f1ee36fc78dcaae49. Image readability not visually inspected; physical-device performance remains unverified.

## 0.6.9 — Public Map Street Names (2026-11-29)

- Applied six guarded replacements from docs/staged-map-street-labels.md. Graph-backed road names including Cedar Road on western approach, merged street spans, measured 11px font bounds, prioritized constrained south label, rotated vertical text, dark backgrounds and short leader lines. Layout avoids overlapping labels and fixed destination pin bounds; active route and markers draw above names. No changes to map bounds, destination or waypoint picking, minimap, road geometry, economy, controls or saves. One new layout assertion (1108 expected) checks all six names at 400×280 and 680×460 with actual fallback font, plus mandatory in-engine frame 259; preserve 33 dedicated race checks and previous captures. Approximate geometry preflight passed eight sampled layouts; engine compilation, actual font fit, screenshot readability and physical-device performance remain pending. Version 0.6.9/Android code 159. Next: verify both exact-head workflows, diagnose any layout failure without weakening the assertion, inspect frame 259 if accessible, then apply staged residential infill using current source context.

### 0.6.9 — Verification (2026-11-29)

- Exact head b57dbda3fed76cbd08001dd1faba8e1770108df4 passed Android 46307780122 and Windows 46307780161, including exported launch and 259 captures. Godot log confirms all six names fit compact and expanded maps without covering destination pins; smoke and dedicated race suite zero failures; frame 259 saved. PR #237 merged at b296888619ad870e8f65ed351ab29fba9e161285. Manual visual readability and physical-device performance remain unverified.

## 0.6.10 — Residential Infill (2026-11-29)

- Applied all fourteen guarded replacements from docs/staged-residential-infill.md after verified #237 merge. Four new outward-facing single-storey homes on Alder/Pine Avenue (18 city homes total), two color/style variants using existing weather-aware plaster shader, 1.5 m entrance walkways to side sidewalks; existing 3.9 m paths unchanged. Preserve authored roads, NPC routes, navigation, controls, economy and saves. Real static walls; full-width pedestrian corridor overlap query excludes transient characters only. Shared roof and gable mesh caches retain geometry/materials/transforms, expected 36 roof panels using two resources and 36 gables using twelve resources. Five new smoke checks (1113 expected), including actual infill mesh/static/window counts 272/4/36, two new required frames 260/261, retain all 33 dedicated race checks and previous captures. Windows capture timeout 900 s, job timeout 35 min, without reducing frame count or settling. Version 0.6.10/Android code 160. Exact-head engine, exports, visual appearance and device FPS pending; mesh resource reuse is not proof of reduced draw calls or FPS improvement. Next: verify both workflows and exact geometry budget, inspect frames 260/261 if accessible, then assess further streetscape/yard detail and measure actual performance before expanding population or map.

### 0.6.10 — Smoke test parser repair (2026-11-29)

- Initial head 39a679264e2a1a4f08de401566d7a886afa4fa1b failed Windows 46311570585 (job 141498920895) and Android 46311570604 (job 141498921011) during import/smoke script parsing: duplicate local variable walk_start in tests/prototype_smoke.gd. No actual infill geometry assertions or export tests ran on this head. Renamed colliding infill-only locals (walk_start, wall_ray) after checking the whole test source. Production geometry, road behavior and all assertions unchanged. Repair commit 4318db1a96550c2f636c8ef6456274263844164d. Re-run exact-head Windows and Android; verify all five new tests, 33 dedicated race checks and 261 captures before merging. Geometry and device FPS still unverified.

### 0.6.10 — District-aware roof cache test repair (2026-11-30)

- Head 2e8fad691ed0797593b2125dcdf2bc6c6bb20fdb passed Android 46319036225 and parsed/ran Windows smoke on 46319036255 (job 141522611489). Exactly one smoke assertion failed: roof/gable cache test. Actual four-house count, sidewalk clearance, all four wall collisions and geometry budget passed (272 meshes, 4 static bodies, 36 windows). Source inspection confirms CountryDistrict._build_cedar_glen calls world._house four more times, so its eight roof panels and eight gables are parented directly to world along with 36 city panels/gables. Previous test incorrectly expected only 36 roof instances in the combined world. Corrected test separates city and Cedar Glen by authored x bounds, requires exact 36+8 counts for both panels and gables, verifies actual roof resource membership and distinct resource counts (2 roof, 12 gable), logs detailed observed counts. No production changes, no removed tests, no relaxed resource budget. Repair 5c596331d6c1e8884c366b6c558fa1ea553bb010. Re-run both exact-head workflows; 1113 smoke assertions, 33 dedicated race checks and 261 captures required. No final Windows build or device FPS verified yet.

### 0.6.10 — Verification (2026-11-30)

- Exact head ea3e25d75ec411d79327b87b1b9caf23cd3f955a passed Android 46333516629 and Windows 46333516633, including exported launch and 261 captures. Logs confirm five infill checks, 272 meshes / four static bodies / 36 windows, 36 city and eight rural roof panels and gables sharing two roof and twelve gable meshes, zero smoke/race failures and saved frames 260/261. PR #238 merged at 2179ffd017463d8f7bca2935d22fcc6e638281cf. Actual frame appearance and physical-device FPS remain unverified.

## 0.6.11 — Residential Gardens (2026-11-30)

- Applied six guarded replacements from docs/staged-infill-gardens.md on verified #238. Eight side planting beds on private plots, 24 seasonal shrubs grouped into two MultiMesh batches; shared soil mesh and existing foliage materials. No new colliders, NPC paths, save or control changes. Eight bed instances and two shrub batch nodes, no claimed draw-call or FPS measurements. Three additional smoke checks (1116 expected) for instance counts, clearance from sidewalks/house footprints and shared seasonal materials; mandatory frame 262; preserve all 33 dedicated race checks and previous frames. Version 0.6.11/Android code 161. Both exact-head CI workflows, actual image appearance and physical-device performance pending. Next verify exact-head tests and captures, then implement independent performance diagnostic from docs/staged-render-profile.md before expanding population/map.

### 0.6.11 — Verification (2026-11-30)

- Exact head 6d38901c50655c8b905c58c194cbaba52167c70e passed Windows 46397870745 and Android 46397870615, including exported launch and 262 captures. Logs confirm three garden checks, zero smoke/race failures and frame 262 saved. PR #239 merged at 9efdfe993a34685fe224d6808c4d9d3267739129. Physical-device FPS and manual visual appearance remain unverified.

## Render-profile diagnostics — no release version change (2026-11-30)

- Implemented tests/render_profile.gd, tests/compare_render_profiles.py and .github/workflows/render-profile.yml from staged documents. Compare exact verified 0.6.10 and 0.6.11 heads in isolated worktrees on same software-rendered host; three quality settings, two camera views, frozen/live modes, 90 measured real frames per sample, 24 total samples. Record renderer counters, frame times, engine and adapter metadata; require all sample keys and matching metadata. Explicit user argument --profile-compatibility avoids engine CLI filtering; verify non-RD backend and OpenGL Compatibility startup log. Reports and diagnostic logs uploaded even on failure. Keep Windows/Android gates unchanged; no release version bump, production source, saves or gameplay changes. Next verify actual diagnostic run and both exact-head build workflows, repair any engine/API or metric failures, then analyze measured results before expanding world. Shared runner FPS is not physical-device FPS. No measurements yet.

### Render-profile diagnostics — Verification (2026-11-30)

- Exact head 8246057bf93cce62209b299c0a4a7f2d44caf879 passed Windows 46410593489 (including exported launch), Android 46410593984 and independent profile 46410593471 (job 141820180682). PR #240 merged at bbd64e192d2ba721e437ac0de0429e5c53561fa9. All 24 samples valid on Godot 4.3 Compatibility, Mesa llvmpipe OpenGL 4.5 software rendering, 960x540. Live city FPS low 13.46->13.44, balanced 6.26->6.26, high 5.66->5.66; east residential 14.99->14.87, 6.60->6.62, 6.08->6.09. Draw calls increased 6–34 per frozen scene; live increases approximately 9–34. One paired run, not device performance or a causal estimate. Raw JSON and logs: https://github.com/FOXEY-CZ/Open-World-Game/actions/runs/46410593471/artifacts/15375775346 (expires Dec 7). Frozen city low FPS outlier +15.8% despite increased geometry shows runner variation. Prioritize reducing avoidable mesh nodes/draw calls; compare same views before/after.

## 0.6.12 — Main Street Shrub Batching (2026-11-30)

- Applied eight guarded replacements from docs/staged-main-street-shrub-batching.md. Preserve 48 original Main Street shrubs' authored transforms, colors, materials, dimensions, shadow defaults and non-solid status. Four side/color MultiMesh batches instead of 48 individual mesh nodes; share two SphereMesh resources across 72 original/infill shrubs (44 fewer individual render nodes, 48 fewer sphere resources by construction; actual renderer counts/FPS pending). No beds, dividers, collisions, routes, saves, controls or gameplay changes. Two new smoke checks (1118 expected) and mandatory frame 263, retain 33 dedicated race checks and previous captures. Version 0.6.12/Android code 162. Harden comparator to reject Boolean metrics; add nine synthetic unit tests and run them before comparison. Separate diagnostic workflow now compares verified 0.6.11 exact head to explicit PR head checked out, logs exact revisions, never represents unverified candidate as release. All three exact-head CI workflows pending. Next verify actual tests/exports, inspect frame 263 if accessible, compare render profile and check culling; no physical-device FPS claim.

### 0.6.12 — CI parser repair (2026-11-30)

- Initial exact head aa5e9dbede2665ca1382f518ca4b23444b833d7a failed Windows 46412566873 (job 141826945271) and Android 46412566633 (job 141826944695). Both logs identify GDScript type inference failures for main_shrub_ok and main_shrub_resources_ok in tests/prototype_smoke.gd. Changed only the two declarations to explicit bool types; assertions and production geometry unchanged. No runtime assertions or export validation completed on the failing head. Re-run both platform workflows and exact-head render comparison; require 1118 smoke assertions, 33 race checks, 263 captures, nine comparator tests and all 24 profile rows. Do not merge until validated. Physical-device performance and manual image appearance remain unverified.

### 0.6.12 — Verification (2026-11-30)

- PR head ff913ed3435c329fd7d38e7e7c38ccaf6310ea47; Windows 46413008340 and Android 46413008484 both passed on actual synthetic checkout 048408de7d7ca59897e7785708335fb67cbd5d3b. Compare to PR head showed only AGENTS.md changed; verified both new shrub assertions, zero smoke/race failures, 263 capture successes including frame 263, checksum and Windows launch. Profile 46413008226 passed on exact PR head with nine comparator tests and 24 samples; all 12 paired rows had fewer draw calls (27.5–116 fewer), live city FPS slightly higher and residential mixed on software renderer. Merged #241 at f5cf6d32a900c3008893775c0aeb7fa3c2ef2dbe; compare to PR head shows maintenance documentation only. Refreshed artifact links in TESTING_GUIDE.md. Manual image appearance and physical-device performance remain unverified. Next: infrastructure-only maintenance from verified baseline.

## CI reliability maintenance — no gameplay version change (2026-11-30)

- Applied staged workflow hardening on verified 0.6.12 main f9656264b0a80b63f57d23263eeb8b9a7c45239a: Windows and Android PR gates unconditional for main-target PRs, exact head checkout and SHA assertion, all five checkouts disable credential persistence; main smoke includes assets/export presets. Repaired manual visual capture timeout (900 s / 25 min), import/diagnostic/error checks, complete visual inventory. Moved all 263 original explicit Windows frame checks to shared tests/visual_frames.txt after exact set comparison to capture source; both Windows and visual workflow now run six checker unit tests (missing/empty/duplicate/minimum/source mismatch/invalid names covered), then verify all required outputs. Added narrowly scoped visual PR trigger for workflow/checker changes to verify migration without manual dispatch. Future captures must update manifest and source together. Added preventive credential/generated output ignores. No game code, exports settings, signing, version, save changes or removal of gameplay checks. Local source-set/guard checks passed; YAML/runtime/CI verification pending. Next: verify both exact-head platform runs, visual workflow, Godot smoke and profile; do not merge on pending or failing checks. Branch protection/release settings unavailable through connector.

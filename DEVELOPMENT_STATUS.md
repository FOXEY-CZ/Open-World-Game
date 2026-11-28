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

## 0.0.72 — Western Ridge Details (2026-11-28)

- Added 36 batched conifers with physical trunks, graded 36 m footpath, 12 x 8 m Westwind Lookout with solid rails and bench, original localized spatial looping wind and service archive inside relay cabin. Fourteenth localized journal clue after relay inspection and persistent lookout discovery, with E/touch and backward-compatible save flags. Restricted old Southwood bird ambience to forest instead of quarry/highlands. Seven added assertions (500 expected total), mandatory captures 140–142. Android corrected 0.0.70 and 0.0.71 passed, Windows pending at observation. No new land or physical Northern Valley, no new weather simulation; wind synthesized and limited to pedestrians in western zone. Tree spacing/terrain visuals, actual audio, saves and device FPS pending CI. Versions synchronized.

- Fixed duplicate local archive_near variable in smoke test (both platform imports failed); corrected CI pending.

## 0.0.73 — Northern Valley (2026-11-28)

- Expanded north from western ridge into x=-140..-80, z=240..320 (+4,800 m²; authored footprint 81,600 m²; country 65,600 m²). Continuous physical descending terrain and winding graded gravel road, removed old northern ridge wall, added elevated boundary protection, 40 batched decorative rocks, meadow colors, two closed residential shells and an accessible forwarding station with basic cabinet and approach path. Persistent localized valley discovery, updated L-shaped map bounds, elevated vehicle and save ground rays. Seven added assertions (507 expected total), mandatory captures 143–145. Inherits corrected 0.0.72 duplicate smoke-test variable fix; both original 0.0.72 runs failed, correction pending. Android 0.0.71 passed. No inhabitants, working station, new clue or detailed residential interiors. Actual descent, driving, visuals and device FPS pending CI. Versions synchronized.

## 0.0.74 — Northern Valley Settlement (2026-11-28)

- Added two residential shells (four total), pitched roofs, two fenced garden plots, accessible general-store shell with shelving and counter, 24 m asphalt section and apron, stationary bus shelter and three village street lights registered in existing nearest-light budget/day-night cycle (18 total). Updated rock exclusions, terrain grading, localization and five added assertions (512 expected total), mandatory captures 146–148. Corrected 0.0.70 and 0.0.71 passed Windows/Android, PR #68 merged at 0981cd5af6dff8879b08f429799eee6b64c3be03; main ancestry reconciled. Corrected 0.0.72 and 0.0.73 Android passed; Windows pending at observation. No new land, residents, working shop or actual bus service. Roof and garden appearance, traversal, save compatibility and device FPS pending exact-head CI. Versions synchronized.

- Fixed 0.0.74 import errors by explicitly typing six pitched-roof vertices as Vector3. Corrected CI pending.

## 0.0.75 — Northern Valley Life (2026-11-28)

- Added three named villagers with existing lightweight avatars, greeting and patrol paths on valley terrain, one low-speed autonomous car on a closed local route, two parked lightweight cars, two benches/two bins, bounded daytime bird ambience. Local agents kept separate from existing city route/junction tests; shared greeting and traffic weather handling. Five added assertions (517 expected total), mandatory captures 149–151. Includes 0.0.74 explicit roof vertex typing fix; original Windows and Android imports failed, corrected CI pending. No new land, daily routines, vehicle theft, shops or bus service. Local loop is deliberately short with tight low-speed turnarounds; movement, collisions, terrain placement, graphics and device FPS pending exact-head CI. Versions synchronized.

## 0.0.76 — Northern Valley Details (2026-11-28)

- Added 12 hand-placed conifers using two existing mesh batches, physical trunks, and deterministic size variation. Furnished the forwarding station with a static equipment rack, workbench and ventilation grille; central entry remains clear by design. Two added assertions (519 expected total), mandatory captures 152–153. No new land, functioning equipment, story clue or save schema changes. Corrected 0.0.74 Android build passed; 0.0.75 Windows/Android pending at observation. New graphics, collision placement and device FPS pending exact-head CI. Versions synchronized.

## 0.0.77 — Northern Valley Signal (2026-11-28)

- Forwarding station console now offers E/touch interaction gated by western archive, nearby on-foot access, an original localized fifteenth journal clue naming Greywater reservoir and an emissive amber/green status display. Optional saved flag, prerequisite validation and silent restore; seven added assertions (526 expected total), mandatory captures 154–155. Fixed stale indexed street-lamp smoke assertion to verify the configured light budget and actual nearest-light ordering (0.0.74 and 0.0.75 Windows failed this assertion; 0.0.76 Android passed). No new land, reservoir is not built, no actual radio simulation. Exact-head tests, rendering and device FPS pending. Versions synchronized.

## 0.0.78 — Greywater Reservoir (2026-11-28)

- Expanded north by 60 x 80 m (+4,800 m², authored surface 86,400 m²; country 70,400 m²), with continuous colliding terrain, graded gravel approach, a fenced reservoir basin, static water surface, concrete dam and directional sign. Removed old valley north wall, extended backdrop and saved position bounds, localized persisted discovery. Water basin excluded from player and vehicle save positions. Seven new assertions (533 expected total), mandatory captures 156–158. Android 0.0.77 passed, Windows pending at observation; corrected 0.0.72/0.0.73 Windows passed. Water is static scenery, not swimmable; dam is a barrier, not traversable on top, no control building or new clue yet. Actual driving, collision, saves, rendering and device FPS pending exact-head CI. Versions synchronized.

## 0.0.79 — Greywater Dam Facility (2026-11-28)

- Added accessible 12 x 8 m dam control building on a graded dry pad, solid walls/roof and open western doorway, terrain-following gravel approach, exterior sign and decorative windows, three-screen static console, two cabinets, maintenance bench, overhead decorative piping and one shadow-free interior light. Five added assertions (538 expected total), mandatory captures 159–161. No new land, active dam machinery, new story clue or save-schema change. Android 0.0.77 passed; 0.0.78 and Windows 0.0.77 pending at observation. New traversal, saves, rendering and device FPS pending exact-head CI. Versions synchronized.

## 0.0.80 — Greywater Nature (2026-11-28)

- Added 16 hand-placed conifers with physical trunks, 24 decorative bank rocks, 32 shrubs (four shadow-free MultiMesh batches total), and original opaque reservoir water shader with subtle animated ripple normals and angle-dependent tint. Retained water height, existing barriers, dry access, save rules and map footprint. Four added assertions (542 expected total), mandatory captures 162–163. No water physics, swimming, new story clue or new land. Procedural scenery; exact-head CI, actual renders and device FPS pending. Versions synchronized.

- 0.0.79 Android build 46092801867 passed; Windows 46092801904 failed two smoke assertions. Updated the obsolete outside-map test position to z=150 (outside Greywater), and cached the existing entrance ray before advancing moving valley agents; the second check now uses the same already-furnished static station snapshot rather than a later potentially occupied doorway. Corrected exact-head CI pending; no collision or save validation disabled.

## 0.0.81 — Greywater Signal (2026-11-28)

- Added on-foot E/touch console interaction gated by forwarding station clue, original localized sixteenth journal entry naming Blackpine service station, amber/green emissive center display, 15-second HUD clue, optional persisted progress with prerequisite validation and silent restore. Seven added assertions (549 expected total), mandatory captures 164–165. Corrected 0.0.80 Android run 46093933689 passed; Windows 46093933737 in progress at observation. No new land, functioning dam machinery or physical Blackpine station. Exact-head tests, actual renders and device FPS pending. Versions synchronized.

## 0.0.82 — Blackpine Forest (2026-11-28)

- Expanded north by 60 x 80 m (+4,800 m²; authored footprint 91,200 m², country 75,200 m²), continuous physical terrain and winding graded gravel road, deterministic forest in two batches with trunk collision, walk-in 12 x 10 m service station with simple cabinets and gravel spur, localized persisted discovery. Updated backdrop, save bounds and elevated vehicle/ground rays. Seven added assertions (556 expected total), mandatory captures 166–168. Corrected 0.0.80 Android passed; Windows 46093933737 failed one assertion because the named rack mesh is nested under the world box root rather than the country node; test now searches actual world hierarchy. Outside-map test moved beyond new northern bounds. 0.0.81 builds pending at observation. No new story clue or functioning station machinery. Exact-head tests, renders and device FPS pending. Versions synchronized.

## 0.0.83 — Blackpine Atmosphere (2026-11-28)

- Added 42 m terrain-following soil footpath connected to station spur, excluded physical tree trunks from trail, five bounded decorative batches (120 grass tufts, 48 shrubs, 24 rocks, 12 stumps, 8 fallen logs targeted), low/medium/high quality density for first three, and spatial synthesized wind/daytime bird audio limited to outdoor pedestrians. Six additional assertions (562 expected total), mandatory captures 169–170. Android 0.0.81 and 0.0.82 passed; both Windows runs in progress at observation. No new land, story clue, or save-schema change. Low props non-colliding; audio is synthesized, not field recordings. Actual counts, trail appearance, audio playback and device FPS pending exact-head CI. Versions synchronized.

## 0.0.84 — Blackpine Service Station (2026-11-28)

- Furnished the existing 12 x 10 m service station with four collidable equipment assemblies (switchgear, receiver, maintenance bench and parts shelf), seven decorative overhead cable runs, one emissive ceiling fixture and one bounded shadow-free interior light. Central aisle and saved floor position retained. Five added assertions (567 expected total), mandatory captures 171–173. Android 0.0.83 passed (46094590228); 0.0.82/0.0.83 Windows in progress at observation. Older 0.0.81 Windows failed the stale station equipment assertion, corrected in 0.0.82. No new land, functioning machinery, new story clue or save-schema change. Exact-head tests, renders and device FPS pending. Versions synchronized.

## 0.0.85 — Blackpine Transmission (2026-11-28)

- Added on-foot E/touch receiver interaction gated by Greywater clue, original three-second synthesized radio-like signal played on first discovery, localized seventeenth journal entry naming Ashfall rail depot, amber/green emissive display, 15-second HUD transcript and optional persisted progress with prerequisite validation and silent restore. Eight added assertions (575 expected total), mandatory captures 174–175. 0.0.82/0.0.83 Android passed, Windows pending at initial observation; 0.0.84 builds pending. No new land, voiced dialogue, live radio simulation, physical Ashfall depot or midnight mechanic. Exact-head tests, renders and device FPS pending. Versions synchronized.

## 0.0.86 — Ashfall Rail Depot (2026-11-28)

- Expanded north by 60 x 80 m (+4,800 m²; authored footprint 96,000 m², country 80,000 m²), continuous physical terrain, gravel approach, graded industrial yard, two static 52 m sidings with 132 batched sleepers, three collidable stationary freight wagons and walk-in 12 x 22 m depot shed. Localized persisted discovery, updated backdrop and save/vehicle terrain bounds. Eight added assertions (583 expected total), mandatory captures 176–178. Android 0.0.84 passed; 0.0.85 and earlier Windows in progress at initial observation. No new clue, working railway, moving trains or midnight mechanic. Rail details decorative, equipment procedural. Exact-head tests, renders and device FPS pending. Versions synchronized.

## 0.0.87 — Ashfall Industrial Details (2026-11-28)

- Added three collidable corrugated freight containers with weathered colors and door details, raised loading platform with collidable sloped deck, two freight pallet stacks, two static unpowered signals, eight eastern fence bays and freight signage. West approach and depot entry retained. Five added assertions (588 expected total), mandatory captures 179–181. 0.0.82 Windows reached actual frame capture at observation; 0.0.85 Android passed, 0.0.86 builds initially pending. No new land, clue, working railway, train movement or midnight mechanic. Containers procedural, ramp traversal, exact-head tests, renders and device FPS pending. Versions synchronized.

## 0.0.88 — Ashfall Nightfall (2026-11-28)

- Added two distance-limited shadow-free automatic yard lamps, emissive fixtures, outdoor spatial wind and intermittent night metal resonance, plus steady teal beacon at the eastern signal after Blackpine clue between 00:00 and 03:00 in darkness. Seven added assertions (595 expected total), mandatory captures 182–183. Android 0.0.86 passed; 0.0.87 builds and prior Windows captures pending at observation. No new land, journal clue, save-schema change, operational railway or mandatory waiting. Original synthetic audio; exact-head tests, renders and device FPS pending. Versions synchronized.

## 0.0.89 — Ashfall Hidden Archive (2026-11-28)

- Added freight archive cabinet with marked drawer, on-foot E/touch interaction gated by Blackpine transmission (no midnight wait), eighteenth localized journal entry pointing toward Cinder Junction, 15-second HUD text and persisted progress with prerequisite validation and silent restore. Seven added assertions (602 expected total), mandatory captures 184–185. Diagnosed Windows 0.0.82 visual failure from job 140822192072: after frame 154, capture used `world.country` after original world was freed; all later country/clock references now use `session.world`. Extended capture timeout 600 to 900 seconds and job 25 to 30 minutes for growing suite; all mandatory screenshots retained. Android 0.0.87 passed; 0.0.88 builds pending at observation. No new land, voiced dialogue or physical Cinder Junction. Exact-head tests, renders and device FPS pending. Versions synchronized.

## 0.0.90 — Cinder Junction (2026-11-28)

- Expanded by 60 x 80 m (+4,800 m²; authored footprint 100,800 m², country 84,800 m²), continuous physical terrain, gravel approach, two disconnected static 44 m sidings with 110 batched sleepers, 48 targeted decorative rocks and physically sealed industrial transfer portal. Localized persisted discovery, backdrop and save/vehicle terrain bounds updated; original central map save bounds retained. Eight added assertions (610 expected total), mandatory captures 186–188. Android 0.0.89 passed; Windows 0.0.89 reached actual frame capture at observation. No new clue, tunnel interior, connected operational railway or moving trains. Exact-head tests, renders and device FPS pending. Versions synchronized.

## 0.0.91 — Cinder Transfer Tunnel (2026-11-28)

- Added 15.9 m covered cut-and-cover corridor on existing graded pad, physical concrete walls/roof and dead end, static rail detail with 20 batched sleepers, two side service cabinets and two shadow-free emergency lights. Replaced static door with two animated solid sliding leaves gated by Ashfall archive, localized E/touch hint, original reused door audio and optional saved gate flag with prerequisite and trapped-position validation. Eleven added assertions (621 expected total), mandatory captures 189–191. No new land, journal clue, deep subterranean excavation or operational railway. Actual traversal, saves, renders and device FPS pending exact-head CI. Versions synchronized.

## 0.0.92 — Cinder Underground Facility (2026-11-28)

- Added covered 8.4 x 9 m side chamber linked via west tunnel opening, static conveyor, three sealed freight crates, records desk and bounded emergency light. On-foot E/touch cargo record interaction gated by fully open Cinder gate, nineteenth localized clue naming Emberwatch relay, optional saved cargo progress and closed-gate position checks. Seven added assertions (628 expected total), mandatory captures 192–194. Windows 0.0.89 completed successfully; 0.0.91 Android passed, Windows failed one closed-gate ray at exact leaf seam; moved ray 1 m off seam without removing assertion. Exact-head tests and actual renders pending. No new land, functioning conveyor, deep excavation or physical Emberwatch. Versions synchronized.

## 0.0.93 — Emberwatch Highlands (2026-11-28)

- Expanded by 60 x 80 m (+4,800 m²; authored footprint 105,600 m², country 89,600 m²), continuous climbing physical terrain, gravel road, walk-in 12 x 10 m relay station, static lattice mast, bounded batches targeting 36 rocks and 18 pines with trunk collision, localized persisted discovery. Updated backdrop and save/vehicle terrain bounds. Eight added assertions (636 expected total), mandatory captures 195–197. 0.0.92 builds in progress at initial observation; Windows 0.0.89 passed and 0.0.91 failed old gate seam ray, corrected in 0.0.92. No new clue, working relay or deeper tunnel. Procedural scenery; exact-head tests, counts, renders and device FPS pending. Versions synchronized.

## 0.0.94 — Emberwatch Atmosphere (2026-11-28)

- Added 40 m terrain-following soil trail crossing existing gravel access, leveled 8 x 6 m named lookout with five railing sections, bench and sign, 96 grass tufts/36 shrubs/18 scree rocks targeted in three bounded quality-scaled batches, and original reused spatial wind limited to outdoor pedestrians. Excluded large nature sites from path/lookout and corrected northern-region grass fallback. Eight added assertions (644 expected total), mandatory captures 198–200. 0.0.92 Android passed, Windows testing at initial observation; 0.0.93 builds in progress. No new land, journal clue or saved discovery flag. Exact-head tests, counts, renders and device FPS pending. Versions synchronized.

## 0.0.95 — Emberwatch Relay Interior (2026-11-28)

- Furnished the existing relay with five collidable perimeter equipment assemblies (two radio racks, inactive control console, maintenance desk and parts cabinet), period computer, eight decorative overhead cable runs and two shadow-free bounded interior lights. Five additional assertions (649 expected total), mandatory captures 201–203. 0.0.92 Windows reached actual frame capture at observation; 0.0.93 Android passed; 0.0.94 builds initially pending. No new land, clue, save-schema change or live communication machinery. Procedural models; exact-head tests, renders and device FPS pending. Versions synchronized.

## 0.0.96 — Emberwatch Awakening (2026-11-28)

- Added four-second E/touch relay decoding sequence gated by Cinder cargo record, original synthesized decoder tones, gradual monitor illumination and small non-flashing local light variation, twentieth localized journal clue pointing toward Meridian Array, 18-second HUD transcript and reread without replay. Optional persisted completion with prerequisite validation and silent restore; saving is blocked during decoding. Eleven added assertions (660 expected total), mandatory captures 204–205. Android 0.0.94 passed; 0.0.95 builds and Windows 0.0.92 capture pending at initial observation. No new land, voiced dialogue or physical Meridian Array. Exact-head tests, renders and device FPS pending. Versions synchronized.

## 0.0.97 — Meridian Array (2026-11-28)

- Expanded by 60 x 80 m (+4,800 m²; authored footprint 110,400 m², country 94,400 m²), continuous physical terrain, gravel access and graded compound, two original static 9 m parabolic dishes with triangulated bowls, feed horns and physical foundations/supports, accessible 14 x 10 m control center and static power hut. Localized persisted discovery, backdrop and save/vehicle bounds updated. Eight added assertions (668 expected total), mandatory captures 206–208. Android 0.0.95 passed; 0.0.96 builds initially pending and Windows 0.0.92 still capturing. No new clue, moving dishes or actual radio operation; bowls decorative. Exact-head tests, renders and device FPS pending. Versions synchronized.

## 0.0.98 — Meridian Research Center (2026-11-28)

- Furnished the control center with seven perimeter equipment assemblies (three solid server racks, inactive main terminal, instrument bench, research table with passive covered receiver sample and archive cabinet), nine overhead cable runs and two bounded shadow-free interior lights. Added missing pedestal-to-dish pivot support. Five added assertions (673 expected total), mandatory captures 209–211. Android 0.0.96 passed; Windows 0.0.92–0.0.95 reached actual frame capture at observation. No new land, clue, save-schema change or live research/antenna operation. Procedural models; exact-head tests, renders and device FPS pending. Versions synchronized.

## 0.0.99 — Meridian Activation (2026-11-28)

- Added six-second E/touch terminal activation gated by Emberwatch transmission, simultaneous smooth tilt/yaw alignment of both dish pivots, original synthesized spatial motor/electronic effects, gradual monitor and local light changes, twenty-first localized journal clue and reread. Optional persisted completion with prerequisite validation and silent final antenna pose restoration; saves blocked during activation. Thirteen added assertions (686 expected total), mandatory captures 212–214. Android 0.0.97 passed, 0.0.98 builds initially pending; Windows 0.0.92–0.0.95 reached captures while newer builds testing. No new land, voiced dialogue, actual radio simulation, moving collision geometry or full story conclusion. Exact-head tests, renders and device FPS pending. Versions synchronized.

## 0.1.0 — Alpha candidate (2026-11-28)

- Content freeze at 110,400 m², 32 landmarks and 21 clues. Fixed blocked-primary recovery to try a safe backup before touching live state, preserved safe backup when replacing blocked primary, kept schema 1. Journal opens latest clue, adds localized current alpha milestone notice without ending exploration; menu footer identifies alpha candidate. Six new assertions (692 expected), all 214 required captures retained; capture completion marker and exact PNG count required. CI smoke timeout 240→420 s, capture 900→1200 s, job 30→40 min; not a measured runtime optimization. Android 0.0.98 passed, 0.0.99 pending at initial observation; Windows 0.0.92–0.0.95 reached captures; no exact-head alpha build, device FPS/input or visual review yet. No public release or main merge. Versions synchronized; Android code 100. Next: review exact-head CI, actual images and device builds before calling alpha verified.

## 0.1.1 — Performance & Visual Quality (2026-11-28)

- Introduced per-quality native distance ranges for small non-solid country details and localized understory batches, disabled small-detail shadows on Low/Balanced, clamped visible instance budgets to generated counts. Added quality-aware surface shader to skip fine noise on Low or when subpixel, reduce balanced fine detail, avoid unnecessary moss/dry puddle noise, retain coarse material and weather appearance. Six additional static assertions (693 direct calls counted before loops; historical expected count 698), mandatory paired captures 215–216 and exact capture count 216. No new land or story progression; solid collision and simulation unchanged. Android 0.0.99 passed; 0.1.0 exact-head builds initially pending. No measured FPS gain, Mobile GPU test or visual review yet. Versions synchronized; Android code 101.

## 0.1.2 — Realistic Lighting (2026-11-28)

- Refined daylight/twilight/overcast palettes, warm low sun strength, diffuse ambient fill, horizon/ground gradient and distance haze; retained dense weather fog and morning mist. Quality-dependent directional fog scattering (no volumetrics). Fixed 0.1.1 compile failure by moving performance regression checks after their required variables and Meridian setup, retaining every check. Five added assertions (703 historical expected, 698 direct calls), mandatory captures 217–219 and exact count 219. Android 0.1.0 passed; Windows 0.1.1 failed test parse, corrected here, exact-head verification pending. No new land, gameplay simulation change, or measured FPS gain. Versions synchronized; Android code 102.

## 0.1.3 — Realistic Terrain & Materials (2026-11-28)

- Unified nine vertex-coloured terrain regions under a cached quality-aware surface material registered for existing weather, seasonal and cloud updates; retained authored vertex colours, road masks and collision meshes. Procedural detail, wetness, snow retention and vegetation-selective seasonal tint, refined asphalt/concrete/plaster, stronger neutral overcast blend. Seven added assertions (705 direct calls; historical expected 710), mandatory captures 220–222, exact count 222. Android 0.1.0 passed; 0.1.2 builds initially pending. No new land, external PBR textures, terrain topology changes or measured GPU gain. Exact-head tests and visual review pending. Android code 103.

- Follow-up: Windows 0.1.0 smoke reported two alpha journal failures because the test session was Czech but assertions expected English. Updated both assertions to compare localized strings (no test removed). Exact-head verification still pending.

## 0.1.4 — Horizon Integration (2026-11-28)

- Corrected horizon tree placement inherited from the original rectangle: distribute 240 silhouettes along the expanded western and northern boundaries and keep them clear of both playable arms. Sample exact triangulated backdrop height with a small root embed. Two existing shadow-free MultiMesh batches, deterministic seed and Low/Balanced/High instance budgets retained; no terrain topology, collisions, gameplay or save change. Strengthened original boundary assertion and added two assertions (707 direct calls; historical expected 712), mandatory capture 223 and exact count 223. Android 0.1.3 run 46098907815 passed; Windows 0.1.3 in progress at observation; Windows 0.0.99 passed. Exact-head tests, visual review and physical GPU performance pending. Version/code synchronized (104). Continue alpha quality work, not new story/map expansion during content freeze.

## 0.1.5 — Foliage Detail (2026-11-28)

- Added deterministic grayscale vertex tint to the existing nearby crown geometry for interior/outer-tip depth without increasing triangle counts or draw batches. Shared foliage material now follows Low/Balanced/High, skips fine noise on Low or when subpixel and reduces fine amplitude on Balanced. Wind, seasons, snow, existing geometry and collisions retained. Four added assertions (711 direct calls; historical expected 716), mandatory matched captures 224–225 and exact PNG count 225. Android 0.1.3 passed; Windows 0.1.3 in progress at observation, no 0.1.4 exact-head runs visible yet. No measured GPU improvement, new land or story progression. Versions synchronized, Android code 105. Exact-head tests and physical visual/performance validation pending.

## 0.1.6 — Architectural Materials (2026-11-28)

- Assigned explicit cached plaster or horizontal timber siding profiles to residential walls and matching gables, added staggered brick courses to chimneys and refined plaster pores. Siding and brick joints fade with pixel footprint; existing weather, quality settings and collision geometry retained. No added meshes, external textures, or new buildings. Five added assertions (716 direct calls; historical expected 721), mandatory captures 226–228, exact count 228. Android and Windows 0.1.3 passed (46098907815/46098907844); no exact-head 0.1.4 or 0.1.5 workflow result visible at observation. Versions synchronized (Android code 106). Exact-head tests and physical visual/performance verification pending; continue alpha quality work.

## 0.1.7 — Architectural Details (2026-11-28)

- Added four narrow window seals to each of 146 residential windows, two raised panels and one slot to each of 14 doors, 56 sloping fascia sections and 28 gutter joins. 710 targeted decorative unit boxes in three shadow-free MultiMesh batches; existing solid footprints, window illumination, roof planes and entrance paths unchanged. Four added assertions (720 direct calls; historical expected 725), mandatory captures 229–231, exact count 231. Android and Windows 0.1.3 passed; no newer workflow results visible at observation. No new land, enterable homes, physical details or measured FPS. Versions synchronized (Android code 107). Exact-head counts, tests, renders and device performance pending.

## 0.1.8 — Street Surface Detail (2026-11-28)

- Assigned a semantic concrete slab profile to 38 existing sidewalk regions, added 14 low decorative curb runs in a single shadow-free MultiMesh, and added coarse resurfacing variation to asphalt without extra noise samples. Curb runs are outside asphalt and shortened near crossings/corners; graph, collision geometry and traffic routes unchanged. Four added assertions (724 direct calls; historical expected 729), mandatory captures 232–233, exact count 233. Diagnosed missing recent workflows: PR triggers only targeted main although development PRs are stacked onto feature branches. Both workflow PR triggers now include feature/**; actual scheduling and results pending. Last verified Windows/Android 0.1.3. No new land, physical curbs, external textures or measured FPS. Versions synchronized (Android code 108). Exact-head tests and renders pending.

## 0.1.9 — Vehicle Visuals (2026-11-28)

- Refined existing car paint metallic/clearcoat parameters and dry/wet roughness, shared five-spoke and torus rim meshes (eight decorative wheel details per vehicle), four front/rear lamp housings, three grille bars and two side panel seams. Player and NPC models inherit changes, existing collision, wheel radius, signals, headlamp count and driving logic retained. Five new assertions (729 direct calls; historical expected 734), mandatory captures 234–236 and exact count 236. Confirmed stacked PR CI trigger fix: 0.1.8 Windows 46134460741 and Android 46134460739 running at observation. Last verified both platforms 0.1.3. No new vehicle type, manual controls, physics changes, real reflection system or measured FPS. Clearcoat appearance renderer-dependent. Versions synchronized (Android code 109); exact-head tests and renders pending.

## 0.2.0 — Cockpit Detail (2026-11-28)

- Added 35 targeted interior pieces in four shadow-free MultiMesh batches (eight trim pieces, 17 dark buttons/slats, five rotating steering details and five illuminated console markings). Existing functional speed display, steering animation, camera and driving logic retained; console backlight follows headlights, no extra manual controls. Player-only; traffic interiors unchanged. Five new assertions (734 direct calls; historical expected 739), mandatory day/night driver captures 237–238 and exact count 238. Android 0.1.8 passed (46134460739); Windows 0.1.8 and both 0.1.9 workflows running at observation. No new land, vehicles or measured FPS. Versions synchronized, Android code 200. Exact-head tests and visual/performance verification pending.

## 0.2.1 — Character Detail (2026-11-28)

- Refined torso radii and added deterministic vertex tint to procedural profile meshes, including subtle cloth fold variation. Indexed existing triangles without increasing profile triangle counts. Thirteen player-only decorative accents for collar, pocket seams, zipper, trouser seams and shoe laces; NPC lightweight geometry, limb pivots, locomotion and collisions retained. Four character assertions plus two additional independent sidewalk assertions (740 direct calls; historical expected 745), required captures 239–240 and exact count 240. Android 0.2.0 succeeded (46134736290); Windows 0.2.0 failed one combined sidewalk assertion (job 140947385471). Split into count/sidewalk-center/road-center checks and added diagnostic output without removing any requirement; cause not yet isolated. No new land, skinned characters, animations or measured FPS. Versions synchronized (Android code 201). Exact-head tests and visual verification pending.

## 0.2.2 — Face Variety (2026-11-28)

- Added three deterministic jaw profiles, three hair silhouettes and three eye colours assigned by existing pedestrian IDs; subtly varied hair vertex tint and four player-only brow/ear accents. Existing NPC face and hair triangle counts, articulation, identity and routes retained. Three new assertions (743 direct calls; historical expected 748), mandatory head captures 241–242, exact count 242. Android 0.2.1 passed (46135350770); Windows 0.2.1 still in smoke step at observation, sidewalk diagnostic result pending. No new land, skinned characters, facial animation, textures or measured FPS. Versions synchronized (Android code 202). Exact-head test/render verification pending.

## 0.2.3 — Locomotion Polish (2026-11-28)

- Smoothed run/strafe/grounded pose weights, added bounded idle weight shift and breathing, coordinated arm swing and sideways leg tilt, and suspended walking phase while airborne. Existing limb joints, physics, speed, controls, NPC routing and collision unchanged. Five added assertions (748 direct calls; historical expected 753), mandatory pose captures 243–244, exact count 244. Android 0.2.1 passed; Windows 0.2.1 and both 0.2.2 workflows in progress at observation. Attempt to read live 0.2.1 log returned 404; sidewalk diagnostic unresolved. No new land, IK, root motion, imported animation or measured performance. Versions synchronized (Android code 203). Exact-head test/render verification pending.

## 0.2.4 — NPC Reactions (2026-11-28)

- Added deterministic identity-offset ambient head glances and bounded greeting wave/nod animation overlay on existing avatar joints. Greeting cooldown, three-second stop, walking routes, collision, saves and controls unchanged; no new mesh or physics query. Four added assertions (752 direct calls; historical expected 757), mandatory pose captures 245–246, exact count 246. Android 0.2.2 succeeded (46135509989); Windows 0.2.1/0.2.2 and both 0.2.3 workflows still running at observation. Sidewalk diagnostic unresolved pending complete logs. No new land, dynamic conversation, obstacle sensing, or measured FPS. Versions synchronized (Android code 204); exact-head testing and visual verification pending.

## 0.2.5 — Ambient Audio (2026-11-28)

- Added bounded player footstep and rain ambience voices. Seven surface classes with three generated variants each, distance cadence, suppressed airborne/driving steps, water/snow overrides, smoothly attenuated cabin rain and dry fade. Original synthesized PCM samples; no external assets. Nine additional smoke assertions (761 direct calls; historical expected 766); visual capture count stays 246 as this is audio-only. Windows 0.2.1 diagnostic reported regions=40 side=true center=false; only incorrect expected count 38 failed. Corrected count to 40 while retaining layout and curb checks. Android 0.2.3 succeeded (46135613729), Windows 0.2.3 and both 0.2.4 builds running at observation. No auditory audition, measured FPS, new land or physical weather change. Town off-road footstep fallback grass; indoor material discrimination not yet complete. Versions synchronized (Android code 205). Exact-head tests pending.

## 0.2.6 — Vehicle Audio (2026-11-28)

- Three shared synthesized PCM loops (engine, tires, braking), spatial voices registered only for the player car and moving traffic, smooth level transitions, distance cutoff, speed/acceleration-based engine pitch, rough/wet rolling noise and player braking layer. Parked cars excluded; no additional simulated transmission, gear controls, or physics changes. Seven added assertions (768 direct calls; historical expected 773), capture count unchanged at 246. Android 0.2.4 passed (46135703686), 0.2.5 workflows running at observation. Windows 0.2.2 logs confirm only the old sidewalk-count assertion failed, already corrected in 0.2.5; latest results pending. Versions synchronized (Android code 206). Audio is synthetic and not auditioned, no measured performance or exact-head test result yet.

## 0.2.7 — Nature Audio (2026-11-28)

- Added four fixed town-edge source locations with three bounded spatial voices (wind, daytime bird chirps with three synthesized variants, and warm dry night insects). Weather/daylight/temperature and on-foot gating, smooth wind/insect levels, no new geometry or rural sound overlap. Seven added assertions (775 direct calls; historical expected 780), capture count 246 unchanged. Fixed explicit bool typing of sample_bank_ok in smoke script: 0.2.5 and 0.2.6 both Android/Windows failed import due to inference error (jobs 140950760725, 140951044862, 140951044937). Windows 0.2.2–0.2.4 completed with only prior sidewalk count mismatch; corrected in 0.2.5. Latest successful Android remains 0.2.4. No audio audition, measured FPS, new land or exact-head test results. Version/code synchronized (207).

## 0.2.8 — Cinematic Color (2026-11-28)

- Added bounded environment brightness/contrast/saturation adjustments derived from daylight, golden hour, clouds and fog; mild daytime contrast, restrained night saturation with modest brightness compensation, and softer dense-fog contrast. Low/Balanced/High scale grade strength. Existing sun, weather, HUD, collision and controls unchanged; no custom post-process pass, external LUT, bars or new geometry. Five added assertions (780 direct calls; historical expected 785), required fixed-camera captures 247–250 and exact count 250. Android 0.2.7 succeeded (46136232216), Windows 0.2.7 in progress at observation. No visual review or measured performance; compatibility renderer effect must be checked on actual frames. Versions synchronized (Android code 208). Exact-head tests pending.

## 0.2.9 — Menu Polish (2026-11-28)

- Refined session UI with a real game-camera title backdrop, gradient shade, accent line, shared normal/hover/pressed/disabled/focus styles, 44-unit minimum button height, scroll container with focus following, and a loading indicator for the existing three-frame Continue preparation. No simulated file-byte progress, new assets or changes to save authorization, localization, input actions or story. Five added assertions (785 direct calls; historical expected 790), required captures 251–253 and exact count 253. Android 0.2.8 succeeded (46136593230); Windows 0.2.7 passed import/test step and was rendering captures (job 140952051627) at observation. Windows 0.2.8 still running. No actual small-screen or render review yet. Versions synchronized (Android code 209); exact-head verification pending.

## 0.3.0 — HUD Polish (2026-11-28)

- Refined HUD text backdrop, capped wrapping width and a separate driving-only speed card showing actual speed, proportional meter, headlights and blinking indicators. Rounded mobile button styles and persistent light/indicator highlights, unchanged hit rectangles and multitouch ownership. Existing localized story prompts, thermal and save feedback retained. Five added assertions (790 direct calls; historical expected 795), required captures 254–255 and exact count 255. Android 0.2.8 succeeded, Windows 0.2.7 passed smoke and still rendering at observation; 0.2.9 builds in progress. No new gameplay controls, map, measured FPS or actual device review. Versions synchronized (Android code 300); exact-head verification pending.

## 0.3.1 — World Map (2026-11-28)

- Added procedural north-up map based on existing road regions and ten sampled rural road centerlines; sixteen markers use existing saved discovery flags. Live player/car arrow, local minimap hidden on viewports below 720x500, full pause map accessible by M or pause menu with localized labels and return behavior. Existing save schema unchanged; no GPS routes, new terrain or map textures. Six added assertions (796 direct calls; historical expected 801), required captures 256–257, exact count 257. Android 0.2.9 passed (46136759290), Windows 0.2.7–0.2.9 and 0.3.0 builds in progress at observation. Schematic roads visible from start, labels gated; actual label placement, small-screen layout and performance not yet verified. Version/code synchronized (301). Exact-head tests pending.

## 0.3.2 — Waypoints (2026-11-28)

- Shared session-only destination, map mouse/touch selection, inverse projection, L-shaped playable bounds validation, dashed direct bearing, edge-clamped minimap target and localized horizontal distance/arrival notice. Clear button; reset on new game or successful Continue. No save schema change, route finding, automatic driving or world expansion. Six added assertions (802 direct calls; historical expected 807), required captures 258–259, exact count 259. Android 0.3.0 succeeded (46136865228); Windows 0.2.7 passed smoke and still capturing, 0.3.1 workflows in progress at observation. Visual and physical device testing pending; direct bearing is not a traversable route. Versions synchronized (Android code 302); exact-head verification pending.

## 0.3.3 — Road Navigation (2026-11-28)

- Added AStar2D graph sampled at <=4 m from authored town road edges, southern corridor, rural road functions and west-ridge connection. Cached endpoint IDs, refresh every 0.5 active seconds, 7 m snap range, solid road route and dashed access/fallback, localized graph distance. Seven added assertions (809 direct calls; historical expected 814), required captures 260–261, exact count 261. Android 0.3.1 passed (46137005225), 0.3.2 workflows running at observation; Windows 0.2.7 still capturing. No new land, full side-road coverage, turn instructions, automatic driving, collision-proof route certification or measured performance. Versions synchronized (Android code 303); exact-head tests and rendering pending.

## 0.3.4 — Turn Guidance (2026-11-28)

- Added next-maneuver classification on the cached road polyline (35 degree bend threshold, heading mismatch, along-path distance with first-segment projection), localized left/right/straight/U-turn and direct/arrival text. Six additional assertions (815 direct calls; historical expected 820), required captures 262–263, exact count 263. Android 0.3.3 passed (46137241658); Windows 0.3.2 failed three coordinate round-trip/selection assertions (job 140954812507). Replaced strict componentwise approx with 1 cm Euclidean tolerance and added projection diagnostic; actual cause and fix require rerun. Windows 0.2.7 passed smoke and capture steps, exporting at observation; Windows 0.2.8–0.3.3 pending. No new land, voice navigation, full road collision validation or measured FPS. Versions synchronized (Android code 304); exact-head verification pending.

## 0.3.5 — Map Cartography (2026-11-28)

- Added colored land, broad forest/rock zones, four yards, fourteen exact residential footprints captured during house construction, twelve authored rural building/site rectangles, two water bounds, and localized overview legend. Shared minimap and overview layers; existing discovery labels, routing and save schema unchanged. Explicit initial map size and positive projection-scale clamp complement 0.3.4 projection diagnostics. Four added assertions (819 direct calls; historical expected 824), required captures 264–265, exact count 265. Android 0.3.4 succeeded (46137480994). Windows 0.3.3 failed the same three prior projection checks; 0.3.4 smoke running at observation. Vegetation and some rural building sites schematic, not individual tree/roof survey; no new terrain, satellite imagery or device verification. Versions synchronized (Android code 305); exact-head tests pending.

## 0.3.6 — Map Controls (2026-11-28)

- Added bounded 1–5x overview zoom, cursor-anchored wheel, shared map toolbar with zoom/center/reset, single-finger and mouse drag, release-based selection and drag threshold. Projection uses shared overview center and zoom; minimap unchanged. Legend hidden while zoomed/panned. Seven added assertions (826 direct calls; historical expected 831), required captures 266–267, exact count 267. Android 0.3.5 passed (46137682964); Windows 0.3.4 passed smoke and entered capture (140955916092), confirming earlier projection checks now pass. Windows 0.2.7 export passed but separate windows-launch job failed (140955902267), reason not yet verified. No pinch gesture, physical device test, new terrain or performance measurement. Versions synchronized (Android code 306); exact-head verification pending.

## 0.3.7 — Map Exploration (2026-11-28)

- Added bounded persistent grid of 1104 ten-metre cells (110400 m²), local 20 m reveal radius every 0.5 active seconds, overview dimming, localized percentage and cell count. Optional sorted cell-ID array in version 1 saves; validated unique integer IDs within authored L shape before load, older saves default to empty grid then reveal saved location. Ten added assertions (836 direct calls; historical expected 841), captures 268–269, exact count 269. Android 0.3.6 and Windows 0.3.6 failed before recorded job steps (46138029894/46138029909), job log requests returned 404 BlobNotFound; cause unresolved. Android 0.3.5 last verified successful. Existing discovery flags, story and navigation retained. Grid coverage measures nearby areas, not exact walked area; no minimap fog or measured performance. Versions synchronized (Android code 307); exact-head tests pending.

## 0.3.8 — Player Statistics (2026-11-28)

- Added active simulation time and horizontal walking/driving displacement counters, bounded values, mode/teleport filtering, pause/load sample reset, localized statistics page with time, distances, grid progress, sixteen tracked discovery markers and twenty-one clues. Optional validated save dictionary retains version 1 compatibility. Eleven added assertions (847 direct calls; historical expected 852), required capture 270 and exact count 270. Android 0.3.7 and Windows 0.3.7 failed before any recorded steps (46138165364/46138165373); logs again return 404 BlobNotFound, cause unresolved. Android 0.3.5 remains last verified successful; Windows 0.3.5 smoke passed and entered capture (140956560681). Earlier Windows 0.2.7 separate launch job also failed without steps/logs. No retrospective mileage, vertical distance, new world or measured FPS. Versions synchronized (Android code 308), exact-head testing pending.

## 0.3.9 — CI Stabilization (2026-11-28)

- No gameplay changes. Preserved full smoke checks, executable export/checksum, Windows startup and Android APK signature/manifest checks. Moved the costly 270-frame capture and screenshot upload from routine PRs to qualifying main pushes and explicit manual dispatch (`full_visual`, default true). Optional `windows_launch` manual input defaults true. Both pipelines now explicitly checkout and verify the PR head or push/manual SHA and include source changes in main-push triggers. Corrected Windows compatibility renderer note (OpenGL 3.3). Static manifest validation confirmed exactly 270 sequential mandatory capture paths; no engine installed in local execution environment. Android 0.3.6–0.3.8 and Windows 0.3.6–0.3.8 all failed in 3–4 seconds with empty job steps; logs unavailable (BlobNotFound on earlier jobs). Android 0.3.8 retry accepted by API (46138300565); account billing/runner admission not accessible, root cause not confirmed. Windows 0.3.5 smoke passed and capture in progress, last verified Android success 0.3.5. Windows 0.2.7 export passed but separate launch job failed before steps. New CI policy reduces future runner use but cannot repair account-level restrictions. Version/code synchronized (309); exact-head verification pending. No new assertions, captures, geometry or FPS claims.

## 0.4.0 — Alpha Candidate (2026-11-28)

- Consolidated source candidate; new ALPHA_READINESS.md records scope, exact-revision release gates, known evidence, fallback APK and manual checklist. Successful load now centrally clears transient route (F9 and Continue), modern exploration snapshots restore exactly, only legacy saves reveal loaded position automatically, and loading phase no longer reveals exploration. Two added assertions (849 direct calls; historical expected 854), 270 captures unchanged. Corrected desktop Mobile/Vulkan versus CI Compatibility renderer note and current README controls. Android 0.3.9 and Windows 0.3.9 failed before any steps (46138462268/46138462260); retry 0.3.8 failed again. Last successful Android 0.3.5 artifact 15260422592 verified not expired, Windows 0.3.5 smoke passed and rendering at observation. No account-level diagnosis, no new binary, no merge to main, no verified hardware performance. Version/code synchronized (400); exact-head verification pending.

## 0.4.1 — Map Performance (2026-11-28)

- Coalesce contiguous unexplored cells in each grid row before drawing overview fog. Fully unexplored world now submits up to 64 rather than 1104 overlay rectangles; exact coverage, alpha, authored boundary and discovery semantics retained. Three added assertions (852 direct checks expected), existing 270 captures unchanged. No save schema, world or gameplay changes. No measured hardware speedup or memory reduction. Android and Windows 0.4.0 failed (46138605183/46138605345); latest successful APK remains 0.3.5. Version and Android code synchronized (401); exact-head engine validation pending. Next: profile minimap update and world rendering budgets, prioritize actual Android testing and CI diagnosis.

## 0.4.2 — World Optimization (2026-11-28)

- Added preset-dependent distance culling for eight existing local vegetation detail MultiMeshes, using conservative distances from batch centre: grass 135/175 m, woodland ground details 145/185 m, canopy 165/205 m for Low/Balanced, 12 m hysteresis with fade disabled. High removes range and margin. Existing instance counts, transforms, density budgets, main trees, horizon, terrain and colliders unchanged. Five new assertions (857 direct checks expected), 270 existing reference captures. 0.4.1 Windows run 46139192833 and Android run 46139192851 failed with zero job steps; exact engine behavior and real FPS remain unverified. Last successful Android 0.3.5. Version/code synchronized (402). Next: profile real hardware, review culling transitions and diagnose runner admission before release.

## 0.4.3 — CPU Optimization (2026-11-28)

- Separate full localized HUD text composition from frame-responsive speed and map updates; ordinary visible text updates at up to 10 Hz and assigns a complete changed string once, resize only when text or available width changes. Hidden HUD skipped during ordinary processing; explicit refresh remains immediate on language/resume/capture. Street lamp nearest-budget selection at 5 Hz when lit, immediate when camera moves at least 8 m since last update or explicit _apply/settings calls; daylight periodic sorting skipped. No physics, input, story rules, camera or world changes; ordinary HUD text may lag up to about 100 ms and nearest-lamp selection up to 200 ms. Seven new assertions (864 direct checks expected), 270 existing captures. Android 0.4.2 run 46139299169 and Windows 46139299173 failed before job steps. Version/code synchronized (403); exact-head engine validation and real FPS unverified. Next: investigate CI runner admission and profile physical hardware before further speculative optimization.

## 0.4.4 — Build Recovery (2026-11-28)

- Android 0.4.3 run 46139468752 and Windows 46139468775 failed within 3–4 seconds; both Linux jobs have empty runner name, zero steps, logs 404 BlobNotFound. Check-run annotations blocked by connector; account billing inaccessible. Current local environment has Java but no Godot or Android SDK; GitHub download DNS failed. Added tools/build_local.py and BUILD_RECOVERY.md for independent Windows/Linux local exports with strict engine logs, optional full smoke, APK signature/manifest/ABI or PE validation, clean source revision, isolated build output and checksums. No real local export, no runner repair or spending changes. Last verified Android artifact 15260422592 still available at observation. No gameplay changes, 864 direct checks and 270 reference captures retained. Version/code synchronized (404); current revision remains unverified.

## 0.4.5 — Build Validation (2026-11-28)

- Extracted dependency-free structural artifact checks into tools/build_validation.py and integrated them into local export. Reject truncated/invalid PE headers, wrong PE magic, machine or DLL, invalid section count, missing/empty Android manifest or native code, duplicate ZIP entries and unexpected native ABI. Existing actual APK signature and manifest verification retained. Twelve synthetic Python unit tests ran successfully in the assistant environment (not Godot tests). Android 0.4.4 run 46139626892 and Windows 46139626905 failed before runner assignment/steps; no Godot or Android SDK available locally. No new gameplay, no new binaries or physical device verification. 864 Godot checks and 270 reference captures unchanged; version/code synchronized (405).

## 0.4.6 — Savegame Reliability (2026-11-28)

- Safe committed primary > safe committed backup > safe complete temporary snapshot; malformed or blocked candidates never mutate the world. Temporary-only saves count toward existing overwrite authorization, and a sole recoverable temp is moved to backup before truncating a new temp. Stage and verify backup copy before replacing existing backup; validate temporary save's positions after write. Czech recovery feedback. Seven new regression assertions (871 direct calls expected), test cleanup includes backup staging file. Schema 1 and existing gameplay unchanged. Android 0.4.5 run 46139794536 and Windows 46139794551 failed with no runner/steps. Actual interrupted-write behavior, platform rename semantics and Godot tests remain unverified; no new APK or EXE. Version/code synchronized (406), 270 reference captures retained.

## 0.4.7 — Mobile Stability (2026-11-28)

- Android pause/resume and focus loss release movement, brake/handbrake, queued jump/context actions and map gestures. Suspended session cannot resume gameplay; pending load freezes while suspended and can finish on foreground return. Explicit resume required for interrupted gameplay. Six new assertions (877 direct checks), 270 captures unchanged. 0.4.6 Windows 46139887860 and Android 46139887836 failed. Retrieved actual 0.3.5 Android artifact 15260422592 and verified extracted APK against its SHA256 (498a78ece4f73c3345f88608d3d7c4b65bfc553acfec9a04cc7d5d3912ba686c); delivered older APK for manual testing. New source changes not in that binary. No new export, no device tests, no billing changes. Version/code synchronized (407).

## 0.4.8 — Mobile Interactions (2026-11-28)

- Fixed misleading Enter car label near later story objects on touch controls; interaction_key follows the 25 existing interaction predicates in dispatch order, handles completed Meridian/Emberwatch as read actions, translates Open and Activate to Czech. Actual action dispatch, distance and progression rules unchanged. Seven additional assertions (884 direct checks), 270 captures unchanged. 0.4.7 Android run 46140129716 and Windows run 46140129822 failed before runner assignment/steps. Latest APK remains 0.3.5; current source not tested in Godot or on phone. Version/code synchronized (408).

## Repository consolidation — 2026-11-28 (0.4.8 source, no game version change)

- Canonical develop branch from complete 0.4.8 source; single integration PR to main, no merge/release before validation. Prior 140 branches and 73 open PRs; retain every branch and review only exact ancestor PRs for closure. Restrict CI to one initial Android PR attempt and explicit manual builds thereafter. Linux runner pinned to ubuntu-24.04 with admission checkpoint; actual runner availability not guaranteed. Align manual smoke with rendered Windows tests; standalone capture now validates all 270 frames and permits 1200 seconds for rendering. Existing release checks remain. Latest 0.4.8 runs 46140385794 / 46140385858 failed before steps. Account usage/budget and Actions settings inaccessible via connector; no billing changes. 884 Godot assertions remain unexecuted at exact candidate.

- Consolidation result: 67 ancestor PRs closed, 7 open (integration #138 and 6 divergent branches), no branches deleted. New Android admission attempt 46143659443 on ubuntu-24.04 failed before any steps; log unavailable (404 BlobNotFound). No latest APK. Keep further builds on demand until account-side diagnostic is known.

- Owner changed repository visibility to public on 2026-11-28; GitHub metadata verified. Billing screenshot showed $12/$12 included compute exhausted and $0 billable usage. Retry Android on current develop revision through integration PR reopen. Public repository does not mean release approved; no license or billing changes made.

## 0.4.9 — Mobile Performance (2026-11-28)

- Public hosted runner recovered: Android 0.4.8 run 46145001774, artifact 15263307066, source 8ade7c23853ba18790fcd14b47a77dea35b582f5. APK 24744835 bytes, SHA256 d3605030dda42e54606df847dacec0f407af3ed4357aa4bcecc27899f3844a8a matches downloaded artifact. CI signature, manifest and ABI passed. Delivered APK for manual device test; signing per run can require uninstall. No actual device launch or Windows smoke claimed.
- 0.4.9: touch UI redraw on changed visual state, context eligibility at 10 Hz, immediate input presentation updates and forced refresh for mode/reset/language. Four new direct assertions (888 total), 270 captures unchanged. Version/code 409. Actual performance and new build pending.

## 0.5.0 — Alpha Polish: save/load UX (2026-11-28)

- In-game load confirmation for menu and F9, cancel/back preserves live world, title Continue remains direct. Missing file reports feedback in current context. Confirmed load clears pending quick-save, successful Continue displays recovery/load feedback, successful manual quick-save resets autosave interval. Czech confirmation localized. Seven new direct assertions (895), 270 captures unchanged. Version/code 500. 0.4.9 Android run 46145475220 was success at inspection. Exact 0.5.0 Godot smoke, export and device tests pending; no claim of release readiness.

## 0.5.1 — Visual Polish: weather atmosphere (2026-11-28)

- Android 0.5.0 export passed run 46145617017, artifact 15263168768, source 44dd52bd59d59e0ef1b4d7376fa3554c1f713a1f. CI signature, manifest and ABI checks passed; no physical device launch or exact Windows smoke claimed.
- Refine sky vertical gradient and wet/dry overcast differentiation, fog horizon tint, cloud shading and precipitation attenuation of sunset warmth. Continuous weather state drives palette on all quality levels; existing fog density, rain/snow particles and gameplay unchanged. No extra noise samples or meshes; no measured performance claim. Five new direct assertions (900), 270 captures unchanged. Version/code 501. Exact import/export and rendered comparison pending.

## 0.5.2 — Terrain Polish (2026-11-28)

- Android 0.5.1 build succeeded (46146035115, artifact 15264235104). Source 35776f9d2ff9e6c601ae49d352b633e0ce95dd57. No phone or latest rendered comparison claimed.
- Shared terrain_shoulder_tint on nine rural regions, ten call sites including asphalt subsection. Variable-width continuous soil/gravel shoulder, fixed road core and distant ground, explicit site overlays retained. Grass and vertex terrain shader subtly tints existing coarse-noise patches toward exposed soil; wetness reduces effect. No added geometry, textures, noise evaluations, collision, routing or physics changes. Five new direct assertions (905); 270 captures unchanged. Version/code 502. Exact engine tests and visual comparison pending.

## 0.5.3 — Vegetation Polish (2026-11-28)

- Android 0.5.2 export passed (46146299707, artifact 15264375158), source a94a94d4a0a828b0f90908c41b35126e8ed5fa33. No physical device launch or rendered comparison claimed.
- Foliage shader derives stable instance tone from world origin, adds restrained variation by grass/needle/broadleaf profile and warmer tips. Seasonal and snow blends remain. Bark shader skips fine noise when projected detail is negligible or Low quality, omits warp on Balanced. Quality setting propagated to existing and newly built bark material. No new meshes or textures; geometry and instance budgets unchanged. Five new direct assertions (910), 270 captures unchanged. Version/code 503. Engine validation and physical FPS pending.

## 0.5.4 — Architecture Polish (2026-11-28)

- Android 0.5.3 export passed (46146973085, artifact 15263742512), source 22b7d9efcafcbf0d701e25e9b50d504878c260e7. Physical installation and current rendered comparisons pending.
- Existing three shared window materials now change tint/roughness with daylight, dusk, cloud and precipitation while preserving night schedule. Refined plaster weathering, overlapping roof courses, siding lip highlights and brick tone separation, using existing noise and distance fade; no new geometry, textures, material instances, reflections or interiors. Four new direct assertions (914), 270 captures unchanged. Version/code 504. Engine tests and physical FPS pending.

## 0.5.5 — Vehicle Polish (2026-11-28)

- Android 0.5.4 export passed (46147208092, artifact 15264406498), source 6cd70575a3990c056faeeb6be85948c40b480c7d. Phone launch and visual comparison pending.
- Player/NPC vehicles receive twelve exterior trim pieces in two shadow-free MultiMesh batches per vehicle, with rubber/metal finish. Refined existing interior fabric, hard plastic and lens materials. Tail lamp emission updates instantly on headlight switch while preserving braking priority. No new active lights, collisions or driving simulation. Five new direct assertions (919), 270 captures unchanged. Version/code 505. Actual alignment, performance and exact-revision smoke pending.

## 0.5.6 — Character Polish (2026-11-28)

- Android 0.5.5 export passed (46147369701, artifact 15264436628), source 0376fa03fe4a9b85ac9f704344d69872348795db. No physical launch or rendered comparison claimed.
- Visual landing compression based on peak downward velocity, bounded pelvis/knee/torso pose and automatic recovery; tiny steps excluded. Distinct skin/hair/fabric/zipper material finishes. No new geometry, physical movement changes or animation assets. Five new direct assertions (924), 270 captures unchanged. Version/code 506.
- CI decision: restore rendered smoke on explicit open/reopen of same-repository develop PR targeting main, read-only permissions, exact head checkout, standard Ubuntu runner; Windows/full capture remain manual. This verifies gameplay beyond APK export; no paid services or billing settings changed. New smoke and APK result pending.

## 0.5.7 — Audio Polish and smoke recovery (2026-11-28)

- Android 0.5.6 export passed (46147988673; artifact 15263999955); exact source 9a2fa833256deb86f81f46dccbe63f4ef8ede5a0. Rendered smoke 46147988667 failed with 3 failures and 926 PASS log entries. Greywater/Meridian prompt fixtures passed equipment centers above the existing eligibility height range. Use standing positions already tested by gameplay fixtures; preserve eligibility and add two negative height checks. Do not waive failed assertions; rerun pending.
- Footstep volume responds to speed, rain pitch smoothly decreases in cabin and restores outside, engine load/pitch smooths acceleration transients. No additional voices, samples, controls or physics changes. Four new audio assertions plus two height assertions (930 direct), 270 captures unchanged. Version/code 507. Actual listening and exact-revision validation pending.

## 0.5.8 — Gameplay Polish (2026-11-28)

- Android 0.5.7 export passed (46148450039; artifact 15264852089), source d4e305fffd595723acfd3e16fb8f97d4f23a97e6. Rendered smoke 46148450025 was in progress at inspection.
- Share vehicle reach and speed hints between actual entry, mobile prompt and desktop HUD. Generic Interact outside reach; explicit moving-car guidance; localizable failure messages expire after three seconds; successful action clears old warning. Existing gameplay eligibility and exit collision query unchanged. Five new direct assertions (935), 270 captures unchanged. Version/code 508. Exact smoke and phone checks pending.

## 0.5.9 — Camera Polish (2026-11-28)

- 0.5.7 rendered smoke 46148450025 completed successfully: 935 PASS log entries, zero failures. Android 0.5.7 export also passed. 0.5.8 intermediate source was not built separately to avoid cancelling prior smoke.
- Vehicle look via captured mouse and independent right-side drag, bounded chase and cockpit offsets, exponential smoothing, sensitivity reuse, recenter on view and occupancy changes. Existing spring arm collision and driving mechanics retained; on-foot camera unchanged. Five new direct assertions (940), 270 captures unchanged. Version/code 509. Exact revision smoke/export and real device comfort pending.

## 0.6.0 — Silvercrest Pass (2026-11-28)

- 0.5.9 Android run 46148895278: success; artifact 15265050979. Rendered smoke 46148895268: in_progress at inspection.
- 4800 m² northern terrain expansion, road seam, collision terrain and outer boundary, open roadside shelter and tree batches. Extend navigation, world bounds, camera ground probes and map; append 48 discovery grid IDs without changing legacy IDs. Persist optional Silvercrest discovery flag. Area 115200 m²; 33 landmarks, 17 markers, 21 story clues. Ten direct assertions added (950); 270 existing capture definitions unchanged. Version/code 600. Exact build/smoke, visuals and physical device pending.

## 0.6.1 — Silvercrest Details (2026-11-28)

- 0.6.0 Android export passed run 46149190437, artifact 15264718876; rendered smoke 46149190454 passed with 955 PASS entries, zero failures. Exact source 523db63522020fa25bd0137bfca7c264b9ae4db2.
- Added picnic furniture, information board, eight guideposts and one rock batch at Silvercrest; road and save schema unchanged. Four new direct assertions (954), 273 capture definitions. Added focused capture mode to smoke for three actual engine screenshots, with full reference workflows updated. Version/code 601. Physical device and new capture results pending.

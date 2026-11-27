# Roads Yet Unknown (working title)
A FOXEY Games project. Private development repository.

## Prototype 0.0.36 (development branch)
Godot 4, GDScript, Mobile renderer. Godot 4.3 is the initial CI test baseline; the first automated Windows export and headless startup have passed.

### Run locally
Download the repository, extract it, open Godot Project Manager, Import the root project.godot, then press F6 only for the current scene or F5 to launch the game.

### Desktop controls
WASD movement, mouse look, Shift sprint, Space jump, V toggles FPS/TPS, Escape releases mouse; click to capture again.

### Touch controls (untested)
Left drag moves, right drag looks. On-screen buttons for jumping, sprinting and switching view.

### Validation
Actions → Godot smoke test. Runs on relevant main-branch changes and can be dispatched manually. Includes headless import/startup and basic movement, sprint, avatar animation, camera and collision assertions. Not a visual or physical-device input test. The PR Windows build workflow passed all 69 gameplay, landscape, material, character, vehicle, cockpit, handling, NPC, traffic and road network assertions using software OpenGL Compatibility, generated screenshots and successfully exported and launched a Windows executable headlessly. One known dummy renderer teardown diagnostic is explicitly reported as a warning; physical-device rendering/input remain unverified. The separate legacy headless smoke workflow may still report that renderer issue.

See DEVELOPMENT_STATUS.md for the design and actual implementation status.

### Rendered screenshots
Actions → Godot visual capture → Run workflow. Downloads actual engine-rendered PNGs as an artifact when successful. Software OpenGL Compatibility rendering is used in CI; this is not the target Mobile renderer. Screenshot generation verified via Windows build workflow.

The procedural articulated avatar is temporary, not a finished realistic character. Jump uses a fresh key press rather than repeated hopping on a held key.

The test street now contains three related house styles with detailed exterior trim. Interiors and production-quality meshes are not implemented.

Street furnishings include ten marked parking bays, eight front gardens, four benches, six bins and one pedestrian crossing. Parking spaces are visual only; there are no vehicles or parking rules yet.

### Windows standalone build (no Godot editor required to play)
Open Actions → Windows prototype build → select a successful run (or Run workflow on main). Download the RoadsYetUnknown-Windows-x64 artifact, extract the archive and launch RoadsYetUnknown.exe. The build is unsigned and private; the included SHA256SUMS.txt and SOURCE_COMMIT.txt identify the binary and source revision. It uses the Mobile renderer and requires compatible graphics drivers. Builds run automatically on changes to the preset/build workflow, and otherwise only on manual request to limit CI usage. The workflow must pass the smoke tests before export. Verified build: https://github.com/FOXEY-CZ/Open-World-Game/actions/runs/46051445101 (artifacts expire 2026-12-04). The Windows launch test is headless, not a graphics benchmark.

0.0.8 landscape: three procedural tree silhouettes, batched near/far vegetation, and a non-playable rolling terrain backdrop. Automated rendering and landscape assertions passed; actual screenshots inspected. Real GPU performance remains unverified, and the assets are still prototype quality.

0.0.9 material pass: separate procedural profiles for grass, asphalt, concrete, plaster, roofing and road paint; reduced concrete/plaster brightness, distinct weathering, and distance-filtered roof tile detail. Automated validation passed and actual rendered captures inspected. Physical GPU performance remains unverified. These are procedural materials, not scanned textures.

0.0.10: original procedural ring-mesh character, clothed proportions, face and clothing details, ankle joints and improved locomotion. The fourth character close-up capture and both additional assertions passed in the Windows build workflow. This is not a continuous skinned production model.

0.0.11 adds one original prototype car behind the spawn point: approach it and press E to enter, WASD to steer/accelerate/reverse, Space to brake, E again while stationary to exit. Touch drag and entry/brake buttons are implemented but not device-tested. Kinematic flat-road motion, swept body collision and chase camera; no suspension, traffic, cockpit or seated driver model. All nine vehicle assertions and the fifth driving screenshot passed CI validation. Physical Windows GPU and touch input remain untested.

0.0.12 adds a tapered procedural body shell, transparent cabin panels, seats, dashboard, animated steering wheel, live digital speed display and driver camera. Press V while driving (or the FPS/TPS touch button) to toggle the cockpit view. All six rendered captures and five additional cockpit assertions passed CI. Cockpit visual review identified framing and interior trim limitations. No seated driver, operational mirrors, door animation or simulation-grade vehicle physics yet.

0.0.13 adds adjusted driver camera, dashboard and door/roof lining, headlights (L), automatic braking/reversing lamps, stronger handbrake (Shift), rotation clearance guard and impact telemetry. All six new assertions passed CI; revised cockpit capture reviewed. Handling is still kinematic, not a drift or suspension simulation; touch controls remain untested on devices.

0.0.14 adds four named pedestrians with differing outfits, speeds and identity metadata, sidewalk patrol routes, obstacle yielding and a short greeting. Approach a pedestrian and press F (or Talk on touch); proximity and line of sight are checked. NPCs pause and turn toward the player before resuming patrol. All eight extra assertions and the seventh actual render passed CI; NPC screenshot inspected. NPCs currently yield to the player/car but do not physically block them. Jobs are identity metadata only; no traffic crossing, schedule, persistent relationship, voice, or general navigation mesh yet.

0.0.15 adds two autonomous traffic cars with opposite right-hand lanes, speed control, swept obstacle detection, braking lights and guarded endpoint recycling. All eight new checks and the eighth rendered screenshot passed CI; actual traffic screenshot reviewed. Traffic models reuse simplified exterior geometry without cockpit/cameras. The prototype road has no intersections; vehicles stop at obstructions rather than overtake. Original movement tests isolate ambient traffic, followed by dedicated player-collider traffic tests.

0.0.16 expands the playable rectangle from 120 x 100m to 160 x 100m. A road graph with six junctions and seven bidirectional edges generates two connected loops, sidewalks, lane markings and crossings. Six extra houses bring the total to 14. All eight new road graph and player driving checks and the ninth actual render passed CI. Traffic still uses its verified original straight lane/recycling controller; turning and intersection priority remain future work.

0.0.17 replaces endpoint recycling with two continuous right-hand traffic loops generated from graph junctions, rounded corner paths, corner speed control, swept collision checks and animated steering. Player vehicle starts in a parking bay. The previous recycling assertion becomes a continuous route-seam assertion, plus five extra checks (74 expected total). All 74 assertions and tenth actual render passed CI. No intersection priority, overtaking, lane changes or physically simulated steering yet.

0.0.18 adds four US-inspired YIELD and SPEED LIMIT 30 km/h signs, shared-junction NPC reservations and flashing left/right/hazard indicators. Player controls: Q left, R right, H hazards (press again to cancel); touch buttons included. NPCs signal upcoming turns automatically. All 85 assertions, eleven actual renders and Windows startup passed CI. US-inspired English signage and future US-style traffic signals are the approved fictional-country design; speed remains metric and the existing yellow center/white edge markings are retained. The 30 km/h signs are visual; player speed enforcement is not implemented. Priority applies only to the two current NPC routes; no player traffic law enforcement, general right-of-way, stop signs, traffic lights or automatic player signal cancellation yet.

0.0.19 introduces a continuous world clock (7200 real simulation seconds per game day), moving sun, warm twilight, dark blue night sky, interpolated ambient/fog colors and five automatic illuminated street lamps. HUD shows game time. All 94 assertions, sunset/night/sunrise captures and Windows startup passed CI; the three new frames were inspected. No moon, stars, weather, seasonal sun paths, vehicle automatic headlights or persistence yet.

0.0.20 adds a camera-relative 180-star batched field and stylized moon, three shared window lighting schedules, ten more street lamps (15 total, at most eight active nearby), and automatic NPC headlights with one beam per nearby vehicle and emissive lenses at distance. Player headlights remain manual. All 102 checks, sixteen actual renders, Windows export and headless startup passed CI; the two new night frames were inspected. No real moon phases, interior lighting simulation or measured device performance yet.

0.0.21 adds seeded automatic clear/overcast/rain/fog weather, 20-second profile transitions, weather-aware sun/sky/fog and NPC headlights, 320 camera-local CPU rain particles, and shared surface wetness that darkens and reduces roughness and dries after rain. HUD displays target weather. All 113 checks, twenty actual render captures, Windows export and headless startup passed CI; the four new weather screenshots were inspected. No volumetric clouds, actual puddles, splash collision, traction changes, snow or weather persistence yet.

0.0.22 links persistent road wetness to player braking, acceleration and steering response, and makes NPC traffic reduce target speed in wet/foggy conditions and look farther ahead for braking. Rain streaks align with velocity and wind gusts; particle budget unchanged. All 121 checks, 21 renders, Windows export and headless startup passed CI. Measured stop distances 3.25m dry / 5.276m wet at 36 km/h. This is a simplified flat-road kinematic grip model, not tire physics, hydroplaning or vehicle suspension. Wind currently affects rain only.

0.0.23 adds batched vertex-shader wind motion for existing tree crowns and shrubs, 480 rooted grass clumps in the outer verges and shared seasonal tint controls for future climate. All 126 checks, 23 renders, Windows export and headless startup passed CI. Trunk colliders remain static; no physically bending tree trunks, leaf shedding or seasonal calendar yet.

0.0.24 adds a provisional 360-day fictional regional calendar, four 90-day seasons, continuous seasonal foliage/grass palettes, distinct evergreen colors, temperature varying by season, time of day and weather, and HUD season/day/temperature. Starts in midsummer. All 136 checks, 27 actual renders, Windows export and headless startup passed CI; the four seasonal frames were visually inspected. Snow, leaf shedding, seasonal sunrise/sunset, regional climate migration and player temperature effects are not implemented yet.

0.0.25 introduces temperature-dependent rain/sleet/snow, 180 bounded local snow particles, normalized persistent snow cover with gradual accumulation and melting into surface moisture, upward-facing material snow on roofs/roads/foliage, distant hill tint, and snow-dependent grip and NPC speed. All 149 checks, 30 real render captures, Windows export and headless startup passed CI; the three winter frames were inspected. Measured full-snow braking from 36 km/h: 9.176m. Snow is a material layer, not physical depth or terrain deformation; no tracks, plowing, ice simulation or bare branches yet.

0.0.26 introduces seasonal daylight (8.5–15.5 hours in the prototype region), seasonal sun altitude, lightweight thermal exposure and three provisional insulation choices (O or touch Outfit), slower movement after prolonged heat/cold, and recovery in a vehicle. All 163 checks, 32 required renders, Windows export and headless startup passed CI. Clothing choices do not yet change visible models or require inventory; vehicles are idealized shelters. No health damage, death or medical temperature model.

0.0.27 adds manual local personal-world save/load (F5/F9 or touch Save/Load). Save while standing on solid ground with the car stopped. Versioned JSON records player pose, camera, outfit and exposure, parked car and lights, game day/time, weather transition, snow/wetness and exact weather RNG state. Temporary-file validation and previous-save backup recovery; reject malformed files and blocked positions. All 174 checks, 32 required renders, Windows export and headless startup passed CI, including eleven additional save-system checks. No automatic loading/saving, NPC persistence, cloud sync, or public-server trust of offline data yet.

0.0.28 adds the actual session entry scene, title menu (Continue/New game/Quit), Esc or touch Menu pause, save/load, autosave toggle and return-to-title confirmation. New sessions preserve existing files and require explicit consent before replacement; F5 and autosave cannot bypass the gate. Autosave attempts every 120 active seconds at safe grounded, on-foot, stopped-car points, retrying after 10 seconds when unsafe. Single local slot remains; no cloud or multiplayer. All 186 checks, 34 required frames, Windows export and headless startup passed CI; the actual menus were visually reviewed.

0.0.29 adds Czech/English interface localization and Settings language selection from the title or pause menu. Menu, HUD, weather, thermal status, touch labels and save feedback are translated; preference is stored independently in user://interface.cfg. English is the default. Eight new checks (194 expected total) and two localized menu captures await CI. First CI failed the live HUD localization check; explicit refresh and frame-based retest added. A separate title camera and hidden HUD improve menu presentation. Names, in-world English signage and existing bilingual NPC greetings remain unchanged; full dialogue localization and subtitles are future work.

0.0.29 verified: 194 checks, 36 rendered frames, Windows export and headless launch passed. 0.0.30 adds persisted Low/Balanced/High graphics budgets, 30/60/unlimited FPS cap, three look sensitivity options, immediate application and restore defaults. Nine new checks (203 expected total) and three new actual renders await CI. No measured hardware speedup, resolution scaling or renderer switch yet.

0.0.31 replaces fixed-position mobile buttons with a responsive drawn touch overlay, dynamic joystick, independent movement/look/action fingers, walking/driving contextual controls, held sprint/brakes and cancellation/reset on mode changes, pause and application focus loss. Save/load remains accessible through the menu. Twelve additional checks (215 expected total) and two forced-touch actual Godot screenshots await CI; physical Android touch behavior is not verified yet.

0.0.32 prepares the first native ARM64 Android development export, using Godot 4.3 prebuilt APK template, JDK 17 and Android SDK build tools 34.0.0. Android uses Compatibility rendering, landscape orientation, touch overlay, Low/30 FPS defaults for new settings, and system Back opens/closes pause instead of terminating. A separate GitHub Actions workflow builds and verifies the APK signature, manifest, ABI, archive and checksum. Temporary debug signing is per run, so replacing builds may require uninstalling and losing local save data. Not a Play Store release or a verified device launch. No network permission requested. Five additional game assertions plus separate APK validation await CI.

0.0.32 verified: 220 game assertions and 41 renders, Windows export/headless startup plus ARM64 Android APK signature, manifest and architecture verification. 0.0.33 extends the playable flat map south by 160 × 90 m (total 30,400 m²), with continuous road, Pineway Service, Alder Farm, rest area and 24 batched solid-trunk trees. Existing coordinates and v1 save schema retained; enlarged z bound. Nine new traversal/save tests (229 expected) and three real renders await CI. Landmarks are exterior-only; no refueling, agriculture, interiors or new NPC routes yet.

0.0.33 verified: Android run 46057383424 and Windows run 46057383696 completed successfully; merged into main.

0.0.34 adds roadside service signage, canopy and facade details, protective pump bollards, a solid farm equipment shed, 240 decorative crops in one MultiMesh, a picnic shelter and rest-area parking markings. World size unchanged. Two new assertions (231 expected total) for crop count and shed collision; existing countryside captures reused. New solid props may invalidate older saves at their precise locations; existing roads and schema unchanged. No refueling, farming, interiors or measured device performance. CI and visual review pending.

0.0.35 adds 240 distant tree silhouettes in two shadow-free MultiMesh batches with deterministic placement beyond the playable rectangle; Low/Balanced/High render 80/160/240 additional trees. Refined rolling backdrop heights and vertex color variation, while retaining flat playable ground and existing collisions. Three additional assertions (234 expected total); existing countryside renders cover the horizon. No new playable land, no authored final vegetation assets, and no measured device performance. Branch depends on unmerged 0.0.34 and is not yet validated.

Android 0.0.34 verification passed in run 46058761416. Version 0.0.35 adds two required comparative horizon captures (46 total); actual output pending.

0.0.36 adds 96 visible branch forks to 32 nearby deciduous trees in one MultiMesh using the existing trunk mesh; conifer tier crowns have deterministic slight offsets, rotations and oval widths. Existing tree locations, trunk collision, random sequence, material count and distant tree density retained. One new assertion (235 expected total). No final authored art or measured GPU performance; unverified branch depends on 0.0.35. No PR until prerequisite checks are reviewed.

Extended 0.0.36 with 444 non-colliding meadow details (360 grass clumps, 48 shrubs, 36 stones) in two rural greenbelts, using three MultiMesh batches, shared seasonal foliage materials and preset-dependent counts 118/266/444. Three additional assertions (238 expected total) and required meadow capture 47. Android 0.0.35 run 46059040694 passed, artifact 15226934640; preceding Windows builds pending. No new land or physical-device performance measurement. All 0.0.36 changes remain unverified.

Extended 0.0.36 with dedicated procedural cultivated soil and gravel material profiles (distance-filtered clods/aggregate, moisture darkening and roughness, existing snow response). Two connected gravel lane surfaces with decorative wheel tracks north of Alder Farm field; underlying flat collider unchanged. No surface-specific tire friction or physical mud/ruts. Two new assertions (240 expected total) and required actual frame 48. Visual quality and runtime remain unverified.

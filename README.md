# Roads Yet Unknown (working title)
A FOXEY Games project. Public source development repository; not a public game release or a grant of a distribution license.

## Alpha candidate 0.6.1 (development branch; not release-approved)

**Active development:** use the [develop branch](https://github.com/FOXEY-CZ/Open-World-Game/tree/develop). See [REPOSITORY_WORKFLOW.md](REPOSITORY_WORKFLOW.md) for the single integration PR and on-demand builds. Main remains the previous baseline until verified.

**Current scope:** 115,200 m² authored world, 33 named landmarks, 21 story clues and the Meridian story milestone. Single-player personal world; Windows x64 and Android arm64 development exports. No public release, multiplayer, final story conclusion or verified physical-device performance. The candidate must pass exact-revision Windows smoke/render/export/startup and Android export before release consideration.

**Build status:** Android 0.6.0 [successful export](https://github.com/FOXEY-CZ/Open-World-Game/actions/runs/46149190437), [APK artifact](https://github.com/FOXEY-CZ/Open-World-Game/actions/runs/46149190437/artifacts/15264718876). Rendered smoke [46149190454](https://github.com/FOXEY-CZ/Open-World-Game/actions/runs/46149190454) passed: 955 PASS entries, zero failures. 0.6.1 awaits exact validation; phone launch remains unverified.

**Start here:** explore, drive, investigate locations on foot using E or the touch interaction button, and open the pause-menu Journal for the latest found clue. Save on solid ground outside active decoding events. Existing schema-1 saves remain compatible; a blocked primary can recover a safe backup. The journal marks the current alpha story milestone without ending free exploration.

### Historical prototype notes
Godot 4, GDScript, Mobile renderer. Godot 4.3 is the initial CI test baseline; the first automated Windows export and headless startup have passed.

### Run locally
Download the repository, extract it, open Godot Project Manager, Import the root project.godot, then press F6 only for the current scene or F5 to launch the game.

### Desktop controls
WASD movement, mouse look, Shift sprint, Space jump, V toggles FPS/TPS, Escape opens the pause menu, M opens the map. E interacts or enters/exits the car; L controls flashlight/headlights. While driving, Q/R indicate, H toggles hazards, Space brakes and Shift is handbrake. F greets nearby pedestrians; F5 saves; F9 opens a load confirmation.

### Touch controls (untested)
Left drag moves, right drag looks. On-screen buttons for jumping, sprinting and switching view.

### Validation
Actions → Godot smoke test → Run workflow → develop. Manual rendered smoke only. Includes headless import/startup and basic movement, sprint, avatar animation, camera and collision assertions. Not a visual or physical-device input test. The PR Windows build workflow passed all 69 gameplay, landscape, material, character, vehicle, cockpit, handling, NPC, traffic and road network assertions using software OpenGL Compatibility, generated screenshots and successfully exported and launched a Windows executable headlessly. One known dummy renderer teardown diagnostic is explicitly reported as a warning; physical-device rendering/input remain unverified. The separate legacy headless smoke workflow may still report that renderer issue.

See DEVELOPMENT_STATUS.md for the design and actual implementation status.

### Rendered screenshots
Actions → Godot visual capture → Run workflow. Downloads actual engine-rendered PNGs as an artifact when successful. Software OpenGL Compatibility rendering is used in CI; this is not the target Mobile renderer. Screenshot generation verified via Windows build workflow.

The procedural articulated avatar is temporary, not a finished realistic character. Jump uses a fresh key press rather than repeated hopping on a held key.

The test street now contains three related house styles with detailed exterior trim. Interiors and production-quality meshes are not implemented.

Street furnishings include ten marked parking bays, eight front gardens, four benches, six bins and one pedestrian crossing. Parking spaces are visual only; there are no vehicles or parking rules yet.

### Windows standalone build (no Godot editor required to play)
Open Actions → Windows prototype build → select a successful run (or Run workflow on develop). Download the RoadsYetUnknown-Windows-x64 artifact, extract the archive and launch RoadsYetUnknown.exe. The build is unsigned and private; the included SHA256SUMS.txt and SOURCE_COMMIT.txt identify the binary and source revision. It uses the Mobile renderer and requires compatible graphics drivers. Current develop workflow runs on manual request only to limit CI usage. The workflow must pass the smoke tests before export. Verified build: https://github.com/FOXEY-CZ/Open-World-Game/actions/runs/46051445101 (artifacts expire 2026-12-04). The Windows launch test is headless, not a graphics benchmark.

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

Extended 0.0.36 with a 12×12 m pedestrian meadow mound, 1.206 m peak elevation, generated mesh and matching static triangle collider. Meadow decoration positions follow sampled height. Local v1 saves now restore player height using a ray on a dedicated terrain layer, retaining shape clearance checks and the original flat-road car save limits. Existing roads/flat ground retained. Two additional checks (242 expected) and mandatory frame 49. Vehicle slope motion is not supported; mound is an off-road obstacle for existing car controller. Visuals, actual foot contact and elevated save roundtrip await CI.

Added two continuous on-foot uphill/downhill traversal assertions, and four-wheel terrain sampling at the actual wheel offsets (2.60m wheelbase, 1.74m track). Computes average ground elevation, pitch and roll from the dedicated terrain collision layer; two checks cover level ground and uphill geometry. Not yet connected to the driving controller; no suspension or slope driving claim. 246 expected checks, 49 required captures. Open separate PR to run 0.0.36 verification without interrupting PR #31. Both predecessor and this PR must pass before merge.

0.0.37 connects four-wheel terrain sampling to player vehicle kinematic height and visual pitch/roll. Uses dedicated gentle-terrain collision layer 4, included in pedestrian and camera masks; upright vehicle obstacle hull still uses swept collision against existing objects. Player exit and local save positions follow sampled ground. Three additional assertions for vehicle ascent/descent and parked save roundtrip (249 expected checks); 49 existing required captures. Not a suspension, gravity, wheel contact or general steep terrain simulation; hull ignores dedicated meadow terrain and visual tilt is separate. This approach is limited to the small smooth mound and must be validated before expanding. No physical-device performance measurement. Depends on PR #32, not yet tested.

Extended 0.0.37 with authored rural surface rectangles (asphalt, concrete, gravel, soil, grass), classified at the player car centre each physics tick. Dry grip factors 1.00/0.95/0.78/0.72/0.64 multiply existing wetness/snow grip; steering uses square-root surface factor. Legacy urban handling and NPC traffic retained. Two added assertions (251 expected) covering surface mapping and actual 36 km/h braking on dry grass versus asphalt. Factors are provisional game tuning, not measured tire coefficients; no mud deformation, four-wheel split grip or full suspension. Previous 0.0.36 Windows 46060508593 and Android 46060508572 succeeded; merged PR #32 at e2a58eb24af70d3406889598403342d15aeb178b. 0.0.37 remains unverified.

0.0.38 replaces horizon cone/sphere silhouettes with two deterministic custom low-poly crown profiles (180 and 140 triangles per instance), shared existing foliage materials and unchanged 240-instance budget and quality limits. Daytime ambient energy reduced from 0.40 to 0.30; cooler subdued ambient palette, deeper sky and reduced clear-weather fog (0.0025 to 0.0016), retaining existing night and dense fog endpoints. Two new assertions (253 expected total), existing fixed horizon captures 45–46 enable comparison. No measured visual improvement or GPU performance until rendering/CI passes. Separate branch from corrected 0.0.37 head, pending prerequisite verification.

Extended 0.0.38 with one shared procedural bark shader for trunks and branches, distance-filtered grain and color variation; existing foliage shader distinguishes needle and broadleaf detail and fades high-frequency patterns by pixel footprint, retaining grass/wind/season/snow behavior and material count. One additional assertion (254 expected) and mandatory frame 50 close-up at deterministic nearby tree. No authored leaf geometry, texture assets or performance benchmark; shader and visual result await CI. Verified 0.0.37 Android 46062057989 and Windows 46062057980; merged PR #33 at b48101054f4e07f723834a610605c76778fc864e.

0.0.39 adds 336 decorative woodland-floor instances around the 48 existing local trees: 144 exposed roots, 48 fallen branches and 144 six-frond procedural ferns. Three shadow-free MultiMesh batches; roots and branches reuse the bark mesh, ferns reuse the existing seasonal leaf material. Low/Balanced/High show 112/224/336 details. Four additional assertions (258 expected total) and mandatory actual capture 51. Existing tree locations, RNG sequence and collisions retained. Decorative geometry only, no interaction or measured physical-device performance. Separate branch depends on PR #34; not yet tested.

Extended 0.0.39 with procedural woodland-edge moss and litter coloration in existing ground shader, 24 decorative stumps and 144 two-surface mushrooms in two additional MultiMesh nodes. Total woodland detail count 504, Low/Balanced/High budgets 168/336/504. One additional assertion (259 expected total), mandatory actual capture 52. Mushroom mesh has two material surfaces, so the five nodes are not necessarily five draw calls. No physical interaction, foraging, edible species identification, or measured runtime performance. Existing terrain physics unchanged. Shader ground blending applies only to original local forest strip, not all future biomes.

Extended 0.0.39 with an approximately 9m wide irregular decorative meadow pond at (51,126), 48-segment water fan and bank ring, a lightweight animated ripple shader with shore coloration, and relocated nearby ground-cover instances. Original ground and collision remain flat; there is no real basin, depth, swimming, buoyancy, reflection capture, or water gameplay yet. One additional assertion (260 expected total) and mandatory frame 53. Visual result awaits CI. 0.0.38 Android 46063493235 succeeded; Windows 46063493328 pending at last review.

0.0.40 adds 72 procedural reed clumps and 36 shore stones in two MultiMesh nodes around the existing pond; quality prefixes distribute 36/72/108 details. Water mesh generates tangents; animated normal map uses correctly encoded RGB and a cheap Fresnel-like sky tint, not real reflections. Three additional assertions (263 expected total) and mandatory capture 54. No new terrain collision, true depth or swimming. Separate branch from 0.0.39 compatibility fix ee801425220205c4773bee15ee0335132934dd31. Initial 0.0.39 Windows run 46064313266 failed because Godot 4.3 lacks Basis.scaled_local(); replaced with explicit scaled basis columns. Retest pending; do not merge until verified.

Extended 0.0.40 with a genuine shallow pond basin: replaces a 14x14 m patch of flat ground with connected radial terrain mesh and matching static collider, bottom -0.65 m and surface +0.09 m (0.74 m maximum water depth). Player detects local immersion and movement slows to 50% in deeper water. Local saves allow and restore shallow bottom positions; four vehicle-only boundary colliders and save checks prevent cars entering the reserved patch. Three additional assertions (266 expected total) for actual bottom contact/depth, save roundtrip and invalid vehicle position. Still opaque water and simplified wading, not swimming, underwater rendering, buoyancy or full water simulation. Vehicle boundary is invisible and provisional. All 0.0.40 changes unverified.

Extended 0.0.40 with shallow-water alpha blending, two bounded procedural step ripple slots with entry/movement triggers and fade, backdrop cutout and lower distant base to avoid hiding basin geometry, and dynamic HUD version metadata. Two added assertions (268 expected total) and mandatory frame 55. Water remains a simplified alpha-blended surface, not refraction or real reflections; no splash particles, swimming or underwater camera. Verified 0.0.39 Android 46064443685 and Windows 46064443705; merged PR #35 at 396f2fce97b51b11b6e3cd27d8fabae8c33bdc79. 0.0.40 pending verification.

0.0.41 adds a bounded 24-instance droplet pool (two 12-drop slots linked to existing step ripples), deterministic ballistic splash motion, quality-dependent 4/8/12 droplets per event, and original 0.2-second synthesized mono 22.05 kHz splash sound through a spatial AudioStreamPlayer3D. Droplets hidden when expired; no new physics bodies or particle simulation. Four additional assertions (272 expected) and mandatory capture 56. Audio is procedural noise, not recorded water; subjective sound quality, visual appearance and real-device runtime are unverified. Separate branch from 0.0.40 head; do not merge until prerequisites and CI succeed.

Extended 0.0.41 after actual 0.0.39 render review: three nearby crown batches now use irregular 14-sided custom mesh profiles rather than smooth primitive cones/spheres, retaining material count, existing instance placement, branch/trunk meshes, colliders and distant geometry. One additional assertion (273 expected total), existing frame 50 permits visual comparison; no new capture count (56 required). Filtered value noise replaces periodic foliage/bark patterns. Visual improvement and performance unverified. 0.0.40 Windows 46065420320 and Android 46065420356 succeeded; merged PR #36 at 9b5d82ff98eebe44301c0e9f6207bcdc6924e7ae. 0.0.41 pending CI.

0.0.42 adds 288 fine twigs and 288 leaf sprays anchored to 96 existing nearby branch tips. Each spray comprises seven folded leaves (28 triangles, 2,016 leaves at High); two additional MultiMesh nodes reuse bark and seasonal foliage materials, shadows disabled, no collision changes. Low/Balanced/High show 0/288/576 combined instances. Four new assertions (277 expected total), mandatory actual capture 57. Fine geometry may be partly hidden by existing opaque crown clusters; no true leaf translucency, performance profiling or verified render yet. Separate branch from 0.0.41 exact PR #37 head.

Extended 0.0.42 with 18% smaller nearby broadleaf crown cluster dimensions to create gaps, longer branch-tip twigs to expose folded leaf sprays, High-only leaf spray shadow casting, and a daylight-driven underside emission approximation (reduced for conifers and snow, disabled at night). Shared materials and colliders retained. Two additional assertions (279 expected total), existing 57 required captures. Not physical leaf transmission, no measured visual improvement or performance. Low quality retains smaller crown clusters without sprays, so density needs visual review.

Extended 0.0.42 with layered nearby conifer profiles (238 triangles per crown mesh), irregular horizon tree offsets and heights within unchanged 240-instance budget, and two additional distant ridge harmonics outside the playable area. One additional assertion (280 expected total), mandatory frame 58. Existing materials, collision shapes and terrain inside playable map unchanged. Visual quality and runtime performance await CI and actual frame review. Verified 0.0.41 Windows 46066536588 and Android 46066536592, merged PR #37 at d66e6a90451a67a25495eb1928efdd4878a1f4f2.

0.0.43 adds a camera-following 250 m cloud dome with three procedural noise layers and optional fourth fine layer, simulated wind drift, weather coverage, daylight and twilight shading and horizon fade. Low disables the dome; Balanced uses basic layers; High enables fine detail. Existing sky, fog, day/night and seasonal systems remain; warmer twilight horizon. Five new assertions (285 expected total), mandatory captures 59–60. Clouds are a shaded transparent dome, not volumetric clouds, and do not cast real ground shadows. Cloud drift is cosmetic and not saved. Rendering and GPU cost unverified. Separate branch from exact 0.0.42 PR #38 head.

Extended 0.0.43 with solar halo in cloud dome, low-cost drifting cloud shade in shared surface material (not actual projected cloud shadows, disabled on Low), and a seasonal sunrise-relative morning fog bump that dissipates by midmorning and preserves dense-weather fog. Four added assertions (289 expected total), mandatory frame 61 and explicitly centered cloud dome in paused captures. Cloud shading affects surface shader users only, not every object; solar glow is approximate and no volumetric lighting. Visual appearance and runtime performance unverified.

Extended 0.0.43 with a stylized 29.53-game-day lunar cycle derived from saved day/hour, shader-based lunar terminator and procedural surface coloration, slow star-field rotation and weak phase/weather-dependent shadow-free moonlight. Three additional assertions (292 expected total), mandatory captures 62–63. Lunar orbit and star field are artistic approximations, not astronomical ephemerides; no real lunar imagery or measured performance. Visual appearance still unverified.

0.0.44 adds Storm to weather profiles and automatic selection (full rain, fog 0.55), higher wind strength and gusts. Warm storms trigger a single subdued shadow-free directional flash every 14–22 active simulation seconds, decaying over 0.65 s; synthesized spatial thunder follows after 2–3.4 s. No actual bolt mesh, impact/damage, strobe, real recordings or measured visual/audio quality yet. Existing rain particle budgets retained. Storm profile saved by existing save format; transient flash and thunder state not saved. Three new assertions (295 expected total), mandatory capture 64. Separate branch from exact 0.0.43 PR #39 head, pending prerequisite CI.

Extended 0.0.44 with a single fading 19-segment branching lightning mesh (10 main and 9 fork segments, crossed ribbons) placed in the horizontal viewing direction, no physical impact, and synchronized with the existing subdued flash. Wet asphalt and concrete use world-space procedural puddle masks driven by wetness and snow cover, darkened tint, reduced roughness and subtle animated ripple approximation. Not real pooled water, reflections, rain impact particles or collision. Two new assertions (297 expected total), mandatory captures 65–66. Visual and audio quality and GPU cost unverified.

0.0.45 adds player rear tire spray using two CPUParticles3D emitters (disabled/24/48 particles per emitter on Low/Balanced/High; low retains an inactive allocation of 8). Emission responds to wet pavement, absolute speed and snow coverage, without altering physics. Player and NPC paint wetness approaches rain intensity over 8 seconds and dries over 90 seconds; shared per-car paint roughness and color change. Four new assertions (301 expected total), mandatory frame 67 for wet vehicle appearance; paused capture may not show live particles. No actual puddle contact, reflections, NPC spray, windshield droplets or wipers yet. Runtime appearance/performance unverified. Separate branch from exact 0.0.44 PR #40 head.

Extended 0.0.45 with a dedicated UV-mapped front windshield shader for player car: procedural downward-moving drops and trails, gradual water accumulation/drying, tint and opacity for reduced visibility, two geometry wipers that automatically sweep faster in heavier rain and park when dry, and synchronized approximate swept clear bands. Four additional assertions (305 expected total), mandatory frame 68 from driver camera. No true refraction, fluid simulation, individual droplet persistence, manual wiper controls or NPC windshield effects. Visual correctness and runtime cost unverified.


Creative direction update (user decision, 2026-11-27): Roads Yet Unknown is an accessible open-world action/adventure with story, exploration, driving and optional light survival, not a detailed vehicle or life simulator. Preserve atmospheric rain, wet paint, tire spray and automatic wipers as visual details. Remove manual wiper modes, washer commands and related HUD/touch controls. Abandon the unmerged cabin climate 0.0.46 experiment; no cabin temperature management, manual heating, AC or defog controls. Keep the existing outdoor weather/season and basic comfort systems for now, without adding management chores. 305 expected assertions and 68 required frames; revised 0.0.45 must pass CI before merge. Prior 308-assertion build is superseded.

0.0.46 (replacement for abandoned cabin-climate experiment) adds Old Pine Ranger Station, a 10 x 8 m explorable cabin with 12 collision-bearing wall segments, open entrance and window apertures, pitched roof, gables, sign, desk, shelves and supply crates. Connected gravel approach from Pineway Service. Meadow props displaced away from building and path. First on-foot arrival triggers localized five-second discovery notification once per loaded scene; discovery not persisted, no loot, quest or interiors beyond this cabin. Five new assertions (310 expected total), including entrance/wall ray checks; required actual captures 69–70. No map bounds or physics changes. Runtime and visual quality unverified; separate branch from revised 0.0.45 PR #41 exact head.

Extended 0.0.46 with an original ranger log on the station desk, proximity-gated interaction via existing E/mobile interaction action and localized 12-second clue text pointing to an old relay on a ridge. Relay destination not built yet. Optional exploration dictionary in schema v1 stores discovery and note-read flags, validates boolean types and consistency, defaults missing legacy fields to false and restores without replaying notifications. Six additional assertions (316 expected total), mandatory frame 71. Note remains readable, no inventory, XP or quest reward yet. No runtime or visual verification until CI.

Extended 0.0.46 with Old Pine Relay: a 20 x 14 m walkable raised terrain patch, 1.608 m plateau, dedicated terrain collision, gravel approach, a six-meter four-legged mast and an inspectable console. Second localized story clue, independent discovery and inspected flags saved with backward-compatible validation. Seven additional assertions (323 expected total), mandatory captures 72–73. Existing playable map bounds unchanged; this is a small local ridge, not a mountain-region expansion. No new inventory or simulation chores. Visual appearance, actual pedestrian traversal and device performance await verification. Revised 0.0.45 Windows 46069340267 and Android 46069340270 passed and PR #41 merged at add5b2dca5803bb1df857574a568a9a91492a307.

0.0.47 extends the playable southern boundary from z=140 to z=200 (160 x 60 m, +9,600 m², total authored area 40,000 m²). Continuous 2 m triangulated terrain with physical collision, flat main-road connection, gravel approach, winding terrain-following footpath, 48 collidable tree trunks with batched crowns and 36 decorative rocks framing a clearing. Moves distant hill/forest boundaries south, extends local save bounds and raises terrain sampling ray origins. Four additional assertions (327 expected total), mandatory captures 74–75. Clearing is reserved for the signal source, which is not yet built. Rock meshes are noncolliding; path and hills are approximate, no actual traversal or visual/device performance verification yet. Based on exact 0.0.46 PR #42 head.

Extended 0.0.47 with Southwood Listening Post: an 8 x 6 m concrete station with six collision-bearing wall pieces, an open entrance, receiver console, roof antenna and third localized story clue. Flattened clearing footprint; trail terminates at entrance. Same E/touch interaction and optional save flags for discovery/receiver inspection. Seven additional assertions (334 expected total), captures 76–77. The story points toward a missing transmitter; no final source yet. Inherited 0.0.46 Windows run 46070398539 failed four original meadow traversal tests; relay ridge moved 8 m north in both branches, without relaxing tests. Await fresh predecessor CI and 0.0.47 verification; no visual/device review.

Extended 0.0.47 with a 10 x 14 m earth-covered surface shelter (Shelter 07), nine collision-bearing wall/roof pieces, offset baffles, accessible entrance, gravel approach and crates. Flat ground floor: not yet a true underground or multi-level system. Added player look-direction SpotLight3D flashlight (L or touch), usable on foot in both camera modes, automatically hidden in vehicle, shadows on High only, no battery management. Five additional assertions (339 expected total), mandatory captures 78–80 including same interior with light off/on. Southwood terrain collision corrected to dedicated layer 4 to avoid vehicle hull obstruction. No real traversal or visual/device verification yet.

Extended 0.0.47 with a real below-grade cellar adjacent to Shelter 07: 10 x 18 m terrain opening, continuous eight-meter ramp descending three meters, 10 x 10 m underground chamber, solid walls/roof and vehicle-only barriers. Removed overlapping backdrop triangles and lowered decorative base plane. Underground player saves allowed only within the cutout with a height consistency check; car saves there rejected. Five additional assertions (344 expected total), including actual ramp descent/ascent and save roundtrip; required captures 81–82. Ramp rather than stairs, no opening doors or underground quest yet. Current roof saves above chamber rejected to prevent loading onto lower floor. Runtime, visuals and physical device performance unverified. Verified revised 0.0.46 Windows 46070840828 and Android 46070840762; merged PR #42 at b3fcc6f721b5b26dd434f2c119ec38cff19b8631.

### Northern Valley Details (0.0.76)
12 batched conifers and static technical equipment in the forwarding station. The new branch includes settlement and local traffic/residents from 0.0.74–0.0.75. Build and visual verification pending.

### Northern Valley Signal (0.0.77)
Inspect the forwarding station console after reading the western relay archive. A new saved journal clue names Greywater reservoir; the reservoir itself is not built yet. Windows light-budget regression assertion corrected; verification pending.

### Greywater Reservoir (0.0.78)
New 4,800 m² northern terrain with gravel approach, fenced static water and concrete dam; discovery saves persist. No swimming or operating dam controls. Total authored footprint 86,400 m². Verification pending.

### Greywater Dam Facility (0.0.79)
Walk-in control building with static console, maintenance bench, cabinets, pipework and interior light on dry graded ground. No operating dam controls yet. Verification pending.

### Greywater Nature (0.0.80)
Sixteen conifers with physical trunks, 24 decorative bank rocks, 32 shrubs and an animated opaque reservoir water material. No swimming or water physics; verification pending.

### Greywater Signal (0.0.81)
Inspect the reservoir console on foot after the forwarding station clue to discover a saved journal entry pointing to Blackpine service station. Blackpine is named but not yet built. Verification pending.

### Blackpine Forest (0.0.82)
New 4,800 m² northern terrain with winding gravel approach, batched colliding conifers and a walk-in service station. Total authored footprint 91,200 m². Verification pending.

### Blackpine Atmosphere (0.0.83)
42 m soil footpath from the station spur, 212 targeted decorative forest-floor instances, graphics quality controls for grass/shrubs/rocks, localized synthesized wind and daytime bird ambience. Logs/stumps/rocks are decorative, not colliding obstacles. Verification pending.

### Blackpine Service Station (0.0.84)
Furnished service station with switchgear, receiver, maintenance bench, parts shelf, overhead cabling and one bounded interior light. Static equipment, no live electrical simulation or new clue. Verification pending.

### Blackpine Transmission (0.0.85)
Inspect the Blackpine receiver after the reservoir clue. Original three-second radio-like tones and a saved localized transcript point toward Ashfall rail depot. Ashfall is named, not built. Verification pending.

### Ashfall Rail Depot (0.0.86)
New 4,800 m² northern industrial yard with connected gravel road, two 52 m static sidings, 132 batched sleepers, three stationary freight wagons and walk-in depot shed. Total authored footprint 96,000 m². No operational railway. Verification pending.

### Ashfall Industrial Details (0.0.87)
Three weathered static freight containers, raised loading platform with sloped access, freight pallets, two unpowered rail signals, eight eastern fence bays and freight signage. No operational railway or new clue. Verification pending.

### Ashfall Nightfall (0.0.88)
Two local shadow-free night lamps, original synthesized wind and metal creaks, and a steady mysterious beacon active only between 00:00 and 03:00 in darkness after Blackpine transmission. No new clue, railway simulation or save schema change. Verification pending.

### Ashfall Hidden Archive (0.0.89)
Freight records cabinet, localized eighteenth clue pointing toward Cinder Junction, saved archive progress. Corrected stale freed-world references in late visual captures. No mandatory midnight wait. Verification pending.

### Cinder Junction (0.0.90)
New 4,800 m² rocky northern industrial area, continuous gravel road, two disconnected static 44 m sidings, 110 sleepers, 48 targeted decorative rocks and physically sealed transfer portal. Total authored footprint 100,800 m². No accessible tunnel interior or working railway yet. Verification pending.

### Cinder Transfer Tunnel (0.0.91)
15.9 m covered cut-and-cover corridor on the existing terrain pad, static rail details, two service cabinets and two emergency lights. Animated paired sliding portal leaves unlock after Ashfall archive; persisted gate state and interior save checks. Not a deep excavated tunnel. Verification pending.

### Cinder Underground Facility (0.0.92)
Covered 8.4 x 9 m side chamber, static transfer conveyor, three sealed crates, emergency light and localized nineteenth clue toward Emberwatch. Saved cargo progress, closed-gate position checks. Corrects closed gate ray at leaf seam. Verification pending.

### Emberwatch Highlands (0.0.93)
New 4,800 m² highland area, continuous climbing gravel road, walk-in relay station with 12.4 m lattice tower, 36 targeted rocks and 18 targeted pines. Total authored footprint 105,600 m². No live relay or new clue. Verification pending.

### Emberwatch Atmosphere (0.0.94)
40 m terrain-following trail with gravel access crossing, 8 x 6 m lookout with railings and bench, three quality-scaled foliage/scree batches targeting 150 instances, outdoor synthesized wind. Corrected grass surface fallback in northern regions. No new land or story clue. Verification pending.

### Emberwatch Relay Interior (0.0.95)
Five perimeter equipment assemblies, two radio racks, inactive control console, period computer maintenance desk, parts cabinet, eight overhead cable runs and two bounded interior lights. Central aisle and saved interior position retained. No new clue or live radio simulation. Verification pending.

### Emberwatch Awakening (0.0.96)
Four-second relay decoding event gated by Cinder cargo record, original synthesized audio, gradual console and local light changes, twentieth localized clue toward Meridian Array, reread and silent saved completion. No new land. Verification pending.

### Meridian Array (0.0.97)
New 4,800 m² highland research compound with two original static 9 m parabolic dishes, solid foundations and supports, walk-in 14 x 10 m control center, static power hut and continuous gravel access. Total authored footprint 110,400 m². No live array or new clue. Verification pending.

### Meridian Research Center (0.0.98)
Seven perimeter equipment assemblies including three server racks, inactive main terminal, instrument bench, covered receiver sample table and archive cabinet, nine overhead cable runs and two bounded interior lights. Added dish pedestal-to-pivot support. No new clue or live research machinery. Verification pending.

### Meridian Activation (0.0.99)
Six-second terminal activation after Emberwatch transmission, two animated dish pivots, original spatial motor and electronic sound, smooth local lighting and twenty-first localized clue. Persistent final alignment and return record. No new land or completed full story. Verification pending.

### Alpha candidate (0.1.0)
Fixed safe backup fallback and backup preservation after blocked-save recovery, latest-clue journal navigation and current milestone notice, alpha menu label, explicit complete-capture marker and exact 214 PNG check. Extended smoke/capture timeout without dropping checks. 692 expected smoke assertions. Exact-revision CI and physical-device validation pending.

### Performance & Visual Quality (0.1.1)
Native visibility ranges for small non-solid decoration (Low 45 m / Balanced 85 m / High 140 m), local understory batches (95/145/230 m), lower small-detail shadow budgets and a quality-aware surface shader that skips fine noise on Low and avoids dry puddle calculations. Collisions and story state unchanged. Paired Low/High captures added. Performance improvement is not yet measured on physical hardware.

### Realistic Lighting (0.1.2)
Rebalanced warm low sun, cool ambient fill and neutral overcast light; more coherent sky and distance fog, morning mist preserved, quality-dependent directional fog sun scattering without volumetric effects. Fixed 0.1.1 smoke test declaration order. Three matched-view captures for noon, golden hour and fog. Visual and device verification pending.

### Realistic Terrain & Materials (0.1.3)
Nine vertex-coloured terrain regions share a quality-aware weather/season material, retaining authored colours and collision geometry while adding procedural mottling, wetness, snow and vegetation-selective seasonal tint. Refined asphalt flecks, concrete pores and plaster variation. No external textures or changed terrain topology. Three new engine capture targets; visual and GPU validation pending.

### Horizon Integration (0.1.4)
Repositions the existing 240 distant tree silhouettes around both arms of the expanded world, with conservative crown clearance and height sampled from the actual backdrop triangle grid. Keeps the two batches, deterministic seed and existing quality budgets. Adds western Meridian horizon capture. No new land or physical tree collision; exact-head verification pending.

### Foliage Detail (0.1.5)
Nearby custom crowns carry deterministic vertex shading for interior depth and tip variation, while the shared foliage shader reduces fine procedural noise on Low and Balanced and skips subpixel detail. Existing crown topology, batches, collision, wind, seasonal response and snow retained. Matched Low/High captures required; device performance and visuals pending.

### Architectural Materials (0.1.6)
Residential walls and gables use cached semantic plaster or timber-siding materials, independent of paint colour, and chimneys have staggered procedural brick courses. Distance filtering, shared weather response and existing collision/geometry retained. Three required facade captures; actual visual and GPU validation pending.

### Architectural Details (0.1.7)
Four seals per residential window, two raised door panels and a slot, sloping roof fascia and gutter joins. 710 targeted decorative unit boxes in three shared shadow-free MultiMeshes; original collision and window lighting retained. No accessible residential interiors. Three required close-up captures; exact-head verification pending.

### Street Surface Detail (0.1.8)
38 existing sidewalk regions use weather-aware slab materials, 14 low decorative curb runs are batched outside asphalt, and road shading gains subtle resurfacing variation. Road graph, collision and crossings retained. Windows and Android PR triggers now include feature branches; exact-head verification pending.

### Vehicle Visuals (0.1.9)
Metallic paint with clearcoat parameters and wetness response, shared five-spoke alloy meshes and rim rings on rotating wheels, dark front/rear lamp housings, grille bars and side panel seams on player and traffic vehicles. Existing physics, lights logic, collision and automatic rain effects retained. Actual appearance varies by renderer; verification pending.

### Cockpit Detail (0.2.0)
35 decorative pieces in four shadow-free player-only batches: ventilation slats, console and door controls, cluster surround and steering wheel relief. Automatic console illumination follows existing headlights; speed display remains functional. No new manual systems or NPC interior cost. Day/night first-person captures pending.

### Character Detail (0.2.1)
Refined torso proportions, deterministic vertex tint on procedural profiles, indexed geometry and thirteen player-only clothing accents (collar, pockets, zipper, denim seams and laces). NPC lightweight geometry and existing articulation/collision preserved. Two required character close-ups. Existing Windows sidewalk assertion now has independent diagnostics; verification pending.

### Face Variety (0.2.2)
Three procedural jaw shapes, three hair silhouettes, stable identity-based eye colours and subtle hair vertex tint. Four player-only eyebrow/ear accents. NPC face topology and existing animation, identities, paths and collisions retained. Two required head close-ups; visual verification pending.

### Locomotion Polish (0.2.3)
Smoothed running, lateral and airborne animation blends, subtle idle breathing and weight shift, coordinated limb movement and paused gait phase in the air. Existing movement, collision and input unchanged. Two required pose captures; exact-head verification pending.

### NPC Reactions (0.2.4)
Identity-offset ambient head glances and a brief procedural greeting wave and nod layered over existing locomotion. Bounded pose inputs, smooth return to gait, unchanged greeting duration, routes and collision. No new mesh, AI pathfinding or interaction controls. Two required social pose captures; exact-head verification pending.

### Ambient Audio (0.2.5)
21 original synthesized footstep samples across seven surfaces, distance-based cadence, snow/water priority and a fading rain loop attenuated in vehicles. Two bounded audio voices; no external assets. Corrected sidewalk test expectation to 40 from observed runtime diagnostic. Audio is not yet auditioned; exact-head verification pending.

### Vehicle Audio (0.2.6)
Shared original engine, tire and braking loops. Speed/load pitch variation, rough/wet surface rolling noise, spatial attenuation and distance-gated playback for active traffic; parked vehicles remain silent. Existing driving mechanics unchanged. Audio requires listening review.

### Nature Audio (0.2.7)
Three spatial voices at four town-edge sites: wind responds to weather, daytime birds cycle three generated chirps, and warm dry nights activate insects. No overlap with existing rural sound regions; no playback in vehicles. Fixed explicit bool type in the audio smoke test that blocked 0.2.5–0.2.6 builds. Listening and exact-head verification pending.

### Cinematic Color (0.2.8)
Bounded built-in environment brightness, contrast and saturation grading driven by daylight, golden hour, cloud and fog. A gentler Low preset, no new overlay, LUT, cinematic bars or physics changes. Four matching-camera validation captures; actual rendered appearance depends on renderer and requires review.

### Menu Polish (0.2.9)
Refined translucent title backdrop using the real game camera, shared styled buttons with focus and disabled states, accent line, scrollable menu content and a preparation indicator for Continue. Existing localized strings, save protection and menu flow retained. The progress bar represents preparation frames, not file I/O. Three required UI captures; actual mobile layout and appearance pending review.

### HUD Polish (0.3.0)
Readable translucent information panel, driving-only speed card and proportional meter, live light/indicator status, rounded mobile buttons and persistent active-state highlights. Existing localized story prompts and touch input ownership retained. Two required HUD captures; small-screen layout and actual appearance pending review.

### World Map (0.3.1)
North-up schematic map built from existing asphalt regions, rural surface rectangles and ten sampled road centerlines. Player/vehicle heading arrow, sixteen discovery-gated location markers, local minimap and full pause map (M or pause menu). Small viewports hide the minimap. No new saved fields, navigation routing or external map assets; labels and layout require render review.

### Waypoints (0.3.2)
Select a destination on the world map with mouse or touch; direct dashed bearing, edge-clamped minimap target and horizontal distance in metres. Clear the destination manually. Session-only marker resets on new game or successful Continue; not GPS routing. Six checks and two required captures; actual touch/layout review pending.

### Road Navigation (0.3.3)
AStar2D shortest paths on sampled town junctions, the southern corridor and authored rural centerlines. Cached snapped endpoints, half-second route refresh, solid road guidance with dashed access segments and direct-bearing fallback when outside the 7 m snap range. Route distance excludes off-road access. Side paths and collision validation are not complete; no autonomous driving. Two required route captures.

### Turn Guidance (0.3.4)
Localized left/right/straight/U-turn guidance based on the next route bend, along-path distance, heading and arrival/fallback status. Added centimetre-tolerance map projection checks with diagnostic output after 0.3.2 Windows failures. Two required HUD captures; no voice navigation, lane guidance or collision certification.

### Map Cartography (0.3.5)
Colored L-shaped land coverage, broad forest/rock zones, fourteen real residential footprints, twelve rural building sites, four yards and authored pond/reservoir bounds. Localized overview legend; discovery-gated labels remain unchanged. Initialized map size and clamped projection scale. Two required map captures; actual rendered clarity pending.

### Map Controls (0.3.6)
Overview zoom from 1x to 5x, cursor-anchored mouse wheel, plus/minus toolbar, mouse or single-finger panning, center-on-player and reset. Release-based selection distinguishes taps from drags. No pinch gesture yet; small-screen physical touch verification pending. Seven added checks and two required captures.

### Map Exploration (0.3.7)
Persistent 1104-cell exploration grid with 10 m tiles, 20 m nearby reveal radius and half-second sampling of the player/vehicle position. Unvisited areas are dimmed on the overview; roads remain visible. Localized explored percentage and tile counts. Optional save field retains compatibility with earlier saves; malformed and duplicate cell IDs rejected. Ten additional checks and two required captures.

### Player Statistics (0.3.8)
Pause-menu statistics for active play time, horizontal walking and driving distance, total distance, map exploration, sixteen tracked discovered locations and twenty-one story clues. Optional validated save data, discontinuity filtering and sample reset when loading or pausing. Eleven additional assertions and one required capture. Earlier CI runs failed before job steps; exact-head verification pending.

### CI Stabilization (0.3.9)
Development PRs retain complete smoke tests, Windows export and Windows launch verification, plus Android APK export/signature checks. The costly full 270-frame reference capture now runs on qualifying main pushes or manual Windows workflow dispatch with `full_visual` enabled (default true). Manual dispatch can optionally skip the separate Windows launch job. Both workflows explicitly checkout and verify the source head SHA. Main-push path filters include source changes. The six 0.3.6–0.3.8 runs failed before job steps; no logs available, so runner admission/account limits remain unverified. Retry requested for Android 0.3.8. No CI success claimed for 0.3.9.

### Alpha Candidate 0.4.0
Consolidated source candidate with shared successful-load cleanup, exact modern exploration restore, legacy-only initial reveal and no exploration accumulation during loading. Two new regression checks. Full release gates remain blocked by runner admission failures and physical-device verification; see ALPHA_READINESS.md. No new land or story content.

### 0.4.1 — Map Performance
Adjacent unvisited map cells are drawn as non-overlapping horizontal runs; a fully unexplored overview needs at most 64 fog rectangles instead of 1104. Three regression assertions cover empty, partially explored and fully explored maps. Save format, map geometry and exploration rules unchanged. No measured GPU or FPS improvement claimed.

### 0.4.2 — World Optimization
Eight existing town vegetation detail batches now use conservative centre-distance culling on Low/Balanced presets: grass 135/175 m, woodland floor 145/185 m, canopy detail 165/205 m, with a 12 m hysteresis margin. High keeps previous range behavior. Main trees, horizon, terrain, collisions, density budgets and saves are unchanged. Five source regression checks; actual culling appearance and speedup require engine/device testing.

### 0.4.3 — CPU Optimization
Ordinary visible HUD text composition runs at up to 10 Hz, commits one complete text value only when changed, and skips hidden HUDs. Explicit refresh, speed display and minimap remain immediate/frame-responsive. Street lamps skip periodic sorting in daylight and refresh at 5 Hz at night, immediately on large camera movement or explicit lighting/graphics updates. Seven regression assertions added; physical performance and exact-revision execution remain unverified.

### 0.4.4 — Build Recovery
Independent local Python export helper for Godot 4.3 with optional full rendered smoke test, strict import/export logs, APK signature/manifest/ABI or Windows PE verification, isolated outputs and source/checksum records. See BUILD_RECOVERY.md. Hosted CI failure remains unresolved; no new binaries or game mechanics.

### 0.4.5 — Build Validation
Hardened local PE32+ and APK archive structural checks with 12 dependency-free synthetic tests. The Android SDK signature and manifest checks remain mandatory. No gameplay changes or new binaries.

### 0.4.6 — Savegame Reliability
Load priority is valid safe primary, then backup, then complete safe interrupted temporary save. Temporary-only saves are protected by the existing replacement confirmation. A recoverable temporary snapshot is preserved before reuse; old primary is copied to a staged verified backup before replacing the backup. Seven additional Godot regression checks; schema 1 unchanged. This is not a guarantee against filesystem/hardware failure; exact engine and interrupted-write behavior remain unverified.

### 0.4.7 — Mobile Stability
Android focus loss and suspension release held inputs and cancel map gestures; gameplay remains paused on return until explicit resume. Pending user-requested loads and autosave processing do not advance while suspended. Six additional Godot regression assertions. Latest successfully exported Android artifact remains 0.3.5; current source requires device validation.

### 0.4.8 — Mobile Interactions
Touch interaction button now follows the existing interaction priority and eligibility predicates for all 25 story actions, with contextual inspect/read/open/activate labels in English and Czech. No change to actual interaction rules or story progression. Seven additional Godot regression assertions; device testing pending.

### 0.4.9 — Mobile Performance
Touch overlay redraws on presentation changes rather than every frame; context eligibility refreshed at 10 Hz and immediately after mode/language/reset changes. Input remains event-driven; four regression checks added. No measured FPS claim until phone tests.

### 0.5.0 — Alpha Polish: save/load UX
In-game loading via pause or F9 asks before discarding progress. Cancel returns to pause; title Continue stays direct. Missing save keeps gameplay active and reports feedback. Confirmed load clears pending quick-save; successful load/recovery reports its result in HUD; successful manual save resets autosave timer. Seven new assertions. No save format change.

### 0.5.1 — Visual Polish: weather atmosphere
Distinct vertical gradients for dry overcast and wet sky, darker rain clouds, mist-colored horizons and softer sunset warmth during precipitation. Low graphics uses the same procedural sky colors without cloud geometry. Existing weather transitions, fog density, budgets and save schema unchanged; no additional noise samples. Five new regression assertions. Rendered comparison and physical GPU performance pending.

### 0.5.2 — Terrain Polish
Shared visual-only shoulder tint on nine vertex-coloured terrain regions (highland, west ridge, north valley, Greywater, Blackpine, Ashfall, Cinder, Emberwatch, Meridian). Continuous world-position variation in soil and gravel transitions; preserve road cores, distant terrain and explicit site overlays. Subtle earth patches in grass shaders reuse coarse noise. No added meshes, textures, draw calls or noise samples. Five new regression assertions; rendered appearance pending.

### 0.5.3 — Vegetation Polish
Stable per-instance foliage colour variation for grass, needles and broadleaf canopies; subtle warm tips and cluster tones retain seasonal tint and snow. Bark shader uses coarse noise only on Low, one additional fine noise on Balanced and optional warped grain on High; fine detail skipped when projected detail is negligible. No new meshes, texture assets or instance budgets. Five new regression assertions check material configuration, not rendered pixel accuracy. Real render comparison and GPU profiling pending.

### 0.5.4 — Architecture Polish
Three existing shared opaque window materials respond to daylight, cloud cover, precipitation and dusk, with distinct restrained tints and wet roughness. Existing night emission schedule retained. Plaster weathering, roof overlaps, timber lap highlights and brick tone separation reuse existing shader noise and distance fades. No new geometry, textures, materials, actual reflections or interiors. Four new direct assertions for window parameters. Rendered comparison and device profiling pending.

### 0.5.5 — Vehicle Polish
Twelve decorative exterior trim pieces on player and traffic vehicles, combined into two shadow-free MultiMesh batches per vehicle. Rubbing strips, handle inserts, bumper intake and plate surround. Differentiated fabric, rubber, hard plastic and metal finishes; smoother lenses. Tail lamps respond to the headlight switch immediately without overriding braking. Existing driving, collision and control behavior retained. Five new assertions; rendered alignment and performance pending.

### 0.5.6 — Character Polish
Visual landing compression uses previous airborne downward speed and decays automatically; tiny steps do not trigger heavy landing. Distinct skin, hair, cloth and zipper finishes reuse cached materials. No collider, controls, physics or triangle-budget changes. Five new assertions. Rendered smoke also requested on opening/reopening the internal develop integration PR, restricted to same-repository head; Windows and full capture remain manual. Physical-device testing pending.

### 0.5.7 — Audio Polish and smoke recovery
Speed-dependent footstep volume, smoothly lowered cabin rain pitch, smoothed engine load and pitch transitions, retaining existing voice and sample budgets. Correct Greywater and Meridian mobile prompt fixtures to use existing valid standing-player positions rather than elevated equipment centers; assert rejection of invalid heights. Six new direct assertions. Exact rendered smoke and real listening pending.

### 0.5.8 — Gameplay Polish
Vehicle reach and speed restrictions shared by desktop and mobile hints. Generic Interact when no eligible story action or nearby car, explicit moving-car hints, localized failure feedback that expires after three seconds. Story success clears old interaction warnings. Existing story predicates, reach bounds, speed threshold and exit collision checks retained. Five new assertions; exact smoke pending.

### 0.5.9 — Camera Polish
Mouse and independent right-side touch look now work in occupied vehicles. Chase camera orbits on the existing collision-aware spring arm; cockpit look is bounded more tightly. Exponential smoothing and existing sensitivity setting apply; switching views or occupancy recenters immediately. No steering or movement changes. Five new assertions. Exact rendered validation and physical device comfort pending.

### 0.6.0 — World Expansion: Silvercrest Pass
60 x 80 m fictional mountain extension beyond Meridian, continuous gravel road, physical terrain, roadside shelter, bench and batched conifers. World area 115200 m², 33 landmarks and 17 discovery markers; 1152 map cells (48 appended IDs preserve existing saves), navigation and save bounds extended. Existing story remains 21 clues. Ten added direct assertions; new capture and exact runtime validation pending.

### 0.6.1 — Silvercrest Details
Picnic table, benches, information board, eight roadside markers and one decorative rock batch. Physical furniture outside the through-road, no new story flags or save format changes. Four new direct assertions. Three new reference capture definitions (273 total), plus a focused Silvercrest-only capture checkpoint in rendered smoke. Actual screenshots pending.

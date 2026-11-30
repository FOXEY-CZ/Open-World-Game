# Parallel development inventory

Audit baseline: main 449a5c6ca023c26eecfee2b8ebc6a68aee024007 (gameplay 0.5.1), candidate #220 head 432cb0744fa74d01a7af97ac3a04d9b7832fc175 (0.5.2). All numbers are historical observations, not permanent branch status.

Do not merge old branches wholesale or assume a historical successful build establishes compatibility with current main. Preserve branches and compare actual features against the current implementation before selective porting. No gameplay changes are made by this audit.

| PR | Historical scope | Head | Ahead/behind main | Exact-head Windows / Android | Disposition |
|---|---|---|---|---|---|
| #190 | Rural time trial | 2934aab15d538c1a3714b9a12d6316904036756e | 2/307 at prior audit | pass/pass | Port first when developing races |
| #191 | AI duel | 48e3728ba2e19a1849725f7e5c9bcb34351e88be | 3/307 at prior audit | pass/pass | Port after time trial |
| #192 | City circuit, difficulty | 8bf3be184c07493645074b91e0f2711465829533 | 4/307 at prior audit | pass/pass | Port after duel |
| #183 | Testing guide | bbcb7b12b255706262625385eee9d8acb92eb95e | 1/304 | no runs returned | Refresh documentation against actual release process |
| #166 | Street names, crossing warnings, infill | 68b0fd592f393d53a7362f324f3b78cc26d0b7cb | 4/331 | pass/pass | Review physical street detail separately from map code |
| #165 | Map guidance, ten destinations | 5e42e8d449ce46abdc6ca305cd381ad0d0dcc27b | 3/331 | pass/pass | Compare existing map and navigation before porting missing details |
| #164 | Road-cell GPS | 253157646e70811ff8c1e894e2da497205fc3d5b | 2/332 | pass/pass | Compare existing public road graph; do not replace blindly |
| #163 | Map atlas, minimap | 42b106df3f5f5f5cb0b4c1ad63e5a7b9483b25c6 | 1/333 | pass/pass | Review zoom and coverage against canonical map |
| #138 | Old consolidated develop candidate | 897046f69a7afc43141b7d9c12970222c77c0082 | 88/373 | smoke fail / Android fail; no Windows pass returned | Archive for comparison only, not canonical |
| #129 | Mobile performance | 5a3833813ff3f5e437720041b1e24e1b2ced39d9 | 65/373 | fail/fail | Measure current code before selective optimization |
| #101 | Journal navigation | 33e814bc1b40887316aa3efece7c066a6295e188 | 33/373 | no runs returned | Compare current journal UX |
| #48 | Underground archive | a861331dcbd75e2c328f8649add8b61421f2692d | 1/404 | fail/pass | Compare content; do not merge on empty compare file list alone |
| #47 | Underground atmosphere | ed2b230e9e5c36ff2b5981fc54568c1134345b66 | 1/403 | pass/pass | Compare ambience and door behavior before porting |
| #29 | Wallet and parcel delivery | e202dbe3ed5bdd5f5bc5fa08da6ca6398d46f73d | 32/733 | pass/pass | Current economy exists; compare missing behavior only |
| #28 | Fuel and refueling | 65d310686ed6b49ba934e6ed1cd1cf83cb8026dd | 17/733 | pass/pass | Current fuel system exists; compare missing behavior only |

## Recovery order

1. #220–222 (NPC subtitles, tips and directions) have been merged after both platform builds passed.
2. #190 rural time trial is recovered in merged #223 (0.5.5); #191 rural duel is recovered in candidate #224 (0.5.6), pending Windows CI at this audit. Preserve the historical source branches.
3. When prioritizing racing, use historical #190–192 as source material: separate geometry and checkpoint logic from legacy economy, save data, menu and version changes. Port the time trial first, using current exclusive job state rules and vehicle ownership checks. Reconcile saved data and capture numbering; test cancellation, duplicate rewards, legacy saves and PC/touch controls. Only then add AI and city variants.
4. For map, journal, ambient world details and mobile performance, compare current code and identify actual missing features before implementation. Preserve historical branches even if superseded; no deletions or closures without checking coverage.

This audit does not establish that all old features are missing, or that all old features have already been incorporated. It records the evidence necessary to avoid duplicating work.

## Next selective port: #192 (2026-11-29)

Reviewed historical head 8bf3be184c07493645074b91e0f2711465829533 and candidate #224 head 27bb392cbc04a753be6a36201c7708b134f91234. Historical Android 46181954257 and Windows 46181954149 passed. Current candidate Windows smoke passed but full export and launch remain pending; do not merge or start a new feature from it until validated.

- Rural duel difficulty from the historical source: easy 9 m/s / $35; normal 12 m/s / $50; hard 16 m/s / $75. Retain normal as default and existing start_race(true) compatibility. Add a validated difficulty ID, per-run rival target speed, reward selected before reset, and localized menu choices. Keep swept collisions, weather reduction, countdown movement cancellation, active-race guard, job lock and result reset. Do not copy the historical finish/reset functions wholesale: they lack the current active-race single-payout guard and exclusive job lock.
- City solo circuit: starts at (2, 0.02, 25), nine gates at x/z (2,41), (20,41), (36,41), (36,0), (36,-41), (18,-41), (2,-41), (2,0), (2,25). Original 50-second limit and $65 reward, unlocked after one completed rural solo run. Revalidate road alignment and turning space on current geometry; preserve the physical rural sign. Rotate city gates to face incoming segments and hide both sets on reset. Reuse shared checkpoint engine with course-specific points and limit; no AI on city circuit until curved-route AI exists.
- Economy: separate city completion count and personal best, optional paired save fields with finite range 0–50 seconds and count bounds, require rural completion before city records, preserve existing taxi/delivery/farm/cleanup and rural records. Never serialize active race lock. Successful load retires opponent and hides all gates.
- UI: current work overview shows rural records; add separate city records without removing other work statistics. Use existing contextual interaction for both keyboard and touch, localized start menu and HUD; offer three difficulty choices only in rural duel menu. Ensure escape/back returns correctly. Do not expose a city duel yet.
- Test invalid difficulty, default normal, target speed/reward selection, no duplicate payout, no competing job, city locked before rural completion, ordered city gate traversal, timeout and teleport, separate records, legacy save without city fields, malformed fields, cancellation and reset. Capture next available frame (251 or later after checking actual head). Preserve frame 250. Human driving balance still unverified.

This is a reviewed port specification, not implemented gameplay. Next step after #224 succeeds: split difficulty and city circuit into focused validated increments if practical, keeping version numbers unique.

### City route static geometry check

Compared original #192 CITY_RACE_START/POINTS with current #224 road_network.gd: 8 m road width, junctions x = -38/0/38 and z = ±43, trimmed straight segments with 8×8 junction squares. All ten start/checkpoint centers and 937 samples at 0.25 m intervals along the nine straight route segments fall inside the reconstructed asphalt rectangles (0 off-road samples). Nominal center-to-center length 232 m. This is a static coordinate check only; it does not prove vehicle turning clearance, traffic behavior, weather grip or achievable time. Add a Godot regression check against actual road_network.is_road() during the city port and retain human playtest requirement. No gameplay changes.

## Race map follow-up — source review (2026-11-29)

Reviewed candidate #228 at 02c359d704070bba41daa4ce35cf1c7480d106cf. Android package and Windows import/smoke passed; full Windows validation remains pending at this observation. Do not start a new gameplay branch until both exact-head workflows pass.

- The public map BOUNDS is Rect2(-140,-49,220,194), ending at z=145; rural finish is z=153. The public road router ends at z=144. For complete race display, extend mapped southern coverage to at least z=154, ideally z=164 after confirming actual authored asphalt and updating the public router's south_end consistently. Do not expand the NPC graph. Test that distant uncharted areas remain excluded.
- Existing PUBLIC_DESTINATIONS has five entries, shared by navigation menus, map hit-testing, world markers, minimap and road approaches. Add start destinations using the actual CountryScript.RACE_START/CITY_RACE_START coordinates and suitable approach points, preserving existing IDs/order. City start may be discoverable before unlock, but explicitly label the unlock requirement; do not allow starting the race prematurely. Reconcile navigation smoke assertions that currently require exactly five destinations. No save schema change is needed for transient navigation.
- During a race, public map should use race_navigation_route() with the same gold color as the minimap and the next checkpoint pin; suppress ordinary waypoint/taxi overlays, not their underlying state. Preserve manual navigation selection and restore normal presentation after reset. Avoid drawing a misleading line beyond map boundaries; test both ends of rural course and city loop. Existing public_map destination and waypoint input should continue to work after racing; consider disabling route-changing selections while the race is active without altering the pre-race waypoint.
- Verify map legend, touch selection, start navigation/back menu, route endpoints and current gate, no duplicate markers, manual selection restoration, destination lock behavior, unchanged vehicle/taxi navigation, and additional rendered frame after checking latest head. Full AI lap and physical performance remain separate unverified requirements.

This review is not an implemented gameplay change.

### City rival timing review (2026-11-29)

Source checked at #228 head 02c359d704070bba41daa4ce35cf1c7480d106cf: road_network.gd lane_loop, prototype.gd city_rival_route and race_rival.gd advance_curved. A separate numerical approximation reconstructed the authored quadratic corner samples and 259.90 m outer lane loop, starting at (-2,25), with 60 Hz speed integration, 3.2 m/s² acceleration, 7 m/s² slowing, 4 m/s corner cap, forward/rear tangent thresholds and existing weather speed multipliers. No collision checks, no traffic, no actual Godot baked-curve/runtime execution. Approximate lap times in seconds (excluding countdown):

| Conditions | Easy | Normal | Hard |
|---|---:|---:|---:|
| Dry (1.0) | 34.7 | 27.4 | 21.6 |
| Maximum wetness (0.75) | 45.4 | 36.5 | 27.8 |
| Maximum snow cover (0.5) | 67.3 | 54.3 | 43.5 |

City duel timer is 50 seconds regardless of weather. At maximum snow the two slower rival tiers may not finish even in unobstructed conditions. This is a balancing concern, not proof of a runtime defect; actual lap time can differ because of baking, collision and traffic. Consider dedicated full-lap Godot tests at dry/wet/snow conditions and a clearly communicated weather-aware duel limit or other balancing approach, keeping solo record validation (50 seconds) unchanged. No gameplay changes from this analysis. Do not claim full AI lap validated.

## Superseded PR cleanup (2026-11-29)

Verified original PR bodies and unchanged historical heads, confirmed replacements merged in #223–226 and the refreshed TESTING_GUIDE.md on main; no outstanding PR comments. Closed historical #190, #191, #192 and #183 without merging, with explicit replacement references in their PR bodies. Their source branches and commits are retained; no branch deletion, gameplay change, or wholesale merge. Remaining divergent PRs are not closed by this cleanup. This removes obsolete open-PR ambiguity before continuing the canonical #229 lineage.

## Windows CI timing observation (2026-11-29)

Measured completed Windows run 46256928489 (verified 0.6.0), export job 141327531492 from actual job timestamps: import/smoke 11:22:58–11:25:50 UTC (~2m52s); visual capture 11:25:50–11:32:55 (~7m05s; all 254 captures reported result 0); screenshot upload ~6s (159,734,901 bytes); export ~33s; final build upload ~4s. The dominant cost is rendering the sequential full regression capture suite, not a stuck deploy or downloading the engine. Current 0.6.1 requires 255 frames; Windows run 46258522430 has completed smoke and is capturing. Do not remove required frames or shorten waits blindly. After the candidate is verified, consider measuring frame waits and profiling expensive captures or separating quick feedback from full validation (both platforms and all required captures still gate merges). No workflow or gameplay changes in this observation.

## City rival vehicle footprint review (2026-11-29)

Source checked at #230 head 92e4e745ec0b688c0ffaea20971583eba04c714e: road_network.gd authored 8 m roads and quadratic corner samples; test_vehicle.gd collision box 1.82 m wide by 4.35 m long. Reconstructed the 259.9027 m lane loop using authored junction coordinates, 2 m lane offsets and 2.7 m corner trimming. At 5,199 equally spaced poses (approximately 5 cm along the loop), reconstructed the tangent using ±0.2 m samples and sampled the rotated rectangular footprint on a 9 by 21 grid. All 982,611 footprint points were inside the reconstructed asphalt union, including the turns. This is a geometric approximation, not a Godot baked-curve, swept-motion or dynamic traffic test. No gameplay changes. The next dedicated runtime test should exercise actual advance_rival() until finished (without forcing finished), verify bounded monotonic route progress and endpoint, and report dry/wet/snow times. Isolate unrelated traffic first, preserve static colliders, and test traffic interactions separately. Keep the existing payout/record assertions.

## Historical map and urban branch feature reconciliation (2026-11-29)

Compared current #230 head 92e4e745ec0b688c0ffaea20971583eba04c714e to original #163–166, including their PR bodies, changed-file ancestry, historical world_map.gd, road_gps.gd, road_network.gd, traffic_signs.gd and prototype.gd, and current public_map.gd, public_road_router.gd, session.gd, prototype.gd and traffic_signs.gd. Do not close these PRs as fully recovered yet.

- #163 (42b106df3f5f5f5cb0b4c1ad63e5a7b9483b25c6): current public map and minimap already implement map viewing; historical map had an atlas covering Rect2(-140,-50,220,450), local zoom, player/car/job markers and a direct M key. Current public map covers only Rect2(-140,-49,220,214), lacks the historical zoom control. Selectively recover wider public-area cartography and useful markers using current world data, not old hardcoded coordinates or an incompatible atlas replacement.
- #164 (253157646e70811ff8c1e894e2da497205fc3d5b): current graph router, click/tap waypoints and turn guidance already exist. Historical road-cell AStar and automatic delivery fallback are different approaches; current router covers a limited public-road graph and race/ taxi navigation has evolved. Compare delivery routing and public road coverage before recovering specific omissions; never replace the working graph merely to recover old code.
- #165 (5e42e8d449ce46abdc6ca305cd381ad0d0dcc27b): historical map contains ten locations, label collision avoidance and six fictional street names (Main Street, Alder Avenue, Pine Avenue, North Street, South Street, Cedar Road). Current numbered public destinations are seven and include race starts; historical coordinates differ even for existing locations. Current road network does not have the old street-name API. Recover named streets and additional public locations incrementally, avoiding spoilers and validating actual current coordinates, map bounds, mobile readability and collision-free signage.
- #166 (68b0fd592f393d53a7362f324f3b78cc26d0b7cb): current traffic_signs.gd contains yield/speed signs only; historical branch adds street-name posts and crossing warnings. Current prototype retains existing outer houses but not the historical four infill houses (x=±26.5, z=±20) and short walkway parameter. These are candidates, not validated locations: check current geometry, foliage, NPC paths and vehicle clearance before porting. Preserve existing race roads and render budget.

This review identifies genuinely unported features; it does not implement or certify them. Current #230 Android and gameplay smoke passed; final Windows validation remains pending at observation. Next canonical increment remains full-lap rival runtime validation, then selective street/map improvements.

## Race traffic collision audit (2026-11-29)

Source checked at #231 head d0d2fce88883efb1c6a3a911bed684a1a05fa8ac. The isolated nine-lap runtime gate passed, but `traffic_vehicle.gd:_ready()` sets collision_mask=3 after `test_vehicle.gd:_ready()` ORs in bit 8. `race_rival.gd:deploy()` places the rival on layer 8 with mask 11; therefore normal traffic's sweeps/rotation queries exclude the rival, while the rival's queries see traffic on layer 1. `police_vehicle.gd:deploy()` also sets mask 3, although entering wanted status cancels an active race. This is a confirmed asymmetric mask configuration, not yet a reproduced overlap or deadlock. Junction reservations currently include ordinary traffic only; do not simply pass a finite RaceRival into the traffic-loop API, which expects route, yielding, junction_owner, traffic_id and wraparound semantics.

Proposed focused follow-up after exact-head build completes: make active road vehicles include the rival layer while preserving their existing layer-1/2 checks and inactive zero masks; audit production mask resets and test fixtures separately. Add deterministic straight-lane obstruction tests with an actual traffic body and deployed rival: (1) traffic approaches stationary rival, brakes before contact and lights brake lamps, then resumes when rival retires; (2) rival approaches a stopped traffic car, brakes/stops with bounded path error, then resumes and finishes after it clears; (3) active police masks include rival while inactive ones remain zero, if police deployment behavior is changed. Keep real static colliders, use force_update_transform and physics-frame synchronization for fixture placement, do not move colliders out of the way during each asserted obstruction. Preserve existing player obstruction tests, nine isolated laps, captures and race rewards/records. Then run a bounded real mixed-traffic city lap with deterministic initial positions and normal junction updates, record delays/stalls and add an explicit junction policy only if measurements justify it. No collision or gameplay code changed in this audit.

Weather note: weather.gd advance() can increase wetness from 0 to 1 in 35 simulated seconds and snow cover in at least 160 seconds; a start-only wetness sample may be inadequate during a longer duel. Consider a stable, clearly displayed all-weather duel cap based on measured maximum-snow time plus modest traffic allowance, or a conservative forecast-aware limit; solo 20/50-second record gates must remain unchanged. No cap selected before actual lap diagnostics.

## Moving traffic lap test design (2026-11-29)

Reviewed candidate #233 at 4f365dd332a658ce44945611b7396ea1b16e4cd5 after its smoke and dedicated full-lap gates passed. `road_network.gd:lane_loop` offsets both incoming and outgoing vectors by 2 m to the same side. Rival travels south_main → south_east → north_east → north_main, opposite the east civilian loop t001. West civilian t002 travels south_main → south_west → north_west → north_main; its north_main → south_main straight shares the rival's x=-2 lane, then diverges west at south_main. This makes following a slower car and mutual intersection blocking separate cases; the earlier stationary-body tests do not cover either. `prototype.gd:_physics_process` calls advance_race before junction_control.update_traffic(traffic), and the traffic children then run their movement. The rival is not a junction reservation participant.

Next test implementation: preserve both city traffic actors' actual route objects, spawn positions, cruise speeds and masks before the existing isolated tests alter traffic[0]. After those tests, restore both routes/masks and reset junction owners for each scenario. Leave player/fleet, police, pedestrians and rural traffic isolated. Run deterministic 60 Hz simulation in production order: advance_rival, update_traffic on the two city actors, each traffic._physics_process; force transform updates after movement to make positions visible to subsequent physics queries. No teleport or reset during a measured run. Use dry and maximum-snow normal-difficulty cases from authored spawns; add a same-lane lead-car case starting t002 12–18 m ahead of rival to stress following. Check initial clearance before starting; record actual finish time, remaining distance, maximum path error, longest continuous standstill and each civilian's travel distance. Compare finish to 85-second cap; flag stalls/timeout rather than forcing completion or claiming gameplay is balanced. Test finite progress and collisions; retain all previous 21 dedicated assertions, 1100 smoke checks and 256 captures. If full mixed traffic produces a persistent deadlock, first reproduce at exact coordinates and inspect reservations/swept geometry, then implement a minimal priority policy rather than removing collisions or teleporting cars. No gameplay or runtime test source edited yet; #233 still exporting Windows at observation.

## Urban signage and infill placement audit (2026-11-29)

Reviewed candidate #235 head 924d7f2508d81cbce87cae8402a55ad9e5cf0e10 and historical #165/#166 before further porting. Android 46304811562 passed; Windows 46304811574 still running at review. Preserve this head until exact-head validation completes.

- Existing zebra crossings are already authored at z=-36.5 and +36.5, across Main Street x=-4..4. Existing speed signs at (5.5,-31) and (-5.5,31), yield signs at (-8,-37.4)/(8,37.4), street-name posts at junction sidewalk corners including (5.25,-37.75)/(5.25,37.75); bins at x=±6.65 and z=-34,3,34. Historical four crossing-warning posts must not be copied blindly. Prefer two advance warning signs on the central approaches, candidate (5.4,-28.5) facing +Z and (-5.4,28.5) facing -Z, ahead of the actual crossings in their travel direction. Keep existing speed signs, road width and crossing geometry. The short approach between junction and crossing has limited room; do not place a board inside the intersection or on top of a name post. Validate pole/board clearances against actual sign nodes, street furniture and static bodies, labels and facing. Signs remain decorative until an actual pedestrian-crossing policy is separately designed. Two-sided naming boards are not regulatory signs. Add required in-engine capture and preserve existing regulatory count assertions (update total only if new warning signs are included in sign_count).
- Public map uses Rect2(-140,-49,220,214), minimum 400×280, 18 px destination pick radius. At minimum scale ~1.196 px/m, 38 m between parallel city streets corresponds to only ~45 px; horizontal 11–12 character labels are too wide to place all three across town. Use graph-backed labels, rotated vertical text or short separate labels with an explicit collision-aware layout; measure with the actual fallback font at minimum size, avoid destination marker exclusion circles, preserve the gold race route and waypoint hit testing. Draw street names before active route/pins, do not introduce selectable destinations or alter existing map bounds. Cedar Road label belongs on the western approach, not the north/south graph. Test minimum and expanded layouts; require actual map frame.
- Four proposed infill homes at x=±26.5, z=±20 are plausible but not yet approved geometry. Existing inner homes centered x=±15 have 10 m walls and 10.5 m roof caps (roof pieces/gutters extend to ~5.4 m from center), leaving ~0.6–1.5 m lateral clearance for an identical house. Candidate outer-facing front at x=±31.525; sidewalk starts at |x|=32, asphalt at |x|=34. Existing fixed 3.9 m walkway would extend to |x|=35.425 into driving lane. Parameterize walkway length for infill (~1.5 m, preserving existing house defaults), verify all authored roof/canopy/facade bounds and pedestrian/traffic paths and foliage, use actual collision and camera captures before merging. Existing tree trunks are generated at |x|=63..75, not in these lots; other foliage still needs verification. No gameplay or runtime source changed in this audit.

## Visual capture duration audit (2026-11-29)

While #237 head b57dbda3fed76cbd08001dd1faba8e1770108df4 was running, checked all eight guarded residential infill replacements against that exact source; each matched once, including map-era smoke and capture files. No active source changed. Prior verified #236 Windows job 141482263634 emitted 258 successful capture lines; elapsed first-to-last PNG was 537.266 s, leaving under 63 s of the 600 s capture-command timeout before accounting for startup/shutdown. Slowest individual interval was storm flash (10.719 s); most cost is distributed over the suite, not a single blocked capture. `_save_frame` waits ten real post-draw frames then saves a 1280×720 PNG; do not reduce frame settling or remove visual assertions without validating equivalent output. With further world growth, review capture wall time and proactively raise the command timeout to 900 s and job timeout to 35 min if needed, or partition the suite into independent deterministic scenarios and compare images before adopting. Preserve all required frames, actual rendering, Windows launch and Android gates. No workflow changed during this audit; #237 still requires its exact-head completed result. Next implement already-staged housing after verified merge, not a duplicate map or housing patch.

## Repository health recheck (2026-11-30)

Main at 29c4d3aa20946d722b5a6f9ae19952e306a73a84 is one handoff-only commit beyond verified diagnostic merge bbd64e192d2ba721e437ac0de0429e5c53561fa9; its smoke run 46412288980 passed. #241 is the only current candidate. Initial parser failure repaired at ff913ed3435c329fd7d38e7e7c38ccaf6310ea47; corrected Android passed, Windows and render comparison pending at this observation. Do not merge until both required platform gates and candidate checks pass. No branch closures or deletions during review.

Enumerated 244 branches across three pages and all 12 open PRs; 11 historical PRs remain divergent. Exact-head status and ahead/behind relative to main at review:

| PR | Ahead / behind | Windows / Android |
|---|---:|---|
| #166 | 4 / 638 | pass / pass |
| #165 | 3 / 638 | pass / pass |
| #164 | 2 / 639 | pass / pass |
| #163 | 1 / 640 | pass / pass |
| #138 | 88 / 680 | no run / fail (smoke fail) |
| #129 | 65 / 680 | fail / fail |
| #101 | 33 / 680 | no run / no run |
| #48 | 1 / 711 | fail / pass |
| #47 | 1 / 710 | pass / pass |
| #29 | 32 / 1040 | pass / pass |
| #28 | 17 / 1040 | pass / pass |

Map/urban work in #163–166 has been partially recovered in canonical main, including street names, crossing warnings, infill and map labels; do not assume all old map coverage/zoom features are recovered. Review remaining journal, economy, fuel, underground and mobile performance changes selectively. Historic checks do not certify compatibility with current main. Repository is public, main reports unprotected and no rulesets returned. Recommend requiring exact-head Windows/Android checks before merge; do not change repository settings automatically. No GitHub releases exist; baseline ZIP artifacts verified present and unexpired through December 7, 2026. Signing secret configuration, physical device performance, full security audit and actual capture appearance are not verified.

## Maintenance quarantine (2026-11-30)

Converted all 11 open historical PRs to drafts, confirmed the original head SHA of each is unchanged and all remain open. No branches deleted, no old changes merged. #241 remains the only open non-draft PR. Draft status is reversible and blocks normal merging; it is not a substitute for main branch protection. The branch audit dispositions above remain authoritative for selective recovery. Historical feature coverage is not assumed complete. See REPOSITORY_MAINTENANCE.md for CI and security observations.

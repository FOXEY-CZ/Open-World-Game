# Development status

## 0.0.1 — Engine bootstrap (2026-11-27)

- Separate private repository, unrelated to CROSSVEX and FOXEY Arcade.
- Engine: Godot 4; GDScript planned.
- Target platforms: Windows and Android; crossplay is a goal, not implemented.
- Added a minimal 3D startup scene, camera, environment, sunlight and diagnostic label.
- Mobile renderer selected provisionally to support the planned PC/mobile target; revisit after graphics and device testing.
- No GitHub Pages or second repository planned.
- Engine launch, rendering, exports and CI are not verified or configured yet.

## Approved creative direction (2026-11-27)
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
- Exact scope and game title remain open.
- No gameplay or networking implemented yet.

## Next milestone
1. Define core gameplay priorities, map scope and story premise together.
2. Choose a shared stable Godot 4 version and run the bootstrap locally.
3. Set up headless import/smoke checks and native build automation.
4. Create a playable visual-quality prototype and measure performance on real devices.

## Workflow
Read this file and relevant source files before each development change. Update this file after each completed milestone. Distinguish implemented features from plans and verified test results from assumptions.

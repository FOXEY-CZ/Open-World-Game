# Roads Yet Unknown (working title)
A FOXEY Games project. Private development repository.

## Prototype 0.0.7
Godot 4, GDScript, Mobile renderer. Godot 4.3 is the initial CI test baseline; runtime compatibility not yet verified.

### Run locally
Download the repository, extract it, open Godot Project Manager, Import the root project.godot, then press F6 only for the current scene or F5 to launch the game.

### Desktop controls
WASD movement, mouse look, Shift sprint, Space jump, V toggles FPS/TPS, Escape releases mouse; click to capture again.

### Touch controls (untested)
Left drag moves, right drag looks. On-screen buttons for jumping, sprinting and switching view.

### Validation
Actions → Godot smoke test. Runs on relevant main-branch changes and can be dispatched manually. Includes headless import/startup and basic movement, sprint, avatar animation, camera and collision assertions. Not a visual or physical-device input test. Results are not yet verified. No executable exports yet.

See DEVELOPMENT_STATUS.md for the design and actual implementation status.

### Rendered screenshots
Actions → Godot visual capture → Run workflow. Downloads three actual engine-rendered PNGs as an artifact when successful. Software OpenGL Compatibility rendering is used in CI; this is not the target Mobile renderer. Workflow not yet verified.

The procedural articulated avatar is temporary, not a finished realistic character. Jump uses a fresh key press rather than repeated hopping on a held key.

The test street now contains three related house styles with detailed exterior trim. Interiors and production-quality meshes are not implemented.

Street furnishings include ten marked parking bays, eight front gardens, four benches, six bins and one pedestrian crossing. Parking spaces are visual only; there are no vehicles or parking rules yet.

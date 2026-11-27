# Roads Yet Unknown (working title)
A FOXEY Games project. Private development repository.

## Prototype 0.0.3
Godot 4, GDScript, Mobile renderer. Godot 4.3 is the initial CI test baseline; runtime compatibility not yet verified.

### Run locally
Download the repository, extract it, open Godot Project Manager, Import the root project.godot, then press F6 only for the current scene or F5 to launch the game.

### Desktop controls
WASD movement, mouse look, Shift sprint, Space jump, V toggles FPS/TPS, Escape releases mouse; click to capture again.

### Touch controls (untested)
Left drag moves, right drag looks. On-screen buttons for jumping, sprinting and switching view.

### Validation
Actions → Godot smoke test. Runs on relevant main-branch changes and can be dispatched manually. Includes headless import/startup and basic movement, camera and collision assertions. Not a visual or physical-device input test. Results are not yet verified. No executable exports yet.

See DEVELOPMENT_STATUS.md for the design and actual implementation status.

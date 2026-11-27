# Development status

## 0.0.1 — Engine bootstrap (2026-11-27)

- Separate private repository, unrelated to CROSSVEX and FOXEY Arcade.
- Engine: Godot 4; GDScript planned.
- Target platforms: Windows and Android; crossplay is a goal, not implemented.
- Added a minimal 3D startup scene, camera, environment, sunlight and diagnostic label.
- Mobile renderer selected provisionally to support the planned PC/mobile target; revisit after graphics and device testing.
- No game genre, world, player controller or gameplay selected yet.
- No GitHub Pages or second repository planned.
- Engine launch, rendering, exports and CI are not verified or configured yet.

## Next milestone
1. Define the game concept together before building gameplay.
2. Choose a shared stable Godot 4 version and run the bootstrap locally.
3. Set up headless import/smoke checks and native build automation.
4. Create a playable visual-quality prototype and measure performance on real devices.

## Workflow
Read this file and relevant source files before each development change. Update this file after each completed milestone. Distinguish implemented features from plans and verified test results from assumptions.

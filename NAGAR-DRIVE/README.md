# NAGAR DRIVE — SATYA GAMES

A separate Godot 4.x driving-game project, kept independent from SATYA WALL RACE.

## Playable browser prototype
https://apper.integrately.com/projects/5391693d96424694990253c491f9d64e

The early browser demo includes a 16:9 driving view, a test-city scene, selectable placeholder cars, Free Drive / City Race / Mission Run modes, a speed HUD and mobile touch buttons. It is a prototype, not a finished 3D open-world game.

## Android controls and export
- Landscape 16:9 Android export preset: `export_presets.cfg`.
- On-screen left/right steering, brake and drive buttons are added to the Godot scene.
- Dedicated GitHub Actions workflow: `.github/workflows/nagar-drive-android.yml`.
- Run it from GitHub Actions → Build NAGAR DRIVE Android APK → Run workflow.
- When the run succeeds, download the `NAGAR-DRIVE-Android-APK` artifact from that workflow run.

## Current scope
- Planned districts: realistic Indian city and modern international district.
- Planned modes: Open World Free Drive, Racing and Missions.
- Planned vehicle types: hatchbacks, sedans, SUVs, sports cars, supercars and Indian cars.

## Honest build status
The Android touch controls and APK export workflow have been committed, but the workflow still needs to complete successfully before an APK is available. The Godot scene now has a more detailed procedural placeholder car (body, cabin, wheels and lights), building facades with window details, sidewalks, street lamps, trees, moving placeholder traffic, generated engine-tone audio, Android touch buttons and ground collision. These are original primitive-based prototype assets, not production-quality realistic vehicle models or a finished open-world city. Traffic AI, authored 3D assets, collision-aware traffic, polished sound design, full missions and race systems remain future development work.

## Open in Godot
1. Open Godot 4.x.
2. Choose Import and select this folder's `project.godot`.
3. Run the project in landscape mode.

## Branding
Studio: SATYA GAMES  
YouTube: VEXNVRDIE_1  
Instagram: gamewithsatya_

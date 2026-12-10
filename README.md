# Van Cozy Simulator (Restaurant Sim 3D)

Godot 4.5 mobile game — Food Truck / Camper Van cozy simulator for Android (Play Store target, 60 FPS on device).

**Current version: v54e (lawn phase) — 2026-12-10**

## Project Structure

```
project.godot          Godot 4.5 project config (mobile renderer, Jolt physics)
scenes/                31 scenes (main.tscn = entry point)
scripts/               37 gameplay scripts (GDScript)
shaders/               anime_sky.gdshader
assets/                models / textures / fonts / sounds / ui (binary, see below)
icons/                 UI icons
LOOP_NOTES_MM.md       Full development log (Burmese)
probe_*.gd / test_*.gd Dev-time probe & test scripts
```

## Status Highlights

- Town 1 rebuild: 140m x 140m map, 3m walls with West Entry + Road-to-Town-2 gates
- Central roundabout (30m), 4 connecting roads with crosswalks, four districts
  (Central Plaza / Residential 8 cottages / Market & Parking / NE Park)
- v54 ground detail phases: scatter (b), hills & paths (c), final tune (d), lawn (e)
- Grab3D Cozy model pipeline with 3-step check before import

## About Binary Assets

The `assets/` binaries (GLB models, textures, sounds, fonts ~218 MB) are NOT stored in
this repository branch — GitHub file tools available in this workflow handle text only.
Full project zips (`restaurant-sim-godot-v5x_*.zip`) are archived as GitHub Release
attachments instead. Clone this repo for code, download the release zip for the
complete runnable project.

## Development Notes

- Language: GDScript, all dev notes in Burmese (see `LOOP_NOTES_MM.md`)
- Physics: Jolt, ground collision = single flat BoxShape3D
- UI: virtual joystick, mobile-first HUD

# CS Offline Prototype

Android-first, single-player FPS prototype built with Godot 4.3.

## Current prototype
- Offline solo play on the included FPS map
- Touch controls: left virtual joystick, right-side camera look, fire, jump, reload and pause
- Keyboard/mouse and controller input actions are configured in the project
- Pistol with a 12-round magazine and 48 reserve rounds
- Android mobile renderer
- Android ARM64 debug APK and Windows x64 PC builds through GitHub Actions

## Build
Push to `main` or run the corresponding workflow manually:
- **Build CS Android APK** — creates `CS-Offline-APK`
- **Build CS Windows PC** — creates `CS-Windows-x64`

Both workflows import and smoke-test the Godot project before exporting. The Windows artifact contains the standalone executable with the game data embedded.

The Android workflow caches its debug signing key so subsequent APKs from the same workflow cache can be installed as updates over the previous build.

## PC controls
- WASD: move
- Right mouse button: look around
- Left mouse button: shoot
- Space: jump
- Escape: pause

## Android controls
- Left side: move
- Right side: look around
- FIRE: shoot
- JUMP: jump
- RELOAD: reload pistol
- Pause icon: pause/resume

## Notes
This branch is the offline prototype. Multiplayer functionality is intentionally not active.
The current map is still the prototype map; the Pokrovsky Estate asset has not yet been added because its downloadable model file is not present in the repository.

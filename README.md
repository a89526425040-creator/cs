# CS Offline Prototype

Android-first, single-player FPS prototype built with Godot 4.3.

## Current prototype
- Offline solo play on the included FPS map
- Touch controls: left virtual joystick, right-side camera look, fire, jump, reload and pause
- Pistol with a 12-round magazine and 48 reserve rounds
- Mobile renderer and landscape orientation
- Android ARM64 debug APK build through GitHub Actions

## Build
Push to `main` or run **Build CS Android APK** manually from GitHub Actions.
The workflow validates/imports the project with Godot 4.3 before exporting the APK.
The APK is uploaded as the `CS-Offline-APK` workflow artifact.

The workflow caches its Android debug signing key so subsequent APKs from this repository
can be installed as updates over the previous build from the same workflow cache.

## Controls
- Left side: move
- Right side: look around
- FIRE: shoot
- JUMP: jump
- RELOAD: reload pistol
- Pause icon: pause/resume

## Notes
This branch is the offline prototype. Multiplayer functionality is intentionally not active.

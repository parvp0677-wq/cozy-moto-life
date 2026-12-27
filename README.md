# Cozy Moto Life — Android-ready prototype

A small 3D motorcycle prototype for Godot 4.x using the Compatibility renderer.

## Play on desktop
1. Install Godot 4.2 or newer.
2. Import `project.godot`.
3. Press Play.
4. WASD / arrow keys steer and accelerate; Space brakes; V changes camera.

## Touch controls
On-screen LEFT, RIGHT, ACCELERATE, BRAKE / REVERSE and BRAKE buttons are included. The camera button switches between first- and third-person views.

## Multiplayer
- Host a session on port UDP 2456.
- Other players enter the host IP and join.
- Same-Wi-Fi play is the easiest test.
- Internet play needs a reachable server/public IP, UDP port forwarding, or a hosted relay/dedicated server.
- This is still a prototype: it relays player transforms but does not yet have authoritative anti-cheat physics, reconnect handling, matchmaking, or a production server.

## Android APK export
This ZIP is a Godot project, not an APK. To export an APK you need Godot 4.x on a PC, Godot Android export templates, Android SDK, and JDK. In Godot, install the Android build template, configure the SDK/JDK paths in Editor Settings, add an Android export preset, then export a debug APK. Install that APK on your phone for testing.

## 4 GB RAM performance
The project uses the Compatibility renderer, simple geometry, low-cost materials, and disabled real-time shadows. It is designed as a lightweight starting point, but actual FPS and memory use must be measured on the target phone. The current prototype still needs optimized final assets, sound, proper collision/road boundaries, menus, and device testing before release.

# Echoes • Unreal migration lab

The first UE 5.6 C++ prototype isolates a first-person encounter in Castle Vesper. It can coexist with the full Godot game in the parent directory. No Godot save files are opened or modified. The Unreal module has not been built or run in the editor yet.

![Nightwing mesh rendered offline in Blender](Nightwing.jpg)

The image is a Blender geometry preview with studio lighting. In the prototype, Unreal generates the mesh and hall at runtime. The scene appears when you play.

## Linux

Install the [Unreal Engine 5.6 Linux editor and C++ toolchain](https://dev.epicgames.com/documentation/en-us/unreal-engine/linux-development-quickstart-for-unreal-engine?application_version=5.6). The folder passed to the launcher should contain Engine. From the repository root, adjust the path for your installation.

```bash
bash Unreal/play-linux.sh "$HOME/UE_5.6"
```

The launcher builds ValeEditor and opens a windowed game using the Vesper mode. On a build error, check the first compiler diagnostic. On a launch error, see Unreal/Saved/Logs/Vale.log. The script does not install engine packages or edit your OS.

## Windows

With UE 5.6 and Visual Studio 2022 C++ game development tools installed, right-click Vale.uproject, generate project files and build ValeEditor in Development Editor / Win64. Open Vale.uproject and press Play. If Entry is blank, confirm the active game mode is VesperMode.

## Test the encounter

Move with WASD and aim with the mouse. Left click to slash after the initial 0.65-second draw. Stay within 2.7 metres and face the bat. Space dodges in your movement direction or backward while standing. Watch for the dive cue. R resets the fight.

Before promoting this branch, verify the editor compiles, the material accepts the Color parameter, the wings are visible from both sides, controller possession works and a fight can be lost, won and restarted. Test on the target GPU. The first prototype uses simple room geometry, articulated procedural wings and a camera-attached sword. It has no third-person player model, networking, save conversion, campaign, crafting or settlement systems.

## Portable tests

Run `bash Unreal/Tests/run.sh` with a C++17 compiler. Optionally pass an absolute OBJ output path for inspection. These tests cover the model topology, normals, attack timing, distance, facing, dodge and victory. They do not exercise Unreal APIs.

## Migration order

1. Verify this slice in the editor. Profile the 44,976-triangle mesh and implement lower detail versions before spawning a colony. Compare character proportions, silhouette, deformation, shading and motion in the actual engine.
2. Port the player, camera modes, input, equipment and animation. Bring over Glasswind’s kill counter, Regent and Castle Vesper rooms with their existing reward rules.
3. Port inventory, public contracts, companion schedules, skills, property and world locations. Introduce versioned save import with backups and compare against the Godot scenarios.
4. Test gameplay parity before switching the default branch. Keep the Unraid dedicated server milestone separate until gameplay authority and persistence are defined.

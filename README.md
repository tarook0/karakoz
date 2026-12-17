# Karakoz — The Last Light

A Syrian shadow theatre puppet must recover a stolen flame and relight the stage. This is a single 3840 × 720 level with a 1280 × 720 camera. Use Godot 4.7.2 (the tested version). Import project.godot in Project Manager, open it and press F5. No dependencies or asset downloads are needed.

| Key | Action |
|---|---|
| A / D or arrows | Walk and face left or right |
| Space | Jump. Release early for a shorter jump |
| K | Switch forms |
| J | Swing the baton in puppet form |
| Esc | Pause or resume |
| R | Restart at any time |

## Build guide and manual checks

Each step builds on the previous one. Scene files live in scenes/ and scripts in scripts/.

1. **Stage.** project.godot sets the window, main scene and Input Map. The .gitignore excludes Godot's cache. main.tscn and main.gd place reusable block.tscn instances from rectangles so the visible floor matches its solid shape. Press F5 and check the amber stage fills the window. Next, try moving on the floor.
2. **Movement.** player.tscn and player.gd use CharacterBody2D and move_and_slide() to resolve collisions. A short grace period lets you jump just after leaving an edge. A buffer remembers a jump pressed just before landing. Run right, hold Space shortly before the step, then try a short hop. Check the camera stays level. Next, walk into the gate.
3. **Transformation.** player.gd changes only the gate mask bit. A physics query checks the entire rectangle before restoring it. Press K at the gate and again halfway through. Check the hint appears and you can still move. Toggle quickly after leaving. Next, approach the moth.
4. **Combat.** moth.tscn and moth.gd use an Area2D for contact. The player's Attack area listens only during a swing and remembers targets until the next attack. Try J then K immediately. Pass through the moth unharmed, return to puppet form and take a hit. Check the flashing grace period. Face the moth and land two separate blows. Next, collect the drop.
5. **Ending.** main.gd listens for defeat and death signals so the moth and player do not need to know about the ending. First bypass the moth, jump the gap at a run and check the unlit lantern's hint. Return, defeat the moth and touch the flame as a puppet. Run and hold jump near the gap's edge. Reach the lantern as a puppet and check the bow. Restart after victory, falling and losing all three health diamonds. Next, check presentation.
6. **Presentation.** stage.gd draws the arches and skyline. frame.gd draws curtains on the HUD CanvasLayer so they stay fixed. puppet.gd and wings.gd animate the actors separately from physics. Check both directions, the baton arc, wing motion, shadow trail, pause and restart. Next, have a teammate try the level without instructions and note where they hesitate.

## Collision and tuning

| Object | Layer | Mask |
|---|---|---|
| Floor, step and end walls | 1 | None |
| Gate | 2 | None |
| Puppet | 1 | 1, 2 |
| Shadow | 1 | 1 |
| Moth | 3 | 1 |
| Attack | None | 3 |

Godot numbers layers from one. Layer 3 has bit value 4. The moth checks for a damage method because layer 1 also includes scenery. Flame and lantern use distance checks.

Select Player or Moth in main.tscn to tune exported properties in the Inspector. Change speed, jump speed and gravity together carefully. The current jump rises about 96 pixels over a 70-pixel step. Recheck the 120-pixel gap after changes. Edit block rectangles and LANTERN in main.gd to change the route.

To replace artwork, keep Visuals and Wings as Node2D anchors and replace their drawing scripts with AnimatedSprite2D children and a small animation controller. Keep the physics shapes on their existing parents. Visuals flips, stretches and bows independently of the hitbox.

## Verification

Run from the project directory.

```sh
godot --headless --path . --import
godot --headless --path . --quit-after 120
godot --headless --fixed-fps 60 --quit-after 2000 -s tests/play.gd
godot --headless --fixed-fps 60 --quit-after 2000 -s tests/route.gd
```

Look for PASS from each test and check for script errors. A timeout alone does not count. play.gd positions actors for isolated cases. route.gd drives the player from spawn to victory using input actions. Both depend on the default tuning.

Known limits include silent gameplay, runtime placement of scenery (use F5 to view the layout) and no desktop visual or physical keyboard verification yet. Headless checks cannot judge readability or how responsive movement feels.

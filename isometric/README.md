# Karakoz — The Last Light · Isometric edition

A shadow moth has taken the flame from a theatre in Damascus. Guide Karakoz through the courtyard, slip through the wooden lattice, recover the flame and light the lantern.

## Run

Use Godot 4.7.2, the tested desktop version. Open the existing project.godot in the parent directory. Open **isometric/Main.tscn** and press **F6** to run this scene. F5 still launches the original 2D game. Most of the courtyard is built at runtime, so the editor view will look sparse.

From the project root you can also run

```sh
godot --path . res://isometric/Main.tscn
```

The game uses the existing 1280 × 720 window and Compatibility renderer. Everything is built with Godot primitives, GDScript and the default font.

| Key | Action |
|---|---|
| WASD or arrows | Move relative to the screen. Combine two keys for diagonals. |
| Space | Jump |
| K | Switch between puppet and shadow |
| J | Strike toward the red chevron |
| Esc | Pause or resume |
| R | Restart, including while paused or after the ending |

**First run tip.** Go around the near side of the fountain. Approach the central lattice and press K. Hold D and S together to cross toward the moth. Press K again when clear. Stop just outside contact range, aim toward the moth and tap J twice about half a second apart. Touch the flame as a puppet. Cross back in shadow form, return to puppet form and jump onto the lantern platform. The lantern lights automatically when you land.

## Build guide and manual checks

### 1. Courtyard and camera

Main.tscn contains Environment, Actors, CameraRig, Sun, Sky and HUD. The environment uses courtyard.gd to build the floor, boundaries and dais. Fountain.tscn has a round collider under an octagonal mesh. geometry.gd separates visible parts from collision shapes so decorative edges never catch the player.

main.gd sets an orthographic Camera3D to KEEP_HEIGHT with size 14. It looks at (0, 0.7, 0) from an offset of (12, 12, 12). The equal offsets give 45° yaw and about 35.26° elevation. Objects keep the same apparent size across the courtyard.

- [ ] Run with F6. Check all corners are visible and the foreground walls stay low.
- [ ] Walk against the fountain, walls and platform. Check that the player stops.

### 2. Movement and flat artwork

Player.tscn uses CharacterBody3D. In player.gd, the camera's right and back vectors are flattened onto XZ, normalized and combined with input. Limiting the result to length one keeps diagonal movement fair. Gravity acts only on Y. A short grace period permits a jump just after leaving an edge. A buffer remembers a jump pressed just before landing. A downward ray places the floor marker.

cutout.gd sends a transparent SubViewport texture to a camera-facing Sprite3D. puppet.gd and wings.gd draw and animate the two actors. The sprite offset puts Karakoz's feet at the body origin.

- [ ] Try all eight directions. W should move straight toward the top of the screen.
- [ ] Approach the platform without jumping, then jump onto it. Check the marker stays below the puppet and the lantern remains out without a flame.

### 3. Transformation

ShadowGate.tscn and gate.gd put the lattice on layer 4. K changes one bit in the player's collision mask. Before switching back, player.gd checks the full capsule against the gate using intersect_shape. The same capsule handles both forms.

- [ ] Try jumping the gate and walking around its ends. Both routes should be blocked.
- [ ] Press K halfway through the lattice. Check the hint and keep walking. Switch rapidly outside it.
- [ ] In shadow form, try J and walk into the moth. Neither should deal damage.

### 4. Combat

The AttackPivot rotates independently of the artwork. aim.gd draws a chevron and a brief arc. A temporary Area3D detects targets. A direction check rejects targets behind you, a ray checks for walls, and a list prevents a second hit in the same swing. ShadowMoth.tscn uses moth.gd for patrol, a brief hurt state and a single defeat signal.

- [ ] Approach from different sides and strike. Press K during a swing to cancel it.
- [ ] Take contact damage, then check for one second of protection. Lose all three diamonds and restart.
- [ ] Defeat the moth with two swings. Check that only one flame appears.

### 5. Light and restart

main.gd listens for defeat and death. It checks flame pickup distance and requires a grounded puppet on the raised platform to win. Lantern.tscn uses lantern.gd to light the glass. The theatre screen reuses the live puppet texture as Karakoz bows. HUD.tscn and hud.gd keep input active during pause. Reloading the scene resets the run.

- [ ] Collect the flame, cross back, and try standing on the platform as a shadow. Switch to puppet form to win.
- [ ] Verify the bow, projection and lighting. Try R after victory, during play and during pause. Check Esc resumes.

### 6. Presentation and tuning

theatre.gd draws the fixed curtains and brass trim. courtyard.gd uses alternating stone colors, patterned tiles and a curtained screen. Static boxes of one material share a MultiMesh to reduce drawing work. The gold marker above shadow form helps track it behind the gate.

- [ ] Look for clipping at the lattice, behind the fountain and near the lantern. Check hints and attack direction against the tiles.
- [ ] Ask a teammate to find the return route without instructions. Watch where they hesitate.

## Physics reference

| Object | Layer number | Mask scans layers |
|---|---:|---|
| World and props | 1 | None |
| Puppet | 2 | 1 and 4 |
| Shadow | 2 | 1 |
| ShadowMoth contact area | 3 | 2 |
| Lattice | 4 | None |
| Baton area | 5 | 3 during a swing |

Layer numbers start at one. Layer 4 has bit value 8, so the puppet mask is 1 + 8 = 9. The gate's empty mask lets the player control passage. The moth's area handles both contact and being hit. The flame and lantern use proximity checks.

## Team changes

Select Player in Main.tscn to adjust speed (4.5 m/s), acceleration, braking, gravity (20 m/s²), jump speed (5 m/s), grace and buffer (0.1 s each), health (3), protection (1 s) or cooldown (0.35 s). The jump rises about 0.6 m above the floor. Keep the 0.4 m platform reachable. Select ShadowMoth to change patrol endpoints and speed. Change Main's view height to adjust framing. Input bindings are added at runtime in main.gd without editing project.godot.

To replace the art, keep Visuals, Paper and the Drawing node. Add an AnimatedSprite2D under Drawing, replace the drawing calls with animation selection, and keep the existing pose variables. Align the feet to Drawing's origin. Both the character and the projection will receive the new texture. Keep the capsule and attack pivot separate.

## Automated checks

Run these commands from the parent project root.

```sh
godot --headless --path . --import
godot --headless --path . --quit-after 120 res://isometric/Main.tscn
godot --headless --path . --fixed-fps 60 --quit-after 2200 -s isometric/tests/check.gd
godot --headless --path . --fixed-fps 60 --quit-after 1200 -s isometric/tests/route.gd
```

Look for PASS and PASS route. A timeout alone does not count. check.gd sets positions for isolated cases, checks key mappings, and verifies all eight movement and attack directions. route.gd plays from spawn to victory with input actions alone. Its timings assume the default settings.

## Known limitations

This prototype is silent. The low foreground walls have tall invisible boundaries. Props can briefly cover part of the silhouette. The fixed layout targets 16:9. Physical keyboard feel and frame rate on team hardware still need hands-on testing.

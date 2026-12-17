extends SceneTree

func _initialize() -> void:
	run.call_deferred()

func frames(count: int) -> void:
	for i in count:
		await physics_frame

func run() -> void:
	assert(change_scene_to_file("res://isometric/Main.tscn") == OK)
	await frames(5)
	var cam := root.get_camera_3d()
	var bindings := {
		KEY_W:"move_up", KEY_UP:"move_up", KEY_S:"move_down", KEY_DOWN:"move_down",
		KEY_A:"move_left", KEY_LEFT:"move_left", KEY_D:"move_right", KEY_RIGHT:"move_right",
		KEY_SPACE:"jump", KEY_K:"toggle_shadow", KEY_J:"attack", KEY_ESCAPE:"pause", KEY_R:"restart"
	}
	for code: Key in bindings:
		var event := InputEventKey.new()
		event.keycode = code
		event.pressed = true
		assert(event.is_action_pressed(bindings[code]))
	assert(cam.projection == Camera3D.PROJECTION_ORTHOGONAL)
	for x in [-7,7]:
		for z in [-4,4]:
			assert(cam.is_position_in_frustum(Vector3(x,0,z)))
	var actor := current_scene.get_node("Actors/Player") as Node3D
	assert(cam.is_position_in_frustum(actor.position))
	var ray := PhysicsRayQueryParameters3D.create(Vector3.UP, Vector3.DOWN)
	assert(actor.get_world_3d().direct_space_state.intersect_ray(ray))
	var p := actor as CharacterBody3D
	assert(p.is_on_floor() and p.get_node("Visuals").texture != null)
	for x in [-1,0,1]:
		for y in [-1,0,1]:
			if not x and not y:
				continue
			p.position = Vector3(-5,0.01,1.5)
			p.velocity = Vector3.ZERO
			drive(x,y)
			await frames(12)
			var screen := cam.unproject_position(p.position)-cam.unproject_position(Vector3(-5,0,1.5))
			assert(screen.normalized().dot(Vector2(x,y).normalized()) > 0.95)
			assert(absf(p.velocity.length()-4.5) < 0.02)
			drive(0,0)
			await frames(9)
	p.position = Vector3(-5,0.01,0)
	await frames(3)
	drive(1,-1)
	await frames(18)
	assert(p.position.z > -0.3)
	await tap("jump")
	await frames(20)
	drive(0,0)
	await frames(15)
	assert(absf(p.position.y-0.4) < 0.02)
	p.position = Vector3(-1,0.01,0)
	drive(1,1)
	await frames(19)
	await tap("jump")
	await frames(35)
	assert(p.position.x < -0.42)
	await tap("toggle_shadow")
	await tap("toggle_shadow")
	assert(p.collision_mask == 1 and p.position.x < -0.16)
	assert(current_scene.get_node("HUD").get("warning") > 0)
	await frames(13)
	await tap("toggle_shadow")
	assert(p.collision_mask == 9 and p.position.x > 0.44)
	drive(0,0)
	for i in 11:
		await tap("toggle_shadow")
	assert(p.collision_mask == 1)
	p.position = Vector3(-1,0.01,2)
	drive(1,1)
	await frames(40)
	assert(p.position.x < -0.44 and p.is_on_floor())
	drive(0,0)
	await tap("toggle_shadow")
	var moth := current_scene.get_node("Actors/ShadowMoth") as Area3D
	moth.set("speed",0.0)
	p.position = Vector3(-0.65,0,0)
	moth.position = Vector3(0.65,0.72,0)
	drive(1,1)
	await tap("attack")
	drive(0,0)
	await frames(5)
	assert(moth.get("health") == 2)
	await tap("toggle_shadow")
	assert(not p.get_node("AttackPivot/Area").monitoring)
	p.position = Vector3(3,0,0)
	moth.position = Vector3(3,0.72,0)
	await frames(25)
	await tap("attack")
	assert(p.get("health") == 3 and p.get("swing") <= 0)
	await tap("toggle_shadow")
	await frames(5)
	assert(p.get("health") == 2)
	p.position = Vector3(3,0,0)
	await frames(6)
	assert(p.get("health") == 2)
	await frames(20)
	for side in [-1,1]:
		p.position = Vector3(3,0.01,side*1.35)
		p.velocity = Vector3.ZERO
		drive(side,-side)
		await tap("attack")
		drive(0,0)
		await frames(22)
		if side == -1:
			assert(moth.get("health") == 1)
	assert(not is_instance_valid(moth))
	assert(current_scene.get_node("Flame").visible)
	p.position = Vector3(-5,0.41,-1.15)
	await frames(6)
	assert(not current_scene.get("won"))
	p.position = Vector3(3,0.01,0)
	await frames(5)
	assert(current_scene.get("collected"))
	p.position = Vector3(-5,0.41,-1.15)
	await frames(6)
	assert(current_scene.get("won"))
	await command("restart")
	assert(not current_scene.get("won"))
	await command("pause")
	assert(paused)
	await command("pause")
	assert(not paused)
	var previous := current_scene
	await command("pause")
	await command("restart")
	assert(not paused and current_scene != previous)
	p = current_scene.get_node("Actors/Player")
	for i in 3:
		p.call("take_damage",Vector3(-6,0,1.5))
		await frames(65)
	assert(current_scene.get("ended") and not current_scene.get("won"))
	await command("restart")
	assert(not current_scene.get("ended"))
	# Verify contact in every camera-relative direction using a fresh
	# stationary enemy for each swing.
	for x in [-1,0,1]:
		for y in [-1,0,1]:
			if not x and not y:
				continue
			await command("restart")
			p = current_scene.get_node("Actors/Player")
			moth = current_scene.get_node("Actors/ShadowMoth")
			moth.set("speed",0.0)
			p.position = Vector3(4,0.01,0)
			var direction := Vector3(x+y,0,y-x).normalized()
			moth.position = p.position+direction*1.35+Vector3.UP*0.72
			drive(x,y)
			await frames(2)
			await tap("attack")
			drive(0,0)
			await frames(11)
			assert(moth.get("health") == 1)
	print("PASS")
	quit()

func drive(x: int,y: int) -> void:
	var axes := {"move_left":x<0,"move_right":x>0,"move_up":y<0,"move_down":y>0}
	for action: String in axes:
		if axes[action]:
			Input.action_press(action)
		else:
			Input.action_release(action)

func tap(action: String) -> void:
	Input.action_press(action)
	await frames(1)
	Input.action_release(action)
	await frames(1)

func command(action: String) -> void:
	var event := InputEventAction.new()
	event.action = action
	event.pressed = true
	Input.parse_input_event(event)
	await frames(5)
	Input.action_release(action)

extends SceneTree

func _initialize() -> void:
	run.call_deferred()

func frames(count: int) -> void:
	for i in count:
		await physics_frame

func run() -> void:
	change_scene_to_file("res://scenes/main.tscn")
	await frames(6)
	var p: CharacterBody2D = current_scene.get_node("Player")
	assert(p.is_on_floor())
	Input.action_press("move_right")
	await frames(61)
	Input.action_press("jump")
	await frames(31)
	Input.action_release("jump")
	assert(p.position.y < 470 and p.position.x > 500)
	await frames(200)
	assert(abs(p.position.x - 1354) < 1)
	await tap("toggle_shadow")
	await tap("toggle_shadow")
	assert(p.get("form") == 1 and p.position.x < 1370)
	await frames(30)
	for i in 5:
		await tap("toggle_shadow")
	assert(p.get("form") == 0 and p.position.x > 1486)
	Input.action_release("move_right")
	var moth: Area2D = current_scene.get_node("Moth")
	await tap("attack")
	await tap("toggle_shadow")
	assert(p.get("swing") <= 0)
	p.position = moth.position
	await tap("attack")
	await frames(24)
	assert(p.get("health") == 3 and moth.get("health") == 2)
	await tap("toggle_shadow")
	await frames(6)
	assert(p.get("health") == 2)
	p.position = moth.position
	await frames(4)
	assert(p.get("health") == 2)
	for i in 2:
		p.position = moth.position - Vector2(65,0)
		await frames(2)
		await tap("attack")
		await frames(23)
		if i == 0:
			assert(moth.get("health") == 1)
	assert(not is_instance_valid(moth))
	p.position = Vector2(3560,540)
	await frames(3)
	assert(not current_scene.get("won"))
	p.position = current_scene.get_node("Light").position
	await frames(3)
	assert(current_scene.get("collected"))
	Input.action_press("move_right")
	while p.position.x < 2750:
		await frames(1)
	Input.action_press("jump")
	await frames(30)
	Input.action_release("jump")
	await frames(180)
	Input.action_release("move_right")
	assert(current_scene.get("won"))
	await tap("restart")
	await frames(6)
	assert(not current_scene.get("won"))
	current_scene.get_node("Player").position = Vector2(2880,560)
	await frames(60)
	assert(current_scene.get("lost"))
	await tap("restart")
	await frames(6)
	assert(not current_scene.get("lost"))
	await tap("pause")
	assert(paused)
	await tap("pause")
	assert(not paused)
	var hero: Node2D = current_scene.get_node("Player")
	for i in 3:
		hero.call("damage",1000.0)
		await frames(65)
	assert(current_scene.get("lost"))
	print("PASS")
	quit()

func tap(action: String) -> void:
	var event := InputEventAction.new()
	event.action = action
	event.pressed = true
	Input.parse_input_event(event)
	await frames(1)
	Input.action_release(action)
	await frames(1)

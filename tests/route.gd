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
	var moth: Area2D = current_scene.get_node("Moth")
	while moth.position.x - p.position.x > 90:
		await frames(1)
	Input.action_release("move_right")
	await tap("attack")
	await frames(22)
	Input.action_press("move_right")
	while moth.position.x - p.position.x > 80:
		await frames(1)
	await tap("attack")
	while p.position.x < 2750:
		await frames(1)
	Input.action_press("jump")
	await frames(30)
	Input.action_release("jump")
	await frames(180)
	Input.action_release("move_right")
	assert(current_scene.get("won"))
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

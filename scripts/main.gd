extends Node2D

const BLOCK := preload("res://scenes/block.tscn")

func _ready() -> void:
	for action: String in ["move_left","move_right","jump","attack","toggle_shadow","restart","pause"]:
		assert(InputMap.action_has_event(action, InputMap.action_get_events(action)[0]))
	block(Rect2(0,580,2820,280))
	block(Rect2(-60,0,60,800))
	block(Rect2(3840,0,60,800))
	block(Rect2(480,510,190,70))
	var gate := block(Rect2(1370,0,100,580))
	gate.collision_layer = 2
	gate.get_node("Face").color = Color("422439")
	gate.draw.connect(draw_gate.bind(gate))
	gate.get_node("Face").show_behind_parent = true
	block(Rect2(2940,580,900,280))
	$Moth.defeated.connect(drop_flame)
	player.died.connect(lose)
	$Light.draw.connect(draw_flame)

func block(rect: Rect2) -> StaticBody2D:
	var body: StaticBody2D = BLOCK.instantiate()
	body.position = rect.get_center()
	body.get_node("Shape").shape.size = rect.size
	body.get_node("Face").position = -rect.size / 2
	body.get_node("Face").size = rect.size
	add_child(body)
	return body

@onready var player := $Player
var collected := false
var won := false
var lost := false
var dropped := false
const LANTERN := Vector2(3560,520)

func drop_flame(at: Vector2) -> void:
	dropped = true
	$Light.position = at
	$Light.queue_redraw()

func lose() -> void:
	lost = true
	player.set_physics_process(false)

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("restart"):
		get_tree().paused = false
		get_tree().reload_current_scene.call_deferred()
	elif event.is_action_pressed("pause") and not (won or lost):
		get_tree().paused = not get_tree().paused
		$HUD/Guide.text = "Paused    •    Esc to resume    /    R to restart"

func _process(_delta: float) -> void:
	if get_tree().paused:
		return
	var pos: Vector2 = player.position
	var puppet: bool = player.form == 0
	if pos.y > 820:
		lose()
	if dropped and puppet and pos.distance_to($Light.position) < 70:
		collected = true
		dropped = false
		$Light.hide()
	var hint := "A / D or arrows    •    Move                 Space    •    Hold to jump higher"
	if pos.x > 900:
		hint = "K    •    Become a shadow to slip through the patterned gate"
	if pos.x > 1486:
		hint = "K    •    Return to puppet form" if not puppet else "J    •    Strike the moth twice to recover the flame"
	if dropped:
		hint = "Touch the flame in puppet form"
	if pos.x > 2560 and not collected:
		hint = "← Return to the moth for the flame"
	if collected:
		hint = "Jump across the gap    •    Carry the flame to the lantern →"
	if pos.distance_to(LANTERN) < 100:
		if not collected:
			hint = "← Recover the stolen flame from the moth first"
		elif not puppet:
			hint = "Press K to light the lantern in puppet form"
		elif not won:
			won = true
			$Player/Visuals.show()
			player.velocity = Vector2.ZERO
			player.swing = 0
			player.set_physics_process(false)
			$Stage.queue_redraw()
			queue_redraw()
			create_tween().tween_property($Player/Visuals,"rotation",0.65 * player.facing,0.6)
	if won:
		hint = "The Last Light    •    The theatre shines again!        R to replay"
	if lost:
		hint = "The light fades…        R to try again"
	$HUD/Guide.text = hint
	$HUD/Status.text = "◆ ".repeat(player.health) + "     " + ("PUPPET" if puppet else "SHADOW") + "      /      " + ("Flame recovered" if collected else "Flame missing") + "                                     Esc   Pause      R   Restart"

func draw_gate(gate: Node2D) -> void:
	for y in range(-260,290,60):
		for angle in [0.0,PI/4]:
			gate.draw_set_transform(Vector2(0,y),angle)
			gate.draw_rect(Rect2(-20,-20,40,40),Color("cd8763"),false,2)

func _draw() -> void:
	draw_set_transform(LANTERN)
	for side in [-1,1]:
		draw_line(Vector2(side*38,60),Vector2(side*38,-58),Color.BLACK,8)
	draw_colored_polygon(PackedVector2Array([Vector2(-57,-56),Vector2(0,-115),Vector2(57,-56)]),Color.BLACK)
	if won:
		for r in range(300,0,-10):
			draw_circle(Vector2.ZERO,r,Color(1,0.9,0.4,0.07))
		draw_circle(Vector2.ZERO,29,Color.LIGHT_YELLOW)

func draw_flame() -> void:
	if dropped:
		$Light.draw_circle(Vector2.ZERO,34,Color(1,0.55,0,0.5))
		$Light.draw_circle(Vector2.ZERO,16,Color.LIGHT_YELLOW)
		$Light.draw_line(Vector2.ZERO,Vector2(6,-28),Color.LIGHT_YELLOW,11)

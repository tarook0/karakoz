extends Node3D

const Player := preload("res://isometric/player.gd")
@onready var player: Player = $Actors/Player
@onready var lantern: Node3D = $Environment/Lantern
var bob: Tween
var collected := false
var ended := false
var won := false

@export var view_height := 14.0
@onready var camera: Camera3D = $CameraRig/Camera3D

func _ready() -> void:
	$Sky.environment.background_color = Color("27131f")
	bind_controls()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.keep_aspect = Camera3D.KEEP_HEIGHT
	camera.size = view_height
	var target := Vector3(0,0.7,0)
	camera.global_position = target + Vector3(12,12,12)
	camera.look_at(target,Vector3.UP)
	camera.current = true
	$Actors/Player.blocked.connect($HUD.show_blocked)
	$Actors/Player.died.connect(finish.bind(false))
	$Actors/ShadowMoth.defeated.connect(drop_flame)

func bind_controls() -> void:
	var keys := {
		"move_up": [KEY_W, KEY_UP], "move_down": [KEY_S, KEY_DOWN],
		"move_left": [KEY_A, KEY_LEFT], "move_right": [KEY_D, KEY_RIGHT],
		"jump": [KEY_SPACE], "attack": [KEY_J], "toggle_shadow": [KEY_K],
		"pause": [KEY_ESCAPE], "restart": [KEY_R]
	}
	for action: String in keys:
		if not InputMap.has_action(action):
			InputMap.add_action(action)
		for code: Key in keys[action]:
			var event := InputEventKey.new()
			event.keycode = code
			if not InputMap.action_has_event(action,event):
				InputMap.action_add_event(action,event)

func drop_flame(at: Vector3) -> void:
	bob = create_tween().set_loops()
	bob.tween_property($Flame/Spark,"position:y",0.15,0.45)
	bob.tween_property($Flame/Spark,"position:y",-0.12,0.45)
	$Flame.position = at
	$Flame.show()

func _physics_process(delta: float) -> void:
	if ended:
		return
	var puppet := player.form == Player.Form.PUPPET
	var pos := player.global_position
	if puppet and $Flame.visible and pos.distance_to($Flame.position) < 0.95:
		$Flame.hide()
		bob.kill()
		collected = true
	var on_dais := player.is_on_floor() and pos.y >= 0.38 and pos.distance_to(lantern.global_position) < 1.6
	$HUD.update_status(player.health,player.max_health,puppet,collected,guide(pos,puppet),delta)
	if puppet and collected and on_dais:
		finish(true)

func guide(pos: Vector3, puppet: bool) -> String:
	if absf(pos.x) < 1.25:
		return "K   Become a shadow to slip through the lattice" if puppet else "Walk through the lattice, then press K when clear"
	if pos.x > 0:
		if collected:
			return "Return through the gate in shadow form"
		if not puppet:
			return "K   Return to puppet form"
		if $Flame.visible:
			return "Touch the golden flame"
		return "Face the moth and press J twice   •   Watch your direction marker"
	if collected:
		return "Space   Jump onto the lantern platform" if puppet else "K   Return to puppet form to light the lantern"
	if pos.distance_to(lantern.global_position) < 2.4:
		return "The lantern is dark   •   Recover the moth’s flame beyond the lattice"
	return "WASD or arrows   Move      Space   Jump      K   Shadow      J   Strike"

func finish(victory: bool) -> void:
	ended = true
	won = victory
	$HUD.update_status(player.health,player.max_health,true,collected,"",0.0)
	$HUD.finish(won)
	$Actors.process_mode = Node.PROCESS_MODE_DISABLED
	if won:
		$Environment/Lantern.ignite()
		$Actors/Player/AttackPivot.hide()
		$Sky.environment.ambient_light_energy = 0.57
		$Environment/Projection.texture = $Actors/Player/Visuals.texture
		$Environment/Projection.show()
		$Environment/Projection.modulate = Color("251622")
		player.art.attacking = false
		player.art.pace = 0.0
		player.art.airborne = false
		player.art.hurt = false
		player.art.scale = Vector2.ONE
		player.art.queue_redraw()
		var bow := create_tween().set_parallel()
		bow.tween_property($Sun,"light_energy",0.73,1.0)
		bow.tween_property($Sun,"light_color",Color("ffdc9a"),1.0)
		bow.tween_property(player.art,"bow",0.76,0.75)
		player.art.process_mode = Node.PROCESS_MODE_ALWAYS

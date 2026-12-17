extends CharacterBody3D

enum Form { PUPPET, SHADOW }
signal blocked
var form := Form.PUPPET
var morph: Tween

signal died
@export var max_health := 3
@export var cooldown := 0.35
@export var protection := 1.0

@onready var health := max_health
@onready var area: Area3D = $AttackPivot/Area
var struck: Array[Area3D] = []
var recovery := 0.0
var swing := 0.0
var immune := 0.0
var stagger := 0.0

@export var speed := 4.5
@export var acceleration := 34.0
@export var braking := 42.0
@export var gravity := 20.0
@export var jump_speed := 5.0
@export var coyote_time := 0.1
@export var jump_buffer := 0.1

@onready var art := $Visuals/Paper/Drawing
var grace := 0.0
var buffered := 0.0
var facing := Vector3(1,0,-1).normalized()

func _physics_process(delta: float) -> void:
	if Input.is_action_just_pressed("toggle_shadow"):
		switch_form()
	var direction := read_direction()
	if direction and swing <= 0:
		facing = direction
		var side := facing.dot(get_viewport().get_camera_3d().global_basis.x)
		if absf(side) > 0.01:
			art.scale.x = signf(side)
	fight(delta)
	move_player(direction,delta)
	update_visuals()

func read_direction() -> Vector3:
	var stick := Input.get_vector("move_left","move_right","move_up","move_down")
	var camera := get_viewport().get_camera_3d()
	var right := camera.global_basis.x
	var back := camera.global_basis.z
	right.y = 0
	back.y = 0
	return (right.normalized()*stick.x + back.normalized()*stick.y).limit_length()

func move_player(direction: Vector3, delta: float) -> void:
	if stagger > 0:
		direction = Vector3.ZERO
	var horizontal := Vector3(velocity.x,0,velocity.z)
	var rate := acceleration if direction else braking
	if stagger > 0:
		rate = 12.0
	horizontal = horizontal.move_toward(direction*speed,rate*delta)
	velocity.x = horizontal.x
	velocity.z = horizontal.z
	grace = coyote_time if is_on_floor() else grace-delta
	buffered = jump_buffer if Input.is_action_just_pressed("jump") else buffered-delta
	velocity.y -= gravity*delta
	if buffered > 0 and grace > 0:
		velocity.y = jump_speed
		buffered = 0
		grace = 0
	move_and_slide()

func update_visuals() -> void:
	art.pace = Vector2(velocity.x,velocity.z).length()/speed
	art.airborne = not is_on_floor()
	# Project the landing marker onto the nearest solid floor.
	var ray := PhysicsRayQueryParameters3D.create(global_position+Vector3.UP*0.5,global_position+Vector3.DOWN*2,1)
	var hit := get_world_3d().direct_space_state.intersect_ray(ray)
	if hit:
		$Marker.global_position = hit.position + Vector3.UP*0.018

func switch_form() -> void:
	if form == Form.SHADOW:
		var query := PhysicsShapeQueryParameters3D.new()
		query.shape = $Shape.shape
		query.transform = $Shape.global_transform
		query.collision_mask = 8
		query.margin = 0.01
		if not get_world_3d().direct_space_state.intersect_shape(query,1).is_empty():
			blocked.emit()
			return
		form = Form.PUPPET
	else:
		form = Form.SHADOW
		swing = 0.0
	set_collision_mask_value(4,form == Form.PUPPET)
	art.shadow = form == Form.SHADOW
	$Wisp.visible = art.shadow
	if morph:
		morph.kill()
	art.scale.y = 0.25
	morph = create_tween()
	morph.tween_property(art,"scale:y",1.0,0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func fight(delta: float) -> void:
	immune -= delta
	stagger -= delta
	recovery -= delta
	swing -= delta
	if form == Form.PUPPET and recovery <= 0 and Input.is_action_just_pressed("attack"):
		swing = 0.17
		recovery = cooldown
		struck.clear()
	$AttackPivot.look_at(global_position + facing,Vector3.UP)
	$AttackPivot/Aim.visible = form == Form.PUPPET
	$AttackPivot/Aim.swing(swing > 0)
	area.monitoring = swing > 0
	art.attacking = swing > 0
	art.progress = clampf(1.0-swing/0.17,0,1)
	art.hurt = immune > 0 and int(immune*12)%2 == 1
	if swing <= 0:
		return
	for target: Area3D in area.get_overlapping_areas():
		if target in struck:
			continue
		var origin := global_position + Vector3.UP*0.68
		var towards := target.global_position-origin
		if towards.normalized().dot(facing) < 0.42:
			continue
		# Check both world and gate before applying an overlap.
		var ray := PhysicsRayQueryParameters3D.create(origin,target.global_position,9)
		if get_world_3d().direct_space_state.intersect_ray(ray).is_empty():
			struck.append(target)
			target.call("hit")

func take_damage(source: Vector3) -> void:
	if form == Form.SHADOW or immune > 0 or health == 0:
		return
	health -= 1
	immune = protection
	stagger = 0.17
	var away := global_position-source
	away.y = 0
	velocity = (away.normalized() if away else -facing)*4.0 + Vector3.UP*2.5
	if health == 0:
		died.emit()

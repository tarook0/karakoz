extends CharacterBody2D

@export var speed := 280.0
@export var gravity := 1500.0
@export var jump_speed := -550.0
@export var grace := 0.1
@export var buffer := 0.12
var coyote := 0.0
var queued := 0.0
var facing := 1.0

func _physics_process(delta: float) -> void:
	if Input.is_action_just_pressed("toggle_shadow"):
		transform_form()
	combat(delta)
	move_player(delta)

func move_player(delta: float) -> void:
	var axis := Input.get_axis("move_left","move_right")
	if axis and swing <= 0:
		facing = signf(axis)
		$Visuals.scale.x = facing
	velocity.x = move_toward(velocity.x, axis * speed, delta * (2100 if axis else 2800))
	coyote = grace if is_on_floor() else coyote - delta
	queued = buffer if Input.is_action_just_pressed("jump") else queued - delta
	velocity.y += gravity * delta
	if queued > 0 and coyote > 0:
		velocity.y = jump_speed
		queued = 0
		coyote = 0
	if Input.is_action_just_released("jump") and velocity.y < -200:
		velocity.y *= 0.45
	move_and_slide()

enum Form { PUPPET, SHADOW }
var form := Form.PUPPET

func transform_form() -> void:
	if form == Form.SHADOW:
		var query := PhysicsShapeQueryParameters2D.new()
		query.shape = $Shape.shape
		query.transform = $Shape.global_transform
		query.collision_mask = 2
		if not get_world_2d().direct_space_state.intersect_shape(query,1).is_empty():
			$Hint.show()
			await get_tree().create_timer(1).timeout
			$Hint.hide()
			return
		form = Form.PUPPET
	else:
		form = Form.SHADOW
		swing = 0
	set_collision_mask_value(2,form == Form.PUPPET)
	$Visuals.modulate.a = 0.6 if form == Form.SHADOW else 1.0
	$Visuals.scale.y = 0.3
	create_tween().tween_property($Visuals,"scale:y",1.0,0.2)

signal died
@export var max_health := 3
@export var immunity := 1.0
@export var cooldown := 0.35
@onready var health := max_health
var swing := 0.0
var recovery := 0.0
var protected_time := 0.0
var struck: Array[Area2D] = []

func combat(delta: float) -> void:
	protected_time -= delta
	$Visuals.visible = health == 0 or protected_time <= 0 or int(protected_time * 12) % 2 == 0
	recovery -= delta
	swing -= delta
	if form == Form.PUPPET and recovery <= 0 and Input.is_action_just_pressed("attack"):
		swing = 0.16
		recovery = cooldown
		struck.clear()
		$Attack.position.x = facing * 50
	$Attack.monitoring = swing > 0
	if swing > 0:
		for target: Area2D in $Attack.get_overlapping_areas():
			if not struck.has(target):
				struck.append(target)
				target.call("hit")

func damage(source: float) -> void:
	if form == Form.SHADOW or protected_time > 0 or health <= 0:
		return
	health -= 1
	protected_time = immunity
	velocity = Vector2(390 if position.x >= source else -390,-210)
	if health == 0:
		died.emit()

extends Area3D

signal defeated(at: Vector3)
enum State { PATROL, HURT, DEAD }

@export var start := Vector3(4,0.72,-1.6)
@export var finish := Vector3(4,0.72,1.6)
@export var speed := 1.35
var state := State.PATROL
var health := 2
@onready var target := finish

func _ready() -> void:
	position = start

func _physics_process(delta: float) -> void:
	if state != State.PATROL:
		return
	position = position.move_toward(target,speed*delta)
	if position == target:
		target = start if target == finish else finish
	for body: Node3D in get_overlapping_bodies():
		body.call("take_damage", global_position)

func hit() -> void:
	if state != State.PATROL:
		return
	health -= 1
	if health == 0:
		state = State.DEAD
		defeated.emit(global_position)
		queue_free()
		return
	state = State.HURT
	$Visuals.modulate = Color(4,1,0.6)
	$Visuals.scale *= 0.75
	await get_tree().create_timer(0.22,false).timeout
	$Visuals.scale = Vector3.ONE
	$Visuals.modulate = Color.WHITE
	state = State.PATROL

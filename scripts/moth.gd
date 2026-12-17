extends Area2D

signal defeated(at: Vector2)
enum State { PATROL, HURT, DEAD }
@export var left := 2110.0
@export var right := 2450.0
@export var speed := 85.0
var state := State.PATROL
var health := 2
var direction := 1

func _physics_process(delta: float) -> void:
	if state != State.PATROL:
		return
	position.x += direction * speed * delta
	if position.x >= right or position.x <= left:
		direction *= -1
	for body: Node2D in get_overlapping_bodies():
		if body.has_method("damage"):
			body.damage(position.x)

func hit() -> void:
	if state != State.PATROL:
		return
	health -= 1
	if health == 0:
		state = State.DEAD
		defeated.emit(position)
		queue_free()
		return
	state = State.HURT
	modulate.a = 0.3
	await get_tree().create_timer(0.23).timeout
	modulate.a = 1
	state = State.PATROL

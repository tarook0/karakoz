extends "res://isometric/geometry.gd"

const GOLD := Color("ffbc25")
const RUST := Color("a42718")
var arc: Array[Node3D] = []

func _ready() -> void:
	luminous(GOLD)
	for side in [-1,1]:
		box(Vector3(side*0.085,0.04,-0.56),Vector3(0.08,0.035,0.31),RUST).rotation.y = side*0.69
	for i in range(-10,11):
		var angle := i*0.105
		var point := Vector3(0,0.54,-1.47).rotated(Vector3.UP,angle)
		var slice := box(point,Vector3(0.18,0.12,0.14),GOLD)
		slice.rotation.y = angle
		slice.visible = false
		arc.append(slice)

func swing(active: bool) -> void:
	for piece in arc:
		piece.visible = active

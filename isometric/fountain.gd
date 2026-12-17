extends "res://isometric/geometry.gd"

func _ready() -> void:
	drum(Vector3(0,0.12,0), 1.04,0.24,Color("795048"))
	drum(Vector3(0,0.31,0), 1.0,0.16,Color("fff0bc"))
	drum(Vector3(0,0.4,0), 0.85,0.025,Color("42a59e"))
	drum(Vector3(0,0.59,0), 0.18,0.4,Color("e7b66f"))
	drum(Vector3(0,0.82,0), 0.37,0.09,Color("ffdfa0"))
	var body := StaticBody3D.new()
	body.collision_mask = 0
	var collider := CollisionShape3D.new()
	var shape := CylinderShape3D.new()
	shape.radius = 1.0
	shape.height = 1.4
	collider.shape = shape
	collider.position.y = 0.7
	body.add_child(collider)
	add_child(body)
	for i in 8:
		var angle := i*TAU/8
		var rim := Vector3(0,0.43,0.865).rotated(Vector3.UP,angle+PI/8)
		box(rim,Vector3(0.71,0.11,0.12),Color("216967")).rotation.y = angle+PI/8
		var jet := Vector3(0,0.62,0.36).rotated(Vector3.UP,angle)
		drum(jet,0.021,0.41,Color("9af8e3"))
	drum(Vector3(0,0.928,0),0.16,0.16,Color("bc7e39"))
	drum(Vector3(0,1.055,0),0.075,0.15,Color("ffe5a0"))

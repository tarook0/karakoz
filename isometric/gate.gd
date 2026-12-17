extends "res://isometric/geometry.gd"

func _ready() -> void:
	# The gate never scans for the player. Only the player's mask changes.
	solid(Vector3(0,1.5,0), Vector3(0.32,3,2.4),8)
	var wood := Color("502636")
	for z in [-1.17,1.17]:
		box(Vector3(0,0.82,z),Vector3(0.32,1.64,0.18),wood)
	for y in [0.09,1.45]:
		box(Vector3(0,y,0),Vector3(0.26,0.15,2.4),wood)
	for z in [-0.81,-0.27,0.27,0.81]:
		for side in [-1,1]:
			box(Vector3(0,0.77,z),Vector3(0.08,1.47,0.065),wood).rotation.x = side*0.38
	for z in [-1.17,1.17]:
		drum(Vector3(0,1.66,z),0.2,0.11,Color("d1873b"))
		drum(Vector3(0,1.77,z),0.1,0.14,Color("ffce70"))
	for z in [-0.81,-0.27,0.27,0.81]:
		box(Vector3(0,0.77,z),Vector3(0.14,0.18,0.18),Color("ffa847")).rotation.x = PI/4

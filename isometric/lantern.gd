extends "res://isometric/geometry.gd"

const BRONZE := Color("71391a")
var glass: MeshInstance3D

func _ready() -> void:
	drum(Vector3(0,0.1,0),0.45,0.2,BRONZE)
	drum(Vector3(0,0.28,0),0.32,0.16,Color("d69030"))
	glass = drum(Vector3(0,0.75,0),0.32,0.8,Color("743835"))
	for i in 6:
		drum(Vector3(0.32,0.74,0).rotated(Vector3.UP,i*TAU/6),0.037,0.82,BRONZE)
	drum(Vector3(0,1.17,0),0.45,0.12,BRONZE)
	drum(Vector3(0,1.31,0),0.26,0.17,Color("d69030"))
	drum(Vector3(0,1.49,0),0.085,0.22,BRONZE)
	solid(Vector3(0,0.7,0),Vector3(0.55,1.4,0.55))

func ignite() -> void:
	var fire := paint(Color("ffec94"))
	fire.emission_enabled = true
	fire.emission = Color("ffe782")
	glass.material_override = fire
	create_tween().tween_property($Glow,"light_energy",4.0,0.8)

extends "res://isometric/geometry.gd"

const STONE := Color("bd8259")
const SAND := Color("d5a375")
const WOOD := Color("683729")

func _ready() -> void:
	box(Vector3(0,-0.25,0), Vector3(14,0.5,8), SAND)
	solid(Vector3(0,-0.25,0), Vector3(14,0.5,8))
	for side in [-1,1]:
		var height := 2.4 if side < 0 else 0.24
		wall(Vector3(side * 7.15,0,0), Vector3(0.3,height,8.6))
		wall(Vector3(0,0,side * 4.15), Vector3(14,height,0.3))
		wall(Vector3(0,0,side * 2.6), Vector3(0.36,0.83,2.8))
	var dais := Vector3(-5,0.2,-1.6)
	box(dais, Vector3(2.4,0.4,2.1), WOOD)
	solid(dais, Vector3(2.4,0.4,2.1))
	tile_floor()
	decorate_walls()
	stage()
	batch_boxes()

func wall(at: Vector3, size: Vector3) -> void:
	box(at + Vector3.UP * size.y/2, size, STONE)
	solid(at + Vector3.UP * 1.5, Vector3(size.x,3,size.z))

const TEAL := Color("327271")
const INLAY := Color("985444")
const CREAM := Color("ffdfa3")
const GOLD := Color("e4a048")
const DARK := Color("493035")

func tile_floor() -> void:
	# Leave the middle of the two play areas quiet for combat.
	for x in range(-7,7):
		for z in range(-4,4):
			var center := Vector3(x+0.5,0.002,z+0.5)
			var color := Color("e1b580") if (x+z)%2 else Color("ddb181")
			box(center,Vector3(0.986,0.004,0.986),color)
			if absf(center.x) == 6.5 or absf(center.z) == 3.5:
				box(center+Vector3.UP*0.004,Vector3(0.97,0.005,0.97),INLAY)
				star(center+Vector3.UP*0.009,0.53,TEAL,CREAM)
			elif x > 0 and not x%2 and not z%2:
				box(Vector3(x,0.007,z),Vector3(0.15,0.006,0.15),INLAY).rotation.y = PI/4
	for side in [-1,1]:
		for offset in [0.0,0.14]:
			var color := DARK if offset == 0 else CREAM
			box(Vector3(0,0.013,side*(3-offset)),Vector3(12,0.005,0.062),color)
			box(Vector3(side*(6-offset),0.013,0),Vector3(0.062,0.005,6),color)
		# Layered wood and brass plinth beneath the stonework.
		box(Vector3(0,-0.36,side*4.18),Vector3(14.55,0.35,0.32),DARK)
		box(Vector3(side*7.18,-0.36,0),Vector3(0.32,0.35,8.7),DARK)
		box(Vector3(0,-0.34,side*4.35),Vector3(14.67,0.042,0.04),GOLD)
		box(Vector3(side*7.35,-0.34,0),Vector3(0.04,0.042,8.7),GOLD)
	star(Vector3(4,0.009,0),2.22,Color("be8555"),Color("eac592"))
	star(Vector3(4,0.017,0),1.52,Color("daac78"),Color("eac592"))
	box(Vector3(-5,0.397,-1.6),Vector3(2.28,0.01,2.0),GOLD)
	box(Vector3(-5,0.404,-1.6),Vector3(2.11,0.009,1.86),TEAL)
	star(Vector3(-5,0.411,-1.6),1.1,WOOD,GOLD)

func star(at: Vector3, size: float, base: Color, center: Color) -> void:
	for i in 2:
		box(at+Vector3.UP*i*0.001,Vector3(size,0.004,size),base).rotation.y = i*PI/4
	box(at+Vector3.UP*0.003,Vector3(size*0.51,0.004,size*0.51),center).rotation.y = PI/4

func decorate_walls() -> void:
	for side in [-1,1]:
		box(Vector3(0,0.88,2.62*side),Vector3(0.45,0.12,2.75),CREAM)
		for y in [0.18,0.63]:
			box(Vector3(0,y,2.62*side),Vector3(0.38,0.095,2.75),WOOD)
		for i in 5:
			box(Vector3(0,0.4,(1.59+i*0.51)*side),Vector3(0.39,0.23,0.23),TEAL).rotation.x = PI/4
	for y in [0.19,2.29,2.47]:
		box(Vector3(0,y,-4.14),Vector3(14.62,0.13,0.5),WOOD)
		box(Vector3(-7.14,y,0),Vector3(0.5,0.13,8.51),WOOD)
	box(Vector3(0,2.38,-4.14),Vector3(14.6,0.06,0.47),GOLD)
	box(Vector3(-7.14,2.38,0),Vector3(0.47,0.06,8.51),GOLD)
	for i in 7:
		arch(-6+2*i)
	for i in 8:
		var x := -7.0+i*2
		for j in 9:
			box(Vector3(x,0.12+j*0.255,-3.93),Vector3(0.22,0.255,0.29),DARK if j%2 else CREAM)
		box(Vector3(x,2.17,-3.91),Vector3(0.39,0.16,0.4),GOLD)
	for x in [-4,0,4]:
		hanging_light(Vector3(x,1.74,-3.58))

func arch(x: float) -> void:
	# Alternating stone blocks follow a semicircle above each recessed panel.
	box(Vector3(x,0.86,-3.97),Vector3(1.48,1.33,0.08),DARK)
	for i in 13:
		var angle := PI*(i+0.5)/13
		var point := Vector3(x+cos(angle)*0.75,1.45+sin(angle)*0.75,-3.9)
		box(point,Vector3(0.16,0.195,0.18),CREAM if i%2 else DARK).rotation.z = angle
		var h := sin(angle)*0.71
		box(Vector3(x+cos(angle)*0.71,1.44+h/2,-3.96),Vector3(0.18,h,0.06),DARK)
	box(Vector3(x,0.94,-3.9),Vector3(1.05,1.32,0.03),TEAL)
	for i in range(-2,3):
		box(Vector3(x+i*0.215,0.94,-3.865),Vector3(0.043,1.35,0.05),WOOD)
	for y in [0.39,1.47]:
		box(Vector3(x,y,-3.83),Vector3(1.15,0.08,0.07),GOLD)
	for angle in [0.0,PI/4]:
		box(Vector3(x,1.83,-3.86),Vector3(0.28,0.28,0.042),GOLD).rotation.z = angle

func hanging_light(at: Vector3) -> void:
	box(at+Vector3.UP*0.41,Vector3(0.035,0.75,0.035),DARK)
	drum(at,0.15,0.38,CREAM).material_override = luminous(Color("ffec94"))
	for side in [-1,1]:
		drum(at+Vector3.UP*side*0.215,0.195,0.09,WOOD)
	drum(at-Vector3.UP*0.32,0.045,0.17,GOLD)
	var lamp := OmniLight3D.new()
	lamp.light_color = Color("ffb446")
	lamp.light_energy = 1.15
	lamp.omni_range = 2.0
	lamp.position = at+Vector3(0,0,0.23)
	add_child(lamp)

func stage() -> void:
	var screen := box(Vector3(-6.94,1.32,-1.4),Vector3(0.08,2.18,4.6),CREAM)
	screen.material_override = luminous(Color("f6c884"))
	for y in [0.24,2.36]:
		box(Vector3(-6.85,y,-1.4),Vector3(0.16,0.1,4.9),GOLD)
	for side in [-1,1]:
		for i in 5:
			var z: float = -1.4+side*(1.97+i*0.11)
			box(Vector3(-6.81,1.26,z),Vector3(0.17,2.18,0.14),Color("8e2630") if i%2 else Color("611527"))
		box(Vector3(-6.7,1.08,-1.4+side*2.19),Vector3(0.12,0.13,0.56),GOLD)
	for i in 6:
		box(Vector3(-6.91,1.2,1.41+i*0.48),Vector3(0.19,2.12,0.42),WOOD)
		box(Vector3(-6.78,1.25,1.41+i*0.48),Vector3(0.09,0.27,0.27),GOLD).rotation.x = PI/4

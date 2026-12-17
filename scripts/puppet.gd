extends Node2D

const INK := Color("21151b")
const GOLD := Color("ffce70")
@onready var actor := get_parent()
var time := 0.0

func _process(delta: float) -> void:
	time += delta
	queue_redraw()

func limb(start: Vector2, angle: float, length: float) -> Vector2:
	var end := start + Vector2.DOWN.rotated(angle) * length
	draw_line(start,end,INK,9,true)
	draw_circle(start,3,GOLD)
	draw_circle(end,5,INK)
	return end

func _draw() -> void:
	if actor.form == 1:
		for i in 18:
			draw_circle(Vector2(-i*2,22-i*0.7+sin(time*8+i*0.4)*6),17-i*0.85,INK)
		draw_circle(Vector2(5,0),17,INK)
		draw_line(Vector2(7,-2),Vector2(17,-5),GOLD,3)
		return
	var stride := sin(time*16)*absf(actor.velocity.x)/400 if actor.is_on_floor() else 0.85
	for side in [-1,1]:
		var foot := limb(Vector2(side*5,12),stride*side,21)
		draw_line(foot,foot+Vector2(9,0),INK,9)
	draw_set_transform(Vector2(0,sin(time*4)*1.4))
	limb(Vector2(-7,-6),-stride+0.38,23)
	draw_colored_polygon(PackedVector2Array([Vector2(-9,-12),Vector2(9,-12),Vector2(16,16),Vector2(-16,16)]),INK)
	draw_line(Vector2(-12,5),Vector2(12,2),Color("ad4130"),5)
	draw_circle(Vector2(1,-21),13,INK)
	draw_colored_polygon(PackedVector2Array([Vector2(9,-25),Vector2(23,-17),Vector2(8,-16)]),INK)
	draw_circle(Vector2(8,-23),2.6,GOLD)
	draw_colored_polygon(PackedVector2Array([Vector2(-15,-29),Vector2(-18,-45),Vector2(6,-40),Vector2(13,-29)]),INK)
	draw_line(Vector2(-17,-30),Vector2(15,-30),Color("8b3022"),4)
	draw_line(Vector2(-17,-43),Vector2(-23,-26),INK,3)
	draw_circle(Vector2(-23,-25),4,INK)
	var attacking: bool = actor.swing > 0
	var hand := limb(Vector2(9,-6),-1.6 if attacking else stride-0.4,22)
	var angle: float = 0.8-actor.swing*10 if attacking else -1.32
	var tip := hand+Vector2.RIGHT.rotated(angle)*(52 if attacking else 30)
	draw_line(hand,tip,INK,5)
	draw_circle(tip,4,INK)
	if attacking:
		draw_arc(hand,55,-0.85,0.85,24,GOLD,6,true)

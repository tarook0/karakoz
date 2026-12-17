extends Node2D

const INK := Color("21151b")
const BRASS := Color("ffc467")
const RED := Color("a83224")
var time := 0.0
var pace := 0.0
var airborne := false
var shadow := false
var attacking := false
var progress := 0.0
var hurt := false
var bow := 0.0

func _process(delta: float) -> void:
	time += delta
	queue_redraw()

func limb(at: Vector2, angle: float, length: float) -> Vector2:
	var end := at + Vector2.DOWN.rotated(angle) * length
	draw_line(at,end,INK,16,true)
	draw_circle(end,8,INK)
	draw_circle(at,4,BRASS)
	return end

func _draw() -> void:
	modulate = Color(3,0.6,0.5) if hurt else Color.WHITE
	if shadow:
		for i in 23:
			var ripple := sin(time*9-i*0.38) * 11
			draw_circle(Vector2(-4*i,-31+ripple),32-i*1.25,INK)
		draw_circle(Vector2(10,-48),30,INK)
		draw_line(Vector2(10,-48),Vector2(32,-55),BRASS,6)
		return
	var stride := 0.77 if airborne else sin(time*14)*pace*0.62
	for side in [-1,1]:
		var foot := limb(Vector2(side*11,-52),side*stride,43)
		draw_line(foot,foot+Vector2(17,0),INK,16)
	draw_set_transform(Vector2(0,-54+sin(time*4)*2),bow)
	draw_line(Vector2(-12,-44),Vector2(-106,28),INK,4)
	limb(Vector2(-18,-35),0.5-stride,47)
	draw_colored_polygon(PackedVector2Array([Vector2(-18,-51),Vector2(18,-51),Vector2(31,9),Vector2(-32,9)]),INK)
	draw_line(Vector2(-25,-9),Vector2(25,-14),RED,10)
	draw_circle(Vector2(1,-69),28,INK)
	draw_colored_polygon(PackedVector2Array([Vector2(20,-81),Vector2(47,-65),Vector2(17,-61)]),INK)
	draw_circle(Vector2(15,-76),6,BRASS)
	draw_circle(Vector2(17,-76),3,INK)
	draw_colored_polygon(PackedVector2Array([Vector2(-30,-87),Vector2(-37,-124),Vector2(12,-115),Vector2(26,-87)]),INK)
	draw_line(Vector2(-36,-88),Vector2(31,-88),RED,10)
	draw_line(Vector2(-34,-122),Vector2(-52,-89),INK,5)
	draw_circle(Vector2(-52,-89),8,INK)
	var hand := limb(Vector2(17,-34),-2.25+progress if attacking else -0.7+stride,45)
	var tip := hand+(Vector2(69,0).rotated(progress*1.35-0.8) if attacking else Vector2(22,-56))
	draw_line(hand,tip,INK,10)
	draw_circle(tip,8,INK)

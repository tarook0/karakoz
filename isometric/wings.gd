extends Node2D

const INK := Color("231427")
var time := 0.0

func _process(delta: float) -> void:
	time += delta
	queue_redraw()

func _draw() -> void:
	var center := Vector2(0,7*sin(time*5))
	for side in [-1,1]:
		draw_set_transform(center,side*0.31*sin(time*13),Vector2(side,1))
		draw_colored_polygon(PackedVector2Array([Vector2.ZERO,Vector2(48,-45),Vector2(108,-56),Vector2(84,-3),Vector2(54,4),Vector2(66,22),Vector2(38,60)]),INK)
		draw_circle(Vector2(57,-21),16,Color("d85025"))
		draw_circle(Vector2(57,-21),9,Color("ffdf76"))
		draw_circle(Vector2(42,25),7,Color("d85025"))
		draw_line(Vector2(4,-22),Vector2(30,-53),INK,5)
	draw_set_transform(center)
	draw_line(Vector2(0,-29),Vector2(0,38),INK,28)
	draw_circle(Vector2.ZERO,9,Color.GOLD)

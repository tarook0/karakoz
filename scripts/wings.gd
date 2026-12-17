extends Node2D

var time := 0.0

func _process(delta: float) -> void:
	time += delta
	queue_redraw()

func _draw() -> void:
	for side in [-1,1]:
		draw_set_transform(Vector2.ZERO,side*sin(time*14)*0.32,Vector2(side,1))
		draw_colored_polygon(PackedVector2Array([Vector2.ZERO,Vector2(23,-31),Vector2(52,-37),Vector2(42,-3),Vector2(27,4),Vector2(34,12),Vector2(19,31)]),Color("29192a"))
		draw_circle(Vector2(28,-13),8,Color("be592f"))
		draw_circle(Vector2(28,-13),4,Color("ffdc75"))
		draw_line(Vector2(2,-12),Vector2(15,-29),Color.BLACK,2)
	draw_set_transform(Vector2.ZERO)
	draw_line(Vector2(0,-16),Vector2(0,19),Color.BLACK,15)
	draw_circle(Vector2.ZERO,5,Color.GOLD)

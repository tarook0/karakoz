extends Control

func _draw() -> void:
	for side in [0,1]:
		draw_set_transform(Vector2(1280*side,0),0,Vector2(1-2*side,1))
		for i in range(5,0,-1):
			draw_colored_polygon(PackedVector2Array([Vector2.ZERO,Vector2(34*i,0),Vector2(8*i,370),Vector2(14*i,720),Vector2(0,720)]),Color("702d28") if i%2 else Color("48191d"))
		draw_line(Vector2(0,370),Vector2(42,363),Color("e3ac56"),9)
	draw_set_transform(Vector2.ZERO)
	draw_rect(Rect2(0,0,1280,83),Color("38191b"))
	draw_line(Vector2(0,82),Vector2(1280,82),Color("e3ac56"),3)
	for x in range(0,1290,24):
		draw_set_transform(Vector2(x,12),PI/4)
		draw_rect(Rect2(-5,-5,10,10),Color("dc9950"),false,2)

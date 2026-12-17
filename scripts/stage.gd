extends Node2D

const WOOD := Color("493224")
const HONEY := Color("ffe3a0")

func _draw() -> void:
	draw_rect(Rect2(0,0,3840,720),Color("ffd074") if get_parent().won else Color("df9855"))
	for x in range(240,3840,480):
		for r in range(360,0,-12):
			draw_circle(Vector2(x,330),r,Color(1,0.91,0.65,0.043))
		for i in range(-3,4):
			var roof := Vector2(x+i*72,440+55*sin(i*7+x))
			draw_circle(roof,36,Color("cf9054"))
			draw_rect(Rect2(roof-Vector2(36,0),Vector2(73,220)),Color("cf9054"))
			draw_line(roof,roof-Vector2(0,48),Color("cf9054"),3)
			for j in 3:
				draw_rect(Rect2(roof+Vector2(j*20-23,12),Vector2(7,19)),HONEY)
		for side in [-1,1]:
			var center := Vector2(x-side*65,317)
			var start := -1.32 if side == 1 else PI
			for width in [44,28,21]:
				draw_arc(center,280,start,start+1.32,50,Color("77432e") if width != 28 else HONEY,width,true)
			draw_rect(Rect2(x+side*215-20,312,40,270),Color("77432e"))
			draw_rect(Rect2(x+side*215-29,305,58,18),WOOD)
		draw_line(Vector2(x,0),Vector2(x,175),WOOD,3)
		draw_circle(Vector2(x,200),56,Color(1,0.9,0.5,0.25))
		draw_set_transform(Vector2(x,200),PI/4)
		draw_rect(Rect2(-23,-23,46,46),WOOD)
		draw_rect(Rect2(-16,-16,32,32),HONEY)
		draw_set_transform(Vector2.ZERO)
	for i in 340:
		draw_circle(Vector2((i*317)%3840,100+(i*i*73)%470),1.6,HONEY)

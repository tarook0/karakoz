extends Control
## Canvas drawn over the unused edges of the camera view.

const BRASS := Color("e6ad58")
const DARK := Color("27121a")

func _draw() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 713
	for i in 200:
		var x := rng.randf_range(24,1256)
		var y := rng.randf_range(85,642)
		if x < 128 or x > 1152 or (x < 350 and y > 510) or (x > 960 and y < 210):
			draw_circle(Vector2(x,y),rng.randf_range(0.7,2.1),Color(1,0.75,0.36,0.5))
	for side in [0,1]:
		draw_set_transform(Vector2(side*1280,0),0,Vector2(1-2*side,1))
		for i in range(7,0,-1):
			var cloth := Color("78252e") if i%2 else Color("4a1724")
			draw_colored_polygon(PackedVector2Array([Vector2.ZERO,Vector2(24*i,0),Vector2(13*i,130),Vector2(5*i,340),Vector2(14*i,720),Vector2(0,720)]),cloth)
		draw_line(Vector2(0,341),Vector2(36,331),BRASS,8,true)
		draw_line(Vector2(36,331),Vector2(49,372),BRASS,3,true)
		draw_circle(Vector2(49,372),6,BRASS)
		draw_rect(Rect2(0,0,410,62),DARK)
		draw_line(Vector2(0,62),Vector2(410,62),BRASS,2)
		draw_set_transform(Vector2(410 if side == 0 else 870,62),PI/4)
		draw_rect(Rect2(-5,-5,10,10),BRASS)
	draw_set_transform(Vector2.ZERO)
	draw_rect(Rect2(0,646,1280,74),DARK)
	draw_line(Vector2(0,646),Vector2(1280,646),BRASS,2)
	for x in range(16,1280,24):
		draw_set_transform(Vector2(x,709),PI/4)
		draw_rect(Rect2(-3,-3,6,6),BRASS,false,1)

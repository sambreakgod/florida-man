extends Node2D


func _draw():
	for x in range(80, 320, 16):
		for y in range(48, 192, 16):
			draw_rect(Rect2(x, y, 16, 16), Color("bc7656") if (x + y) % 32 else Color("cd885e"))
	draw_rect(Rect2(80, 34, 240, 35), Color("477982"))
	for x in [100, 250]:
		draw_rect(Rect2(x, 42, 42, 22), Color("242039"))
		draw_rect(Rect2(x + 2, 44, 38, 18), Color("91d8ce"))
		draw_rect(Rect2(x + 20, 44, 2, 18), Color.BEIGE)
	draw_rect(Rect2(170, 170, 60, 22), Color("ed5850"))
	draw_rect(Rect2(120, 96, 160, 55), Color("9f5050"), false, 3)

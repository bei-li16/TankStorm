extends Node2D
# Separate canvas commands allow the map ring and dust to animate while the
# complex static layout, buttons and text keep their existing display list.
var host
var on_map = false
var center = Vector2.ZERO

func _process(_delta):
	if visible and host.get_window().has_focus() and host.get_window().mode != Window.MODE_MINIMIZED:
		queue_redraw()

func _draw():
	var t = host.clock
	if on_map:
		draw_arc(center,22 + sin(t * 1.6) * 2,0,TAU,48,host.GOLD,1.5,true)
	else:
		for i in range(16):
			var x = fmod(i * 91.7 + t * (3 + i % 4), 1120) + 30
			var y = 180 + fmod(i * 69.3 - t * 4 + 1200, 570)
			draw_circle(Vector2(x, y), 1 + i % 2, Color(0.95, 0.8, 0.45, 0.2))

extends Node2D

# Coordinates are relative to a 100-unit radius. Keep the middle clear for the hero.
var nature := false
var phase := 0.0
var combined := false

func fit(body: Vector2, time: float, both: bool) -> void:
	phase = time
	combined = both
	var radius := maxf(body.x,body.y) * 0.51
	if both:
		radius *= 1.08 if nature else 0.88
	scale = Vector2.ONE * radius / 100.0
	queue_redraw()

func _draw() -> void:
	if nature:
		_vines()
	else:
		_crystal()

func _glint(p: Vector2, t: float, color: Color) -> void:
	var size := 4.0 + 10.0 * pow(0.5+0.5*sin(t), 3.0)
	draw_circle(p, size*1.3, Color(color,0.22))
	var a := Vector2(size,0)
	var b := Vector2(0,size*1.3)
	draw_colored_polygon(PackedVector2Array([p-a,p-(a+b)*0.2,p-b,p+(a-b)*0.2,p+a,p+(a+b)*0.2,p+b,p+(b-a)*0.2]),Color.WHITE)

func _crystal() -> void:
	var shape := PackedVector2Array([Vector2(0,-98),Vector2(46,-79),Vector2(94,-70),
		Vector2(89,0),Vector2(78,36),Vector2(50,71),Vector2(0,107),
		Vector2(-50,71),Vector2(-78,36),Vector2(-89,0),Vector2(-94,-70),Vector2(-46,-79)])
	var pulse := 0.5+0.5*sin(phase*3.2)
	draw_colored_polygon(shape,Color(0.14,0.66,1,0.08+0.05*pulse))
	for i in range(shape.size()):
		var a := shape[i]
		var b := shape[(i+1)%shape.size()]
		draw_colored_polygon(PackedVector2Array([a,b,b*0.82,a*0.82]),Color(0.1,0.68,1,0.19 if i%2 else 0.34))
	shape.append(shape[0])
	draw_polyline(shape, Color("092b59"), 9, true)
	draw_polyline(shape, Color("39d5ff"), 6, true)
	draw_polyline(shape, Color("e3fcff"), 2.5, true)
	for side in [-1,1]:
		var inset := PackedVector2Array()
		for j in range(1,6):
			inset.append(shape[j]*Vector2(side,1)*0.85)
		draw_polyline(inset,Color(0.68,0.96,1,0.52+pulse*0.4),2.3,true)
	var gem := PackedVector2Array([Vector2(0,70),Vector2(17,90),Vector2(0,113),Vector2(-17,90)])
	draw_colored_polygon(gem,Color("1676d5"))
	draw_colored_polygon(PackedVector2Array([gem[0],gem[1],gem[2]]),Color("65edff"))
	gem.append(gem[0])
	draw_polyline(gem,Color("503412"),7,true)
	draw_polyline(gem,Color("ffe799"),4,true)
	var t := minf(pingpong(phase*2.8,6.0),5.999)
	var pos := shape[int(t)].lerp(shape[int(t)+1],fmod(t,1.0))
	_glint(pos,phase*5,Color.CYAN)
	_glint(Vector2(-pos.x,pos.y),phase*5+1.0,Color.CYAN)

func _leaf(p: Vector2, angle: float, length: float) -> void:
	var axis := Vector2.from_angle(angle)*length
	var width := axis.orthogonal()*0.29
	var leaf := PackedVector2Array([p,p+axis*0.4-width,p+axis*0.71-width*0.72,p+axis,p+axis*0.64+width,p+axis*0.3+width*0.82,p])
	draw_colored_polygon(leaf,Color("4bda63"))
	draw_colored_polygon(PackedVector2Array([p,leaf[1],leaf[2],leaf[3]]),Color("caff72"))
	draw_polyline(leaf,Color("09462c"),3,true)
	draw_line(p,p+axis*0.83,Color("ffffb6"),2,true)

func _vines() -> void:
	var pulse := sin(phase*2.9)
	draw_circle(Vector2.ZERO,92,Color(0.15,1,0.47,0.055))
	for side in [-1,1]:
		var path := PackedVector2Array()
		for j in range(41):
			var a := PI*0.5-j*0.073
			var r := 95.0+sin(j*0.42+phase*2.0)*2.5
			path.append(Vector2(cos(a)*side,sin(a))*r)
		draw_polyline(path,Color("0b4027"),10,true)
		draw_polyline(path,Color("36d982"),6,true)
		draw_polyline(path,Color("dcff89"),2.4,true)
		for j in [6,13,21,29,36]:
			var angle: float = (path[j+1]-path[j]).angle()+side*(0.68 if j%2 else -0.4)
			_leaf(path[j],angle+0.13*sin(phase*3+j),29 if combined else 35)
		var t := minf(pingpong(phase*12+side*8+40,40),39.999)
		var point := path[int(t)].lerp(path[int(t)+1],fmod(t,1.0))
		_glint(point,phase*4+side,Color.GREEN_YELLOW)
		_leaf(Vector2(0,94),-PI/2+side*(0.86+0.08*pulse),34)
	_leaf(Vector2(0,96),-PI/2,32)

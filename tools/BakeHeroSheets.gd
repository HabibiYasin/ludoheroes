extends Node2D

# Offline render rig. Anchors are normalized to the 256-unit character reference.
# Weapon type, grip, tip, casting color. Mesh weights keep boots planted.
const RIGS := {
	"Brillia": ["sword", Vector2(96,115),Vector2(8,24),"ffb12b"],
	"Suki": ["bow",Vector2(215,119),Vector2(249,108),"ff632e"],
	"Mordian": ["shield",Vector2(215,112),Vector2(210,245),"ffb537"],
	"Anata": ["staff",Vector2(202,109),Vector2(224,48),"ffdf72"],
	"Kaelgrave": ["sword",Vector2(60,51),Vector2(137,247),"c878ff"],
	"Nyssara": ["knife",Vector2(105,106),Vector2(8,124),"ffc438"],
	"Vilmira": ["curse",Vector2(100,136),Vector2(50,70),"ff225d"],
	"Zyrella": ["broom",Vector2(148,156),Vector2(235,117),"ff4ca4"],
	"Silvy": ["bow",Vector2(231,141),Vector2(250,133),"afff55"],
	"Garruk": ["axe",Vector2(176,148),Vector2(231,105),"9dff6a"],
	"Pirunrun": ["staff",Vector2(70,115),Vector2(39,54),"fff176"],
	"Mycellia": ["spore",Vector2(106,158),Vector2(110,134),"74ffaf"],
	"Skalfin": ["rapier",Vector2(86,171),Vector2(242,150),"76edff"],
	"Octavus": ["potion",Vector2(64,145),Vector2(76,57),"44ccff"],
	"Velissa": ["staff",Vector2(203,145),Vector2(219,61),"559cff"],
	"Kragor": ["axe",Vector2(222,140),Vector2(230,42),"0beaff"]
}
const SIZE := 512
const GRID := 48
var art: Texture2D
var hero: String
var action: String
var rig: Array
var frame_id: int
var power: float
var tint: Color
var extent: Vector2
var viewer: SubViewport
var keep_source: bool
var indices := PackedInt32Array()
var uvs := PackedVector2Array()

func _ready() -> void:
	if not OS.get_cmdline_user_args().has("--bake"):
		return
	viewer = get_parent() as SubViewport
	for y in range(GRID+1):
		for x in range(GRID+1):
			uvs.append(Vector2(x,y)/GRID)
			if x < GRID and y < GRID:
				var a := y*(GRID+1)+x
				var b := a+GRID+1
				indices.append_array(PackedInt32Array([a,a+1,b,b,a+1,b+1]))
	for id in RIGS:
		hero = id
		rig = RIGS[id]
		tint = Color(rig[3])
		var base := "res://Arts/Characters/"+hero+"/"+hero
		art = load(base+".png")
		extent = art.get_size() * (336.0 / maxf(art.get_width(), art.get_height()))
		for mode in ["attack","hurt","skill"]:
			keep_source = false
			if hero in ["Skalfin","Kragor","Octavus","Velissa"] and mode != "skill":
				keep_source = true
			action = mode
			queue_redraw()
			await RenderingServer.frame_post_draw
			var sheet := viewer.get_texture().get_image()
			assert(sheet.get_size()==Vector2i(SIZE*6,SIZE))
			# Always close on the identical neutral pose, even with GPU rounding.
			sheet.blit_rect(sheet.get_region(Rect2i(0,0,SIZE,SIZE)),Rect2i(0,0,SIZE,SIZE),Vector2i(SIZE*5,0))
			var suffix := " aligned" if keep_source else ""
			var err := sheet.save_png(base+" "+mode+suffix+".png")
			if err != OK:
				push_error("Sheet write failed: "+base)
				get_tree().quit(1)
				return
			print("BAKED ",hero," ",mode)
	get_tree().quit()

func _pose(p: Vector2) -> Vector2:
	var grip: Vector2 = rig[1]
	var tip: Vector2 = rig[2]
	var torso := 1.0-smoothstep(135,245,p.y)
	var q := p
	var lean := power * 0.115
	var shift := Vector2(power*16,absf(power)*2)
	var swing := power * 0.22
	if action == "hurt":
		lean = -power*0.13
		shift = Vector2(-power*16, power*4)
		swing = -power*0.17
	elif action == "skill":
		shift = Vector2(power*5,-power*14)
		lean = -power*0.07
		swing = -power*0.27
		if rig[0] == "broom":
			shift = Vector2(power*29,-power*23)
			lean = power * 0.17
	if grip.x < 128:
		swing *= -1
	if hero in ["Kaelgrave", "Mordian"]:
		# Long blades pass in front of the boots. Limit the lower-body influence.
		swing *= 0.4
	var joint := Vector2(128,164)
	if action == "attack":
		match hero:
			"Skalfin":
				# Thrust along the rapier, leaving the rear foot planted.
				shift = Vector2(33, 2) * power
				lean = 0.065 * power
				swing = -lean
			"Kragor":
				shift = Vector2(14, 3) * power
				swing = 0.32 * power
			"Octavus":
				shift = Vector2(9, -7) * power
				q.y -= 14 * power * (1.0-smoothstep(10,64,p.distance_to(tip)))
			"Velissa":
				shift = Vector2(14, -4) * power
				swing = 0.26 * power
	var arm := 1.0-smoothstep(20,76,p.distance_to(Geometry2D.get_closest_point_to_segment(p,grip,tip)))
	if hero in ["Kaelgrave", "Mordian"]:
		arm *= 1.0 - smoothstep(172, 248, p.y)
	if rig[0] == "bow":
		var draw_amount: float = [0.0,0.65,1.0,-0.28,0.14,0.0][frame_id]
		if action != "hurt":
			var fingers := Vector2(119,grip.y-8)
			q.x -= 19*draw_amount*(1.0-smoothstep(4,42,p.distance_to(fingers)))
			q.x += 10*draw_amount*smoothstep(167,211,p.x)
			q.y += (grip.y-p.y)*0.07*draw_amount*smoothstep(175,220,p.x)
	elif rig[0] == "spore":
		q.y += 14*power*(1.0-smoothstep(0,140,p.y))
	else:
		q += ((p-grip).rotated(swing)-(p-grip))*arm
		q += Vector2(7*power, -5*power)*arm
	if rig[0] in ["broom","potion","curse"] or hero == "Pirunrun":
		torso = 1.0
	q += ((q-joint).rotated(lean)-(q-joint)+shift)*torso
	return (q/256.0-Vector2.ONE*0.5)*extent

func _spark(p: Vector2, r: float, c: Color) -> void:
	draw_circle(p,r*1.7,Color(c,0.19))
	draw_colored_polygon(PackedVector2Array([p+Vector2(0,-r),p+Vector2(r*0.25,-r*0.2),p+Vector2(r,0),p+Vector2(r*0.25,r*0.2),p+Vector2(0,r),p+Vector2(-r*0.25,r*0.2),p-Vector2(r,0),p-Vector2(r*0.25,r*0.2)]),c)
	draw_circle(p,r*0.22,Color.WHITE)

func _draw() -> void:
	if art == null:
		return
	for i in range(6):
		frame_id = i
		draw_set_transform(Vector2(SIZE*i+256,256))
		power = [0.0,-0.36,-0.65,1.0,0.38,0.0][i]
		if action == "hurt":
			power = [0.0,0.6,1.0,0.67,0.22,0.0][i]
		elif action == "skill":
			power = [0.0,-0.35,0.42,1.0,0.46,0.0][i]
		var points := PackedVector2Array()
		for uv in uvs:
			points.append(_pose(uv*256))
		var tone := Color.WHITE
		if action == "hurt" and i in [1,2]:
			tone = Color(1.0,0.76,0.72)
		if action == "skill" and i in [2,3,4]:
			for j in range(8):
				var a := TAU*j/8.0 + i*0.41
				draw_arc(Vector2.ZERO,155+i*9,a,a+0.64,14,tint,5,true)
				_spark(Vector2.from_angle(a)*(155+i*9),10,tint)
		RenderingServer.canvas_item_add_triangle_array(get_canvas_item(),indices,points,PackedColorArray([tone]),uvs,PackedInt32Array(),PackedFloat32Array(),art.get_rid())
		if i > 0 and i < 5:
			_effect(i)

func _effect(i: int) -> void:
	var tip := _pose(rig[2])
	var k: float = [0.0,0.3,0.65,1.0,0.7,0.0][i]
	if action == "hurt":
		var hit := Vector2(57,-14)
		for j in range(9):
			var ray := Vector2.from_angle(j*TAU/9+0.25)
			var p := hit+ray*(i*29)
			draw_line(p,p+ray*(5-i)*8,Color("ff6437"),5,true)
			draw_line(p,p+ray*(5-i)*6,Color("fff7b8"),2,true)
		if i < 3:
			_spark(hit,35.0/i,Color("fff0a4"))
		return
	if action == "skill":
		for j in range(10):
			var p := Vector2.from_angle(j*2.4+i*0.4)*(105+12*i)
			_spark(p,12*k,tint)
		if hero in ["Anata","Mordian","Garruk","Mycellia"]:
			var outline := PackedVector2Array([Vector2(0,-126),Vector2(100,-90),Vector2(85,22),Vector2(0,117),Vector2(-85,22),Vector2(-100,-90),Vector2(0,-126)])
			for j in range(outline.size()):
				outline[j] = outline[j]*k+Vector2(32,23)
			draw_polyline(outline,tint,6,true)
			draw_polyline(outline,Color.WHITE,2,true)
		if hero in ["Kragor","Zyrella","Nyssara"]:
			for j in range(5):
				var p := Vector2(-195, j*44-85)
				draw_line(p,p+Vector2(120*k,-22),tint,5,true)
	if rig[0]=="bow":
		if i >= 3:
			for lane in ([-1,0,1] if hero=="Silvy" and action=="skill" else [0]):
				var end := Vector2(171+(i-3)*51,tip.y+lane*29)
				draw_line(end-Vector2(104,lane*17),end,tint,7,true)
				draw_line(end-Vector2(103,lane*17),end,Color.WHITE,3,true)
				draw_colored_polygon(PackedVector2Array([end+Vector2(14,0),end+Vector2(-10,-10),end+Vector2(-10,10)]),tint)
		else:
			_spark(tip,k*16,tint)
	elif rig[0] == "rapier":
		_spark(tip, 15*k, tint)
		draw_line(tip-Vector2(88,-12)*k,tip,tint,6*k,true)
		draw_line(tip-Vector2(72,-10)*k,tip,Color.WHITE,2*k,true)
	elif rig[0] in ["sword","axe","knife","shield"]:
		_spark(tip,16*k,tint)
		if i>=2:
			var arc := PackedVector2Array()
			var direction := -1 if rig[0] == "knife" or hero == "Brillia" else 1
			for j in range(25):
				var a := tip.angle() + direction * (j - 20) * 0.059
				arc.append(Vector2.from_angle(a)*minf(217,tip.length()+8))
			draw_polyline(arc,Color(tint,0.43),18,true)
			draw_polyline(arc,tint,8,true)
			draw_polyline(arc,Color.WHITE,3,true)
	else:
		_spark(tip,26*k,tint)
		for j in range(6):
			var p := tip+Vector2.from_angle(j*TAU/6+i)*(11+22*k)
			_spark(p,6*k,tint)
		if i>=3:
			var orb := Vector2(122+(i-3)*64,-16)
			draw_arc(orb,19*k,0,TAU,24,tint,4,true)
			_spark(orb,18*k,tint)

extends Node2D

# Each base is 40% of the 1804-unit board. Effect anchors use a 384px art grid.
const CENTERS := [Vector2(-541.2, 541.2), Vector2(-541.2, -541.2), Vector2(541.2, -541.2), Vector2(541.2, 541.2)]
const COLORS := [Color("8fff37"), Color("da58ff"), Color("29dfff"), Color("ff7314")]
var faction := 0
var phase := 0.0
var glow := GradientTexture2D.new()

func _ready() -> void:
	name = "TurnIndicator"
	z_index = 2
	var blend := CanvasItemMaterial.new()
	blend.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	material = blend
	glow.gradient = Gradient.new()
	glow.gradient.offsets = PackedFloat32Array([0, 0.35, 1])
	glow.gradient.colors = PackedColorArray([Color.WHITE, Color(1,1,1,0.48), Color(1,1,1,0)])
	glow.fill = GradientTexture2D.FILL_RADIAL
	glow.fill_from = Vector2(0.5, 0.5)
	glow.fill_to = Vector2(1, 0.5)
	GameManager.OnGameCurrentStateChange.connect(_on_state_changed)
	_on_state_changed(GameManager.GameCurrentState)

func set_faction(color: int) -> void:
	faction = color
	phase = 0.0
	modulate.a = 1.0
	queue_redraw()
	_on_state_changed(GameManager.GameCurrentState)

func _on_state_changed(state: GameManager.GameStateEnum) -> void:
	visible = state == GameManager.GameStateEnum.PlayerCanRollDice

func _process(delta: float) -> void:
	if not visible:
		return
	phase += delta
	modulate.a = 0.86 + 0.14 * cos(phase * TAU / 1.15)
	queue_redraw()

func _halo(p: Vector2, radius: float, tint: Color) -> void:
	draw_texture_rect(glow, Rect2(p - Vector2.ONE * radius, Vector2.ONE * radius * 2), false, tint)

func _star(p: Vector2, seed_value: float, radius := 12.0) -> void:
	var k := pow(0.5 + 0.5 * sin(phase * 4.4 + seed_value), 3.0)
	var color: Color = COLORS[faction]
	_halo(p, radius * 2.7, Color(color, 0.25 + k * 0.65))
	if k < 0.06:
		return
	for axis in [Vector2.RIGHT, Vector2.DOWN]:
		var a: Vector2 = axis * radius * k
		var b := a.orthogonal() * 0.14
		draw_colored_polygon(PackedVector2Array([p+a,p+b,p-a,p-b]), Color(1,1,1,k))

func _fire(p: Vector2, height: float, seed_value: float) -> void:
	var color: Color = COLORS[faction]
	var t := phase * 7.5 + seed_value
	var h := height * (0.9 + 0.09 * sin(t) + 0.07 * sin(t * 2.3))
	_halo(p - Vector2(0, h * 0.45), h * 0.93, Color(color, 0.61))
	for strand in range(3):
		var length: float = h * [1.0, 0.68, 0.48][strand]
		var side: float = [0.0, -0.14, 0.14][strand]
		var points := PackedVector2Array()
		var other := PackedVector2Array()
		for j in range(13):
			var u := j / 12.0
			var sway := sin(t - u * 6.5 + strand * 2.1) * (0.025 + u * 0.09)
			var mid := p + Vector2((side + sway) * height, -length * u)
			var width := height * (0.15 if strand == 0 else 0.075) * (1.0 - u) * (0.6 + sin(u * PI))
			points.append(mid - Vector2(width, 0))
			if j < 12:
				other.append(mid + Vector2(width, 0))
		other.reverse()
		points.append_array(other)
		draw_colored_polygon(points, Color(color, 0.88))
	_halo(p - Vector2(0, h * 0.16), height * 0.29, Color.WHITE)
	for i in range(7):
		var u := fmod(phase * (0.81 + i * 0.06) + i * 0.43 + seed_value, 1.0)
		var pos := p + Vector2(sin(i * 7.1 + u * 4.0) * 0.25, -u * 1.35) * height
		draw_circle(pos, 1.7 * sin(u * PI), Color(color, 0.95))

func _forest() -> void:
	for p in [Vector2(44,107), Vector2(356,290), Vector2(35,191), Vector2(321,340), Vector2(325,48)]:
		_star(p, p.x, 19)
	for i in range(18):
		var u := fmod(phase * 0.24 + i * 0.618, 1.0)
		var x := (38 if i % 2 else 346) + 22 * sin(phase * 1.8 + i * 4.0)
		var p := Vector2(x, 363 - u * 330)
		var axis := Vector2.from_angle(phase * 2.5 + i) * 9.0
		var vein := axis.orthogonal() * 0.46
		var alpha := sin(u * PI)
		draw_colored_polygon(PackedVector2Array([p-axis,p+vein,p+axis,p-vein]), Color(0.48,1,0.09,alpha))
		draw_line(p-axis, p+axis, Color(1,1,0.6,alpha), 1.4)
		_halo(p, 15, Color(0.45,1,0.14,alpha * 0.5))

func _tides() -> void:
	for band in range(3):
		var points := PackedVector2Array()
		for i in range(91):
			var x := 12.0 + i * 4.0
			var y := 357.0 + 7 * band + sin(x * 0.052 + phase * 3.8 + band) * 6 + sin(x * 0.092 - phase * 2) * 3
			points.append(Vector2(x,y))
		draw_polyline(points, Color(0.0,0.55,1,0.38), 9.0, true)
		draw_polyline(points, Color(0.47,0.94,1,0.87), 2.2, true)
	for i in range(22):
		var u := fmod(phase * (0.19 + 0.018 * (i % 6)) + i * 0.618, 1.0)
		var x := (30 if i % 2 else 350) + 17 * sin(i * 3.6 + u * 8.0)
		var p := Vector2(x, 354 - u * 327)
		var r := 2.5 + i % 6
		var alpha := sin(u * PI)
		_halo(p, r * 2, Color(0.05,0.62,1,alpha * 0.5))
		draw_arc(p,r,0,TAU,16,Color(0.26,0.9,1,alpha),1.5,true)
		draw_arc(p,r * 0.7,3.6,4.65,5,Color(1,1,1,alpha),1.7,true)
	_star(Vector2(343,312), 1.2, 18)

func _draw() -> void:
	var scale_factor := 721.6 / 384.0
	# Counter-rotate around the base center, exactly like GameplayLayout's artwork.
	var offset := (Vector2.ONE * -360.8).rotated(-global_rotation)
	draw_set_transform(CENTERS[faction] + offset, -global_rotation, Vector2.ONE * scale_factor)
	var color: Color = COLORS[faction]
	_halo(Vector2(192,54), 76, Color(color, 0.54))
	for i in range(4):
		var corner := Vector2(6 if i < 2 else 378, 6 if i % 2 else 378)
		var dx := Vector2(1 if i < 2 else -1,0)
		var dy := Vector2(0,1 if i % 2 else -1)
		for axis in [dx,dy]:
			for j in range(9):
				var p: Vector2 = corner + axis * (9 + j * 14)
				_halo(p, 22, Color(color, (1.0-j/10.0) * 0.48))
		_star(corner + (dx + dy) * 9, i * 1.7)
	match faction:
		GameManager.PlayerColor.Green:
			_forest()
		GameManager.PlayerColor.Yellow:
			_fire(Vector2(48,107), 68, 0.0)
			_fire(Vector2(346,71), 48, 2.1)
			_fire(Vector2(78,293), 28, 4.0)
			for p in [Vector2(79,207),Vector2(317,207),Vector2(198,324),Vector2(134,48),Vector2(267,45),Vector2(47,172),Vector2(345,329)]:
				_star(p,p.x * 0.63,18)
		GameManager.PlayerColor.Blue:
			_tides()
		GameManager.PlayerColor.Red:
			_fire(Vector2(30,293), 84, 1.2)
			_fire(Vector2(350,217), 78, 3.5)
			for i in range(30):
				var u := fmod(phase * 0.56 + i * 0.618, 1.0)
				var p := Vector2(17 + fmod(i * 83.0,346.0) + 7 * sin(phase * 4 + i), 372 - u * 75)
				draw_line(p, p + Vector2(3,-7), Color(1,0.5,0.08,sin(u * PI)), 2.3, true)
				_halo(p, 7, Color(1,0.27,0.02,sin(u * PI) * 0.75))

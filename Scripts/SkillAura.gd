extends Node2D

const COLORS := {
	"damage": Color("ff6538"), "magic": Color("fb72ff"), "stun": Color("ffc633"),
	"shield": Color("4ecaff"), "nature": Color("61ff96"), "thornhide": Color("baff55"),
	"bleed": Color("ff2455"), "drown": Color("199aff"), "ambush": Color("ae72ff"),
	"move": Color("de8aff"), "shortcut": Color("39ffe6")
}
var kind: String
var elapsed := 0.0
var duration := 0.8
var casting := false
var follow: Node2D

func setup(effect: String, radius: float, announcement := false) -> void:
	name = "SkillAura"
	kind = effect
	scale = Vector2.ONE * radius / 100.0
	casting = announcement
	duration = 1.55 if casting else 0.8
	z_index = 0 if casting else 41

func _process(delta: float) -> void:
	elapsed += delta
	if elapsed >= duration:
		queue_free()
		return
	if is_instance_valid(follow):
		global_position = follow.global_position
	queue_redraw()

func _draw() -> void:
	var t := elapsed / duration
	var tint: Color = COLORS.get(kind, Color.CYAN)
	var r := 68.0 + 32.0 * ease(minf(t * 3.0, 1.0), 0.35)
	var spin := t * 1.6
	modulate.a = minf(1.0, (1.0 - t) * 4.0)
	if not casting and kind in ["shield", "nature", "thornhide"]:
		# The persistent barrier already surrounds the hero. Only draw the cast burst.
		for i in range(12):
			var axis := Vector2.from_angle(i * TAU / 12.0 + t * 0.35)
			var p := axis * (76 + 68 * ease(t, 0.45))
			var side := axis.orthogonal() * (3 if kind == "shield" else 6)
			draw_colored_polygon(PackedVector2Array([p-axis*11,p+side,p+axis*11,p-side]),tint)
			draw_line(p-axis*6,p+axis*6,Color.WHITE,2,true)
		return
	draw_circle(Vector2.ZERO, r, Color(tint, 0.15))
	for width in [15.0, 8.0, 3.0]:
		draw_arc(Vector2.ZERO, r, 0, TAU, 64, Color(tint, 2.8 / width), width, true)
	draw_arc(Vector2.ZERO, r, 0, TAU, 64, Color.WHITE, 1.4, true)
	for i in range(8):
		var a := TAU * i / 8 + spin
		draw_arc(Vector2.ZERO, r * 0.88, a + 0.04, a + 0.71, 12, tint, 3.0, true)
		var p := Vector2.from_angle(a)
		var side := p.orthogonal()
		var c := p * r
		draw_colored_polygon(PackedVector2Array([c + p * 12, c + side * 5, c - p * 12, c - side * 5]), Color.WHITE)
		if casting:
			draw_line(p * r, p.rotated(PI * 0.75) * r, Color(tint, 0.85), 1.8, true)
	for i in range(18):
		var phase := fmod(t * 1.4 + i * 0.37, 1.0)
		var ray := Vector2.from_angle(i * 2.4 - spin * 0.25)
		var point := ray * (r * 0.8 + phase * 47)
		var length := sin(PI * phase) * 9
		draw_line(point, point + ray * length, tint, 4.0, true)
		draw_circle(point, length * 0.23, Color.WHITE)
	if casting:
		return
	match kind:
		"stun", "damage", "magic", "bleed":
			for i in range(3):
				var offset := Vector2((i - 1) * 32, 0)
				draw_line(offset + Vector2(-38,58), offset + Vector2(38,-58), tint, 13, true)
				draw_line(offset + Vector2(-38,58), offset + Vector2(38,-58), Color.WHITE, 4, true)
		_:
			for i in range(3):
				var a := i * TAU / 3 + spin * 3
				draw_arc(Vector2.ZERO, r * 0.67, a, a + 1.5, 20, Color.WHITE, 5, true)

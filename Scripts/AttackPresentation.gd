extends CanvasLayer

const SLASHES = preload("res://Arts/Textures_Game/Effects/AttackSlashes.tres")
const BATTLE_BACKGROUNDS := {
	"Nerathis": preload("res://Arts/Textures_Game/Board/NerathisBattle.png"),
	"Astherion": preload("res://Arts/Textures_Game/Board/AstherionBattle.png"),
	"Thornvale": preload("res://Arts/Textures_Game/Board/ThornvaleBattle.png"),
	"Nekravia": preload("res://Arts/Textures_Game/Board/NekraviaBattle.png"),
}
var pending: Array[Dictionary] = []
var stage: Control
var _sheet_heights: Dictionary = {}

func _skill_title(skill_name: String, top: float, font_size: int) -> Label:
	var title := Label.new()
	title.name = "SkillTitle"
	title.text = skill_name
	title.position = Vector2(30, top)
	title.size = Vector2(940, 160)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	var font := title.get_theme_font("font")
	while font_size > 36 and font.get_string_size(skill_name, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x > 920:
		font_size -= 2
	title.add_theme_font_size_override("font_size", font_size)
	title.add_theme_color_override("font_color", Color("5549a5"))
	title.add_theme_color_override("font_outline_color", Color("eee5cb"))
	title.add_theme_constant_override("outline_size", 8)
	stage.add_child(title)
	return title

func show_skill_name(caster: Piece, skill_name: String) -> void:
	var data := preload("res://Scripts/SkillCatalog.gd").get_skill(caster.HeroId)
	var effect := "magic" if data.get("magical", false) else String(data.get("effect", "damage"))
	GameAudio.play_spell(effect)
	stage = Control.new()
	stage.name = "SkillAnnouncement"
	stage.size = Vector2(1000, 1000)
	stage.clip_contents = true
	stage.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(stage)
	_process(0.0)
	var cover := ColorRect.new()
	cover.name = "WhiteVeil"
	cover.color = Color("10102dcc")
	cover.size = stage.size
	stage.add_child(cover)
	var aura := preload("res://Scripts/SkillAura.gd").new()
	aura.setup(effect, 290.0, true)
	aura.position = Vector2(500, 600)
	stage.add_child(aura)
	var title := _skill_title(skill_name, 110, 90)
	title.add_theme_color_override("font_color", Color("fff3ce"))
	title.add_theme_color_override("font_outline_color", Color("291948"))
	var hero := _hero(caster.PieceSprite.texture, Vector2(500, 600))
	hero.name = "SkillCaster"
	hero.scale *= 1.5
	var cast_sheet := _sheet(caster.HeroId, "skill")
	if cast_sheet:
		_use_sheet(hero, cast_sheet, _visible_height(hero.texture) * hero.scale.y)
	stage.modulate.a = 0.0
	var animation := create_tween()
	animation.tween_property(stage, "modulate:a", 1.0, 0.2)
	if cast_sheet:
		for index in range(6):
			animation.tween_callback(func(): hero.frame = index)
			animation.tween_interval(1.15 / 6.0)
	else:
		animation.tween_interval(1.15)
	animation.tween_property(stage, "modulate:a", 0.0, 0.2)
	await animation.finished
	remove_child(stage)
	stage.queue_free()
	stage = null

func play_skill(caster: Piece, skill_name: String, targets: Array[Dictionary]) -> void:
	if targets.is_empty():
		return
	stage = Control.new()
	stage.name = "SkillBattle"
	stage.size = Vector2(1000, 1000)
	stage.clip_contents = true
	stage.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(stage)
	_process(0.0)
	var background := TextureRect.new()
	background.name = "BattleBackground"
	background.texture = BATTLE_BACKGROUNDS.get(targets[0].territory, BATTLE_BACKGROUNDS.get(caster.Faction))
	background.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	background.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	background.size = stage.size
	stage.add_child(background)
	_skill_title(skill_name, 20, 140)
	var attacker := _hero(caster.PieceSprite.texture, Vector2(220, 540))
	attacker.name = "SkillCaster"
	var columns := 1 if targets.size() == 1 else 2
	var rows := ceili(float(targets.size()) / columns)
	var spacing_y := minf(310, 670.0 / rows)
	var size_limit := minf(340 if targets.size() == 1 else 250, spacing_y * 0.72 if rows > 1 else 340)
	var effects: Array[AnimatedSprite2D] = []
	var numbers: Array[Label] = []
	var target_sprites: Array[Sprite2D] = []
	for index in range(targets.size()):
		var record := targets[index]
		var center := Vector2(720 if columns == 1 else 580 + (index % columns) * 260, 540 + (index / columns - (rows - 1) * 0.5) * spacing_y)
		var target := _hero(record.texture, center)
		target.name = "SkillTarget%d" % index
		target_sprites.append(target)
		target.scale = Vector2.ONE * size_limit / maxf(record.texture.get_width(), record.texture.get_height())
		var slash := AnimatedSprite2D.new()
		slash.z_index = 40
		slash.visible = false
		slash.sprite_frames = SLASHES
		slash.position = center
		var frame_size := SLASHES.get_frame_texture(caster.Faction, 0).get_size()
		slash.scale = Vector2.ONE * (size_limit * 1.25 / maxf(frame_size.x, frame_size.y))
		stage.add_child(slash)
		effects.append(slash)
		var label := Label.new()
		label.z_index = 50
		label.name = "SkillDamage%d" % index
		label.text = "-%d" % record.damage if record.damage > 0 else String(record.get("effect", "0"))
		label.position = center + Vector2(-100, -size_limit * 0.6)
		label.size.x = 200
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.add_theme_font_size_override("font_size", 90 if targets.size() == 1 else mini(64, int(spacing_y * 0.3)))
		label.add_theme_color_override("font_color", Color("ff3038"))
		label.add_theme_color_override("font_outline_color", Color.BLACK)
		label.add_theme_constant_override("outline_size", 6)
		stage.add_child(label)
		label.modulate.a = 0.0
		numbers.append(label)
	await get_tree().create_timer(0.35).timeout
	for index in range(target_sprites.size()):
		var start_position := attacker.position
		await _attack_motion(attacker, caster.HeroId, target_sprites[index].position)
		_hurt(target_sprites[index], String(targets[index].get("name", "")), int(targets[index].damage))
		effects[index].show()
		var burst := preload("res://Scripts/SkillAura.gd").new()
		burst.setup("magic" if preload("res://Scripts/SkillCatalog.gd").get_skill(caster.HeroId).get("magical", false) else "damage", size_limit * 0.5)
		burst.position = target_sprites[index].position
		stage.add_child(burst)
		effects[index].play(caster.Faction)
		numbers[index].modulate.a = 1.0
		create_tween().tween_property(numbers[index], "position:y", numbers[index].position.y - 25.0, 0.45)
		GameAudio.play_attack()
		await effects[index].animation_finished
		effects[index].hide()
		await _return_to_start(attacker, start_position)
	var finish := create_tween()
	finish.tween_interval(0.65)
	finish.tween_property(stage, "modulate:a", 0.0, 0.25)
	await finish.finished
	remove_child(stage)
	stage.queue_free()
	stage = null

func queue_attack(attacker: Piece, defender: Piece, damage: int = -1, battle_cell: WayPoint = null) -> void:
	if damage < 0:
		damage = mini(defender.GetIncomingDamage(attacker.Attack), defender.Health)
	if battle_cell == null:
		battle_cell = defender.CurrentWayPoint
	var territory := ""
	if battle_cell != null and attacker.wayPointManager != null:
		territory = attacker.wayPointManager.GetTerritoryFaction(battle_cell)
	pending.append({
		"attacker_id": attacker.HeroId,
		"defender_id": defender.HeroId,
		"attacker": attacker.PieceSprite.texture,
		"defender": defender.PieceSprite.texture,
		"faction": attacker.Faction,
		"territory": territory,
		# Explicit damage is the HP already lost, including the final hit.
		"damage": damage,
	})

func play_pending() -> void:
	while not pending.is_empty():
		await _play(pending.pop_front())

func _process(_delta: float) -> void:
	if is_instance_valid(stage):
		var viewport_size := get_viewport().get_visible_rect().size
		var fit := minf(viewport_size.x / 1920.0, viewport_size.y / 1080.0)
		stage.scale = Vector2.ONE * fit
		stage.position = (viewport_size - Vector2(1920, 1080) * fit) * 0.5 + Vector2(470, 90) * fit
		stage.scale *= 0.98

func _hero(texture: Texture2D, center: Vector2) -> Sprite2D:
	var sprite := Sprite2D.new()
	sprite.texture = texture
	sprite.position = center
	sprite.scale = Vector2.ONE * (340.0 / maxf(texture.get_width(), texture.get_height()))
	stage.add_child(sprite)
	return sprite

func _play(attack: Dictionary) -> void:
	stage = Control.new()
	stage.size = Vector2(1000, 1000)
	stage.clip_contents = true
	stage.mouse_filter = Control.MOUSE_FILTER_STOP
	stage.modulate.a = 0.0
	add_child(stage)
	_process(0.0)
	var background_texture: Texture2D = BATTLE_BACKGROUNDS.get(attack.get("territory", ""))
	if background_texture != null:
		var background := TextureRect.new()
		background.name = "BattleBackground"
		background.texture = background_texture
		background.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		background.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		background.size = stage.size
		background.mouse_filter = Control.MOUSE_FILTER_IGNORE
		stage.add_child(background)
	else:
		var white := ColorRect.new()
		white.color = Color(1, 1, 1, 0.5)
		white.size = stage.size
		white.mouse_filter = Control.MOUSE_FILTER_IGNORE
		stage.add_child(white)
	var attacker := _hero(attack.attacker, Vector2(250, 520))
	var defender := _hero(attack.defender, Vector2(750, 520))
	var slash := AnimatedSprite2D.new()
	slash.sprite_frames = SLASHES
	slash.position = defender.position
	slash.z_index = 40
	slash.visible = false
	stage.add_child(slash)
	var damage := Label.new()
	damage.z_index = 50
	damage.text = "-%d" % attack.damage
	damage.add_theme_font_size_override("font_size", 110)
	damage.add_theme_color_override("font_color", Color("a92e24"))
	damage.add_theme_color_override("font_outline_color", Color.WHITE)
	damage.add_theme_constant_override("outline_size", 8)
	damage.position = Vector2(675, 260)
	damage.modulate.a = 0.0
	stage.add_child(damage)
	var entrance := create_tween()
	entrance.tween_property(stage, "modulate:a", 1.0, 0.18)
	entrance.tween_interval(0.12)
	await entrance.finished
	var start_position := attacker.position
	await _attack_motion(attacker, String(attack.get("attacker_id", "")), defender.position)
	slash.visible = true
	var animation := StringName(attack.faction)
	var frame_size := SLASHES.get_frame_texture(animation, 0).get_size()
	slash.scale = Vector2.ONE * (440.0 / maxf(frame_size.x, frame_size.y))
	slash.play(animation)
	GameAudio.play_attack()
	damage.modulate.a = 1.0
	_hurt(defender, String(attack.get("defender_id", "")), int(attack.damage))
	var shake := create_tween()
	for offset in [18.0, -16.0, 12.0, -9.0, 5.0, 0.0]:
		shake.tween_property(defender, "position:x", 750.0 + offset, 0.045)
	var number := create_tween()
	number.tween_property(damage, "position:y", 190.0, 0.5).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	await slash.animation_finished
	slash.hide()
	await _return_to_start(attacker, start_position)
	var ending := create_tween()
	ending.tween_interval(0.16)
	ending.tween_property(stage, "modulate:a", 0.0, 0.25)
	await ending.finished
	stage.queue_free()
	stage = null

func _return_to_start(sprite: Sprite2D, origin: Vector2) -> void:
	if sprite.position != origin:
		var retreat := sprite.create_tween()
		retreat.tween_property(sprite, "position", origin, 0.20).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		await retreat.finished
	sprite.position = origin
	sprite.z_index = 0

func _sheet(hero_id: String, action: String) -> Texture2D:
	var folder := "Brillia" if hero_id == "Brilia" else hero_id
	var suffix := " aligned" if folder in ["Kragor","Velissa","Skalfin","Octavus"] and action in ["attack","hurt"] else ""
	var path := "res://Arts/Characters/%s/%s %s%s.png" % [folder, folder, action, suffix]
	if not ResourceLoader.exists(path):
		return null
	return load(path) as Texture2D

func _use_sheet(sprite: Sprite2D, texture: Texture2D, height: float) -> void:
	sprite.texture = texture
	sprite.hframes = 6
	sprite.frame = 0
	sprite.scale = Vector2.ONE * height / _visible_height(texture, 6)

func _visible_height(texture: Texture2D, columns: int = 1) -> float:
	var key := "%s:%d" % [texture.resource_path, columns]
	if not _sheet_heights.has(key):
		var image := texture.get_image()
		image.convert(Image.FORMAT_RGBA8)
		var pixels := image.get_data()
		var width := image.get_width()
		var frame_width := width / columns
		var top := image.get_height()
		var bottom := -1
		# Ignore nearly transparent padding when measuring the visible hero.
		for y in range(image.get_height()):
			for x in range(frame_width):
				if pixels[(y * width + x) * 4 + 3] >= 26:
					top = mini(top, y)
					bottom = maxi(bottom, y)
					break
		_sheet_heights[key] = maxf(1.0, bottom - top + 1)
	return float(_sheet_heights[key])

func _restore(sprite: Sprite2D, texture: Texture2D, old_scale: Vector2) -> void:
	sprite.hframes = 1
	sprite.texture = texture
	sprite.scale = old_scale
	sprite.frame = 0

func _attack_motion(sprite: Sprite2D, hero_id: String, destination: Vector2) -> void:
	var origin := sprite.position
	var portrait := sprite.texture
	var portrait_scale := sprite.scale
	var height := _visible_height(portrait) * absf(portrait_scale.y)
	sprite.z_index = 20
	var sheet := _sheet(hero_id, "attack")
	var ranged := hero_id in ["Velissa", "Octavus", "Silvy", "Suki", "Pirunrun", "Vilmira", "Mycellia", "Anata"]
	if not ranged:
		var approach := create_tween()
		approach.tween_property(sprite, "position", destination - Vector2(180, 0), 0.22).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		await approach.finished
	if sheet != null:
		_use_sheet(sprite, sheet, height)
		var poses := create_tween()
		for index in range(6):
			poses.tween_callback(func(): sprite.frame = index)
			poses.tween_interval(0.07)
		await poses.finished
	if ranged:
		var weapon: Texture2D = null
		# Weapon filenames attach the apostrophe directly to the hero name.
		var weapon_path := "res://Arts/Characters/%s/%s's weapon.png" % [hero_id, hero_id]
		if ResourceLoader.exists(weapon_path):
			weapon = load(weapon_path) as Texture2D
		if weapon != null:
			var projectile := Sprite2D.new()
			projectile.name = "WeaponProjectile"
			projectile.z_index = 30
			_use_sheet(projectile, weapon, 150.0)
			stage.add_child(projectile)
			var start := origin + Vector2(100, -20)
			projectile.position = start
			var flight := create_tween()
			flight.tween_method(func(progress: float):
				projectile.position = start.lerp(destination, progress)
				if hero_id == "Octavus":
					projectile.position.y -= 4.0 * 190.0 * progress * (1.0 - progress)
				projectile.frame = mini(3, int(progress * 4.0))
			, 0.0, 1.0, 0.4)
			await flight.finished
			for index in [4, 5]:
				projectile.frame = index
				await get_tree().create_timer(0.045).timeout
			projectile.queue_free()
		else:
			await _fly_bolt(hero_id, origin, destination)
	_restore(sprite, portrait, portrait_scale)
	# Return is handled after impact so melee stays beside its target.

func _fly_bolt(hero_id: String, origin: Vector2, destination: Vector2) -> void:
	var arrow := hero_id in ["Suki", "Silvy"]
	var colors := {"Suki":"ff8434", "Silvy":"aaff55", "Vilmira":"ff2867", "Mycellia":"77ffbc"}
	var bolt := Line2D.new()
	bolt.name = "WeaponProjectile"
	bolt.z_index = 30
	bolt.default_color = Color(colors.get(hero_id, "ffe376"))
	bolt.width = 7 if arrow else 16
	bolt.points = PackedVector2Array([Vector2(-88,0), Vector2.ZERO])
	bolt.begin_cap_mode = Line2D.LINE_CAP_ROUND
	var head := Polygon2D.new()
	head.polygon = PackedVector2Array([Vector2(15,0), Vector2(-12,-12), Vector2(-7,0), Vector2(-12,12)]) if arrow else PackedVector2Array([Vector2(20,0), Vector2(0,-18), Vector2(-20,0), Vector2(0,18)])
	bolt.add_child(head)
	stage.add_child(bolt)
	bolt.rotation = origin.angle_to_point(destination)
	bolt.position = origin.move_toward(destination, 144)
	await bolt.create_tween().tween_property(bolt, "position", destination, 0.25).finished
	bolt.queue_free()

func _hurt(sprite: Sprite2D, hero_id: String, damage: int) -> void:
	if damage <= 0:
		return
	var portrait := sprite.texture
	var portrait_scale := sprite.scale
	var height := _visible_height(portrait) * absf(portrait_scale.y)
	var sheet := _sheet(hero_id, "hurt")
	if sheet != null:
		_use_sheet(sprite, sheet, height)
	sprite.modulate = Color(1.0, 0.5, 0.5)
	var flash := create_tween()
	flash.tween_property(sprite, "modulate", Color.WHITE, 0.42)
	if sheet != null:
		var reaction := create_tween()
		for index in range(6):
			reaction.tween_callback(func(): sprite.frame = index)
			reaction.tween_interval(0.07)
		reaction.tween_callback(func(): _restore(sprite, portrait, portrait_scale))

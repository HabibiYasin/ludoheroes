extends Node

func _ready() -> void:
	call_deferred("_run")

func _run() -> void:
	var presentation = load("res://Scripts/AttackPresentation.gd").new()
	get_tree().root.add_child(presentation)
	for id in preload("res://Scripts/HeroCatalog.gd").HEROES:
		for action in ["skill", "attack", "hurt"]:
			var strip: Texture2D = presentation._sheet(id, action)
			assert(strip != null and strip.get_size() == Vector2(3072, 512), id + " " + action)
			var image := strip.get_image()
			var width := image.get_width() / 6
			var frames := {}
			var neutral := image.get_region(Rect2i(0, 0, width, image.get_height()))
			for i in range(6):
				var frame := image.get_region(Rect2i(i * width, 0, width, image.get_height()))
				assert(frame.get_used_rect().has_area())
				assert(Rect2i(1,1,510,510).encloses(frame.get_used_rect()), id + " " + action)
				if i == 5:
					assert(frame.get_data() == neutral.get_data(), id + " " + action)
				frames[hash(frame.get_data())] = true
			assert(frames.size() == 5, id + " " + action)
	print("PASS: 48 sheets with four active poses between identical neutral frames")
	for id in ["Suki", "Silvy", "Anata", "Mycellia", "Pirunrun", "Vilmira"]:
		presentation.stage = Control.new()
		presentation.add_child(presentation.stage)
		var texture = load("res://Arts/Characters/%s/%s.png" % [id, id])
		var hero = presentation._hero(texture, Vector2(250, 520))
		var seen := []
		presentation.stage.child_entered_tree.connect(func(child): seen.append(child.name))
		await presentation._attack_motion(hero, id, Vector2(750, 520))
		assert(seen.has("WeaponProjectile") and hero.position == Vector2(250, 520))
		assert(hero.hframes == 1 and hero.texture == texture)
		presentation.stage.queue_free()
		presentation.stage = null
	print("PASS: ranged heroes launch from their original position")
	for hero_id in ["Skalfin", "Kragor", "Velissa", "Octavus"]:
		presentation.stage = Control.new()
		presentation.stage.size = Vector2(1000, 1000)
		presentation.add_child(presentation.stage)
		var texture = load("res://Arts/Characters/%s/%s.png" % [hero_id, hero_id])
		var hero: Sprite2D = presentation._hero(texture, Vector2(250, 520))
		var original_scale := hero.scale
		var base_height: float = presentation._visible_height(texture) * absf(original_scale.y)
		for action in ["attack", "hurt"]:
			var sheet: Texture2D = presentation._sheet(hero_id, action)
			presentation._use_sheet(hero, sheet, base_height)
			var animated_height: float = presentation._visible_height(sheet, 6) * absf(hero.scale.y)
			assert(is_equal_approx(animated_height, base_height))
			presentation._restore(hero, texture, original_scale)
		presentation._attack_motion(hero, hero_id, Vector2(750, 520))
		var saw_frames := false
		var saw_projectile := false
		var saw_curve := false
		var saw_hurt_frames := false
		var deadline := Time.get_ticks_msec() + 3000
		while Time.get_ticks_msec() < deadline:
			await get_tree().process_frame
			assert(hero.z_index > 0)
			saw_frames = saw_frames or (hero.hframes == 6 and hero.frame > 0)
			var projectile = presentation.stage.get_node_or_null("WeaponProjectile")
			if projectile != null:
				assert(projectile.z_index > hero.z_index)
				saw_projectile = true
				if projectile.position.x > 420 and projectile.position.x < 650:
					if hero_id == "Octavus":
						saw_curve = saw_curve or projectile.position.y < 420
					else:
						assert(projectile.position.y >= 500 and projectile.position.y <= 520)
			if saw_frames and hero.hframes == 1 and projectile == null:
				break
		assert(saw_frames)
		assert(saw_projectile == (hero_id in ["Velissa", "Octavus"]))
		assert(hero.position.x == (250 if hero_id in ["Velissa", "Octavus"] else 570))
		await presentation._return_to_start(hero, Vector2(250, 520))
		assert(hero.position == Vector2(250,520) and hero.z_index == 0)
		assert(hero.texture == texture and hero.scale == original_scale)
		if hero_id == "Octavus":
			assert(saw_curve)
		presentation._hurt(hero, hero_id, 1)
		assert(hero.modulate.g < 1.0 and hero.hframes == 6)
		for frame in range(40):
			await get_tree().create_timer(0.015).timeout
			saw_hurt_frames = saw_hurt_frames or (hero.hframes == 6 and hero.frame > 0)
		assert(saw_hurt_frames)
		assert(hero.hframes == 1 and hero.texture == texture and hero.modulate == Color.WHITE)
		presentation._hurt(hero, hero_id, 0)
		assert(hero.hframes == 1 and hero.modulate == Color.WHITE)
		presentation.stage.queue_free()
		presentation.stage = null
		await get_tree().process_frame
		print("PASS: ", hero_id, " attack, projectile path, hurt frames, red flash and restoration")
	for hero_id in ["Skalfin", "Kragor", "Velissa", "Octavus"]:
		var texture = load("res://Arts/Characters/%s/%s.png" % [hero_id, hero_id])
		await presentation._play({"attacker_id": hero_id, "defender_id": hero_id, "attacker": texture, "defender": texture, "territory": "Nerathis", "faction": "Nerathis", "damage": 1})
		assert(presentation.stage == null)
		var caster := Piece.new()
		caster.HeroId = hero_id
		caster.Faction = "Nerathis"
		caster.PieceSprite = Sprite2D.new()
		caster.PieceSprite.texture = texture
		var targets: Array[Dictionary] = [{"name": hero_id, "texture": texture, "territory": "Nerathis", "damage": 1}, {"name": hero_id, "texture": texture, "territory": "Nerathis", "damage": 1}]
		await presentation.play_skill(caster, "Animation test", targets)
		assert(presentation.stage == null)
		caster.PieceSprite.free()
		caster.free()
		print("PASS: ", hero_id, " complete battle and multiple skill targets")
	get_tree().quit()

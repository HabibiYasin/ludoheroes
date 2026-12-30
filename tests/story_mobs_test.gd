extends Node

const ROSTER := {
	"Astherion": ["Bara", "Suluh"],
	"Nekravia": ["Belati", "Sumbu"],
	"Thornvale": ["Duri", "Pucuk"],
	"Nerathis": ["Karang", "Buih"]
}

func _ready() -> void:
	var player := AnimatedSprite2D.new()
	add_child(player)
	Engine.time_scale = 8.0
	for faction in ROSTER:
		for mob in ROSTER[faction]:
			var resource := "res://Arts/StoryMobs/%s/%s.tres" % [faction, mob]
			var frames := load(resource) as SpriteFrames
			assert(frames != null and frames.has_animation("idle"), resource)
			player.sprite_frames = frames
			var idle := frames.get_frame_texture("idle", 0).get_image().get_data()
			for action in ["attack", "skill", "hurt"]:
				assert(frames.get_frame_count(action) == 6 and not frames.get_animation_loop(action))
				var poses := {}
				for index in range(6):
					var cell := frames.get_frame_texture(action, index).get_image()
					assert(cell.get_size() == Vector2i(384,384))
					assert(cell.get_used_rect().has_area())
					assert(Rect2i(1,1,382,382).encloses(cell.get_used_rect()), mob + action + str(index))
					if index in [0,5]:
						assert(cell.get_data() == idle)
					poses[hash(cell.get_data())] = true
				assert(poses.size() == 5)
				player.play(action)
				await player.animation_finished
				assert(player.frame == 5)
			print("PASS: ", mob, " idle, attack, skill, hurt")
	get_tree().quit()

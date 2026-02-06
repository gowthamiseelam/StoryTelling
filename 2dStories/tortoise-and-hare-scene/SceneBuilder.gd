extends Node2D

@onready var bg = $Background
@onready var chars = $Characters
@onready var dialogue = $Dialogue

var scenes = []
var scene_index := 0

# Road alignment
const ROAD_Y := 560

# Side positions to avoid overlap
const RABBIT_X := 560
const TORTISE_X := 700

func _ready():
	load_story()
	play_scene()

# ---------------- LOAD STORY ----------------
func load_story():
	var file = FileAccess.open("res://assets/stories/story.json", FileAccess.READ)
	if file == null:
		push_error("story.json not found")
		return
	scenes = JSON.parse_string(file.get_as_text())["scenes"]

# ---------------- MAIN STORY LOOP ----------------
func play_scene():
	if scene_index >= scenes.size():
		return

	var s = scenes[scene_index]
	var screen = get_viewport_rect().size

	# -------- BACKGROUND --------
	bg.texture = load("res://assets/backgrounds/%s.png" % s["background"])
	bg.centered = true
	bg.position = screen / 2
	var tex = bg.texture.get_size()
	bg.scale = Vector2(screen.x / tex.x, screen.y / tex.y)

	# -------- CLEAR CHARACTERS --------
	for c in chars.get_children():
		c.queue_free()

	# -------- DIALOGUE (TOP TEXT ONLY) --------
	dialogue.text = s["text"]

	# -------- ADD CHARACTERS --------
	for name in s["characters"]:
		var sp = Sprite2D.new()
		sp.centered = true
		sp.texture = load(get_character_texture(name))

		# Size & position
		if name == "rabbit":
			sp.scale = Vector2(0.42, 0.42)
			sp.position = Vector2(RABBIT_X, ROAD_Y)
		else:
			sp.scale = Vector2(0.34, 0.34)
			sp.position = Vector2(TORTISE_X, ROAD_Y)

		chars.add_child(sp)
		animate_scene(sp, name)

	scene_index += 1
	await get_tree().create_timer(6).timeout
	play_scene()

# ---------------- CHARACTER POSTURES ----------------
func get_character_texture(name: String) -> String:
	match scene_index:
		0:
			return "res://assets/characters/%s_talk.png" % name
		1:
			return "res://assets/characters/%s_run.png" % name
		2:
			if name == "rabbit":
				return "res://assets/characters/rabbit_run.png"
		3:
			if name == "rabbit":
				return "res://assets/characters/rabbit_sleep.png"
	return "res://assets/characters/%s_run.png" % name

# ---------------- MOVEMENT (CURVED ROAD) ----------------
func animate_scene(sp: Sprite2D, name: String):
	var tw = create_tween()

	match scene_index:
		0:
			# Talking – no movement
			pass

		1:
			# Both move together (curve illusion)
			tw.tween_property(
				sp,
				"position",
				sp.position + Vector2(40, -60),
				3
			)

		2:
			# Rabbit slows slightly
			if name == "rabbit":
				tw.tween_property(
					sp,
					"position",
					sp.position + Vector2(20, -20),
					4
				)

		3:
			# Rabbit sleeps, tortoise passes ahead
			if name == "rabbit":
				tw.set_loops(4)
				tw.tween_property(sp, "scale", sp.scale * 0.95, 1)
				tw.tween_property(sp, "scale", sp.scale, 1)

			if name == "tortise":
				tw.tween_property(
					sp,
					"position",
					sp.position + Vector2(80, -80),
					5
				)

		4:
			# Tortoise continues forward
			if name == "tortise":
				tw.tween_property(
					sp,
					"position",
					sp.position + Vector2(120, -120),
					4
				)

		5:
			# Finish
			if name == "tortise":
				tw.tween_property(
					sp,
					"position",
					sp.position + Vector2(150, -150),
					3
				)

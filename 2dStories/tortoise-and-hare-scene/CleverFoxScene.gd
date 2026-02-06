extends Node2D

@onready var bg: Sprite2D = $Background
@onready var chars: Node2D = $Characters
@onready var dialogue: Label = $Dialogue

var scenes := []
var scene_index := 0

var fox: Sprite2D
var well: Sprite2D

# ---------------- POSITIONS ----------------
const WELL_POS := Vector2(640, 520)

const FOX_WALK_START := Vector2(200, 540)
const FOX_AT_WELL := Vector2(540, 540)
const FOX_JUMP_TOP := Vector2(640, 470)

# INSIDE WELL (body hidden, head visible)
const FOX_IN_WELL := Vector2(640, 600)

# COMING OUT → LAND ON GROUND
const FOX_LAND := Vector2(760, 540)

# ---------------- SCALE ----------------
const WELL_SCALE := Vector2(0.8, 0.8)   # bigger well
const FOX_SCALE := Vector2(0.32, 0.32)

func _ready():
	load_story()
	play_scene()

# ---------------- LOAD STORY ----------------
func load_story():
	var file = FileAccess.open("res://assets/stories/clever_fox.json", FileAccess.READ)
	scenes = JSON.parse_string(file.get_as_text())["scenes"]

# ---------------- PLAY SCENE ----------------
func play_scene():
	if scene_index >= scenes.size():
		return

	var s = scenes[scene_index]
	var screen = get_viewport_rect().size

	# Background
	bg.texture = load("res://assets/backgrounds/clever_fox/forest.png")
	bg.centered = true
	bg.position = screen / 2
	var t = bg.texture.get_size()
	bg.scale = Vector2(screen.x / t.x, screen.y / t.y)

	# Clear previous
	for c in chars.get_children():
		c.queue_free()

	dialogue.text = s["text"]

	# FOX FIRST (below well)
	fox = Sprite2D.new()
	fox.centered = true
	fox.scale = FOX_SCALE
	fox.z_index = 0
	fox.texture = load(get_fox_texture(s["state"]))
	chars.add_child(fox)

	# WELL AFTER FOX (covers body)
	well = Sprite2D.new()
	well.texture = load("res://assets/characters/clever_fox/well.png")
	well.centered = true
	well.position = WELL_POS
	well.scale = WELL_SCALE
	well.z_index = 1
	chars.add_child(well)

	set_fox_position(s["state"])
	animate_fox(s["state"])

	scene_index += 1
	await get_tree().create_timer(5).timeout
	play_scene()

# ---------------- FOX POSITION ----------------
func set_fox_position(state: String):
	match state:
		"walk":
			fox.position = FOX_WALK_START
		"think":
			fox.position = FOX_AT_WELL
		"jump":
			fox.position = FOX_AT_WELL
		"drenched":
			fox.position = FOX_IN_WELL
		_:
			fox.position = FOX_AT_WELL

# ---------------- FOX TEXTURES ----------------
func get_fox_texture(state: String) -> String:
	match state:
		"walk", "think":
			return "res://assets/characters/clever_fox/fox_talk.png"
		"jump":
			return "res://assets/characters/clever_fox/fox_jump.png"
		"drenched":
			return "res://assets/characters/clever_fox/fox_drenched.png"
		_:
			return "res://assets/characters/clever_fox/fox_talk.png"

# ---------------- ANIMATION ----------------
func animate_fox(state: String):
	var tw = create_tween()

	match state:
		# Walk from left
		"walk":
			tw.tween_property(fox, "position", FOX_AT_WELL, 2.5)

		# Thinking
		"think":
			tw.set_loops(2)
			tw.tween_property(fox, "rotation", -0.08, 0.4)
			tw.tween_property(fox, "rotation", 0.08, 0.4)

		# Jump → fall INTO well
		"jump":
			tw.tween_property(fox, "position:y", FOX_JUMP_TOP.y, 0.5)
			tw.tween_property(fox, "position:y", FOX_IN_WELL.y, 1.0)

		# Come out drenched → land on ground
		"drenched":
			tw.tween_property(fox, "position:y", FOX_JUMP_TOP.y - 120, 0.6)
			tw.tween_property(fox, "position", FOX_LAND, 0.9)
			tw.set_loops(2)
			tw.tween_property(fox, "scale", FOX_SCALE * 0.95, 0.3)
			tw.tween_property(fox, "scale", FOX_SCALE, 0.3)

extends Node2D

@onready var crow: Sprite2D = $Crow
@onready var pot: Sprite2D = $Pot
@onready var stones: Node2D = $Stones
@onready var dialogue: Label = $Dialogue

# ---------- TEXTURES ----------
const CROW_NORMAL := "res://assets/characters/crow/crow_thirsty.png"
const CROW_HOLDING := "res://assets/characters/crow/crow_holding_stone.png"
const CROW_DRINKING := "res://assets/characters/crow/crow_drinking.png"
const POT_WATER := "res://assets/characters/crow/pot_water.png"

# ---------- POSITIONS ----------
const FLY_OFFSET_Y := -140        # flying height
const POT_MOUTH_OFFSET := Vector2(0, -55)
const MOUTH_OFFSET := Vector2(28, -10)

func _ready():
	await start_story()

# ================= STORY FLOW =================

func start_story():
	# Initial state
	crow.texture = load(CROW_NORMAL)
	dialogue.text = "The crow was very thirsty."
	await wait(1.2)

	# Loop through stones
	for stone in stones.get_children():
		await move_crow_above(stone.position)
		await pick_stone(stone)

		await move_crow_to_pot_mouth()
		await drop_stone(stone)

	# Final drinking scene
	await wait(0.8)
	dialogue.text = "The crow drank the water happily."
	pot.texture = load(POT_WATER)
	crow.texture = load(CROW_DRINKING)

	await move_crow_to_pot_mouth()

# ================= ACTIONS =================

func move_crow_above(target: Vector2):
	var t = create_tween()
	t.tween_property(
		crow,
		"position",
		Vector2(target.x, target.y + FLY_OFFSET_Y),
		1.0
	)
	await t.finished

func move_crow_to_pot_mouth():
	var t = create_tween()
	t.tween_property(
		crow,
		"position",
		pot.position + POT_MOUTH_OFFSET,
		1.0
	)
	await t.finished

func pick_stone(stone: Sprite2D):
	dialogue.text = "The crow picked up a stone."
	crow.texture = load(CROW_HOLDING)

	# attach stone near mouth
	stone.position = crow.position + MOUTH_OFFSET
	await wait(0.3)

func drop_stone(stone: Sprite2D):
	dialogue.text = "The crow dropped the stone into the pot."

	var t = create_tween()
	t.tween_property(
		stone,
		"position",
		pot.position + Vector2(0, -25),
		0.4
	)
	await t.finished

	stone.visible = false
	crow.texture = load(CROW_NORMAL)
	await wait(0.5)

# ================= UTILITY =================

func wait(seconds: float):
	await get_tree().create_timer(seconds).timeout

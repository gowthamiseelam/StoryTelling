extends Node3D

@onready var girl_walk = get_node_or_null("girl_walk")
@onready var girl_idle = get_node_or_null("girl_idle")
@onready var boy_walk = get_node_or_null("boy_walk")
@onready var boy_idle = get_node_or_null("boy_idle")
@onready var person3 = get_node_or_null("person3_walk")
@onready var book = get_node_or_null("Book")
@onready var cam = get_node_or_null("Camera3D")

func _ready():

	# -------- SAFETY CHECK --------
	if girl_walk == null or girl_idle == null or boy_walk == null or boy_idle == null or person3 == null or book == null or cam == null:
		print("❌ Node missing. Check Scene Tree names.")
		return

	# -------- CAMERA (FRONT VIEW) --------
	cam.position = Vector3(0, 2.0, 4.5)
	cam.rotation = Vector3(deg_to_rad(-8), 0, 0)

	# -------- ALIGN CHARACTERS --------
	var road_z = -4.5

	girl_walk.position = Vector3(0.25, 0, road_z)
	girl_idle.position = Vector3(0.25, 0, road_z)

	boy_walk.position = Vector3(-0.25, 0, road_z)
	boy_idle.position = Vector3(-0.25, 0, road_z)

	# Person comes from FRONT (camera side)
	person3.position = Vector3(0, 0, road_z - 3)

	# -------- BOOK (ALWAYS RELATIVE TO GIRL) --------
	book.scale = Vector3(0.4, 0.06, 0.3)
	book.visible = true
	book.position = girl_walk.position + Vector3(0.1, 0.6, 0.1) # in hand initially

	# -------- ROTATIONS --------
	girl_walk.rotation.y = 0
	girl_idle.rotation.y = 0

	boy_walk.rotation.y = deg_to_rad(30)
	boy_idle.rotation.y = deg_to_rad(30)

	person3.rotation.y = 0  # walking towards university

	# -------- INITIAL STATE --------
	girl_walk.visible = true
	girl_idle.visible = false
	boy_walk.visible = false
	boy_idle.visible = true
	person3.visible = false

	# -------- STORY --------

	# Girl walks
	await get_tree().create_timer(2.0).timeout

	# Person3 enters from front
	person3.visible = true

	# Move person3 towards university (forward)
	for i in range(3):
		person3.position.z += 1
		await get_tree().create_timer(0.3).timeout

	# Book falls EXACTLY near girl's feet
	book.position = girl_walk.position + Vector3(0.1, 0.05, 0.1)

	# Girl stops
	girl_walk.visible = false
	girl_idle.visible = true

	# Person3 continues into university
	for i in range(3):
		person3.position.z += 1
		await get_tree().create_timer(0.3).timeout

	person3.visible = false

	# Pause
	await get_tree().create_timer(1.0).timeout

	# Boy walks to girl
	boy_idle.visible = false
	boy_walk.visible = true
	boy_walk.position.z += 1
	await get_tree().create_timer(1.2).timeout

	# Boy bends (fake)
	boy_walk.rotation.x = deg_to_rad(25)
	await get_tree().create_timer(0.7).timeout

	# Boy picks book (from ground)
	book.position = boy_walk.position + Vector3(0.15, 0.5, 0.1)

	# Boy gives book to girl
	await get_tree().create_timer(0.7).timeout
	book.position = girl_idle.position + Vector3(0.15, 0.6, 0.1)

	# End
	boy_walk.visible = false
	boy_idle.visible = true

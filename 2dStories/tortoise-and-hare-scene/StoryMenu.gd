extends Control

func _ready():
	print("STORY MENU LOADED")
func _on_tortoise_pressed():
	get_tree().change_scene_to_file(
		"res://scene_builder.tscn"
	)

func _on_fox_pressed():
	get_tree().change_scene_to_file(
		"res://clever_fox_scene.tscn"
	)


func _on_fox_button_pressed() -> void:
	get_tree().change_scene_to_file(
		"res://clever_fox_scene.tscn"
	)
	pass # Replace with function body.

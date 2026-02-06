extends Node3D

@onready var anim = $AnimationPlayer

func _ready():
	anim.play("mixamo_com")

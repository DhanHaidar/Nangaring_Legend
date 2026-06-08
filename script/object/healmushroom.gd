extends Node2D


const MUSHROOM_EFFECT = preload("res://effect/grass_effect.tscn") 
@onready var hurtbox: Hurtbox = $Hurtbox
@export var heal_amount: int = 20 

func _ready() -> void:
	hurtbox.hurt.connect(_on_hurt)

func _on_hurt(_other_hitbox: Area2D) -> void:
	# 1. Munculkan efek hancur (jika ada)
	if MUSHROOM_EFFECT != null:
		var effect_instance = MUSHROOM_EFFECT.instantiate()
		

		get_parent().add_child(effect_instance) 
		effect_instance.global_position = global_position
	

	var player = get_tree().get_first_node_in_group("player")
	if player != null:

		if player.current_health < player.max_health:
			player.heal(heal_amount)
			print("Nyam nyam! Jamur dimakan.")
		else:
			print("Darah masih penuh! Jamur terpotong sia-sia.")
	queue_free()

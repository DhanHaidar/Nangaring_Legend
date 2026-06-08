extends Node2D

const GRASS_EFFECT = preload("res://effect/grass_effect.tscn")
@onready var hurtbox: Hurtbox = $Hurtbox

func _ready() -> void:
	hurtbox.hurt.connect(_on_hurt)

func _on_hurt(_other_hitbox: Area2D) -> void:
	var grass_effect_instance = GRASS_EFFECT.instantiate()
	get_tree().current_scene.add_child(grass_effect_instance)
	grass_effect_instance.global_position = global_position
	var player = get_tree().get_first_node_in_group("player")
	if player != null and player.has_method("add_points"):
		var point_gain = randi_range(1, 5)
		player.add_points(point_gain)
	
	queue_free()

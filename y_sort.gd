extends Node2D

@export var z_offset: int = 0
@export var use_global_position: bool = true

func _process(delta):
	var y_pos = global_position.y if use_global_position else position.y
	z_index = int(y_pos) + z_offset

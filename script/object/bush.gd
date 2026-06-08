extends Sprite2D

func _ready():
	if material:
		material = material.duplicate()
		material.set_shader_parameter("phase_offset", randf() * 10.0)

extends Node2D

@export var grass_scene: PackedScene
@export var area_size: Vector2 = Vector2(500, 500)
@export var count: int = 100

func _ready():
	for i in count:
		var grass = grass_scene.instantiate()
		grass.position = Vector2(
			randf_range(0, area_size.x),
			randf_range(0, area_size.y)
		)
		add_child(grass)

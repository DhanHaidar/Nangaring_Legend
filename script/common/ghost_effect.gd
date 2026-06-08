extends AnimatedSprite2D

func _ready() -> void:
	animation_finished.connect(_on_animation_finished)
	frame = 0
	play("default") 

func _on_animation_finished() -> void:
	
	queue_free()

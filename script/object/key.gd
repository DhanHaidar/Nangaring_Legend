extends Area2D

func _ready() -> void:
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node2D) -> void:

	if body.is_in_group("player"):
		if body.has_method("pick_up_key"):
			body.pick_up_key()
			print("Kunci diambil!")
		queue_free()

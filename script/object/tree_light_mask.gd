extends Sprite2D


var player

func _ready():
	player = get_tree().get_first_node_in_group("player")

func _process(delta):
	if player == null:
		return

	if global_position.y > player.global_position.y:
		light_mask = 2
	else:
		light_mask = 1

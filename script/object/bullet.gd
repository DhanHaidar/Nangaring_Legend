extends Area2D

const SPEED = 100.0
var direction: Vector2 = Vector2.RIGHT
var start_position: Vector2
var current_time: float = 0.0
@export var max_distance: float = 200.0 
@export var max_lifetime: float = 2.0   

@onready var hitbox: Hitbox = $Hitbox

func _ready() -> void:
	start_position = global_position
	if hitbox != null:
		hitbox.area_entered.connect(_on_hitbox_area_entered)
		
	body_entered.connect(_on_body_entered)

func _physics_process(delta: float) -> void:
	global_position += direction * SPEED * delta
	var distance_traveled = global_position.distance_to(start_position)
	if distance_traveled >= max_distance:
		queue_free() 
		
	current_time += delta
	if current_time >= max_lifetime:
		queue_free() 

func _on_body_entered(body: Node2D) -> void:

	queue_free()

func _on_hitbox_area_entered(area: Area2D) -> void:
	if area is Hurtbox:
		queue_free()

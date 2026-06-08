extends StaticBody2D

signal gate_opened

@export_file("*.tscn") var next_scene_path: String
@export_multiline var transition_text: String = "Stage 2" 
@export var transition_duration: float = 1.5 
@export var required_keys: int = 3

@onready var collision: CollisionShape2D = $CollisionShape2D
@onready var sprite: Sprite2D = $Sprite2D
@onready var interaction_zone: Area2D = $InteractionZone

var player_nearby: Node2D = null

func _ready() -> void:
	interaction_zone.body_entered.connect(_on_player_nearby)
	interaction_zone.body_exited.connect(_on_player_left)

func _on_player_nearby(body: Node2D) -> void:
	if body.is_in_group("player"):
		player_nearby = body

func _on_player_left(body: Node2D) -> void:
	if body.is_in_group("player"):
		player_nearby = null

func _process(_delta: float) -> void:
	if player_nearby != null and Input.is_action_just_pressed("interact"):
		if player_nearby.has_method("try_open_gate"):
			player_nearby.try_open_gate(self)

func open_gate() -> void:
	gate_opened.emit()
	collision.set_deferred("disabled", true)
	print("Sistem Gerbang: Gerbang Terbuka! Memuat Stage baru...")
	
	if next_scene_path != "": 
		TransitionScreen.transition_to_scene(next_scene_path, transition_text, transition_duration)
	else:
		print("ERROR: Kamu belum memilih file Stage ke Inspector Gerbang!")

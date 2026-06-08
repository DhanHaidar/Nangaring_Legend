extends CharacterBody2D

const SPEED = 30
const FRICTION = 500 
@export var range: float = 150
@export var max_health: int = 5 
var current_health: int

var last_direction: Vector2 = Vector2.DOWN
var state: String = "Idle"

@onready var animation_tree: AnimationTree = $AnimationTree
@onready var playback = animation_tree.get("parameters/StateMachine/playback") as AnimationNodeStateMachinePlayback
@onready var ray_cast_2d: RayCast2D = $RayCast2D
@onready var hurtbox: Hurtbox = $Hurtbox

@onready var voice_sound: AudioStreamPlayer2D = $VoiceSound
@onready var voice_timer: Timer = $VoiceTimer
@onready var health_bar: ProgressBar = $ProgressBar

func _ready() -> void:
	animation_tree.active = true
	current_health = max_health
	if health_bar != null:
		health_bar.max_value = max_health
		health_bar.value = current_health
		health_bar.visible = false 
	
	hurtbox.hurt.connect(func(other_hitbox: Hitbox):
		velocity = other_hitbox.knockback_direction * 200
		state = "HitState"
		set_collision_mask_value(3, false)
		set_collision_layer_value(3, false)
		take_damage(other_hitbox.damage)
	)

func take_damage(amount: int) -> void:
	current_health -= amount
	if health_bar != null:
		health_bar.value = current_health
		health_bar.visible = true 
	if current_health <= 0:
		die()


func die() -> void:
	queue_free()

func _physics_process(delta: float) -> void:
	var player = get_player()

	match state:
		"Idle":
			velocity = Vector2.ZERO
			playback.travel("Idle")
			
			if can_see_player():
				state = "Chase"
				
		"Chase":
			if can_see_player() and player != null:
				var direction = (player.global_position - global_position).normalized()
				velocity = direction * SPEED
				
				if direction != Vector2.ZERO:
					last_direction = direction
					
				playback.travel("Chase")
			else:
				state = "Idle"
				
		"HitState":
			velocity = velocity.move_toward(Vector2.ZERO, FRICTION * delta)
			
			if velocity == Vector2.ZERO:
				state = "Chase"
				set_collision_mask_value(3, true)
				set_collision_layer_value(3, true)


	update_animation_direction(last_direction)
	move_and_slide()

func update_animation_direction(direction: Vector2):
	var blend = Vector2(direction.x, -direction.y)
	animation_tree.set("parameters/StateMachine/Idle/blend_position", blend)
	animation_tree.set("parameters/StateMachine/Chase/blend_position", blend)

func get_player() -> Node2D:
	return get_tree().get_first_node_in_group("player")

func is_player_in_range() -> bool:
	var player = get_player()
	if player != null:
		var distance_to_player = global_position.distance_to(player.global_position)
		return distance_to_player < range
	return false

func can_see_player() -> bool:
	if not is_player_in_range(): 
		return false
	
	var player = get_player()
	if player == null: 
		return false
		
	ray_cast_2d.target_position = player.global_position - global_position
	ray_cast_2d.force_raycast_update()
	
	if ray_cast_2d.is_colliding():
		var collider = ray_cast_2d.get_collider()
		if collider.is_in_group("player"):
			return true
		return false
		
	return true


func _on_voice_timer_timeout() -> void:
	if voice_sound != null and not voice_sound.playing:
		voice_sound.pitch_scale = randf_range(0.8, 1.2)
		voice_sound.play()
		
	if voice_timer != null:
		voice_timer.wait_time = randf_range(4.0, 10.0)

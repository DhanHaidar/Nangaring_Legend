extends CharacterBody2D

const SPEED = 20.0
const FRICTION = 500

@onready var obstacle_ray: RayCast2D = $ObstacleRay
@export var max_health: int = 7
@export var detection_range: float = 100.0
@export var min_distance: float = 70.0 

var current_health: int
var state: String = "Active" 
var is_moving: bool = false 
var last_direction: Vector2 = Vector2.DOWN
const BULLET_SCENE = preload("res://world/bullet.tscn") 

@onready var animation_tree: AnimationTree = $AnimationTree
@onready var playback = animation_tree.get("parameters/StateMachine/playback") as AnimationNodeStateMachinePlayback
@onready var health_bar: ProgressBar = $ProgressBar
@onready var attack_timer: Timer = $AttackTimer
@onready var reposition_timer: Timer = $RepositionTimer
@onready var hurtbox: Hurtbox = $Hurtbox
@onready var voice_sound: AudioStreamPlayer2D = $VoiceSound
@onready var voice_timer: Timer = $VoiceTimer

func _ready() -> void:
	current_health = max_health
	if health_bar:
		health_bar.max_value = max_health
		health_bar.value = current_health
		health_bar.visible = false
		
	if animation_tree: 
		animation_tree.active = true
		playback.travel("Idle") 
		
	if hurtbox: hurtbox.hurt.connect(_on_hurt)
	
	attack_timer.one_shot = true
	attack_timer.wait_time = 3 
	
	reposition_timer.one_shot = true
	reposition_timer.timeout.connect(_on_reposition_timeout)
	reposition_timer.start(randf_range(3.0, 6.0))

func _on_hurt(other_hitbox: Hitbox) -> void:
	current_health -= other_hitbox.damage
	if health_bar:
		health_bar.value = current_health
		health_bar.visible = true
		
	if current_health <= 0:
		queue_free()
	else:
		velocity = other_hitbox.knockback_direction * 200
		state = "HitState"
		set_collision_mask_value(3, false)
		set_collision_layer_value(3, false)

func _physics_process(delta: float) -> void:
	var player = get_tree().get_first_node_in_group("player")
	if player == null: return
	
	match state:
		"Active":
			var direction = (player.global_position - global_position).normalized()
			var distance = global_position.distance_to(player.global_position)
			if distance > detection_range:
				velocity = Vector2.ZERO
				playback.travel("Idle")
			else:
				if is_moving == true:
					var look_direction = direction
					var move_direction = direction
					if obstacle_ray != null:
						obstacle_ray.target_position = look_direction * 40.0
						obstacle_ray.force_raycast_update()
						if obstacle_ray.is_colliding():
							var wall_normal = obstacle_ray.get_collision_normal()
							move_direction = (move_direction + wall_normal * 1.5).normalized()
					
					velocity = move_direction * SPEED
					last_direction = look_direction
					playback.travel("Chase")
					update_animation_direction(look_direction) 
					if distance <= min_distance:
						is_moving = false
						reposition_timer.start(randf_range(3.0, 6.0)) 
						playback.travel("Idle") 
						if attack_timer.is_stopped(): shoot(look_direction)
						
				else:
					
					velocity = Vector2.ZERO
					last_direction = direction 
					update_animation_direction(direction)
					
					if attack_timer.is_stopped():
						shoot(direction)
					
		"HitState":
			velocity = velocity.move_toward(Vector2.ZERO, FRICTION * delta)
			if velocity == Vector2.ZERO:
				state = "Active"
				playback.travel("Idle")
				set_collision_mask_value(3, true)
				set_collision_layer_value(3, true)
				
	move_and_slide()

func _on_reposition_timeout() -> void:
	var player = get_tree().get_first_node_in_group("player")
	if player != null:
		var distance = global_position.distance_to(player.global_position)
		if distance > min_distance and distance <= detection_range:
			is_moving = true
		else:
			reposition_timer.start(randf_range(3.0, 6.0))

func shoot(direction: Vector2) -> void:
	attack_timer.start()
	playback.travel("Attack")
	
	if BULLET_SCENE != null:
		var bullet = BULLET_SCENE.instantiate()
		get_parent().add_child(bullet) 
		
		var titik_tembak = global_position + Vector2(0, -20)
		
		bullet.global_position = titik_tembak
		bullet.start_position = titik_tembak
		bullet.direction = direction
		bullet.rotation = direction.angle()

func update_animation_direction(direction: Vector2) -> void:
	if animation_tree == null: return
	var blend = Vector2(direction.x, -direction.y)
	animation_tree.set("parameters/StateMachine/Idle/blend_position", blend)
	animation_tree.set("parameters/StateMachine/Chase/blend_position", blend)
	animation_tree.set("parameters/StateMachine/Attack/blend_position", blend)


func _on_voice_timer_timeout() -> void:
	if voice_sound != null and not voice_sound.playing:
		voice_sound.pitch_scale = randf_range(0.8, 1.2)
		voice_sound.play()
		
	if voice_timer != null:
		voice_timer.wait_time = randf_range(4.0, 10.0)

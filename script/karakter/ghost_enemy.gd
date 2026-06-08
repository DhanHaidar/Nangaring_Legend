extends CharacterBody2D


const GHOST_EFFECT = preload("res://effect/ghost_effect.tscn")
const SPEED = 20
const FRICTION = 500 
var state: String = "Chase" 
@export var detection_range: float = 100.0 

@export var max_health: int = 10
var current_health: int


var is_hunting: bool = false 

@onready var appear_timer: Timer = $AppearTimer
@onready var vanish_timer: Timer = $VanishTimer
@onready var hitbox: Hitbox = $Hitbox
@onready var hurtbox: Hurtbox = $Hurtbox
@onready var health_bar: ProgressBar = $ProgressBar

@onready var voice_sound: AudioStreamPlayer2D = $VoiceSound
@onready var voice_timer: Timer = $VoiceTimer

@onready var animation_tree: AnimationTree = $AnimationTree
@onready var playback = animation_tree.get("parameters/StateMachine/playback") as AnimationNodeStateMachinePlayback
# Untuk menyimpan arah hadap hantu
var last_direction: Vector2 = Vector2.DOWN

func _ready() -> void:
	current_health = max_health
	
	# --- SETUP BAR NYAWA ---
	if health_bar != null:
		health_bar.max_value = max_health
		health_bar.value = current_health
		health_bar.visible = false 
	# -----------------------
	
	
	if animation_tree != null:
		animation_tree.active = true
	
	appear_timer.one_shot = true
	vanish_timer.one_shot = true
	
	appear_timer.timeout.connect(_on_appear_timeout)
	vanish_timer.timeout.connect(_on_vanish_timeout)
	
	if hurtbox != null:
		hurtbox.hurt.connect(_on_hurt)
	

	disappear()

func _on_hurt(other_hitbox: Hitbox) -> void:
	current_health -= other_hitbox.damage
	# --- UPDATE BAR NYAWA SAAT KENA HIT ---
	if health_bar != null:
		health_bar.value = current_health
		health_bar.visible = true 
	# --------------------------------------
	if current_health <= 0:
		queue_free()
	else:
		# --- EFEK KNOCKBACK ---
		velocity = other_hitbox.knockback_direction * 200
		state = "HitState" 
		# ----------------------
		set_collision_mask_value(3, false)
		set_collision_layer_value(3, false)
		# ------------------------------------------------------

func disappear() -> void:
	visible = false
	

	if GHOST_EFFECT != null:
		var effect_instance = GHOST_EFFECT.instantiate()
		
		
		effect_instance.position = self.position
		get_parent().add_child.call_deferred(effect_instance)
	
	is_hunting = false 
	
	# --- RESET STATUS ---
	state = "Chase"
	velocity = Vector2.ZERO
	# --------------------
	
	# Matikan pendeteksi tabrakan
	if hitbox != null: hitbox.set_deferred("monitoring", false)
	if hurtbox != null: hurtbox.set_deferred("monitorable", false)
	
	# Mematikan badan fisik musuh agar tidak menghalangi jalan saat tak terlihat
	set_collision_layer_value(3, false)
	set_collision_mask_value(3, false)
	

func reappear() -> void:
	var player = get_tree().get_first_node_in_group("player")
	if player != null:
		var random_angle = randf() * PI * 2
		var random_distance = randf_range(30.0, 80.0) 
		var spawn_offset = Vector2(cos(random_angle), sin(random_angle)) * random_distance
		global_position = player.global_position + spawn_offset
		
	visible = true
	
	
	if GHOST_EFFECT != null:
		var effect_instance = GHOST_EFFECT.instantiate()
		
		
		effect_instance.position = self.position
		get_parent().add_child.call_deferred(effect_instance)
	
	if hitbox != null: hitbox.set_deferred("monitoring", true)
	if hurtbox != null: hurtbox.set_deferred("monitorable", true)
	
	set_collision_layer_value(3, true)
	set_collision_mask_value(3, true)
	
	var random_show_time = randf_range(5.0, 15.0) 
	vanish_timer.wait_time = random_show_time
	vanish_timer.start()

func _physics_process(delta: float) -> void:
	var player = get_tree().get_first_node_in_group("player")
	if player == null: return
	
	if visible == true:
		match state:
			"Chase":
				
				var direction = (player.global_position - global_position).normalized()
				velocity = direction * SPEED
				
				
				if direction != Vector2.ZERO:
					last_direction = direction
					playback.travel("Chase") 
				else:
					playback.travel("Idle")
					
				update_animation_direction(last_direction)
				
			"HitState":
				
				velocity = velocity.move_toward(Vector2.ZERO, FRICTION * delta)
				
				
				playback.travel("Idle") 
				
				
				if velocity == Vector2.ZERO:
					state = "Chase"
					
					set_collision_mask_value(3, true)
					set_collision_layer_value(3, true)
					
		
		move_and_slide()
		
	else:
		
		var distance_to_player = global_position.distance_to(player.global_position)
		
		
		if distance_to_player <= detection_range and is_hunting == false:
			is_hunting = true 
			
			
			var random_hide_time = randf_range(5.0, 20.0)
			appear_timer.wait_time = random_hide_time
			appear_timer.start()
			
			print("Hantu terpicu! Ia akan muncul secara mengagetkan dalam ", random_hide_time, " detik.")

func _on_appear_timeout() -> void:
	reappear()

func _on_vanish_timeout() -> void:
	disappear()
	
func update_animation_direction(direction: Vector2) -> void:
	# Cek agar tidak error jika AnimationTree belum terpasang
	if animation_tree == null: return
	
	# Sama seperti musuh lama, balik sumbu Y untuk Godot BlendSpace2D
	var blend = Vector2(direction.x, -direction.y)
	
	# Kirim nilainya ke dalam AnimationTree
	animation_tree.set("parameters/StateMachine/Idle/blend_position", blend)
	animation_tree.set("parameters/StateMachine/Chase/blend_position", blend)

func _on_voice_timer_timeout() -> void:
	# 1. Mainkan suaranya!
	if voice_sound != null and not voice_sound.playing:
		# Kita acak nadanya agar tawanya kadang melengking, kadang berat. Terasa lebih hidup!
		voice_sound.pitch_scale = randf_range(0.8, 1.2)
		voice_sound.play()
		
	# 2. Trik Pro: Ubah jeda weker selanjutnya secara acak (antara 4 sampai 10 detik)
	# Ini membuat musuh tertawa di saat yang tidak terduga, tidak terpola seperti robot!
	if voice_timer != null:
		voice_timer.wait_time = randf_range(4.0, 10.0)

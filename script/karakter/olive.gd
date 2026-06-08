class_name Player extends CharacterBody2D

const SPEED = 40
var input_vector := Vector2.ZERO
var last_direction := Vector2.DOWN
var current_health: int
var is_dead: bool = false 
var keys: int = 0 
var daftar_kunci: Array = []

@export var max_health: int = 100
@onready var animation_tree: AnimationTree = $AnimationTree
@onready var playback = animation_tree.get("parameters/StateMachine/playback") as AnimationNodeStateMachinePlayback
@onready var warning_label: Label = $"../HUD/WarningLabel"
@onready var health_bar_ui: ProgressBar = $"../HUD/HealthBarUI"
@onready var hitbox: Hitbox = $Hitbox 
@onready var hurtbox: Hurtbox = $Hurtbox
@onready var health_bar: ProgressBar = $ProgressBar
@onready var invincibility_timer: Timer = $InvincibilityTimer
@onready var point_label: Label = $"../HUD/PointLabel"
@onready var key_icon: TextureRect = $"../HUD/KeyIcon" 
@onready var footstep_sound: AudioStreamPlayer2D = $FootstepSound
@onready var attack_sound: AudioStreamPlayer2D = $AttackSound


func _ready() -> void:
	max_health = GameManager.player_max_health
	current_health = GameManager.player_current_health
	keys = 0
	
	if key_icon != null:
		daftar_kunci.append(key_icon)
	
	if health_bar != null:
		health_bar.max_value = max_health
		health_bar.value = current_health
	
	update_point_display() 
	update_key_display()
		
	if invincibility_timer != null:
		invincibility_timer.timeout.connect(_on_invincibility_timeout)
	
	if hurtbox != null:
		hurtbox.hurt.connect(func(enemy_hitbox: Hitbox):
			take_damage(enemy_hitbox.damage)
		)
	
	if health_bar_ui != null:
		health_bar_ui.max_value = max_health
		health_bar_ui.value = current_health

func pick_up_key() -> void:
	keys += 1 
	print("Player mendapatkan kunci! Total kunci saat ini: ", keys)
	update_key_display()

func try_open_gate(gate: Node) -> void:
	if GameManager.total_points < 0:
		show_warning("Aku harus membawa 50 bunga ajaib terlebih dahulu.")
		return 
		

	if keys >= gate.required_keys:
		keys -= gate.required_keys  
		gate.open_gate()
		update_key_display()
	else:
		var kurang = gate.required_keys - keys
		show_warning("Terkunci! Butuh " + str(kurang) + " kunci lagi.")
		
func show_warning(pesan: String) -> void:
	
	if warning_label == null: 
		print(pesan) 
		return
		
	
	warning_label.text = pesan
	warning_label.modulate.a = 1.0 
	
	
	var tween = create_tween()
	tween.tween_interval(1.5) 
	tween.tween_property(warning_label, "modulate:a", 0.0, 1.0) 

func update_key_display() -> void:
	if key_icon == null: return
	
	for icon in daftar_kunci:
		if is_instance_valid(icon):
			icon.visible = false
			
	while daftar_kunci.size() < keys:
		var ikon_baru = key_icon.duplicate()
		key_icon.get_parent().add_child(ikon_baru)
		ikon_baru.position.x = key_icon.position.x + (daftar_kunci.size() * 10)
		daftar_kunci.append(ikon_baru)
		
	for i in range(keys):
		if is_instance_valid(daftar_kunci[i]):
			daftar_kunci[i].visible = true

func add_points(amount: int) -> void:
	GameManager.total_points += amount
	update_point_display()
	print("Potong Rumput! Poin nambah: +", amount, " | Total Poin Bank: ", GameManager.total_points)

func update_point_display() -> void:
	if point_label != null:
		point_label.text = "Poin: " + str(GameManager.total_points)

func heal(amount: int) -> void:
	current_health += amount
	
	if current_health > max_health:
		current_health = max_health
		
	if health_bar != null:
		health_bar.value = current_health
		
	if health_bar_ui != null:
		health_bar_ui.value = current_health
	GameManager.player_current_health = current_health
	
	print("Nyammm! Darah terisi +", amount, " | Nyawa sekarang: ", current_health)


func take_damage(amount: int) -> void:
	if not invincibility_timer.is_stopped():
		return
		
	var point_loss = randi_range(1, 5) 
	GameManager.total_points -= point_loss
	if GameManager.total_points < 0:
		GameManager.total_points = 0 
	update_point_display()
	var final_damage = int(amount * GameManager.difficulty_multiplier)
	if final_damage < 1: 
		final_damage = 1
	
	current_health -= final_damage
	
	if health_bar_ui != null:
		health_bar_ui.value = current_health	
	
	if health_bar != null:
		health_bar.value = current_health
		
	if current_health <= 0:
		die()
	else:
		invincibility_timer.start()
		
	GameManager.player_current_health = current_health

func _on_invincibility_timeout() -> void:
	check_overlapping_enemies()

func check_overlapping_enemies() -> void:
	if hurtbox == null: return
	
	var overlapping_areas = hurtbox.get_overlapping_areas()
	for area in overlapping_areas:
		if area is Hitbox:
			take_damage(area.damage)
			break 

func die() -> void:
	if is_dead: return
	is_dead = true 
	velocity = Vector2.ZERO
	move_and_slide()
	remove_from_group("player")
	set_collision_layer_value(1, false)
	set_collision_mask_value(1, false)
	if hurtbox != null: 
		hurtbox.set_deferred("monitorable", false)
		hurtbox.set_deferred("monitoring", false)
	if footstep_sound != null: footstep_sound.stop()
	if animation_tree != null:
		animation_tree.active = false 
	$AnimationPlayer.play("death") 
	await get_tree().create_timer(3.0).timeout
	TransitionScreen.transition_to_scene("res://world/main_menu.tscn", "GAME OVER...")

func _physics_process(_delta: float) -> void:
	if is_dead == true:
		return 
	if animation_tree == null: return
	
	var state = playback.get_current_node()
	
	match state:
		"MoveState": 
			move_state(_delta)
		"AttackState": 
			attack_state(_delta)
		
func move_state(_delta : float) -> void:
	input_vector = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	
	if input_vector != Vector2.ZERO:
		last_direction = input_vector.normalized() 
		
		var direction_vector := Vector2(input_vector.x, -input_vector.y)
		update_blend_positions(direction_vector)
		
		if hitbox != null:
			hitbox.knockback_direction = last_direction
			
		if footstep_sound != null and not footstep_sound.playing:
			footstep_sound.pitch_scale = randf_range(0.9, 1.1)
			footstep_sound.play()
		
	else:
		if footstep_sound != null and footstep_sound.playing:
			footstep_sound.stop()
	
	if Input.is_action_just_pressed("attack"):
		playback.travel("AttackState")
		if footstep_sound != null: 
			footstep_sound.stop()
		if attack_sound != null:
			attack_sound.pitch_scale = randf_range(0.8, 1.2)
			attack_sound.play()
		# ------------------------------------
		
	velocity = input_vector * SPEED
	move_and_slide()

func attack_state(_delta: float) -> void:
	velocity = Vector2.ZERO 
	move_and_slide()
	
	if hitbox != null:
		hitbox.knockback_direction = last_direction
	
func update_blend_positions(direction_vector: Vector2) -> void:
	if animation_tree == null: return
	animation_tree.set("parameters/StateMachine/MoveState/WalkState/blend_position", direction_vector)
	animation_tree.set("parameters/StateMachine/MoveState/StandState/blend_position", direction_vector)
	animation_tree.set("parameters/StateMachine/AttackState/blend_position", direction_vector)

extends Marker2D

@export var enemy_scene: PackedScene 
@export var respawn_time: float = 240 

var respawn_timer: Timer

func _ready() -> void:
	
	visible = false 
	
	
	respawn_timer = Timer.new()
	respawn_timer.one_shot = true
	respawn_timer.wait_time = respawn_time
	respawn_timer.timeout.connect(spawn_enemy)
	add_child(respawn_timer)
	

	spawn_enemy()

func spawn_enemy() -> void:
	if enemy_scene != null:
		var enemy = enemy_scene.instantiate()
		
		
		enemy.position = self.position
		
	
		enemy.tree_exited.connect(_on_enemy_died)
		
	
		get_parent().add_child.call_deferred(enemy)

func _on_enemy_died() -> void:

	if is_inside_tree():
		print("Sistem Spawner: Musuh hancur! Menyiapkan respawn dalam ", respawn_time, " detik...")
		respawn_timer.start() 

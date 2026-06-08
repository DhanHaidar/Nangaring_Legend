extends CanvasLayer
@onready var layar_gelap: ColorRect = $ColorRect
func _ready() -> void:
	self.visible = true
	if layar_gelap != null:
		layar_gelap.visible = false
func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("ui_cancel"):
		toggle_pause()
func toggle_pause() -> void:
	var is_paused = not get_tree().paused
	get_tree().paused = is_paused
	if layar_gelap != null:
		layar_gelap.visible = is_paused
	
	if has_node("TombolPauseLayar"):
		$TombolPauseLayar.visible = not is_paused

func _on_continue_pressed() -> void:
	
	toggle_pause()

func _on_quit_pressed() -> void:

	get_tree().paused = false
	

	get_tree().change_scene_to_file("res://world/main_menu.tscn") 


func _on_tombol_pause_layar_pressed() -> void:
	toggle_pause()

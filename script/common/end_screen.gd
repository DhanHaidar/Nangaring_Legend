extends Control



func _ready() -> void:
	pass 


func _process(delta: float) -> void:
	pass


func _on_backmainmenu_pressed() -> void:
	TransitionScreen.transition_to_scene("res://world/main_menu.tscn", "Memuat Menu...")

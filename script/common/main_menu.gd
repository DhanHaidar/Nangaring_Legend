extends Control
@onready var score_label: Label = $ScoreLabel

func _ready() -> void:

	if GameManager.total_points > GameManager.high_score:
		GameManager.high_score = GameManager.total_points 
		

	if score_label != null:
	
		score_label.text = "Skor Terakhir: " + str(GameManager.total_points) + "\nSkor Tertinggi: " + str(GameManager.high_score)
	if $CheckButtonMusik != null:
		$CheckButtonMusik.set_pressed_no_signal(GameManager.is_music_on)
func _on_play_game_pressed() -> void:
		
	print("STATUS: Tombol Play merespons klik!") 
	
	GameManager.total_points = 0
	

	TransitionScreen.transition_to_scene("res://world/world.tscn", "Stage 1: The Beginning")


func _on_quit_pressed() -> void:
	
	get_tree().quit()


func _on_mudah_pressed() -> void:
	GameManager.difficulty_multiplier = 1 
	mulai_game()


func _on_normal_pressed() -> void:
	GameManager.difficulty_multiplier = 5 
	mulai_game()


func _on_sulit_pressed() -> void:
	GameManager.difficulty_multiplier = 10 
	mulai_game()

func mulai_game() -> void:
	GameManager.total_points = 0
	GameManager.player_current_health = 100
	GameManager.player_max_health = 100
	
	var narasi_cerita = """Stage 1: The Beginning
	
Nenek Olivia terbaring lemah oleh penyakit langka tak tersembuhkan. Didesak oleh keputusasaan dan rasa sayang yang dalam, Olivia terpaksa menempuh jalan yang sangat berbahaya.

Sebuah legenda kuno menyebutkan tentang Bunga Ajaib penawar segalanya yang mekar di kedalaman Lembah Demiti. Kini, ia harus mempertaruhkan nyawanya menantang maut dan para entitas halus penjaga lembah, demi menyelamatkan satu-satunya keluarga yang ia cintai..."""

	TransitionScreen.transition_to_scene("res://world/world.tscn", narasi_cerita, 15.0)


func _on_guide_pressed() -> void:
	get_tree().change_scene_to_file("res://world/guide.tscn")


func _on_check_button_musik_toggled(toggled_on: bool) -> void:
	GameManager.is_music_on = toggled_on
	
	var daftar_bgm = get_tree().get_nodes_in_group("bgm")
	for musik in daftar_bgm:
		if GameManager.is_music_on == true:
			musik.play() 
		else:
			musik.stop() 

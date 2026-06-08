extends CanvasLayer

@onready var color_rect: ColorRect = $ColorRect
@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var label: Label = $ColorRect/Label

func _ready() -> void:
	
	color_rect.modulate.a = 0
	color_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE 

func transition_to_scene(target_scene: String, text_to_show: String = "", waktu_tahan: float = 1.5) -> void:
	color_rect.mouse_filter = Control.MOUSE_FILTER_STOP 
	label.text = text_to_show
	
	var daftar_bgm = get_tree().get_nodes_in_group("bgm")
	for musik in daftar_bgm:
		var alat_pudar = create_tween()
		alat_pudar.set_trans(Tween.TRANS_SINE)
		alat_pudar.tween_property(musik, "volume_db", -40.0, 20) 
	
	
	animation_player.play("fade_in", -1, 0.5)
	await animation_player.animation_finished
	
	await get_tree().create_timer(waktu_tahan).timeout 
	
	get_tree().change_scene_to_file(target_scene)
	

	var daftar_bgm_baru = get_tree().get_nodes_in_group("bgm")
	for musik in daftar_bgm_baru:
		musik.volume_db = -40.0 
		var alat_muncul = create_tween()
		alat_muncul.set_trans(Tween.TRANS_SINE)
		alat_muncul.tween_property(musik, "volume_db", 1, 1)
	
	animation_player.play("fade_out", -1, 0.5)
	await animation_player.animation_finished
	
	color_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE

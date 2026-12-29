extends CanvasLayer


# Reset game, which just deletes config and loads first scene
# Audio settings
var is_fullscreen = true
signal back_button_pressed


func _ready() -> void:
	%MusicSlider.value = db_to_linear(AudioServer.get_bus_volume_db(AudioServer.get_bus_index("Music"))) * 100
	%SFXSlider.value = db_to_linear(AudioServer.get_bus_volume_db(AudioServer.get_bus_index("SFX"))) * 100
	

func button_handeler(idx : int): 
	if idx == 0: 
		back_button_pressed.emit()
	if idx == 1: 
		if is_fullscreen == true: 
			is_fullscreen = false
			#uncomment the below to make it windowed
			#DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
		elif is_fullscreen == false: 
			is_fullscreen = true
			#uncomment the below to make it fullscreen
			#DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN)
	if idx == 2: 
		self.visible = false
		GameManager.cfg.clear()
		get_tree().change_scene_to_file("res://Scenes/Splash/UIS_splash.tscn")

func set_music_vol(value: float):
	GameManager.set_volume("Music", value)
func set_sfx_vol(value:float): 
	GameManager.set_volume("SFX",value)

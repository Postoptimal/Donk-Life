extends Node

var cfg: ConfigFile = ConfigFile.new()

# Game Settings
var vol_SFX: int
var vol_music: int

# Player Stats
var energy:      float = 0
var skill_climb: float = 0
var skill_run:   float = 0
var skill_swim:  float = 0
var racism:      int
var active_control: bool = false
var wealth : int = 0

# Scene Swapping
var target_scene: String
var scene: PackedScene = preload("uid://bjw5yg0uqdqnr") #trans.tscn uid

func _ready(): 
	boot_config()

func loadscene(SceneUID: String) -> void:
	var packed_scene = load(SceneUID)
	if packed_scene:
		var loader = scene.instantiate()
		target_scene = SceneUID
		get_tree().root.add_child(loader)
	
func boot_config() -> void:
	if FileAccess.file_exists("user://player.cfg"):
		cfg.load("user://Config.cfg")
		vol_SFX = cfg.get_value("Audio","SFX",1)
		vol_music = cfg.get_value("Audio","Music",1)
		energy = cfg.get_value("Player","Energy",1)
		skill_climb = cfg.get_value("Player","Climb",1)
		skill_run = cfg.get_value("Player","Run",1)
		skill_swim = cfg.get_value("Player","Swim",1)
	else:
		cfg.set_value("Audio","SFX",50)
		cfg.set_value("Audio","Music",50)
		cfg.set_value("Player","Energy",10)
		cfg.set_value("Player","Climb",10)
		cfg.set_value("Player","Run",10)
		cfg.set_value("Player","Swim",10)
		cfg.set_value("Player","Racism",0)
		cfg.save("user://player.cfg")
		
	cfg.unreference()

func set_volume(type: String, value: float): 
	var idx = AudioServer.get_bus_index(type)
	if value <= 0.001: 
		AudioServer.set_bus_mute(idx,true)
	else: 
		AudioServer.set_bus_volume_db(idx,linear_to_db(value))
	

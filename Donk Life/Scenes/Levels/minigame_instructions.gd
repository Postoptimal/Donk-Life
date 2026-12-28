extends CanvasLayer

@onready var h_box_start: HBoxContainer = $VBoxContainer/HBoxStart
@onready var h_box_lost: HBoxContainer = $VBoxContainer/HBoxLost
var lobby = "uid://jo11i74k7bv"
@onready var current_scene = get_tree().current_scene

var minigame_start : bool = true

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	SignalBus.minigame_lost.connect(minigame_lost)
	GameManager.active_control = false
	show()
	

func minigame_lost():
	h_box_start.hide()
	h_box_lost.show()
	show()

func _on_lobby_pressed() -> void:
	GameManager.loadscene(lobby)


func _on_start_pressed() -> void:
	SignalBus.minigame_start.emit()
	GameManager.active_control = true
	hide()


func _on_restart_pressed() -> void:
	GameManager.loadscene(ResourceUID.path_to_uid(get_tree().current_scene.scene_file_path))

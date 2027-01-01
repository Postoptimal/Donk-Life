extends CanvasLayer

@onready var instructions: VBoxContainer = $InstructionsContainer
@onready var minigame_title: Label = $InstructionsContainer/Main/MarginContainer/VBoxContainer/Title
@onready var instructions_label: Label = $InstructionsContainer/Main/MarginContainer/VBoxContainer/Instructions
@onready var h_box_start: HBoxContainer = %HBoxStart
@onready var h_box_lost: HBoxContainer = %HBoxLost
@onready var statistics_container: VBoxContainer = %StatisticsContainer
@onready var coins_amount: Label = $"InstructionsContainer/Main/MarginContainer/VBoxContainer/StatisticsContainer/Coins/Coins Amount"
@onready var points_amount: Label = $"InstructionsContainer/Main/MarginContainer/VBoxContainer/StatisticsContainer/Points/Points Amount"
@onready var points_label: Label = $"Points Label"

var points := 0.0
var points_rate := 50.0
var counting : bool = true
var coins := 0

enum Minigame {SWIMMING, RUNNING, CLIMBING}
@export var minigame: Minigame

var lobby = "uid://jo11i74k7bv"
var running_scene = "uid://cuad0bw5oh3or"
var swimming_scene = "uid://d2a3np5pxolqs"
var climbing_scene = "uid://m7l6qsrj8k41"
@onready var current_scene = ResourceUID.path_to_uid(get_tree().current_scene.scene_file_path)

var minigame_start : bool = true

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	# Determine current minigame
	if current_scene == running_scene:
		minigame = Minigame.RUNNING
		minigame_title.text = "Before Bardtholomew's Great Raid"
		instructions_label.text = "The Lemmings are on their way to overthrow the king! 
		However, they forgot to take Lil' Donk along. 
		Chase after them!"
	elif current_scene == swimming_scene:
		minigame = Minigame.SWIMMING
	elif current_scene == climbing_scene:
		minigame = Minigame.CLIMBING
	else:
		push_error("Scene not found!")
		
	counting = false
	SignalBus.points_rate_increase.connect(points_rate_increase)
	SignalBus.minigame_lost.connect(minigame_lost)
	SignalBus.coin_collected.connect(coin_collected)
	GameManager.active_control = false
	instructions.show()
	points_label.hide()
	statistics_container.hide()
	

func _process(delta: float) -> void:
	points_label.text = str(int(points))
	if counting:
		points += 50 * delta

func minigame_lost():
	counting = false
	if points != 0:
		points_amount.text = str(int(points))
		coins_amount.text = str(coins)
		GameManager.wealth += coins
		var skill_increase = points/750
		print("skill increased by: "+str(skill_increase))
		match minigame:
			Minigame.RUNNING: GameManager.skill_climb += skill_increase
			Minigame.SWIMMING: GameManager.skill_swim += skill_increase
			Minigame.CLIMBING: GameManager.skill_climb += skill_increase
		points = 0
		h_box_start.hide()
		points_label.hide()
		h_box_lost.show()
		instructions.show()
		statistics_container.show()

func points_rate_increase():
	points_rate *= 1.2
func coin_collected():
	coins += 1

func _on_lobby_pressed() -> void:
	GameManager.loadscene(lobby)
func _on_start_pressed() -> void:
	counting = true
	SignalBus.minigame_start.emit()
	GameManager.active_control = true
	instructions.hide()
	points_label.show()
func _on_restart_pressed() -> void:
	GameManager.loadscene(current_scene)

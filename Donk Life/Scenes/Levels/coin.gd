extends CharacterBody2D

enum CoinMode {SWIMMING, RUNNING, CLIMBING}
@export var coin_mode: CoinMode
@onready var spawn_timer: Timer = $SpawnTimer

var move_speed = 200

var is_template : bool =true

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	SignalBus.minigame_start.connect(minigame_start)
	SignalBus.minigame_lost.connect(minigame_end)
	SignalBus.player_movement_state.connect(update_coin_mode)

func minigame_start():
	spawn_timer.start()
func minigame_end():
	spawn_timer.stop()

func _physics_process(delta: float) -> void:
	if is_template:
		return
	match coin_mode:
		CoinMode.RUNNING:
			velocity.x = -1 * move_speed
	
	move_and_slide()

func running():
	if not is_template:
		return

	var copy = duplicate(DUPLICATE_GROUPS|DUPLICATE_SCRIPTS|DUPLICATE_USE_INSTANTIATION)
	copy.is_template = false
	add_sibling(copy)
	var spawn_position = Vector2(2000, randi_range(440, 875))
	copy.global_position = spawn_position

func update_coin_mode(mode:String):
	if mode == "swimming":
		coin_mode = CoinMode.SWIMMING
	elif mode == "running":
		coin_mode = CoinMode.RUNNING
	elif mode == "climbing":
		coin_mode = CoinMode.CLIMBING

func _on_spawn_timer_timeout() -> void:
	match coin_mode:
		CoinMode.CLIMBING: pass
		CoinMode.SWIMMING: pass
		CoinMode.RUNNING: running()

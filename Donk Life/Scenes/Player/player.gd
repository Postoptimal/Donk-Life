class_name Player extends CharacterBody2D

# Nodes
#@onready var cooldown_label: Label = $"../CooldownLabel" # temporary
#@onready var player_label: Label = $"../PlayerLabel" # also temporary


@onready var player_animation: AnimationPlayer = $AnimationPlayer
@onready var animation_tree: AnimationTree = $AnimationTree
@onready var swim_sprite: AnimatedSprite2D = $Sprite/CanvasGroup/Swim
var state_machine

# Mode selection
enum PlayerMode {RACING, SWIMMING, RUNNING, CLIMBING}
@export var player_mode: PlayerMode

# Variables

@export var run_gravity: float = 2000
var run_state : int = RunState.RUN
@export var init_global_pos: Vector2 = Vector2(160, 750)
var acceleration: Vector2 = Vector2.ZERO ## Results in changes in velocity (this is changed in script depending on the situation)

# RACING Mode
@export_group("Racing")
@export var base_speed : float = 200

# SWIMMING Mode
@export_group("Swimming")
@export var SWIM_COOLDOWN: float = 0.5 ## Max detection cooldown after jumping or diving
@export var swim_gravity : float = 2000
@export var jump_strength: float = 1
@export var dive_strength: float = 1
@export var swim_speed: float = 1 # horizontal
@export_range(0.0, 1.0, 0.01) var BUOYANCY_RATIO: float = 0.5 ## Proportionality constant for buoyant force (F = -k * g)
var swim_state: int = SwimState.SURFACE ## Stores whether player is underwater, on the surface or in the sky
var swim_cooldown_timer: float = 0 ## Prevent detection for short period after jumping or diving

@export_subgroup("Checking If On Surface")
@export var surface_y: float = 750 ## What y value is considered "on the surface"
@export var surface_range_y: float = 20
enum SwimState {SKY, SURFACE, UNDERWATER}

# SWIMMING Mode ------------------------------------------------------------------------------------
## All the required code for when the player is in the mode SWIMMING.
func swim_controls() -> void:
	#cooldown_label.text = "%.2f" % swim_cooldown_timer
	update_swim_state()
	swim_horizontal_movement()
	swim_jump()
	swim_dive()
	swim_forces()
	
	#var player_label_dict = {"h": global_position.y, "v": velocity.y, "a": acceleration.y}
	#player_label.text = """Height: {h}
	#Velocity: {v}
	#Acceleration: {a}""".format(player_label_dict)
	
	# cooldown timer
	if swim_cooldown_timer > 0:
		swim_cooldown_timer -= get_physics_process_delta_time()

## Updates whether player is in SKY, SURFACE, or UNDERWATER
func update_swim_state() -> void:
	if global_position.y > surface_y + surface_range_y:
		swim_state = SwimState.UNDERWATER
	elif global_position.y < surface_y - surface_range_y:
		swim_state = SwimState.SKY
	else:
		swim_state = SwimState.SURFACE

## Swims left/right based on inputs.
func swim_horizontal_movement() ->void:
	var input_dir: Vector2 = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	velocity.x = input_dir.x * swim_speed * 1000

## Jump when the right button is pressed and the player is on the surface
func swim_jump() -> void:
	var input_jump: float = Input.is_action_just_pressed("jump")

	# Jump only if on surface
	if input_jump and swim_state == SwimState.SURFACE and swim_cooldown_timer <= 0:
		velocity.y = -1 * jump_strength * 1000
		swim_cooldown_timer = SWIM_COOLDOWN

## Dive when the right button is pressed and the player is on the surface
func swim_dive() -> void:
	var input_dive: float = Input.is_action_just_pressed("move_down")
	
	# Dive only if on surface
	if input_dive and swim_state == SwimState.SURFACE and swim_cooldown_timer <= 0:
		velocity.y = dive_strength * 1000
		swim_cooldown_timer = SWIM_COOLDOWN

## Calculate acceleration for each swim state (and set velocity to zero after cooldown finishes)
func swim_forces() -> void:
	match swim_state:
		SwimState.SKY: acceleration.y = swim_gravity
		SwimState.UNDERWATER: acceleration.y = -1 * BUOYANCY_RATIO * swim_gravity
		SwimState.SURFACE:
			# only reset speed to zero if at surface AFTER dive/jump
			# i.e. after cooldown is finished.
			if swim_cooldown_timer <= 0:
				velocity.y = 0
				global_position.y = surface_y
			acceleration.y = 0

# RUNNING Mode -------------------------------------------------------------------------------------
@export_group("Running")
@export var run_speed: float = 300
@export var run_jump_strength: float = 1250
enum RunState {RUN, JUMP}

func run_controls(delta:float):
	update_run_state()
	if not GameManager.active_control:
		return
	run_horizontal_movement(delta)
	run_jump()
	run_forces()
	
## Updates whether player is running, or in the air.
func update_run_state():
	if not is_on_floor():
		run_state = RunState.JUMP
		if player_animation.current_animation != "jump":
			state_machine.travel("jump")
			await animation_tree.animation_finished
			state_machine.travel("fall")
	else:
		run_state = RunState.RUN
		if player_animation.current_animation != "run":
			state_machine.travel("run")


## Swims left/right based on inputs.
func run_horizontal_movement(delta:float) ->void:
	var input_dir: Vector2 = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	velocity.x = input_dir.x * run_speed

## Jump when the right button is pressed and the player is on the surface
func run_jump() -> void:
	var input_jump: float = Input.is_action_just_pressed("jump")
	
	# Jump only if on surface
	if input_jump and run_state == RunState.RUN:
		velocity.y = -1 * run_jump_strength
		
func run_forces() -> void:
	match run_state:
		RunState.JUMP: acceleration.y = run_gravity
		RunState.RUN: acceleration.y = 0
	
# CLIMBING Mode
@export_group("Climbing")
@export var climb_speed: float = 10

# MAIN
func update_player_mode(mode:String):
	state_machine.start("idle")
	if mode == "racing":
		player_mode = PlayerMode.RACING
		swim_sprite.hide()
	elif mode == "swimming":
		player_mode = PlayerMode.SWIMMING
		global_position = init_global_pos
		swim_sprite.show()
	elif mode == "running":
		player_mode = PlayerMode.RUNNING
		swim_sprite.hide()
	elif mode == "climbing":
		player_mode = PlayerMode.CLIMBING
		swim_sprite.hide()
	else:
		push_error("No player mode found: "+ mode)

func _ready() -> void:
	SignalBus.player_movement_state.connect(update_player_mode)
	state_machine = animation_tree["parameters/playback"]
	swim_cooldown_timer = 0

func _process(_delta: float) -> void:
	pass

func _physics_process(delta: float) -> void:
	match player_mode:
		PlayerMode.RACING: pass
		PlayerMode.SWIMMING: swim_controls()
		PlayerMode.RUNNING: run_controls(delta)
	
	# NOTE: in each control, set acceleration.y = (desired gravity)
	if not is_on_floor():
		velocity += Vector2.DOWN * acceleration.y * delta
	move_and_slide()


func _on_hitbox_body_entered(body: Node2D) -> void:
	if body.is_in_group("note"):
		SignalBus.minigame_lost.emit()
	if body.is_in_group("coin"):
		SignalBus.coin_collected.emit()
		body.queue_free()

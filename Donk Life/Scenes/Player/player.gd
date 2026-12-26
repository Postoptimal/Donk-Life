extends CharacterBody2D

@onready var player_animation: AnimationPlayer = $AnimationPlayer
@onready var animation_tree: AnimationTree = $AnimationTree
var state_machine

# Mode selection
enum PlayerMode {RACING, SWIMMING, RUNNING, CLIMBING}
@export var player_mode: PlayerMode

# Variables
@export var gravity: float = 2000
var swim_state: int = SwimState.SURFACE
var run_state : int = RunState.RUN

# RACING Mode
@export_group("Racing")
@export var smth_cool: String = "=]" # placeholder lmao

# SWIMMING Mode ----------------------------------------------------------------------------------
@export_group("Swimming")
@export var swim_jump_strength: float = 1
@export var dive_strength: float = 1
@export var swim_speed: float = 1 # horizontal

## What y value is considered "on the surface"
@export_subgroup("On Surface?")
@export var surface_y: float = 750
@export var surface_range_y: float = 20
enum SwimState {SKY, SURFACE, UNDERWATER}

func swim_controls() -> void:
	update_swim_state()
	swim_horizontal_movement()
	swim_jump()
	swim_dive()

## Updates whether player is in SKY, SURFACE, or UNDERWATER
func update_swim_state() -> void:
	if global_position.y > surface_y + surface_range_y:
		swim_state = SwimState.UNDERWATER
	elif -1 * global_position.y > surface_y + surface_range_y:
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
	if input_jump and swim_state == SwimState.SURFACE:
		velocity.y = -1 * swim_jump_strength * 1000
		
	# Check when to stop falling ???

## Dive when the right button is pressed and the player is on the surface
func swim_dive() -> void:
	var input_dive: float = Input.is_action_just_pressed("move_down")
	
	# Dive only if on surface
	if input_dive and swim_state == SwimState.SURFACE:
		velocity.y = dive_strength * 1000
	
	# Check when to stop diving ???


# RUNNING Mode -------------------------------------------------------------------------------------
@export_group("Running")
@export var run_speed: float = 300
@export var run_jump_strength: float = 1250
enum RunState {RUN, JUMP}

func run_controls(delta:float):
	update_run_state()
	run_horizontal_movement(delta)
	run_jump()
	
## Updates whether player is running, or in the air.
func update_run_state():
	if not is_on_floor():
		run_state = RunState.JUMP
		if player_animation.current_animation != "jump":
			state_machine.travel("jump")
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
		
	
	
# CLIMBING Mode
@export_group("Climbing")
@export var climb_speed: float = 10

# MAIN

func update_player_mode(mode:String):
	if mode == "racing":
		player_mode = PlayerMode.RACING
	elif mode == "swimming":
		player_mode = PlayerMode.SWIMMING
	elif mode == "running":
		player_mode = PlayerMode.RUNNING
	elif mode == "climbing":
		player_mode = PlayerMode.CLIMBING
	else:
		push_error("No player mode found: "+ mode)

func _ready() -> void:
	SignalBus.player_movement_state.connect(update_player_mode)
	state_machine = animation_tree["parameters/playback"]

func _process(_delta: float) -> void:
	pass

func _physics_process(delta: float) -> void:
	match player_mode:
		PlayerMode.RACING: pass
		PlayerMode.SWIMMING: swim_controls()
		PlayerMode.RUNNING: run_controls(delta)
		PlayerMode.CLIMBING: pass
	if not is_on_floor():
		velocity += Vector2.DOWN * gravity * delta
	move_and_slide()


func _on_hitbox_body_entered(body: Node2D) -> void:
	if body.is_in_group("note"):
		SignalBus.minigame_lost.emit()

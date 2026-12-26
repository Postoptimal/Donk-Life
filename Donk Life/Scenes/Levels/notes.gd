extends CharacterBody2D

@onready var sprites: AnimatedSprite2D = $Sprites
var animation_player: AnimationPlayer
var bounce_strength : int = 1000
var gravity : int = 2000
var move_speed : int = 300

@export var is_template: bool = true

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if is_template:
		visible = false
		set_physics_process(false)
		SignalBus.spawn_note.connect(instantiate)
	else:
		visible = true
		set_physics_process(true)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity += Vector2.DOWN * gravity * delta
	else:
		velocity.y = -1 * bounce_strength
	velocity.x = -1 * move_speed
	rotate(-1 * 7 * delta)
	move_and_slide()
	
func instantiate(note_type:String):
	if not is_template:
		return

	var note = duplicate(DUPLICATE_GROUPS|DUPLICATE_SCRIPTS|DUPLICATE_USE_INSTANTIATION)
	note.is_template = false
	add_sibling(note)
	var copy_global_position = %"Barty's Head".global_position
	var spawn_position = Vector2(copy_global_position.x - 10, copy_global_position.y + 10)
	note.global_position = spawn_position
	#print("note spawned")
	note.sprites.play(note_type)
	if note_type == "high":
		note.bounce_strength = 1500
	elif note_type == "mid":
		note.bounce_strength = 1000
	else:
		note.bounce_strength = 0

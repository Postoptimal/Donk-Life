extends Node2D

# Nodes
@onready var player: CharacterBody2D
@onready var clouds: Array[Sprite2D] = [$Sky/Cloud1, $Sky/Cloud2, $Sky/Cloud3]
@onready var endzone: Area2D = $Endzone
@onready var endzone_collision_shape_2d: CollisionShape2D = $Endzone/CollisionShape2D
@onready var spawn_point: Marker2D = $SpawnPoint # temporary before cleaning up?
@export var obstacle_types: Array[PackedScene] = [
	preload("uid://nkc3tmqj4gck"),
	preload("uid://bo5yl1cvb31ta"),
	preload("uid://ckmdtob5gx7l0")
]

# Constants & Variables
@export var obstacle_speed: float = 500 ## How fast obstacles should travel when spawned.
@export_group("Initial Obstacle Generation")
## Average delay time when spanwing initial obstacles
@export var delay_mean: float
## Max delay time - Min delay time when spawning initial obstacles
@export var delay_range: float

# 1. Instantiate obstacles
# 2. Make obstacles move to the left at a specific speed - perhaps variable speed?
# 3. Delete obstacles in end zone
func obstacle_remove(body: Node2D) -> void:
	print(body)
	if body is not SwimObstacle: print("oops!"); return  # print only for debugging
	body.queue_free()
	print("pop!")
	# Create new obstacle
	obstacle_create()

func obstacle_create() -> void:
	# create the object itself & add to child of spawn point;
	# this allows automatic spawning at 
	# (object is randomly chosen out of three types)
	var new_obstacle: SwimObstacle = obstacle_types[randi() % len(obstacle_types)].instantiate()
	spawn_point.add_child(new_obstacle)
	
	# instantiate the properties of the object (random position)
	var random_int: int = RandomNumberGenerator.new().randi_range(0, 100)
	new_obstacle.position = Vector2(random_int, 0)
	new_obstacle.velocity = obstacle_speed
	new_obstacle.collision_layer = 1
	new_obstacle.collision_mask = 1 | 2 | 3
	
	get_tree().current_scene.add_child(new_obstacle)
	# debugging
	print("yay!")

func _ready() -> void:
	# connecting signals
	endzone.body_entered.connect(obstacle_remove)
	
	# creating obstacles (two created after a delay)
	for i in range(3):
		obstacle_create()
		await get_tree().create_timer(randf() * delay_range + delay_mean).timeout

func _process(_delta: float) -> void:
	pass

func _physics_process(_delta: float) -> void:
	pass

extends Node2D

@onready var grass: TextureRect = $Backgrounds/grass
@onready var backgrounds: Parallax2D = $Backgrounds
@onready var points_label: Label = $"Points Label"
@onready var playing_ap: AnimationPlayer = %PlayingAP
@onready var track_ap: AnimationPlayer = %TrackAP
@onready var wagon_ap: AnimationPlayer = %WagonAP
@onready var background_music: AudioStreamPlayer = $Background
@onready var high_notes: AudioStreamPlayer = $"High Notes"
@onready var mid_notes: AudioStreamPlayer = $"Mid Notes"
@onready var low_notes: AudioStreamPlayer = $"Low Notes"
@onready var player: CharacterBody2D = $Player

@export var SCROLL_SPEED := 600
var points := 0.0
var points_rate := 50.0
var counting : bool = true

var width : float
var next_background
var previous_background

func _ready() -> void:
	backgrounds.repeat_size.x = grass.size.x * backgrounds.scale.x
	SignalBus.minigame_lost.connect(minigame_lost)
	SignalBus.player_movement_state.emit("running")
	# SignalBus.spawn_note.emit("high")  # TEST NOTE
	background_music.play()
	track_ap.play("track")

func _process(delta: float) -> void:
	points_label.text = str(int(points))
	if counting:
		points += 50 * delta

func minigame_lost():
	track_ap.stop()
	print("died!")
	var tween = get_tree().create_tween()
	player.set_collision_mask_value(1, false)
	player.set_collision_layer_value(1, false)
	tween.tween_property(player, "rotation_degrees", 180, 1.0)
	tween.tween_property(player, "position:y", 1600, 0.3).set_trans(Tween.TRANS_EXPO)
	counting = false
	

func spawn_high():
	playing_ap.play("playing")
	SignalBus.spawn_note.emit("high")
	high_notes.play()
func spawn_mid():
	playing_ap.play("playing")
	SignalBus.spawn_note.emit("mid")
	mid_notes.play()
func spawn_low():
	playing_ap.play("playing")
	SignalBus.spawn_note.emit("low")
	low_notes.play()

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("interact"):
		SignalBus.spawn_note.emit("high")


func _on_notes_killbox_body_entered(body: Node2D) -> void:
	if body.is_in_group("note"):
		#print("note deleted")
		body.queue_free()


func _on_background_finished() -> void:
	background_music.pitch_scale *= 1.1
	track_ap.speed_scale *= 1.1
	points_rate *= 1.2
	background_music.play()
	track_ap.play("track")

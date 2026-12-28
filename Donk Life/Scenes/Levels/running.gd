extends Node2D

@onready var grass: TextureRect = $Backgrounds/grass
@onready var backgrounds: Parallax2D = $Backgrounds
@onready var points_label: Label = $"Points Label"
@onready var playing_ap: AnimationPlayer = %PlayingAP
@onready var track_ap: AnimationPlayer = %TrackAP
@onready var wagon_ap: AnimationPlayer = %WagonAP
@onready var background_music: AudioStreamPlayer = $Background
@onready var note_sound_player: AudioStreamPlayer = $"Note Sound"
@onready var death_sound: AudioStreamPlayer = $"Death Sound"
@onready var player: CharacterBody2D = $Player

@export var SCROLL_SPEED := 600
var points := 0.0
var points_rate := 50.0
var counting : bool = true

var width : float
var next_background
var previous_background

var note_sounds : Dictionary = {
	"high": preload("uid://dxlslmdt3iyo8"),
	"mid": preload("uid://cc2a55ehor4g6"),
	"low": preload("uid://bej7jgye8ulql"),
}

func _ready() -> void:
	counting = false
	backgrounds.repeat_size.x = grass.size.x * backgrounds.scale.x
	SignalBus.minigame_lost.connect(minigame_lost)
	SignalBus.minigame_start.connect(minigame_start)
	SignalBus.player_movement_state.emit("running")
	# SignalBus.spawn_note.emit("high")  # TEST NOTE

func _process(delta: float) -> void:
	points_label.text = str(int(points))
	if counting:
		points += 50 * delta

func minigame_start():
	counting = true
	track_ap.play("track_6")

func minigame_lost():
	track_ap.stop()
	print("died!")
	death_sound.play()
	var tween = get_tree().create_tween()
	player.set_collision_mask_value(1, false)
	player.set_collision_layer_value(1, false)
	tween.tween_property(player, "rotation_degrees", 180, 1.0)
	tween.tween_property(player, "position:y", 1600, 0.5).set_trans(Tween.TRANS_CUBIC)
	counting = false
	



func spawn_note():
	var note_type := randi_range(0, 2)
	playing_ap.play("playing")
	if note_type == 0:
		SignalBus.spawn_note.emit("high")
		note_sound_player.stream = note_sounds["high"]
		note_sound_player.play()
	elif note_type == 1:
		SignalBus.spawn_note.emit("mid")
		note_sound_player.stream = note_sounds["mid"]
		note_sound_player.play()
	else:
		SignalBus.spawn_note.emit("low")
		note_sound_player.stream = note_sounds["low"]
		note_sound_player.play()
#func spawn_mid():
#	playing_ap.play("playing")
#	SignalBus.spawn_note.emit("mid")
#	mid_notes.play()
#func spawn_low():
#	playing_ap.play("playing")
#	SignalBus.spawn_note.emit("low")
#	low_notes.play()

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("interact"):
		SignalBus.spawn_note.emit("high")


func _on_notes_killbox_body_entered(body: Node2D) -> void:
	if body.is_in_group("note"):
		#print("note deleted")
		body.queue_free()


func _on_track_ap_animation_finished(_anim_name: StringName) -> void:
	track_ap.speed_scale *= 1.1
	points_rate *= 1.2
	track_ap.play("track")

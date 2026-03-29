extends Node

signal floor_changed(floor_number: int)

var floor_number: int = 0
var run_seed: int = 0
var is_run_active: bool = false

# Ajoute tes autres salles ici au fur et à mesure
const ROOM_POOL: Array[String] = [
	"res://scenes/generated_room.tscn",
]

func start_run() -> void:
	floor_number = 0
	run_seed = randi()
	seed(run_seed)
	is_run_active = true
	next_floor()

func next_floor() -> void:
	floor_number += 1
	floor_changed.emit(floor_number)
	var next_room: String = _pick_room()
	FloorTransition.play(floor_number, next_room)

func end_run() -> void:
	is_run_active = false
	FloorTransition.play_death()

func _pick_room() -> String:
	return ROOM_POOL[randi() % ROOM_POOL.size()]

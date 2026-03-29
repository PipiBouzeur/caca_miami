extends Node2D

#  CONFIG 
const TILE_SIZE = 16

const MAP_WIDTH = 80
const MAP_HEIGHT = 80

const MIN_ROOMS = 4
const MAX_ROOMS = 8

const ROOM_MIN_SIZE = 6
const ROOM_MAX_SIZE = 12

const SOURCE_ID = 0
const FLOOR_TILE = Vector2i(0, 0)
const WALL_TILE = Vector2i(1, 0)

#  NODES 
@onready var floor_layer: TileMapLayer = $Floor
@onready var walls_layer: TileMapLayer = $Walls

#  DATA 
var rooms: Array = []

#  READY 
func _ready():
	randomize()
	generate()

#  MAIN GENERATION 
func generate():
	rooms.clear()
	floor_layer.clear()
	walls_layer.clear()

	var target_rooms = randi_range(MIN_ROOMS, MAX_ROOMS)
	var attempts = 0

	while rooms.size() < target_rooms and attempts < 100:
		attempts += 1

		var w = randi_range(ROOM_MIN_SIZE, ROOM_MAX_SIZE)
		var h = randi_range(ROOM_MIN_SIZE, ROOM_MAX_SIZE)

		var x = randi_range(1, MAP_WIDTH - w - 1)
		var y = randi_range(1, MAP_HEIGHT - h - 1)

		var new_room = Rect2i(x, y, w, h)

		var overlaps = false
		for room in rooms:
			if new_room.intersects(room.grow(2)):
				overlaps = true
				break

		if not overlaps:
			create_room(new_room)

			if rooms.size() > 0:
				connect_rooms(rooms[-1], new_room)

			rooms.append(new_room)

	create_walls()
	spawn_enemies()

#  CREATE ROOM 
func create_room(room: Rect2i):
	for x in range(room.position.x, room.end.x):
		for y in range(room.position.y, room.end.y):
			floor_layer.set_cell(Vector2i(x, y), SOURCE_ID, FLOOR_TILE, 0)

#  CONNECT ROOMS 
func connect_rooms(room_a: Rect2i, room_b: Rect2i):
	var point_a = room_a.get_center()
	var point_b = room_b.get_center()

	var x = point_a.x
	while x != point_b.x:
		floor_layer.set_cell(Vector2i(x, point_a.y), SOURCE_ID, FLOOR_TILE, 0)
		x += sign(point_b.x - x)

	var y = point_a.y
	while y != point_b.y:
		floor_layer.set_cell(Vector2i(point_b.x, y), SOURCE_ID, FLOOR_TILE, 0)
		y += sign(point_b.y - y)

#  CREATE WALLS 
func create_walls():
	for x in range(MAP_WIDTH):
		for y in range(MAP_HEIGHT):
			var pos = Vector2i(x, y)

			if floor_layer.get_cell_source_id(pos) == -1:
				for dx in range(-1, 2):
					for dy in range(-1, 2):
						if dx == 0 and dy == 0:
							continue

						var neighbor = pos + Vector2i(dx, dy)

						if floor_layer.get_cell_source_id(neighbor) != -1:
							walls_layer.set_cell(pos, SOURCE_ID, WALL_TILE, 0)
							break

#  SPAWN ENEMIES 
func spawn_enemies():
	for room in rooms:
		var count = randi_range(1, 3)

		for i in range(count):
			var x = randi_range(room.position.x + 1, room.end.x - 2)
			var y = randi_range(room.position.y + 1, room.end.y - 2)

			# DEBUG VISUEL (remplace par ton ennemi)
			var marker = ColorRect.new()
			marker.color = Color.RED
			marker.size = Vector2(8, 8)
			marker.position = Vector2(x, y) * TILE_SIZE

			add_child(marker)

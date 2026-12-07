package main

import "core:math"
import rl "vendor:raylib"

TILE_SIZE :: 32

ROOM_WIDTH :: 48
ROOM_HEIGHT :: 32

Tile :: enum {
	Floor,
	Wall,
}

Room :: struct {
	width:    int,
	height:   int,
	tiles:    [dynamic]Tile,
	spawn:    rl.Vector2,
	exit_pos: rl.Vector2,
	seed:     u32,
	fallback: bool,
}

room_init_empty :: proc() -> Room {
	room := Room {
		width  = ROOM_WIDTH,
		height = ROOM_HEIGHT,
	}

	room.tiles = make([dynamic]Tile, room.width * room.height)

	for y in 0 ..< room.height {
		for x in 0 ..< room.width {
			tile_set(&room, x, y, .Floor)

			if x == 0 || y == 0 || x == room.width - 1 || y == room.height - 1 {
				tile_set(&room, x, y, .Wall)
			}
		}
	}

	for y in 5 ..< 12 {
		for x in 10 ..< 18 {
			tile_set(&room, x, y, .Wall)
		}
	}

	room.spawn = tile_center(2, 16)
	room.exit_pos = tile_center(45, 16)

	return room
}

room_init_fixed :: proc() -> Room {
	room := room_init_empty()

	for y in 5 ..< 12 {
		for x in 10 ..< 18 {
			tile_set(&room, x, y, .Wall)
		}
	}
	return room
}

room_destroy :: proc(room: ^Room) {
	delete(room.tiles)
	room^ = Room{}
}

tile_in_bounds :: proc(room: ^Room, x: int, y: int) -> bool {
	return x >= 0 && y >= 0 && x < room.width && y < room.height
}

tile_at :: proc(room: ^Room, x: int, y: int) -> Tile {
	if !tile_in_bounds(room, x, y) {
		return .Wall
	}

	return room.tiles[y * room.width + x]
}

tile_set :: proc(room: ^Room, x: int, y: int, tile: Tile) {
	if !tile_in_bounds(room, x, y) {
		return
	}

	room.tiles[y * room.width + x] = tile
}

world_to_tile :: proc(position: rl.Vector2) -> (int, int) {
	x := int(math.floor(position.x / f32(TILE_SIZE)))
	y := int(math.floor(position.y / f32(TILE_SIZE)))

	return x, y
}

tile_center :: proc(x: int, y: int) -> rl.Vector2 {
	return rl.Vector2 {
		f32(x) * f32(TILE_SIZE) + f32(TILE_SIZE) / 2,
		f32(y) * f32(TILE_SIZE) + f32(TILE_SIZE) / 2,
	}
}

room_render :: proc(room: ^Room) {
	floor_color := rl.Color{32, 36, 44, 255}
	wall_color := rl.Color{75, 84, 100, 255}
	grid_color := rl.Color{25, 28, 35, 255}

	for y in 0 ..< room.height {
		for x in 0 ..< room.width {
			tile := tile_at(room, x, y)

			color := floor_color

			if tile == .Wall {
				color = wall_color
			}

			px := i32(x * TILE_SIZE)
			py := i32(y * TILE_SIZE)

			rl.DrawRectangle(px, py, TILE_SIZE, TILE_SIZE, color)

			rl.DrawRectangleLines(px, py, TILE_SIZE, TILE_SIZE, grid_color)
		}
	}

	rl.DrawRectangleRec(rl.Rectangle{room.spawn.x - 12, room.spawn.y - 12, 24, 24}, rl.GREEN)

	rl.DrawRectangleRec(
		rl.Rectangle{room.exit_pos.x - 12, room.exit_pos.y - 12, 24, 24},
		rl.ORANGE,
	)
}

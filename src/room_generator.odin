package main

import "core:fmt"
import rl "vendor:raylib"

CORRIDOR_MIN_Y :: 14
CORRIDOR_MAX_Y :: 18

OBSTACLE_MIN_COUNT :: 6
OBSTACLE_MAX_COUNT :: 10

OBSTACLE_MIN_WIDTH :: 2
OBSTACLE_MAX_WIDTH :: 5

OBSTACLE_MIN_HEIGHT :: 2
OBSTACLE_MAX_HEIGHT :: 4

GENERATION_MAX_ATTEMPTS :: 100

tile_is_reserved :: proc(room: ^Room, x: int, y: int) -> bool {
	if y >= CORRIDOR_MIN_Y && y <= CORRIDOR_MAX_Y {
		return true
	}

	spawn_x, spawn_y := world_to_tile(room.spawn)
	exit_x, exit_y := world_to_tile(room.exit_pos)

	if abs(x - spawn_x) <= 1 && abs(y - spawn_y) <= 1 {
		return true
	}

	if abs(x - exit_x) <= 1 && abs(y - exit_y) <= 1 {
		return true
	}

	return false
}

obstacle_can_place :: proc(room: ^Room, x: int, y: int, width: int, height: int) -> bool {
	for ty in y ..< y + height {
		for tx in x ..< x + width {
			if tile_is_reserved(room, tx, ty) {
				return false
			}

			if tile_at(room, tx, ty) != .Floor {
				return false
			}

		}
	}
	return true
}

obstacle_place :: proc(room: ^Room, x: int, y: int, width: int, height: int) {
	for ty in y ..< y + height {
		for tx in x ..< x + width {
			tile_set(room, tx, ty, .Wall)
		}
	}
}

generate_obstacles :: proc(room: ^Room, rng: ^Rng) -> bool {
	target := rng_range(rng, OBSTACLE_MIN_COUNT, OBSTACLE_MAX_COUNT)

	placed := 0
	attempts := 0

	for placed < target && attempts < GENERATION_MAX_ATTEMPTS {

		attempts += 1

		width := rng_range(rng, OBSTACLE_MIN_WIDTH, OBSTACLE_MAX_WIDTH)

		height := rng_range(rng, OBSTACLE_MIN_HEIGHT, OBSTACLE_MAX_HEIGHT)

		x := rng_range(rng, 1, room.width - width - 1)

		y := rng_range(rng, 1, room.height - height - 1)

		if !obstacle_can_place(room, x, y, width, height) {
			continue
		}

		obstacle_place(room, x, y, width, height)

		placed += 1
	}

	return placed >= OBSTACLE_MIN_COUNT
}


reachable_tiles :: proc(room: ^Room, start: rl.Vector2) -> []bool {
	tile_count := room.width * room.height

	visited := make([]bool, tile_count)

	queue := make([]int, tile_count)
	defer delete(queue)

	start_x, start_y := world_to_tile(start)

	if tile_at(room, start_x, start_y) != .Floor {
		return visited
	}

	start_index := start_y * room.width + start_x

	head := 0
	tail := 0

	queue[tail] = start_index
	tail += 1

	visited[start_index] = true

	directions := [4][2]int{{1, 0}, {-1, 0}, {0, 1}, {0, -1}}

	for head < tail {
		index := queue[head]
		head += 1

		x := index % room.width
		y := index / room.width

		for direction in directions {
			nx := x + direction[0]
			ny := y + direction[1]

			if !tile_in_bounds(room, nx, ny) {
				continue
			}

			if tile_at(room, nx, ny) != .Floor {
				continue
			}

			next_index := ny * room.width + nx

			if visited[next_index] {
				continue
			}

			visited[next_index] = true

			queue[tail] = next_index
			tail += 1
		}
	}

	return visited
}

remove_unreachable_tiles :: proc(room: ^Room) {
	visited := reachable_tiles(room, room.spawn)
	defer delete(visited)

	for i in 0 ..< len(room.tiles) {
		if room.tiles[i] == .Floor && !visited[i] {
			room.tiles[i] = .Wall
		}
	}
}

room_zone_is_clear :: proc(room: ^Room, pos: rl.Vector2) -> bool {
	x, y := world_to_tile(pos)

	for ty in y - 1 ..= y + 1 {
		for tx in x - 1 ..= x + 1 {
			if tile_at(room, tx, ty) != .Floor {
				return false
			}
		}
	}

	return true
}


room_validate :: proc(room: ^Room) -> bool {
	// Validate dimensions.
	if room.width != ROOM_WIDTH || room.height != ROOM_HEIGHT {
		return false
	}

	if len(room.tiles) != room.width * room.height {
		return false
	}

	// Validate room kind.
	if room.kind == .Boss {
		if room.has_exit || room.exit_unlocked {
			return false
		}
	} else {
		if !room.has_exit {
			return false
		}
	}

	// Top and bottom walls.
	for x in 0 ..< room.width {
		if tile_at(room, x, 0) != .Wall {
			return false
		}

		if tile_at(room, x, room.height - 1) != .Wall {
			return false
		}
	}

	for y in 0 ..< room.height {
		if tile_at(room, 0, y) != .Wall {
			return false
		}

		if tile_at(room, room.width - 1, y) != .Wall {
			return false
		}
	}

	for y in CORRIDOR_MIN_Y ..= CORRIDOR_MAX_Y {
		for x in 1 ..< room.width - 1 {
			if tile_at(room, x, y) != .Floor {
				return false
			}
		}
	}

	if !room_zone_is_clear(room, room.spawn) {
		return false
	}

	half := rl.Vector2{PLAYER_HALF_SIZE, PLAYER_HALF_SIZE}

	if aabb_hits_wall(room, entity_bounds(room.spawn, half)) {
		return false
	}

	if room.has_exit {
		if !room_zone_is_clear(room, room.exit_pos) {
			return false
		}

		if aabb_hits_wall(room, entity_bounds(room.exit_pos, half)) {
			return false
		}
	}

	visited := reachable_tiles(room, room.spawn)
	defer delete(visited)

	if room.has_exit {
		exit_x, exit_y := world_to_tile(room.exit_pos)

		if !tile_in_bounds(room, exit_x, exit_y) {
			return false
		}

		exit_index := exit_y * room.width + exit_x

		if !visited[exit_index] {
			return false
		}
	}

	for tile, i in room.tiles {
		if tile == .Floor && !visited[i] {
			return false
		}
	}

	if room.kind == .Boss {
		for y in 1 ..< room.height - 1 {
			for x in 1 ..< room.width - 1 {
				if tile_at(room, x, y) != .Floor {
					return false
				}
			}
		}
	}

	return true
}


room_fallback :: proc(seed: u32) -> Room {
	room := room_init_empty()

	room.seed = rng_init(seed).state
	room.fallback = true

	assert(room_validate(&room))

	return room
}

room_validate_or_fallback :: proc(room: ^Room) {
	if room_validate(room) {
		return
	}

	seed := room.seed

	room_destroy(room)

	room^ = room_fallback(seed)
}

generate_room :: proc(seed: u32) -> Room {
	rng := rng_init(seed)

	room := room_init_empty()
	room.seed = rng.state

	if !generate_obstacles(&room, &rng) {
		normalized_seed := room.seed

		room_destroy(&room)

		return room_fallback(normalized_seed)
	}

	remove_unreachable_tiles(&room)

	room_validate_or_fallback(&room)

	return room
}

room_debug_log :: proc(room: ^Room) {
	fmt.println("Room seed:", room.seed, "| Fallback:", room.fallback)
}

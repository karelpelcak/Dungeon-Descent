
package main

import "core:math"
import rl "vendor:raylib"

TILE_SIZE :: 32

ROOM_WIDTH :: 48
ROOM_HEIGHT :: 32

RUN_ROOM_COUNT :: 10
RUN_FLOOR_COUNT :: 3
BOSS_ROOM_INDEX :: 9

NAV_REBUILD_INTERVAL :: 0.2
NAV_MAX_HALF_SIZE :: 14.0

Navigation :: struct {
	distance:      [dynamic]int,
	queue:         [dynamic]int,
	player_tile_x: int,
	player_tile_y: int,
	rebuild_timer: f32,
	valid:         bool,
}

Tile :: enum {
	Floor,
	Wall,
}

Room_Kind :: enum {
	Normal,
	Boss,
}

Run_State :: struct {
	run_seed:    u32,
	floor_index: int,
	room_index:  int,
	room_kind:   Room_Kind,
	room_seeds:  [RUN_ROOM_COUNT]u32,
}

Room :: struct {
	width:         int,
	height:        int,
	tiles:         [dynamic]Tile,
	spawn:         rl.Vector2,
	exit_pos:      rl.Vector2,
	seed:          u32,
	fallback:      bool,
	kind:          Room_Kind,
	has_exit:      bool,
	exit_unlocked: bool,
}

floor_for_room :: proc(index: int) -> int {
	return min(index / 3, RUN_FLOOR_COUNT - 1)
}

room_kind_for_index :: proc(index: int) -> Room_Kind {
	if index == BOSS_ROOM_INDEX {
		return .Boss
	}

	return .Normal
}

run_init :: proc(seed: u32) -> Run_State {
	rng := rng_init(seed)

	run := Run_State {
		run_seed    = rng.state,
		floor_index = 0,
		room_index  = 0,
		room_kind   = .Normal,
	}

	for i in 0 ..< RUN_ROOM_COUNT {
		run.room_seeds[i] = rng_next(&rng)
	}

	return run
}

room_init_empty :: proc() -> Room {
	room := Room {
		width         = ROOM_WIDTH,
		height        = ROOM_HEIGHT,
		kind          = .Normal,
		has_exit      = true,
		exit_unlocked = true,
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

room_init_boss :: proc(seed: u32) -> Room {
	room := room_init_empty()

	rng := rng_init(seed)

	room.seed = rng.state
	room.kind = .Boss

	room.has_exit = false
	room.exit_unlocked = false
	room.exit_pos = rl.Vector2{}

	return room
}

room_destroy :: proc(room: ^Room) {
	delete(room.tiles)
	room^ = Room{}
}

tile_in_bounds :: proc(room: ^Room, x, y: int) -> bool {
	return x >= 0 && y >= 0 && x < room.width && y < room.height
}

tile_at :: proc(room: ^Room, x, y: int) -> Tile {
	if !tile_in_bounds(room, x, y) {
		return .Wall
	}

	return room.tiles[y * room.width + x]
}

tile_set :: proc(room: ^Room, x, y: int, tile: Tile) {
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

tile_center :: proc(x, y: int) -> rl.Vector2 {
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

	if room.has_exit {
		exit_color := rl.RED

		if room.exit_unlocked {
			exit_color = rl.ORANGE
		}

		rl.DrawRectangleRec(
			rl.Rectangle{room.exit_pos.x - 12, room.exit_pos.y - 12, 24, 24},
			exit_color,
		)
	}
}

navigation_init :: proc() -> Navigation {
	return Navigation{distance = make([dynamic]int), queue = make([dynamic]int)}
}

navigation_reset :: proc(nav: ^Navigation) {
	clear(&nav.distance)
	clear(&nav.queue)

	nav.valid = false
	nav.rebuild_timer = 0
	nav.player_tile_x = -1
	nav.player_tile_y = -1
}

navigation_destroy :: proc(nav: ^Navigation) {
	delete(nav.distance)
	delete(nav.queue)

	nav^ = Navigation{}
}

navigation_tile_walkable :: proc(room: ^Room, x, y: int) -> bool {
	if !tile_in_bounds(room, x, y) {
		return false
	}

	if tile_at(room, x, y) != .Floor {
		return false
	}

	pos := tile_center(x, y)

	half := rl.Vector2{NAV_MAX_HALF_SIZE, NAV_MAX_HALF_SIZE}

	return !aabb_hits_wall(room, entity_bounds(pos, half))
}


build_distance_field :: proc(room: ^Room, nav: ^Navigation, player_pos: rl.Vector2) {
	tile_count := room.width * room.height

	resize(&nav.distance, tile_count)
	clear(&nav.queue)

	// Initially all tiles are unreachable.
	for i in 0 ..< tile_count {
		nav.distance[i] = -1
	}

	start_x, start_y := world_to_tile(player_pos)

	nav.player_tile_x = start_x
	nav.player_tile_y = start_y
	nav.valid = false

	if !navigation_tile_walkable(room, start_x, start_y) {
		return
	}

	start_index := start_y * room.width + start_x

	nav.distance[start_index] = 0

	append(&nav.queue, start_index)

	head := 0

	directions := [4][2]int{{1, 0}, {-1, 0}, {0, 1}, {0, -1}}

	for head < len(nav.queue) {
		index := nav.queue[head]
		head += 1

		x := index % room.width
		y := index / room.width

		current_distance := nav.distance[index]

		for direction in directions {
			nx := x + direction[0]
			ny := y + direction[1]

			if !navigation_tile_walkable(room, nx, ny) {
				continue
			}

			next_index := ny * room.width + nx

			if nav.distance[next_index] != -1 {
				continue
			}

			nav.distance[next_index] = current_distance + 1

			append(&nav.queue, next_index)
		}
	}

	nav.valid = true
}

navigation_update :: proc(room: ^Room, nav: ^Navigation, player_pos: rl.Vector2, dt: f32) {
	nav.rebuild_timer = max(0.0, nav.rebuild_timer - dt)

	x, y := world_to_tile(player_pos)

	tile_changed := x != nav.player_tile_x || y != nav.player_tile_y

	if nav.rebuild_timer > 0 {
		return
	}

	if !nav.valid || tile_changed {
		build_distance_field(room, nav, player_pos)

		nav.rebuild_timer = NAV_REBUILD_INTERVAL
	}
}

choose_neighbor :: proc(room: ^Room, nav: ^Navigation, pos: rl.Vector2) -> (rl.Vector2, bool) {
	if !nav.valid {
		return rl.Vector2{}, false
	}

	x, y := world_to_tile(pos)

	if !tile_in_bounds(room, x, y) {
		return rl.Vector2{}, false
	}

	index := y * room.width + x

	current_distance := nav.distance[index]

	if current_distance <= 0 {
		return rl.Vector2{}, false
	}

	best_distance := current_distance

	best_pos := rl.Vector2{}
	found := false

	directions := [4][2]int{{1, 0}, {-1, 0}, {0, 1}, {0, -1}}

	for direction in directions {
		nx := x + direction[0]
		ny := y + direction[1]

		if !tile_in_bounds(room, nx, ny) {
			continue
		}

		next_index := ny * room.width + nx
		distance := nav.distance[next_index]

		if distance < 0 {
			continue
		}

		if distance < best_distance {
			best_distance = distance
			best_pos = tile_center(nx, ny)
			found = true
		}
	}

	return best_pos, found
}

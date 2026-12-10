package main

import rl "vendor:raylib"

ENEMY_MIN_COUNT :: 2
ENEMY_MAX_COUNT :: 3

ENEMY_MIN_PLAYER_DISTANCE :: 160.0
ENEMY_MIN_SPAWN_DISTANCE :: 48.0

ENEMY_MAX_SPAWN_ATTEMPTS :: 64

ENEMY_SPAWN_SEED_SALT :: u32(0x9E3779B9)

ENEMY_STOP_DISTANCE :: 30.0

ENEMY_BLOCKED_TIME :: 0.3

ENEMY_WAYPOINT_REACHED :: 1.0

ENEMY_SEPARATION_RADIUS :: 40.0
ENEMY_SEPARATION_STRENGTH :: 0.35

ENEMY_PATH_CHECK_STEP :: 8.0

Enemy_Kind :: enum {
	Slime,
	Skeleton,
	Brute,
}

Enemy :: struct {
	id:           int,
	kind:         Enemy_Kind,
	pos:          rl.Vector2,
	half_size:    rl.Vector2,
	hp:           int,
	max_hp:       int,
	speed:        f32,
	damage:       int,
	alive:        bool,
	blocked_time: f32,
	waypoint:     rl.Vector2,
	has_waypoint: bool,
	facing:       rl.Vector2,
}

Enemy_Config :: struct {
	max_hp:    int,
	speed:     f32,
	damage:    int,
	half_size: rl.Vector2,
}

enemy_get_config :: proc(kind: Enemy_Kind) -> Enemy_Config {
	switch kind {
	case .Slime:
		return Enemy_Config{max_hp = 30, speed = 90.0, damage = 10, half_size = {12, 12}}

	case .Skeleton:
		return Enemy_Config{max_hp = 50, speed = 120.0, damage = 15, half_size = {11, 11}}

	case .Brute:
		return Enemy_Config{max_hp = 100, speed = 65.0, damage = 25, half_size = {14, 14}}
	}

	return Enemy_Config{}
}

enemy_make :: proc(kind: Enemy_Kind, pos: rl.Vector2, id: int) -> Enemy {
	config := enemy_get_config(kind)

	return Enemy {
		id = id,
		kind = kind,
		pos = pos,
		half_size = config.half_size,
		hp = config.max_hp,
		max_hp = config.max_hp,
		speed = config.speed,
		damage = config.damage,
		alive = true,
		blocked_time = 0,
		has_waypoint = false,
		facing = {0, 1},
	}
}

enemy_bounds :: proc(enemy: ^Enemy) -> rl.Rectangle {
	return entity_bounds(enemy.pos, enemy.half_size)
}

enemy_spawn_is_valid :: proc(
	room: ^Room,
	enemies: []Enemy,
	pos: rl.Vector2,
	half_size: rl.Vector2,
	player_pos: rl.Vector2,
) -> bool {
	x, y := world_to_tile(pos)

	if tile_at(room, x, y) != .Floor {
		return false
	}

	bounds := entity_bounds(pos, half_size)

	if aabb_hits_wall(room, bounds) {
		return false
	}

	if rl.Vector2Distance(pos, player_pos) < ENEMY_MIN_PLAYER_DISTANCE {
		return false
	}

	if rl.Vector2Distance(pos, room.spawn) < ENEMY_MIN_PLAYER_DISTANCE {
		return false
	}

	for enemy in enemies {
		if rl.Vector2Distance(pos, enemy.pos) < ENEMY_MIN_SPAWN_DISTANCE {
			return false
		}
	}

	return true
}

enemy_find_spawn :: proc(
	room: ^Room,
	enemies: []Enemy,
	candidates: []rl.Vector2,
	player_pos: rl.Vector2,
	half_size: rl.Vector2,
	rng: ^Rng,
	max_attempts: int = ENEMY_MAX_SPAWN_ATTEMPTS,
) -> (
	rl.Vector2,
	bool,
) {
	if len(candidates) == 0 {
		return rl.Vector2{}, false
	}

	for attempt in 0 ..< max_attempts {
		index := rng_range(rng, 0, len(candidates) - 1)

		pos := candidates[index]

		if enemy_spawn_is_valid(room, enemies, pos, half_size, player_pos) {
			return pos, true
		}
	}

	for pos in candidates {
		if enemy_spawn_is_valid(room, enemies, pos, half_size, player_pos) {
			return pos, true
		}
	}

	return rl.Vector2{}, false
}

enemy_clear :: proc(enemies: ^[dynamic]Enemy) {
	clear(enemies)
}


spawn_room_enemies :: proc(g: ^Game, max_attempts: int = ENEMY_MAX_SPAWN_ATTEMPTS) {
	enemy_clear(&g.enemies)

	if g.room.kind == .Boss {
		return
	}

	spawn_seed := g.room.seed ~ ENEMY_SPAWN_SEED_SALT

	rng := rng_init(spawn_seed)

	target_count := rng_range(&rng, ENEMY_MIN_COUNT, ENEMY_MAX_COUNT)

	visited := reachable_tiles(&g.room, g.room.spawn)

	defer delete(visited)

	candidates := make([dynamic]rl.Vector2)
	defer delete(candidates)

	// Candidate must support the largest enemy.
	max_half := rl.Vector2{NAV_MAX_HALF_SIZE, NAV_MAX_HALF_SIZE}

	for y in 0 ..< g.room.height {
		for x in 0 ..< g.room.width {
			index := y * g.room.width + x

			if !visited[index] {
				continue
			}

			if tile_at(&g.room, x, y) != .Floor {
				continue
			}

			pos := tile_center(x, y)

			if !enemy_spawn_is_valid(&g.room, g.enemies[:], pos, max_half, g.player.pos) {
				continue
			}

			append(&candidates, pos)
		}
	}

	for i in 0 ..< target_count {
		kind := enemy_kind_for_spawn(&g.run, i, &rng)

		config := enemy_get_config(kind)

		pos, found := enemy_find_spawn(
			&g.room,
			g.enemies[:],
			candidates[:],
			g.player.pos,
			config.half_size,
			&rng,
			max_attempts,
		)

		if !found {
			break
		}

		enemy := enemy_make(kind, pos, g.next_enemy_id)

		append(&g.enemies, enemy)

		g.next_enemy_id += 1
	}
}


enemy_render :: proc(enemy: ^Enemy, debug: bool) {
	if !enemy.alive {
		return
	}

	bounds := enemy_bounds(enemy)

	color := enemy_color(enemy.kind)

	rl.DrawRectangleRec(bounds, color)

	// Type-specific visual details.
	switch enemy.kind {
	case .Slime:
		rl.DrawRectangle(i32(enemy.pos.x - 6), i32(enemy.pos.y - 4), 3, 3, rl.DARKGREEN)

		rl.DrawRectangle(i32(enemy.pos.x + 3), i32(enemy.pos.y - 4), 3, 3, rl.DARKGREEN)

	case .Skeleton:
		rl.DrawRectangle(i32(enemy.pos.x - 7), i32(enemy.pos.y - 5), 5, 5, rl.BLACK)

		rl.DrawRectangle(i32(enemy.pos.x + 2), i32(enemy.pos.y - 5), 5, 5, rl.BLACK)

	case .Brute:
		rl.DrawRectangle(
			i32(bounds.x + 2),
			i32(bounds.y + 3),
			i32(bounds.width - 4),
			5,
			rl.DARKBROWN,
		)
	}

	if debug {
		rl.DrawRectangleLinesEx(bounds, 1, rl.YELLOW)

		rl.DrawCircleV(enemy.pos, 2, rl.WHITE)

		// Movement direction.
		line_end := enemy.pos + enemy.facing * 20

		rl.DrawLineV(enemy.pos, line_end, rl.RED)

		// Navigation waypoint.
		if enemy.has_waypoint {
			rl.DrawLineV(enemy.pos, enemy.waypoint, rl.SKYBLUE)

			rl.DrawCircleV(enemy.waypoint, 3, rl.SKYBLUE)
		}

		rl.DrawText(
			rl.TextFormat("ID: %d", i32(enemy.id)),
			i32(bounds.x),
			i32(bounds.y) - 14,
			10,
			rl.WHITE,
		)

		if enemy.blocked_time >= ENEMY_BLOCKED_TIME {
			rl.DrawText("BLOCKED", i32(bounds.x), i32(bounds.y) - 26, 10, rl.RED)
		}
	}
}


enemy_kind_for_spawn :: proc(run: ^Run_State, spawn_index: int, rng: ^Rng) -> Enemy_Kind {
	// Guaranteed enemy types.
	if spawn_index == 0 {
		switch run.room_index {
		case 0:
			return .Slime

		case 3:
			return .Skeleton

		case 6:
			return .Brute
		}
	}

	// Random selection from unlocked types.
	switch run.floor_index {
	case 0:
		return .Slime

	case 1:
		if rng_range(rng, 0, 1) == 0 {
			return .Slime
		}

		return .Skeleton

	case 2:
		roll := rng_range(rng, 0, 2)

		switch roll {
		case 0:
			return .Slime

		case 1:
			return .Skeleton

		case 2:
			return .Brute
		}
	}

	return .Slime
}

enemy_has_clear_path :: proc(
	room: ^Room,
	from_pos: rl.Vector2,
	to_pos: rl.Vector2,
	half_size: rl.Vector2,
) -> bool {
	distance := rl.Vector2Distance(from_pos, to_pos)

	if distance <= 0.001 {
		return true
	}

	direction := rl.Vector2Normalize(to_pos - from_pos)

	// Check only the path needed to approach
	// the player within stopping distance.
	path_length := max(0.0, distance - ENEMY_STOP_DISTANCE)

	travelled: f32 = 0

	for travelled < path_length {
		travelled = min(travelled + ENEMY_PATH_CHECK_STEP, path_length)

		pos := from_pos + direction * travelled

		if aabb_hits_wall(room, entity_bounds(pos, half_size)) {
			return false
		}
	}

	return true
}

separation_vector :: proc(enemies: []Enemy, index: int) -> rl.Vector2 {
	enemy := enemies[index]

	result := rl.Vector2{}

	for other, i in enemies {
		if i == index || !other.alive {
			continue
		}

		difference := enemy.pos - other.pos

		distance := rl.Vector2Length(difference)

		if distance >= ENEMY_SEPARATION_RADIUS {
			continue
		}

		direction := rl.Vector2{}

		if distance <= 0.001 {
			// Deterministic separation for
			// identical positions.
			if enemy.id < other.id {
				direction = {-1, 0}
			} else {
				direction = {1, 0}
			}
		} else {
			direction = difference * (1.0 / distance)
		}

		weight := 1.0 - distance / ENEMY_SEPARATION_RADIUS

		result = result + direction * weight
	}

	length := rl.Vector2Length(result)

	if length > 1.0 {
		result = result * (1.0 / length)
	}

	return result
}

enemy_choose_waypoint :: proc(enemy: ^Enemy, room: ^Room, nav: ^Navigation) {
	x, y := world_to_tile(enemy.pos)

	center := tile_center(x, y)

	// Center inside the current tile before
	// moving to the next tile.
	if rl.Vector2Distance(enemy.pos, center) > ENEMY_WAYPOINT_REACHED {
		enemy.waypoint = center
		enemy.has_waypoint = true

		return
	}

	waypoint, found := choose_neighbor(room, nav, enemy.pos)

	enemy.waypoint = waypoint
	enemy.has_waypoint = found
}


enemy_update :: proc(
	enemy: ^Enemy,
	room: ^Room,
	nav: ^Navigation,
	player_pos: rl.Vector2,
	separation: rl.Vector2,
	dt: f32,
) {
	if !enemy.alive || dt <= 0 {
		return
	}

	to_player := player_pos - enemy.pos

	player_distance := rl.Vector2Length(to_player)

	// Stop near the player.
	if player_distance <= ENEMY_STOP_DISTANCE {
		enemy.blocked_time = 0
		enemy.has_waypoint = false

		return
	}

	// Check direct path.
	clear_path := enemy_has_clear_path(room, enemy.pos, player_pos, enemy.half_size)

	// Return to direct chase when possible.
	if clear_path && enemy.blocked_time < ENEMY_BLOCKED_TIME {
		enemy.has_waypoint = false
	}

	// Select navigation target when needed.
	if !clear_path || enemy.blocked_time >= ENEMY_BLOCKED_TIME {
		if !enemy.has_waypoint {
			enemy_choose_waypoint(enemy, room, nav)
		}
	}

	// Finish current waypoint.
	if enemy.has_waypoint {
		waypoint_distance := rl.Vector2Distance(enemy.pos, enemy.waypoint)

		if waypoint_distance <= ENEMY_WAYPOINT_REACHED {
			enemy.has_waypoint = false

			if !clear_path {
				enemy_choose_waypoint(enemy, room, nav)
			}
		}
	}

	// Choose movement target.
	target := player_pos

	if enemy.has_waypoint {
		target = enemy.waypoint
	}

	to_target := target - enemy.pos

	target_distance := rl.Vector2Length(to_target)

	if target_distance <= 0.001 {
		return
	}

	direction := to_target * (1.0 / target_distance)

	// Separation is disabled during navigation
	// or when the enemy is stuck.
	if !enemy.has_waypoint && enemy.blocked_time < ENEMY_BLOCKED_TIME {
		direction = direction + separation * ENEMY_SEPARATION_STRENGTH

		length := rl.Vector2Length(direction)

		if length > 0.001 {
			direction = direction * (1.0 / length)
		}
	}

	move_distance := enemy.speed * dt

	if enemy.has_waypoint {
		// Do not overshoot the waypoint.
		move_distance = min(move_distance, target_distance)
	} else {
		// Do not overshoot stopping distance.
		move_distance = min(move_distance, player_distance - ENEMY_STOP_DISTANCE)
	}

	if move_distance <= 0.001 {
		return
	}

	delta := direction * move_distance

	old_pos := enemy.pos

	// Use the shared collision system.
	enemy.pos = move_with_collision(room, enemy.pos, enemy.half_size, delta)

	actual_move := enemy.pos - old_pos

	actual_distance := rl.Vector2Length(actual_move)

	// Detect insufficient movement.
	if actual_distance < move_distance * 0.25 {
		enemy.blocked_time += dt
	} else {
		enemy.blocked_time = 0
	}

	// Discard an unreachable waypoint.
	if enemy.blocked_time >= ENEMY_BLOCKED_TIME {
		enemy.has_waypoint = false
	}

	// Store actual movement direction for debug.
	if actual_distance > 0.001 {
		enemy.facing = actual_move * (1.0 / actual_distance)
	}
}

enemy_update_all :: proc(g: ^Game, dt: f32) {
	if len(g.enemies) == 0 {
		return
	}

	navigation_update(&g.room, &g.navigation, g.player.pos, dt)

	for i in 0 ..< len(g.enemies) {
		if !g.enemies[i].alive {
			continue
		}

		separation := separation_vector(g.enemies[:], i)

		enemy_update(&g.enemies[i], &g.room, &g.navigation, g.player.pos, separation, dt)
	}
}

enemy_color :: proc(kind: Enemy_Kind) -> rl.Color {
	switch kind {
	case .Slime:
		return rl.GREEN

	case .Skeleton:
		return rl.LIGHTGRAY

	case .Brute:
		return rl.BROWN
	}

	return rl.WHITE
}


package main

import "core:math"
import rl "vendor:raylib"

COLLISION_EPSILON :: 0.0001
COLLISION_MAX_STEP :: 8.0

entity_bounds :: proc(pos, half: rl.Vector2) -> rl.Rectangle {
	return rl.Rectangle {
		x = pos.x - half.x,
		y = pos.y - half.y,
		width = half.x * 2,
		height = half.y * 2,
	}
}

aabb_tile_range :: proc(bounds: rl.Rectangle) -> (int, int, int, int) {
	min_x, min_y := world_to_tile(rl.Vector2{bounds.x, bounds.y})

	max_x, max_y := world_to_tile(
		rl.Vector2 {
			bounds.x + bounds.width - COLLISION_EPSILON,
			bounds.y + bounds.height - COLLISION_EPSILON,
		},
	)

	return min_x, min_y, max_x, max_y
}

aabb_hits_wall :: proc(room: ^Room, bounds: rl.Rectangle) -> bool {
	min_x, min_y, max_x, max_y := aabb_tile_range(bounds)

	for y in min_y ..= max_y {
		for x in min_x ..= max_x {
			if tile_at(room, x, y) == .Wall {
				return true
			}
		}
	}

	return false
}

move_with_collision :: proc(room: ^Room, pos, half, delta: rl.Vector2) -> rl.Vector2 {
	result := pos

	max_delta := max(abs(delta.x), abs(delta.y))

	steps := max(1, int(math.ceil(max_delta / COLLISION_MAX_STEP)))

	step := rl.Vector2{delta.x / f32(steps), delta.y / f32(steps)}

	for i in 0 ..< steps {
		candidate_x := rl.Vector2{result.x + step.x, result.y}

		if !aabb_hits_wall(room, entity_bounds(candidate_x, half)) {
			result.x = candidate_x.x
		}

		candidate_y := rl.Vector2{result.x, result.y + step.y}

		if !aabb_hits_wall(room, entity_bounds(candidate_y, half)) {
			result.y = candidate_y.y
		}
	}

	return result
}

collision_debug_draw :: proc(room: ^Room, bounds: rl.Rectangle) {
	min_x, min_y, max_x, max_y := aabb_tile_range(bounds)

	for y in min_y ..= max_y {
		for x in min_x ..= max_x {
			if tile_at(room, x, y) == .Wall {
				tile_bounds := rl.Rectangle {
					x      = f32(x * TILE_SIZE),
					y      = f32(y * TILE_SIZE),
					width  = TILE_SIZE,
					height = TILE_SIZE,
				}

				rl.DrawRectangleRec(tile_bounds, rl.Fade(rl.RED, 0.3))

				rl.DrawRectangleLinesEx(tile_bounds, 2, rl.RED)
			}
		}
	}

	color := rl.GREEN

	if aabb_hits_wall(room, bounds) {
		color = rl.RED
	}

	rl.DrawRectangleLinesEx(bounds, 1, color)
}

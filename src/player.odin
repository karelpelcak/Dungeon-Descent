package main

import rl "vendor:raylib"

PLAYER_SIZE :: 24
PLAYER_HALF_SIZE :: 11.0

Player :: struct {
	pos:    rl.Vector2,
	facing: rl.Vector2,
	speed:  f32,
}

player_init :: proc(spawn: rl.Vector2) -> Player {
	return Player{pos = spawn, facing = {0, -1}, speed = 220.0}
}

player_update :: proc(p: ^Player, room: ^Room, input: Input_State, dt: f32) {
	direction := input.move

	if rl.Vector2Length(direction) > 0 {
		direction = rl.Vector2Normalize(direction)

		p.facing = direction

		delta := rl.Vector2{direction.x * p.speed * dt, direction.y * p.speed * dt}

		half := rl.Vector2{PLAYER_HALF_SIZE, PLAYER_HALF_SIZE}

		p.pos = move_with_collision(room, p.pos, half, delta)
	}
}

player_bounds :: proc(p: ^Player) -> rl.Rectangle {
	return entity_bounds(p.pos, rl.Vector2{PLAYER_HALF_SIZE, PLAYER_HALF_SIZE})
}

player_render :: proc(p: ^Player, debug: bool) {
	bounds := player_bounds(p)

	rl.DrawRectangleRec(bounds, rl.BLUE)

	line_start := p.pos
	line_end := rl.Vector2{p.pos.x + p.facing.x * 18, p.pos.y + p.facing.y * 18}

	rl.DrawLineV(line_start, line_end, rl.RED)

	if debug {
		rl.DrawCircleV(p.pos, 3, rl.GREEN)

		rl.DrawRectangleLinesEx(bounds, 1, rl.GREEN)
	}
}

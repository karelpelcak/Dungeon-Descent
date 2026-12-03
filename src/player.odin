package main

import rl "vendor:raylib"

Player :: struct {
	pos:    rl.Vector2,
	facing: rl.Vector2,
	speed:  f32,
}

player_init :: proc() -> Player {
	return Player{pos = {640, 320}, facing = {0, -1}, speed = 220.0}
}

player_update :: proc(p: ^Player, input: Input_State, dt: f32) {
	direction := input.move

	if rl.Vector2Length(direction) > 0 {
		direction = rl.Vector2Normalize(direction)

		p.facing = direction

		p.pos.x += direction.x * p.speed * dt
		p.pos.y += direction.y * p.speed * dt
	}
}

PLAYER_SIZE :: 24

player_bounds :: proc(p: ^Player) -> rl.Rectangle {
	half := f32(PLAYER_SIZE) / 2

	return rl.Rectangle {
		x = p.pos.x - half,
		y = p.pos.y - half,
		width = PLAYER_SIZE,
		height = PLAYER_SIZE,
	}
}

player_render :: proc(p: ^Player, debug: bool) {
	bounds := player_bounds(p)

	// Hráč
	rl.DrawRectangleRec(bounds, rl.BLUE)

	// Směr pohledu
	line_start := p.pos
	line_end := rl.Vector2{p.pos.x + p.facing.x * 18, p.pos.y + p.facing.y * 18}

	rl.DrawLineV(line_start, line_end, rl.RED)

	if debug {
		// Střed hráče
		rl.DrawCircleV(p.pos, 3, rl.GREEN)

		// Hitbox
		rl.DrawRectangleLinesEx(bounds, 1, rl.GREEN)
	}
}

player_clamp :: proc(p: ^Player, screen_width, screen_height: f32) {
	half := f32(PLAYER_SIZE) / 2

	p.pos.x = max(half, min(p.pos.x, screen_width - half))
	p.pos.y = max(half, min(p.pos.y, screen_height - half))
}

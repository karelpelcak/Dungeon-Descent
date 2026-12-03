package main

import rl "vendor:raylib"

Game_Mode :: enum {
	Playing,
	Paused,
}

Game :: struct {
	mode:          Game_Mode,
	debug_enabled: bool,
	raw_dt:        f32,
	sim_dt:        f32,
	sim_time:      f64,
	player:        Player,
}

MAX_DELTA_TIME :: 0.05
TEST_SPEED :: 100.0
TEST_DISTANCE :: 1000.0

game_init :: proc(g: ^Game) {
	g^ = Game {
		mode          = .Playing,
		debug_enabled = true,
		player        = player_init(),
	}
}

game_update :: proc(g: ^Game, input: Input_State, dt: f32) {
	g.raw_dt = dt
	g.sim_dt = clamp(dt, 0.0, MAX_DELTA_TIME)

	if input.debug_pressed {
		g.debug_enabled = !g.debug_enabled
	}

	if g.mode != .Playing {
		return
	}

	g.sim_time += f64(g.sim_dt)

	player_update(&g.player, input, dt)

	// DELETE
	player_clamp(&g.player, 1280, 720)
}

game_render :: proc(g: ^Game) {
	rl.BeginDrawing()
	defer rl.EndDrawing()

	rl.ClearBackground(rl.BLACK)

	if g.debug_enabled {game_render_debug(g)}

	player_render(&g.player, g.debug_enabled)
}

game_render_debug :: proc(g: ^Game) {
	rl.DrawRectangle(10, 10, 340, 175, rl.DARKGRAY)

	rl.DrawFPS(20, 20)

	rl.DrawText(rl.TextFormat("Raw DT: %.6f s", f64(g.raw_dt)), 20, 50, 20, rl.WHITE)

	rl.DrawText(rl.TextFormat("Sim DT: %.6f s", f64(g.sim_dt)), 20, 75, 20, rl.WHITE)

	rl.DrawText(rl.TextFormat("Sim Time: %.3f s", g.sim_time), 20, 100, 20, rl.WHITE)

	rl.DrawText("F3 - Toggle debug", 20, 150, 20, rl.LIGHTGRAY)
}

game_shutdown :: proc(g: ^Game) {
	g^ = Game{}
}

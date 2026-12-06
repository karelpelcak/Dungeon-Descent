package main

import "core:fmt"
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
	camera:        rl.Camera2D,
	room:          Room,
}

MAX_DELTA_TIME :: 0.05
TEST_SPEED :: 100.0
TEST_DISTANCE :: 1000.0

WORLD_WIDTH :: 1536
WORLD_HEIGHT :: 1024

game_init :: proc(g: ^Game) {
	g^ = Game {
		mode          = .Playing,
		debug_enabled = true,
	}
	g.room = room_init_fixed()
	g.player = player_init(g.room.spawn)
	g.camera = camera_init(g.player.pos)

	fmt.println("Len: {}", len(g.room.tiles))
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

	player_update(&g.player, &g.room, input, g.sim_dt)
	camera_update(&g.camera, g.player.pos, {WORLD_WIDTH, WORLD_HEIGHT})
}

game_render :: proc(g: ^Game) {
	mouse_screen := rl.GetMousePosition()
	aim_world := screen_to_world(g.camera, mouse_screen)

	rl.BeginDrawing()
	defer rl.EndDrawing()

	rl.ClearBackground(rl.BLACK)

	if g.debug_enabled {game_render_debug(g)}

	rl.BeginMode2D(g.camera)

	room_render(&g.room)
	player_render(&g.player, g.debug_enabled)

	// for x := 0; x <= WORLD_WIDTH; x += 64 {
	// 	rl.DrawLine(i32(x), 0, i32(x), WORLD_HEIGHT, rl.LIGHTGRAY)
	// }

	// for y := 0; y <= WORLD_HEIGHT; y += 64 {
	// 	rl.DrawLine(0, i32(y), WORLD_WIDTH, i32(y), rl.LIGHTGRAY)
	// }

	// rl.DrawCircleV(aim_world, 5, rl.RED)

	rl.EndMode2D()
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
	room_destroy(&g.room)
	g^ = Game{}
}

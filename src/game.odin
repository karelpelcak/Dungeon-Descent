
package main

import "core:fmt"
import rl "vendor:raylib"

Game_Mode :: enum {
	Playing,
	Paused,
}

Game :: struct {
	mode:                      Game_Mode,
	debug_enabled:             bool,
	raw_dt:                    f32,
	sim_dt:                    f32,
	sim_time:                  f64,
	player:                    Player,
	camera:                    rl.Camera2D,
	room:                      Room,
	run:                       Run_State,
	room_transition_requested: bool,
	enemies:                   [dynamic]Enemy,
	next_enemy_id:             int,
	navigation:                Navigation,
}

MAX_DELTA_TIME :: 0.05

TEST_SPEED :: 100.0
TEST_DISTANCE :: 1000.0

WORLD_WIDTH :: 1536
WORLD_HEIGHT :: 1024

EXIT_USE_DISTANCE :: 48.0

game_init :: proc(g: ^Game) {
	seed := u32(rl.GetRandomValue(1, 2147483647))

	game_init_seed(g, seed)
}

game_init_seed :: proc(g: ^Game, seed: u32) {
	g^ = Game {
		mode          = .Playing,
		debug_enabled = true,
	}

	g.run = run_init(seed)

	g.player = player_init(rl.Vector2{})

	g.enemies = make([dynamic]Enemy)
	g.next_enemy_id = 1

	g.navigation = navigation_init()

	enter_room(g, 0)

	fmt.println("Run seed:", g.run.run_seed)
}

enter_room :: proc(g: ^Game, index: int) {
	assert(index >= 0 && index < RUN_ROOM_COUNT)

	enemy_clear(&g.enemies)
	navigation_reset(&g.navigation)

	room_destroy(&g.room)

	g.run.room_index = index
	g.run.floor_index = floor_for_room(index)
	g.run.room_kind = room_kind_for_index(index)

	g.room_transition_requested = false

	seed := g.run.room_seeds[index]

	if g.run.room_kind == .Boss {
		g.room = room_init_boss(seed)
	} else {
		g.room = generate_room(seed)
	}

	g.player.pos = g.room.spawn

	g.camera = camera_init(g.player.pos)

	assert(room_validate(&g.room))

	assert(!aabb_hits_wall(&g.room, player_bounds(&g.player)))

	spawn_room_enemies(g)

	if len(g.enemies) > 0 {
		build_distance_field(&g.room, &g.navigation, g.player.pos)

		g.navigation.rebuild_timer = NAV_REBUILD_INTERVAL
	}

	fmt.printf(
		"Floor: %d/3 | Room: %d/10 | Seed: %d | Enemies: %d\n",
		g.run.floor_index + 1,
		g.run.room_index + 1,
		g.room.seed,
		len(g.enemies),
	)
}


try_use_exit :: proc(g: ^Game, pressed: bool) -> bool {
	if !pressed {
		return false
	}

	if g.mode != .Playing {
		return false
	}

	if g.room_transition_requested {
		return false
	}

	if g.run.room_index >= BOSS_ROOM_INDEX {
		return false
	}

	if !g.room.has_exit {
		return false
	}

	if !g.room.exit_unlocked {
		return false
	}

	distance := rl.Vector2Distance(g.player.pos, g.room.exit_pos)

	if distance > EXIT_USE_DISTANCE {
		return false
	}

	g.room_transition_requested = true

	return true
}

advance_room :: proc(g: ^Game) {
	if !g.room_transition_requested {
		return
	}

	g.room_transition_requested = false

	if g.run.room_index >= BOSS_ROOM_INDEX {
		return
	}

	next_index := g.run.room_index + 1

	enter_room(g, next_index)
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

	enemy_update_all(g, g.sim_dt)

	camera_update(&g.camera, g.player.pos, {WORLD_WIDTH, WORLD_HEIGHT})

	try_use_exit(g, input.interact_pressed)

	advance_room(g)
}

game_render :: proc(g: ^Game) {
	rl.BeginDrawing()
	defer rl.EndDrawing()

	rl.ClearBackground(rl.BLACK)

	rl.BeginMode2D(g.camera)

	room_render(&g.room)

	if g.debug_enabled && rl.IsKeyDown(.B) {
		navigation_debug_render(&g.room, &g.navigation)
	}

	for i in 0 ..< len(g.enemies) {
		enemy_render(&g.enemies[i], g.debug_enabled)
	}

	player_render(&g.player, g.debug_enabled)

	if g.debug_enabled && g.room.has_exit {
		rl.DrawCircleLines(
			i32(g.room.exit_pos.x),
			i32(g.room.exit_pos.y),
			EXIT_USE_DISTANCE,
			rl.YELLOW,
		)
	}

	rl.EndMode2D()

	game_render_exit_prompt(g)

	if g.debug_enabled {
		game_render_debug(g)
	}
}

game_render_exit_prompt :: proc(g: ^Game) {
	if !g.room.has_exit {
		return
	}

	distance := rl.Vector2Distance(g.player.pos, g.room.exit_pos)

	if distance > EXIT_USE_DISTANCE {
		return
	}

	text: cstring = "Press E to enter next room"
	color := rl.WHITE

	if !g.room.exit_unlocked {
		text = "Exit locked"
		color = rl.RED
	}

	font_size: i32 = 20

	text_width := rl.MeasureText(text, font_size)

	x := (rl.GetScreenWidth() - text_width) / 2
	y := rl.GetScreenHeight() - 50

	rl.DrawRectangle(x - 10, y - 8, text_width + 20, 36, rl.BLACK)

	rl.DrawText(text, x, y, font_size, color)
}

game_render_debug :: proc(g: ^Game) {
	rl.DrawRectangle(10, 10, 380, 380, rl.DARKGRAY)

	rl.DrawFPS(20, 20)

	rl.DrawText(rl.TextFormat("Raw DT: %.6f s", f64(g.raw_dt)), 20, 50, 20, rl.WHITE)

	rl.DrawText(rl.TextFormat("Sim DT: %.6f s", f64(g.sim_dt)), 20, 75, 20, rl.WHITE)

	rl.DrawText(rl.TextFormat("Sim Time: %.3f s", g.sim_time), 20, 100, 20, rl.WHITE)

	rl.DrawText(rl.TextFormat("Run Seed: %u", g.run.run_seed), 20, 125, 20, rl.WHITE)

	rl.DrawText(rl.TextFormat("Room Seed: %u", g.room.seed), 20, 150, 20, rl.WHITE)

	rl.DrawText(rl.TextFormat("Floor: %d/3", i32(g.run.floor_index + 1)), 20, 175, 20, rl.WHITE)

	rl.DrawText(rl.TextFormat("Room: %d/10", i32(g.run.room_index + 1)), 20, 200, 20, rl.WHITE)

	if g.run.room_kind == .Boss {
		rl.DrawText("Type: BOSS", 20, 225, 20, rl.RED)

		rl.DrawText("End of dungeon - debug", 20, 250, 20, rl.YELLOW)
	} else {
		rl.DrawText("Type: NORMAL", 20, 225, 20, rl.WHITE)

		if g.room.exit_unlocked {
			rl.DrawText("Exit: UNLOCKED", 20, 250, 20, rl.GREEN)
		} else {
			rl.DrawText("Exit: LOCKED", 20, 250, 20, rl.RED)
		}
	}

	if g.room.fallback {
		rl.DrawText("Fallback: YES", 20, 275, 20, rl.RED)
	} else {
		rl.DrawText("Fallback: NO", 20, 275, 20, rl.GREEN)
	}

	rl.DrawText(rl.TextFormat("Enemies: %d", i32(len(g.enemies))), 20, 335, 20, rl.WHITE)

	rl.DrawText(rl.TextFormat("Next Enemy ID: %d", i32(g.next_enemy_id)), 20, 360, 20, rl.WHITE)

	rl.DrawText("F3 - Toggle debug", 20, 310, 20, rl.LIGHTGRAY)

}

navigation_debug_render :: proc(room: ^Room, nav: ^Navigation) {
	if !nav.valid {
		return
	}

	for y in 0 ..< room.height {
		for x in 0 ..< room.width {
			index := y * room.width + x

			distance := nav.distance[index]

			if distance < 0 {
				continue
			}

			pos := tile_center(x, y)

			rl.DrawText(
				rl.TextFormat("%d", i32(distance)),
				i32(pos.x) - 7,
				i32(pos.y) - 5,
				10,
				rl.GRAY,
			)
		}
	}
}

game_shutdown :: proc(g: ^Game) {
	navigation_destroy(&g.navigation)

	delete(g.enemies)

	room_destroy(&g.room)

	g^ = Game{}
}

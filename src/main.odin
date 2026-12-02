package main

import rl "vendor:raylib"

SCREEN_WIDTH :: 1280
SCREEN_HEIGHT :: 720
TARGET_FPS :: 60

main :: proc() {
	rl.InitWindow(SCREEN_WIDTH, SCREEN_HEIGHT, "Dungeon Descent")
	defer rl.CloseWindow()

	rl.SetTargetFPS(TARGET_FPS)

	game: Game

	game_init(&game)
	defer game_shutdown(&game)

	for !rl.WindowShouldClose() {
		input := read_input()
		dt := rl.GetFrameTime()

		game_update(&game, input, dt)
		game_render(&game)
	}
}

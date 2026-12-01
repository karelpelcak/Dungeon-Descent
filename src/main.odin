package main

import rl "vendor:raylib"

SCREEN_WIDTH :: 1280
SCREEN_HEIGHT :: 720
TARGET_FPS :: 60

main :: proc() {
	rl.InitWindow(SCREEN_WIDTH, SCREEN_HEIGHT, "Dungeon Descent")
	defer rl.CloseWindow()
	rl.SetTargetFPS(TARGET_FPS)

	for !rl.WindowShouldClose() {
		rl.BeginDrawing()

		rl.ClearBackground(rl.GRAY)
		text_width := rl.MeasureText("Dungeon Descent", 50)
		rl.DrawText("Dungeon Descent", SCREEN_WIDTH / 2 - text_width / 2, 200, 50, rl.WHITE)
		rl.DrawFPS(30, 30)

		rl.EndDrawing()
	}
}

package main

import rl "vendor:raylib"

main :: proc() {
	rl.InitWindow(1280, 720, "Dungeon Descent")
	defer rl.CloseWindow()
	rl.SetTargetFPS(60)

	for !rl.WindowShouldClose() {
		rl.BeginDrawing()

		rl.ClearBackground(rl.GRAY)
		text_width := rl.MeasureText("Dungeon Descent", 50)
		rl.DrawText("Dungeon Descent", 1280 / 2 - text_width / 2, 200, 50, rl.WHITE)
		rl.DrawFPS(30, 30)

		rl.EndDrawing()
	}
}

package main

import rl "vendor:raylib"

Input_State :: struct {
	debug_pressed:    bool,
	move:             rl.Vector2,
	mouse_screen:     rl.Vector2,
	aim_world:        rl.Vector2,
	interact_pressed: bool,
}

read_input :: proc() -> Input_State {
	input: Input_State

	input.debug_pressed = rl.IsKeyPressed(.F3)
	input.interact_pressed = rl.IsKeyPressed(.E)

	if rl.IsKeyDown(.W) {
		input.move.y -= 1
	}
	if rl.IsKeyDown(.S) {
		input.move.y += 1
	}
	if rl.IsKeyDown(.A) {
		input.move.x -= 1
	}
	if rl.IsKeyDown(.D) {
		input.move.x += 1
	}

	input.mouse_screen = rl.GetMousePosition()

	return input
}

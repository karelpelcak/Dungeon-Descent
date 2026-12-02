package main

import rl "vendor:raylib"

Input_State :: struct {
	debug_pressed: bool,
}

read_input :: proc() -> Input_State {
	return Input_State{debug_pressed = rl.IsKeyPressed(.F3)}
}

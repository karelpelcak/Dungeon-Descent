package main

import rl "vendor:raylib"

camera_init :: proc(pos: rl.Vector2) -> rl.Camera2D {
	return rl.Camera2D {
		offset = {SCREEN_WIDTH / 2, SCREEN_HEIGHT / 2},
		target = pos,
		rotation = 0,
		zoom = 1,
	}
}

camera_update :: proc(camera: ^rl.Camera2D, pos: rl.Vector2, world_size: rl.Vector2) {
	half_view := rl.Vector2{SCREEN_WIDTH / 2 / camera.zoom, SCREEN_HEIGHT / 2 / camera.zoom}

	min_x := half_view.x
	max_x := world_size.x - half_view.x

	min_y := half_view.y
	max_y := world_size.y - half_view.y

	if min_x > max_x {
		camera.target.x = world_size.x / 2
	} else {
		camera.target.x = rl.Clamp(pos.x, min_x, max_x)
	}

	if min_y > max_y {
		camera.target.y = world_size.y / 2
	} else {
		camera.target.y = rl.Clamp(pos.y, min_y, max_y)
	}
}

screen_to_world :: proc(camera: rl.Camera2D, screen_pos: rl.Vector2) -> rl.Vector2 {
	return rl.GetScreenToWorld2D(screen_pos, camera)
}

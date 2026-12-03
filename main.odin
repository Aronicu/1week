package main

import k2 "karl2d"

main :: proc() {
	k2.init(CELL_SIZE * GRID_SIZE.x, CELL_SIZE * GRID_SIZE.y, "Hello World!")
	defer k2.shutdown()

	g := game_init()

	for k2.update() {
		game_frame(g)
	}
}
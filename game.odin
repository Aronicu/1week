package main

import k2 "karl2d"

CELL_SIZE :: 32
GRID_SIZE :: [2]int { 16, 16 }

Vec2 :: [2]f32
IVec2 :: [2]i32

Tile :: enum u8 {
	Air,
	Brick,
}

Level :: struct {
	player_pos: IVec2,
	tiles: [GRID_SIZE.x * GRID_SIZE.y]Tile
}

Game_State :: struct {
	current_level: Level,
}

game_init :: proc(allocator := context.allocator) -> (g: ^Game_State) {
	g = new(Game_State, allocator)
	return
}

game_frame :: proc(g: ^Game_State) {
	dt := k2.get_frame_time()

	player_pos := &g.current_level.player_pos

	if k2.key_went_down(.W, true) { player_pos.y -= 1 }
	if k2.key_went_down(.S, true) { player_pos.y += 1 }
	if k2.key_went_down(.A, true) { player_pos.x -= 1 }
	if k2.key_went_down(.D, true) { player_pos.x += 1 }

	k2.clear(k2.BLACK)
	draw_to_screen(player_pos^, k2.RED)
	k2.present()
}

draw_to_screen :: proc(grid_pos: IVec2, color: k2.Color) {
	k2.draw_rect(k2.rect_from_pos_size(Vec2(grid_pos * IVec2 { CELL_SIZE, CELL_SIZE }), { CELL_SIZE, CELL_SIZE }), color)
}
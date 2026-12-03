package main

import "core:math"
import "core:fmt"
import lm "core:math/linalg"
import k2 "karl2d"

CELL_SIZE :: 32
GRID_SIZE :: [2]int { 16, 16 }

BACKGROUND :: k2.Color { 211, 176, 131, 255 }
FOREGROUND :: k2.Color { 36,  26,  16,  255 }
SECONDARY  :: k2.Color { 168, 62,  43,  255 }
TERTIARY   :: k2.Color { 34,  116, 138, 255 }

Vec2 :: [2]f32
IVec2 :: [2]i32

Static_Tile :: enum u8 {
	Air,
	Brick,
	Grass,
}

Tile_Colors := [Static_Tile]k2.Color {
	.Air = {},
	.Brick = SECONDARY,
	.Grass = TERTIARY,
}

Static_Grid :: [GRID_SIZE.x * GRID_SIZE.y]Static_Tile

Level :: struct {
	player_pos: IVec2,
	static_tiles: Static_Grid,
}

Game_State :: struct {
	current_level: Level,
	editor_mode: bool,
	editor_current_tile: Static_Tile,
}

game_init :: proc(allocator := context.allocator) -> (g: ^Game_State) {
	g = new(Game_State, allocator)
	g.editor_current_tile = .Brick
	load_level(&g.current_level, 1)
	return
}

game_frame :: proc(g: ^Game_State) {
	dt := k2.get_frame_time()

	player_pos := &g.current_level.player_pos

	if k2.key_went_down(.F1) { g.editor_mode = !g.editor_mode }

	if k2.key_went_down(.W, true) { move_position(&g.current_level.player_pos, { 0, -1 }, &g.current_level.static_tiles) }
	if k2.key_went_down(.S, true) { move_position(&g.current_level.player_pos, { 0,  1 }, &g.current_level.static_tiles) }
	if k2.key_went_down(.A, true) { move_position(&g.current_level.player_pos, { -1, 0 }, &g.current_level.static_tiles) }
	if k2.key_went_down(.D, true) { move_position(&g.current_level.player_pos, {  1, 0 }, &g.current_level.static_tiles) }

	k2.clear(BACKGROUND)
	draw_to_screen(player_pos^, FOREGROUND)
	for y in 0..<GRID_SIZE.y {
		for x in 0..<GRID_SIZE.x {
			tile := g.current_level.static_tiles[x * GRID_SIZE.x + y]
			if tile == .Air { continue }
			color := Tile_Colors[tile]
			draw_to_screen({ i32(x), i32(y) }, color)
		}
	}

	// TODO(Aron): Factor this out
	if g.editor_mode {
		gmp := screen_to_grid(k2.get_mouse_position())
		draw_to_screen(gmp, Tile_Colors[g.editor_current_tile])
		if k2.key_went_down(.Left) {
			g.editor_current_tile = Static_Tile(math.wrap(f32(g.editor_current_tile) - 1, f32(len(Static_Tile))))
		} else if k2.key_went_down(.Right) {
			g.editor_current_tile = Static_Tile(math.wrap(f32(g.editor_current_tile) + 1, f32(len(Static_Tile))))
		}

		if k2.mouse_button_is_held(.Left) {
			g.current_level.static_tiles[int(gmp.x) * GRID_SIZE.x + int(gmp.y)] = g.editor_current_tile
		} else if k2.mouse_button_is_held(.Right) {
			g.current_level.static_tiles[int(gmp.x) * GRID_SIZE.x + int(gmp.y)] = .Air
		}

		if k2.key_is_held(.Left_Control) && k2.key_went_down(.S) {
			save_level(&g.current_level, 1)
		}
		k2.draw_text("Editor Mode", {}, 16, k2.WHITE)
	}
	k2.present()
}

move_position :: proc(current_pos: ^IVec2, d: IVec2, tile: ^Static_Grid) {
	new_pos := current_pos^ + d
	if tile[int(new_pos.x) * GRID_SIZE.x + int(new_pos.y)] != .Air {
		return
	}

	current_pos^ = new_pos
}

draw_to_screen :: proc(grid_pos: IVec2, color: k2.Color) {
	k2.draw_rect(k2.rect_from_pos_size(Vec2(grid_pos * IVec2 { CELL_SIZE, CELL_SIZE }), { CELL_SIZE, CELL_SIZE }), color)
}

screen_to_grid :: #force_inline proc "contextless" (pos: Vec2) -> IVec2 {
	return IVec2(lm.floor(pos / Vec2(CELL_SIZE)))
}
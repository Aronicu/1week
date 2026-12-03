package main

import "core:fmt"
import "core:mem"
import "core:path/filepath"
import "core:os"

save_level :: proc(level: ^Level, num: int) {
	level_path, alloc_err := filepath.join({"assets", "levels", fmt.tprintf("lvl_{}.level", num)}, context.temp_allocator)
	assert(alloc_err == nil)
	file, file_err := os.create(level_path)
	assert(file_err == nil, os.error_string(file_err))
	os.close(file)

	b := mem.ptr_to_bytes(level)
	write_err := os.write_entire_file_from_bytes(level_path, b)
	assert(write_err == nil, os.error_string(write_err))
}

load_level :: proc(level: ^Level, num: int, allocator := context.allocator) {
	level_path, alloc_err := filepath.join({"assets", "levels", fmt.tprintf("lvl_{}.level", num)}, context.temp_allocator)
	assert(alloc_err == nil)

	level_bytes, read_err := os.read_entire_file(level_path, allocator)
	if read_err == .Not_Exist {
		fmt.eprintfln("{} doesn't exist", level_path)
		level^ = {}
		return
	}
	assert(read_err == nil, os.error_string(read_err))

	assert(len(level_bytes) == size_of(Level))
	mem.copy(level, raw_data(level_bytes), size_of(Level))
}
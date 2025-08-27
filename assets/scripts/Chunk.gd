extends Node

signal load_chunk(chunk_pos: Vector2)
signal unload_chunk(chunk_pos: Vector2)


const CHUNK_SIZE: int = 64
const TILE_SIZE: int = 16

# Track loaded chunks
var loaded_chunks: Array = []

func request_load_chunk(chunk_pos: Vector2):
    # Use string key for easy comparison
    var key = str(int(chunk_pos.x)) + "," + str(int(chunk_pos.y))
    if key in loaded_chunks:
        return
    loaded_chunks.append(key)
    emit_signal("load_chunk", chunk_pos)

func request_unload_chunk(chunk_pos: Vector2):
    var key = str(int(chunk_pos.x)) + "," + str(int(chunk_pos.y))
    if key in loaded_chunks:
        loaded_chunks.erase(key)
    emit_signal("unload_chunk", chunk_pos)

func world_pos_to_chunk_pos(world_pos: Vector2) -> Vector2:
    var chunk_pixel_size = CHUNK_SIZE * TILE_SIZE
    var chunk_pos = Vector2(
        floor(world_pos.x / chunk_pixel_size),
        floor(world_pos.y / chunk_pixel_size)
    )
    if world_pos.x < 0:
        chunk_pos.x -= 1
    if world_pos.y < 0:
        chunk_pos.y -= 1
    return chunk_pos

func chunk_pos_to_world_pos(chunk_pos: Vector2) -> Vector2:
    var chunk_pixel_size = CHUNK_SIZE * TILE_SIZE
    return chunk_pos * chunk_pixel_size
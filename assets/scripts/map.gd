extends Node2D
@onready var noise = FastNoiseLite.new()
@onready var ground = $Ground

func _ready() -> void:
	noise.frequency = 0.01
	noise.seed = randi()
	Chunk.load_chunk.connect(self._on_chunk_load)



func _on_chunk_load(chunk_pos: Vector2) -> void:
	if ground == null:
		push_error("Ground TileMapLayer not found!")
		return
	var world_pos = chunk_pos * Chunk.CHUNK_SIZE

	for x in range(Chunk.CHUNK_SIZE):
		for y in range(Chunk.CHUNK_SIZE):
			# Calculate world pixel position for noise
			var wx = world_pos.x + x
			var wy = world_pos.y + y
			var n = noise.get_noise_2d(wx, wy)
			var source := 1
			var atlas_coord := Vector2i(2, 0) # Default: grassy

			if n > 0.35:
				source = 1
				atlas_coord = Vector2i(2, 0)
			elif n > 0.15:
				source = 1
				atlas_coord = Vector2i(1, 0)
			elif n > -0.05:
				source = 2
				atlas_coord = Vector2i(0, 0)
			elif n > -0.2:
				source = 2
				atlas_coord = Vector2i(1, 0)
			elif n > -0.35:
				source = 2
				atlas_coord = Vector2i(2, 0)
			elif n > -0.5:
				source = 2
				atlas_coord = Vector2i(3, 0)
			else:
				source = 2
				atlas_coord = Vector2i(4, 0)

			var tile_pos = Vector2i(
				int(chunk_pos.x) * Chunk.CHUNK_SIZE + x,
				int(chunk_pos.y) * Chunk.CHUNK_SIZE + y
			)
			ground.set_cell(tile_pos, source, atlas_coord)

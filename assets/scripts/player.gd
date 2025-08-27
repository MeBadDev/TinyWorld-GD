extends CharacterBody2D
class_name Player

signal new_chunk_entered(old_chunk_pos: Vector2, new_chunk_pos: Vector2)

@onready var anim_sprite = $AnimatedSprite2D
@export var speed: float = 200.0
@export var chunk_load_distance: float = 5

var last_movement_direction: Vector2 = Vector2.ZERO
# Track which chunks are loaded by this player
var loaded_chunks: Array = []

func _ready() -> void:
    anim_sprite.animation = &"idle_down"
    anim_sprite.play()

    # Get current chunk position
    var center_chunk = Chunk.world_pos_to_chunk_pos(global_position)
    # Emit new_chunk_entered for initial load
    emit_signal("new_chunk_entered", center_chunk, center_chunk)

    _load_surrounding_chunks()

func _play_anim(input_vector: Vector2):
    if input_vector != Vector2.ZERO:
        last_movement_direction = input_vector
        if input_vector.y < 0:
            anim_sprite.animation = &"walk_up"
        elif input_vector.y > 0:
            anim_sprite.animation = &"walk_down"
        elif input_vector.x < 0:
            anim_sprite.animation = &"walk_left"
        elif input_vector.x > 0:
            anim_sprite.animation = &"walk_right"
        anim_sprite.play()
    else:
        if last_movement_direction.y < 0:
            anim_sprite.animation = &"idle_up"
        elif last_movement_direction.y > 0:
            anim_sprite.animation = &"idle_down"
        elif last_movement_direction.x < 0:
            anim_sprite.animation = &"idle_left"
        elif last_movement_direction.x > 0:
            anim_sprite.animation = &"idle_right"
        anim_sprite.play()

func _load_surrounding_chunks() -> void:
    var center_chunk = Chunk.world_pos_to_chunk_pos(global_position)
    var new_loaded = []
    for dx in range(-int(chunk_load_distance), int(chunk_load_distance) + 1):
        for dy in range(-int(chunk_load_distance), int(chunk_load_distance) + 1):
            var chunk = center_chunk + Vector2(dx, dy)
            Chunk.request_load_chunk(chunk)
            new_loaded.append(Vector2(int(chunk.x), int(chunk.y)))

    # Unload chunks that are no longer in range
    for chunk in loaded_chunks:
        var found = false
        for n in new_loaded:
            if n == chunk:
                found = true
                break
        if not found:
            Chunk.request_unload_chunk(chunk)

    loaded_chunks = new_loaded.duplicate()

func _physics_process(delta: float) -> void:
    var input_vector = Input.get_vector("move_left", "move_right", "move_up", "move_down")

    _play_anim(input_vector)
    var old_chunk = Chunk.world_pos_to_chunk_pos(global_position)
    var new_chunk = Chunk.world_pos_to_chunk_pos(global_position + input_vector * speed * delta)
    if old_chunk != new_chunk:
        _load_surrounding_chunks()


    velocity = input_vector.normalized() * speed
    move_and_slide()
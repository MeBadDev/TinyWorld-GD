extends CharacterBody2D
@onready var anim_sprite = $AnimatedSprite2D
@export var speed: float = 200.0

var last_movement_direction: Vector2 = Vector2.ZERO

func _ready() -> void:
    anim_sprite.animation = &"idle_down"
    anim_sprite.play()

func _physics_process(delta: float) -> void:
    var input_vector = Input.get_vector("move_left", "move_right", "move_up", "move_down")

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


    velocity = input_vector.normalized() * speed
    move_and_slide()
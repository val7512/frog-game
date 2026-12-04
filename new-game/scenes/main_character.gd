extends CharacterBody2D

const SPEED = 200.0
const JUMP_VELOCITY = -400.0

var animated_sprite: AnimatedSprite2D
var is_hit: bool = false
var start_position: Vector2

func _ready() -> void:
	# Saves the exact spot you placed the player in the level
	start_position = global_position
	
	# Automatically finds the AnimatedSprite2D child node
	for child in get_children():
		if child is AnimatedSprite2D:
			animated_sprite = child
			break
	
	if animated_sprite == null:
		push_error("No AnimatedSprite2D found! Make sure it is a direct child of CharacterBody2D.")

func _physics_process(delta: float) -> void:
	# Apply gravity when in the air
	if not is_on_floor():
		velocity += get_gravity() * delta

	# Handle jump
	if Input.is_action_just_pressed("ui_accept") and is_on_floor() and not is_hit:
		velocity.y = JUMP_VELOCITY

	# Handle left/right movement and sprite flipping
	var direction := Input.get_axis("ui_left", "ui_right")
	if direction and not is_hit:
		velocity.x = direction * SPEED
		if animated_sprite:
			animated_sprite.flip_h = direction < 0
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)

	move_and_slide()
	update_animation(direction)

func update_animation(direction: float) -> void:
	if is_hit or animated_sprite == null:
		return

	if not is_on_floor():
		if velocity.y < 0:
			animated_sprite.play("jumping")
		else:
			animated_sprite.play("fall")
	else:
		if direction != 0:
			animated_sprite.play("run")
		else:
			animated_sprite.play("idle")

func take_hit() -> void:
	if is_hit:
		return
	is_hit = true
	velocity = Vector2.ZERO
	if animated_sprite:
		animated_sprite.play("hit")
	await get_tree().create_timer(0.4).timeout
	global_position = start_position
	is_hit = false

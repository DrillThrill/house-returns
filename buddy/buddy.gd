extends CharacterBody2D

const SPEED: float = 60000
const ACCELERATION: float = 5000
const FRICTION: float = 5000

@export var color: Color = Color.WHITE
@export var player_name: String

@export var camera_shake: float = 0.0

func _ready() -> void:
	%BudyBase.self_modulate = color
	%Name.text = player_name
	
	if not is_multiplayer_authority():
		%Camera2D.queue_free()
	else:
		%Name.visible = false
		
func _process(_delta: float) -> void:
	if is_multiplayer_authority():
		%Light.rotation = global_position.angle_to_point(get_global_mouse_position()) + PI
		%BuddyEyes.position = Vector2.ZERO.direction_to(get_local_mouse_position()) * 10.0
		%Camera2D.position = Vector2(randf_range(camera_shake, -camera_shake), randf_range(camera_shake, -camera_shake))
		
func _physics_process(delta: float) -> void:
	var input_direction: Vector2
	
	if is_multiplayer_authority():
		input_direction = Input.get_vector("move-left", "move-right", "move-up", "move-down")	
	
	if input_direction != Vector2.ZERO:
		velocity = velocity.move_toward(input_direction * SPEED * delta, ACCELERATION * delta)
	else:
		velocity = velocity.move_toward(Vector2.ZERO, FRICTION * delta)
		
	move_and_slide()
	_handle_impulse()

func _handle_impulse() -> void:
	for i in get_slide_collision_count():
		var c = get_slide_collision(i)
		if c.get_collider() is RigidBody2D:
			c.get_collider().apply_central_impulse(-c.get_normal() * 200.0)

@rpc("any_peer", "call_local")
func kill() -> void:
	global_position = Vector2(380, 710)

@rpc("any_peer")
func warn() -> void:
	%Warning.play()

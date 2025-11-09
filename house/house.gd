extends CharacterBody2D


const SPEED: float = 61000
const ACCELERATION: float = 6000
const FRICTION: float = 5000

@export var camera_shake: float = 0.0

var can_move: bool = false

func _ready() -> void:
	if not is_multiplayer_authority():
		%Camera2D.queue_free()
		%CanvasLayer.visible = false
	else:
		warn_timer()
		%VideoStreamPlayer.play()
		await %VideoStreamPlayer.finished
		%CanvasLayer.visible = false
		get_tree().current_scene._house_ready.rpc()

func warn_timer() -> void:
	await Global.delay(13.5)
	get_tree().get_first_node_in_group("buddy").warn.rpc()	
		
func _process(_delta: float) -> void:
	%HouseDebug.position = Vector2(randf_range(-5, 5), randf_range(-5, 5))

func _physics_process(delta: float) -> void:
	var input_direction: Vector2
	
	if is_multiplayer_authority() and can_move:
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
			c.get_collider().apply_central_impulse(-c.get_normal() * 400.0)

func _on_kill_area_body_entered(body: Node2D) -> void:
	if body.is_in_group("buddy"):
		%Taunt.play()
		body.kill.rpc()

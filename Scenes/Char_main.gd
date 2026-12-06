extends CharacterBody2D

var speed = 2000.0          
var jump_power = -400.0   
const ACCELERATION = 120.0
const FRICTION = 400.0
const GRAVITY = 980.0

func _physics_process(delta: float) -> void:
	var direction: float = Input.get_axis("Left", "Right")
	
	if direction == 0.0:
		add_friction(delta)
	else:
		if (direction+velocity.x > velocity.x and velocity.x > 0) or (direction+velocity.x < velocity.x and velocity.x < 0) or (velocity.x == 0):
			accelerate(direction, delta)
		else:
			add_friction(delta*10)
		
		
	jump(delta)
	move_and_slide() 

func accelerate(direction: float, delta: float) -> void:
	velocity.x = move_toward(velocity.x, speed * direction, ACCELERATION * delta)

func add_friction(delta: float) -> void:
	velocity.x = move_toward(velocity.x, 0.0, FRICTION * delta)

func jump(delta: float) -> void:
	if Input.is_action_just_pressed("Jump") and is_on_floor():
		velocity.y = jump_power
	else:
		velocity.y += GRAVITY * delta

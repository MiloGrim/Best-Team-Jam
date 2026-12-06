extends CharacterBody2D

var speed = 2000.0          
var jump_power = -400.0   
var shoot_cooldown = false
const ACCELERATION = 120.0
const FRICTION = 400.0
const GRAVITY = 980.0
const bullet = preload("res://Scenes/bullet.tscn")

func _ready() -> void:
	pass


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
	shoot()
	move_and_slide() 

func accelerate(direction: float, delta: float) -> void:if (direction+velocity.x > velocity.x and velocity.x > 0) or (direction+velocity.x < velocity.x and velocity.x < 0) or (velocity.x == 0):
	velocity.x = move_toward(velocity.x, speed * direction, ACCELERATION * delta)
	if velocity.x > 0:
		$"Visual Stuff".scale.x = 1
	elif velocity.x < 0:
		$"Visual Stuff".scale.x = -1

func add_friction(delta: float) -> void:
	velocity.x = move_toward(velocity.x, 0.0, FRICTION * delta)

func jump(delta: float) -> void:
	if Input.is_action_just_pressed("Jump") and is_on_floor():
		velocity.y = jump_power
	else:
		velocity.y += GRAVITY * delta
		

func shoot():
	if Input.is_action_just_pressed("Shoot") and !shoot_cooldown:
		var temp_bullet = bullet.instantiate()
		temp_bullet.global_position = $".".global_position
		temp_bullet.rotation = $".".rotation
		temp_bullet.scale = $"Visual Stuff".scale
		get_tree().current_scene.add_child(temp_bullet)
		shoot_cooldown = true
		velocity = Vector2(-$"Visual Stuff".scale.x*200, -100)
		await get_tree().create_timer(.5).timeout
		shoot_cooldown = false

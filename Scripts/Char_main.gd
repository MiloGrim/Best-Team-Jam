extends CharacterBody2D
# HELLO! these variables and constants are used in diffrent instances, and can be changed.

var gambleCooldown = false
# Current power
var currentPower = 0
# Next power
var nextPower = 0
# A state for if where attacking (slash)
var isAttacking = false
# A state for slash cooldown
var slashCooldown = false
# Player max speed
@export var speed = 2000.0     
# Jump hight     
@export var jump_power = -560.0   
# A state for shoot cooldown
var shoot_cooldown = false
# How many downshoots you get (change the other one too)
@export var downShoots = 1
# Speed of gaining speed
@export var ACCELERATION = 260.0
# How fast you lose speed while idle
@export var FRICTION = 400.0
# Downward force
const GRAVITY = 980.0
# Dont change but the scene for bullet
const bullet = preload("res://Scenes/bullet.tscn")


func _ready() -> void:
	# Make hitbox not active
	$"Visual Stuff/Area2D/Slash".set_deferred("disabled", true)
	nextPower = randi_range(1,6)
	$CanvasLayer/Label.text = "next power: "+str(nextPower)+"\ncurrent power: "+str(currentPower)
	

func _physics_process(delta: float) -> void:
	# Sets direction from the keys
	var direction: float = Input.get_axis("Left", "Right")
	if direction == 0.0:
		# If theres no direction then use friction
		add_friction(delta)
	else:
		# Otherwise if we are going the same direction we want to accelerate
		if (direction+velocity.x > velocity.x and velocity.x > 0) or (direction+velocity.x < velocity.x and velocity.x < 0) or (velocity.x == 0):
			accelerate(direction, delta)
		else:
			# If we are NOT going right way then run friction fast
			# To simulate a turn
			add_friction(delta*10)
	
	jump(delta)      # Handle jumps
	shoot()          # Handle shots
	slash()          # Handle slash
	Gamble()         # Handle gamble
	move_and_slide() # Use velocity and move


func accelerate(direction: float, delta: float) -> void:if (direction+velocity.x > velocity.x and velocity.x > 0) or (direction+velocity.x < velocity.x and velocity.x < 0) or (velocity.x == 0):
	# Move and turn
	velocity.x = move_toward(velocity.x, speed * direction, ACCELERATION * delta)
	if velocity.x > 0:
		$"Visual Stuff".scale.x = 1
	elif velocity.x < 0:
		$"Visual Stuff".scale.x = -1


func add_friction(delta: float) -> void:
	# Slow down
	velocity.x = move_toward(velocity.x, 0.0, FRICTION * delta)


func jump(delta: float) -> void:
	# If on floor while jumping
	if Input.is_action_just_pressed("Jump") and is_on_floor():
		# Jump
		velocity.y = jump_power
	else:
		# Do gravity
		velocity.y += GRAVITY * delta


func shoot():
	# While on floor regen down shots
	if is_on_floor():
		downShoots = 1
		# If we shoot and arnt on cool down
	if Input.is_action_just_pressed("Shoot") and !shoot_cooldown:
		# Make a bullet
		var temp_bullet = bullet.instantiate()
		temp_bullet.global_position = $".".global_position
		temp_bullet.char = $"."
		get_tree().current_scene.add_child(temp_bullet)
		# Go on cooldown
		shoot_cooldown = true
		# Play sfx
		$AudioStreamPlayer.play()
		# If holding down and have downshots
		if Input.is_action_pressed("down") and downShoots > 0:
			# Send us up and remove 1 downshot
			velocity.y = -900
			temp_bullet.rotation = 90.00
			temp_bullet.is_down = true
			downShoots -= 1
			if currentPower == 3:
				temp_bullet.scale = Vector2(3,3)
		else:
			# Normal shoot
			temp_bullet.rotation = $".".rotation
			temp_bullet.scale = $"Visual Stuff".scale
			if currentPower == 3:
				temp_bullet.scale *= 3
				velocity = Vector2(-$"Visual Stuff".scale.x*1500, -560)
			else:
				velocity = Vector2(-$"Visual Stuff".scale.x*500, -300)
		# Wait
		await get_tree().create_timer(.5).timeout
		# Go off cooldown
		shoot_cooldown = false


func slash():
	if Input.is_action_just_pressed("Slash") and !isAttacking and !slashCooldown:
		isAttacking = true
		$"Visual Stuff/Area2D/Slash".set_deferred("disabled",false)
		$"Visual Stuff/Area2D/Slash".show()
		await get_tree().create_timer(.4).timeout
		isAttacking = false
		$"Visual Stuff/Area2D/Slash".set_deferred("disabled",true)
		$"Visual Stuff/Area2D/Slash".hide()
		slashCooldown = true
		await get_tree().create_timer(.4).timeout
		slashCooldown = false


func Gamble():
	if Input.is_action_just_pressed("GAMBLE") and !gambleCooldown:
		gambleCooldown = true
		currentPower = nextPower
		nextPower = randi_range(1,6)
		ACCELERATION = 260
		FRICTION = 400
		speed = 2000.0  
		jump_power = -550   
		$CanvasLayer/Label.text = "next power: "+str(nextPower)+"\ncurrent power: "+str(currentPower)
		# Speed
		if currentPower == 1:
			ACCELERATION = 400.0
			FRICTION = 100.0
			speed = 4000.0
		if currentPower == 2:
			jump_power = -1100
		await get_tree().create_timer(.7).timeout
		gambleCooldown = false


func HitSomeone(body: CharacterBody2D) -> void:
	if isAttacking and !body == $".":
		if "isDead" in body :
			body.isDead = true
			velocity.x += $"Visual Stuff".scale.x *300


func hit_something(area: Area2D) -> void:
	if "spike" in area:
		if velocity.x > 100 or velocity.x < -100:
			velocity.x = -velocity.x*2
		else: 
			velocity.x = -$"Visual Stuff".scale.x*1500
		if !is_on_floor():
			velocity.y = -1000
		else:
			velocity.y = -400

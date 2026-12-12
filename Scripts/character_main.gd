extends CharacterBody2D
# HELLO! these variables and constants are used in diffrent instances, and can be changed.

const gambleSound = preload("res://Assets/SFX/revolver spin.mp3")
const shootSound = preload("res://Assets/SFX/Shoot.mp3")



@onready var sprite = $"Visual Stuff/AnimatedSprite2D"
var isAirForAnimation = false
var animationLinger = false
# Sets direction from the keys
var direction: float

var gamble_cooldown = false
# Current power
var current_power = 0
# Next power
var nextPower = 0
# A state for if where attacking (slash)
var is_attacking = false
# A state for slash cooldown
var slash_cooldown = false
# A state for shoot cooldown
var shoot_cooldown = false
# How many downshoots you get (change the other one too)
@export var downShoots = 1
# Component of health
@onready var health: HealthComponent = $HealthComponent
@onready var health_bar: ProgressBar = $CanvasLayer/HealthBar

####### Physics variables ######
@export var max_speed = 2000.0			# Maximum speed
@export var max_jump_tick: int = 24		# Maximum tick for a large jump (Think of Mario if hard to understand)
@export var jump_power = -400.0			# Jump velocity
@export var ACCELERATION = 260.0		# Speed of gaining speed
@export var FRICTION = 400.0			# How fast you lose speed while idle
var start_jump_tick: int # For jump tick calculation

# State machine for movement
var movement_state: MovementState = MovementState.STILL

# Downward force
const GRAVITY = 980.0
# Dont change but the scene for bullet
const bullet = preload("res://Scenes/bullet.tscn")


enum MovementState {
	STILL,
	MOVE,
	JUMP,
	FALL,
}

func _ready() -> void:
	FRICTION = 400.0
	$"Visual Stuff/Area2D/Slash".hide()
	# Make hitbox not active
	health.health_changed.connect(_on_health_changed)
	$"Visual Stuff/Area2D/Slash".set_deferred("disabled", true)
	nextPower = randi_range(1,6)
	$CanvasLayer/Label.text = "next power: "+str(nextPower)+"\ncurrent power: "+str(current_power)


func _physics_process(delta: float) -> void:
	if velocity == Vector2.ZERO:
		movement_state = MovementState.STILL
	elif is_on_floor():
		movement_state = MovementState.MOVE
	# Get input for x-axis
	direction = Input.get_axis("Left", "Right")
	if direction == 0.0:
		# If theres no direction then use friction
		add_friction(delta)
	else:
		# Otherwise if we are going the same direction we want to accelerate
		if (direction+velocity.x > velocity.x and velocity.x > 0) or (direction+velocity.x < velocity.x and velocity.x < 0) or (velocity.x == 0):
			accelerate(delta)
		else:
			# If we are NOT going right way then run friction fast to simulate a turn
			add_friction(delta*10)
	
	jump(delta)      # Handle jumps
	shoot()          # Handle shots
	slash()          # Handle slash
	gamble()         # Handle gamble
	handleAnimation()
	move_and_slide() # Use velocity and move


func accelerate(delta: float) -> void:
	# Move and turn
	velocity.x = move_toward(velocity.x, max_speed * direction, ACCELERATION * delta)
	if velocity.x > 0:
		$"Visual Stuff".scale.x = 1
	elif velocity.x < 0:
		$"Visual Stuff".scale.x = -1


func add_friction(delta: float) -> void:
	# Slow down
	print(delta,FRICTION)
	velocity.x = move_toward(velocity.x, 0.0, FRICTION * delta)


func jump(delta: float) -> void:
	# If on floor while jumping
	if Input.is_action_pressed("Jump"):
		if is_on_floor(): # Jump when on floor
			movement_state = MovementState.JUMP
			start_jump_tick = Engine.get_physics_frames()
			velocity.y = jump_power
			return
		elif (movement_state == MovementState.JUMP) and (max_jump_tick + start_jump_tick > Engine.get_physics_frames()): # Hold jump to get higher
			velocity.y = jump_power
			return
		else: # Fall when not holding jump
			pass
			
	# Do gravity
	movement_state = MovementState.FALL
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
		SFXCheck()
		$Shoot.play()
		# If holding down and have downshots
		if Input.is_action_pressed("down") and downShoots > 0:
			# Send us up and remove 1 downshot
			velocity.y = -900
			temp_bullet.rotation = 90.00
			temp_bullet.is_down = true
			downShoots -= 1
			if current_power == 3:
				temp_bullet.scale = Vector2(3,3)
		else:
			
			# Normal shoot
			temp_bullet.rotation = $".".rotation
			temp_bullet.scale = $"Visual Stuff".scale
			if current_power == 3:
				Engine.time_scale = 0.05
				$CPUParticles2D.emitting = true
				temp_bullet.scale *= 3
				velocity = Vector2(-$"Visual Stuff".scale.x*1500, -560)
				await get_tree().create_timer(.025).timeout
				Engine.time_scale = 1.0
				
			else:
				Engine.time_scale = 0.1
				await get_tree().create_timer(.025).timeout
				Engine.time_scale = 1.0
				velocity = Vector2(-$"Visual Stuff".scale.x*500, -300)
		# Wait
		await get_tree().create_timer(.5).timeout
		# Go off cooldown
		shoot_cooldown = false


func slash():
	if Input.is_action_just_pressed("Slash") and !is_attacking and !slash_cooldown:
		is_attacking = true
		$"Visual Stuff/Area2D/Slash".set_deferred("disabled",false)
		$"Visual Stuff/Area2D/Slash".show()
		await get_tree().create_timer(.4).timeout
		is_attacking = false
		$"Visual Stuff/Area2D/Slash".set_deferred("disabled",true)
		$"Visual Stuff/Area2D/Slash".hide()
		slash_cooldown = true
		await get_tree().create_timer(.4).timeout
		slash_cooldown = false


func gamble():
	if Input.is_action_just_pressed("GAMBLE") and !gamble_cooldown:
		SFXCheck()
		$Gamble.play()
		gamble_cooldown = true
		current_power = nextPower
		nextPower = randi_range(1,6)
		ACCELERATION = 260
		FRICTION = 400
		max_speed = 2000.0  
		jump_power = -400.0   
		$CanvasLayer/Label.text = "next power: "+str(nextPower)+"\ncurrent power: "+str(current_power)
		# Speed
		if current_power == 1:
			ACCELERATION = 400.0
			FRICTION = 100.0
			max_speed = 4000.0
		if current_power == 2:
			jump_power = -1100
		await get_tree().create_timer(.7).timeout
		gamble_cooldown = false


func _on_hit_someone(body: CharacterBody2D) -> void:
	if is_attacking and !body == $".":
		if "isDead" in body:
			var health = body.get_node("HealthComponent")
			health.damage(10)
			velocity.x += $"Visual Stuff".scale.x *300


func _on_hit_something(area: Area2D) -> void:
	if "spike" in area:
		Engine.time_scale = 0.1
		$CPUParticles2D.emitting = true
		await get_tree().create_timer(.035).timeout
		Engine.time_scale = 1.0
		if velocity.x > 100 or velocity.x < -100:
			velocity.x = -velocity.x*2
		else: 
			velocity.x = -$"Visual Stuff".scale.x*1500
		if !is_on_floor():
			velocity.y = -1000
		else:
			velocity.y = -400


func _on_health_changed(change: int, current: int, maximum: int) -> void:
	health_bar.set_deferred("value", 1.0 * current / maximum)



func SFXCheck():
	$Shoot.volume_linear = $"../CanvasLayer/Control/Settings".SFXvolume
	$Gamble.volume_linear = $"../CanvasLayer/Control/Settings".SFXvolume


func died() -> void:
	get_tree().paused = true
	$"../CanvasLayer/DeathScreen".show()
	$"../CanvasLayer/DeathScreen/ColorRect/VBoxContainer/Resume".grab_focus()
	


func handleAnimation() -> void:
	if animationLinger:
		return

	if is_on_floor():
		if Input.is_action_just_pressed("Shoot") and Input.is_action_pressed("down"):
			sprite.offset.y = 0
			play_lingering_animation("down shoot", 0.2)
		elif Input.is_action_pressed("shoot"):
			sprite.offset.y = 0
			play_lingering_animation("Shoot", 0.2)
		elif Input.is_action_just_pressed("Jump"):
			sprite.offset.y = -20
			play_lingering_animation("jump start", 0.2)
		elif isAirForAnimation:
			isAirForAnimation = false
			sprite.offset.y = -26
			play_lingering_animation("jump end", 0.2)
		elif direction != 0:
			sprite.offset.y = 0
			sprite.play("run")
		else:
			sprite.offset.y = -26
			sprite.play("idle")
	else:
		isAirForAnimation = true
		if Input.is_action_pressed("Shoot") and Input.is_action_pressed("down"):
			sprite.offset.y = 0
			play_lingering_animation("down shoot", 0.2)
		elif Input.is_action_pressed("Shoot"):
			sprite.offset.y = 0
			play_lingering_animation("shoot", 0.2)
		else:
			sprite.offset.y = -20
			sprite.play("jump")

func play_lingering_animation(anim_name: String, duration: float) -> void:
	sprite.play(anim_name)
	animationLinger = true
	await get_tree().create_timer(duration).timeout
	animationLinger = false

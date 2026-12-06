extends CharacterBody2D
#HELLO! these variables and constants are used in different instances, and can be changed.
# @export let you edit the value in the inspector
#player max speed
@export var speed := 250.0
#speed of gaining speed
@export_range(0, 1) var acceleration := 0.1
#how fast you lose speed while idle, deceleration
@export_range(0, 1) var friction := 0.1
#jump height
@export var jump_power := -400.0   
#How fast jump power decrease when u release jump key
@export_range(0, 1) var jump_deceleration := 0.5
#max number of downshoots
var downshoots := 2
@export var max_downshoots := 2
#downward force
const GRAVITY := 980.0
#dont change but the scene for bullet
const bullet := preload("res://Scenes/bullet.tscn")
#dont change but used in shoot for cooldowns
var shoot_cooldown := false

func _ready() -> void:
	pass

func _physics_process(delta: float) -> void:
	#sets direction from the keys
	var direction := Input.get_axis("Left", "Right")
	#start movement if we got any value
	if direction:
		velocity.x = move_toward(velocity.x, speed * direction, speed * acceleration)
	else:
		#if we are NOT going right way then run friction fast
		#to simulate a turn
		add_friction()
	
	#The gravity forces
	if not is_on_floor():
		velocity.y += GRAVITY * delta

	#if on floor while jumping
	if Input.is_action_just_pressed("Jump") and is_on_floor():
		#jump
		velocity.y = jump_power
	# Decreases acceleration of jumping when u release
	if Input.is_action_just_released("Jump") and velocity.y < 0:
		velocity.y *= jump_deceleration
	#handle shots
	shoot(direction)
	#use velocity and move
	move_and_slide() 

func add_friction() -> void:
	#slow down
	velocity.x = move_toward(velocity.x, 0.0, friction * speed)

func shoot(direction):
	#flips the bullet and model depending on which side we are facing
	if direction != 0:
		$"Visual Stuff".scale.x = sign(direction)
	#while on floor regen down shots
	if is_on_floor():
		downshoots = max_downshoots
		#if we shoot and arnt on cool down
	
	if Input.is_action_just_pressed("Shoot") and !shoot_cooldown:
		#make a bullet
		var temp_bullet := bullet.instantiate()
		temp_bullet.global_position =  $"Visual Stuff/Marker2D".global_position
		get_tree().current_scene.add_child(temp_bullet)
		#go on cooldown
		shoot_cooldown = true
		#play sfx
		$AudioStreamPlayer.play()
		#if holding down and have downshots
		if Input.is_action_pressed("down") and downshoots > 0:
			#send us up and remove 1 downshot
			temp_bullet.global_position = global_position
			velocity.y += -800
			temp_bullet.rotation_degrees = 90.00
			temp_bullet.is_down = true
			downshoots -= 1
		else:
			#normal shoot
			temp_bullet.rotation = rotation
			temp_bullet.scale = $"Visual Stuff".scale
		#wait
		await get_tree().create_timer(0.5).timeout
		#go off cooldown
		shoot_cooldown = false

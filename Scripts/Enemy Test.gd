extends CharacterBody2D

var isDead = false
var died = false
const SPEED = 300.0
const JUMP_VELOCITY = -400.0
const Dead = preload("res://Assets/dead.png")

func _physics_process(delta: float) -> void:
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta
	if isDead and !died:
		$CPUParticles2D.emitting = true
		$Enemy.texture = Dead
		$CollisionShape2D.set_deferred("disabled", true)
		died = true

	move_and_slide()

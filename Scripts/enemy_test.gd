extends CharacterBody2D

const iEnemy = null
var isDead = false
var died = false
const SPEED = 300.0
const JUMP_VELOCITY = -400.0

@onready var health_component: HealthComponent = get_node("HealthComponent")

func _physics_process(delta: float) -> void:
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta
	if (isDead and !died) or health_component.is_dead():
		$CPUParticles2D.emitting = true
		$Enemy.hide()
		$CollisionShape2D.set_deferred("disabled", true)
		died = true
		

	move_and_slide()
	
func SFXCheck():
	$SFX.volume_linear = $"../CanvasLayer/Control/Settings".SFXvolume

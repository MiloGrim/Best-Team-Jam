extends Area2D
# Make a state (boolean) basicly we are doing this or we arnt

var is_down = false
var char = null

var speed:= 3000
var damage: int = 10

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	# If we arent in the state
	if !is_down:
		# Sideways acording to our scale (direction in this case)
		position.x += scale.x * (speed * delta)
	else:
		# Go down
		position.y += speed * delta


func _on_hit_someone(body: CharacterBody2D) -> void:
	var health_component = body.find_child("HealthComponent")
	if !body == char and health_component is HealthComponent:
		health_component.damage(damage)
		queue_free()

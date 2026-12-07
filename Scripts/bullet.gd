extends Area2D
# Make a state (boolean) basicly we are doing this or we arnt

var is_down = false
var char = null

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	# If we arent in the state
	if !is_down:
		# Sideways acording to our scale (direction in this case)
		position.x += scale.x * (3000 * delta)
	else:
		# Go down
		position.y += 3000*delta


func hitSomeone(body: CharacterBody2D) -> void:
	if !body == char:
		body.isDead = true
		queue_free()

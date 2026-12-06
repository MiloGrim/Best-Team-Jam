extends Area2D
var is_down = false
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if !is_down:
		position.x += scale.x * (3000 * delta)
	else:
		position.y += 3000*delta

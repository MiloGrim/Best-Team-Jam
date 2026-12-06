extends Area2D
#make a state (boolean) basically we are doing this or we arnt
var is_down := false
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(delta: float) -> void:
	#if we arent in the state
	if !is_down:
		#sideways acording to our scale (direction in this case)
		position.x += scale.x * (3000 * delta)
	else:
		#go down
		position.y += 3000*delta

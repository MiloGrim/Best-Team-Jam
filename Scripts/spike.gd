extends Area2D

const spike = true

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func Someone_Hit(body: CharacterBody2D) -> void:
	if body == $"../../Char":
		var health_component = body.find_child("HealthComponent")
		health_component.damage(15)
		body.velocity.x = -body.velocity.x/2

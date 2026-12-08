class_name HealthComponent
extends Node

signal health_changed(change: int, current: int, maximum: int)
signal died

@export var max_health: int = 100
var current_health: int

#var health_bar: ProgressBar

func _ready() -> void:
	current_health = max_health
	#add_child(ProgressBar.new())
	#health_bar = $ProgressBar

# Return current_health
func get_health() -> int:
	return current_health

# Check if health zeroed
func is_dead() -> bool:
	return current_health == 0

# Received damage
func damage(amount: int) -> void:
	if amount <= 0 or is_dead(): return
	current_health = max(current_health - amount, 0)
	#if health_bar: health_bar.value = 1.0 * current_health / max_health
	health_changed.emit(-amount, current_health, max_health)
	if is_dead(): died.emit()

# Received healing
func heal(amount: int) -> void:
	if amount <= 0 or is_dead() or current_health == max_health: return
	current_health += min(amount, max_health - current_health)
	#if health_bar: health_bar.value = 1.0 * current_health / max_health
	health_changed.emit(amount, current_health, max_health)
	
func _on_test(change: int, current: int, maximum: int) -> void:
	print("change: ",change, " current: " , current, " max: ", maximum)

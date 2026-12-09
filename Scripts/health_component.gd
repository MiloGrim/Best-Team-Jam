class_name HealthComponent
extends Node

signal health_changed(change: int, current: int, maximum: int)
signal died


@export var built_in_health_bar: bool = true
@export var max_health: int = 100
var current_health: int

var health_bar: ProgressBar

func _ready() -> void:
	current_health = max_health
	if built_in_health_bar:
		_create_health_bar()
		health_changed.connect(_update_health_bar)

func _create_health_bar() -> void:
	health_bar = ProgressBar.new()
	health_bar.name = "HealthBar"
	health_bar.min_value = 0
	health_bar.max_value = 1
	health_bar.value = 1
	health_bar.show_percentage = false
	health_bar.z_index = 50
	health_bar.size = Vector2(100, 10)
	health_bar.position = - health_bar.size / 2.0
	
	var background := StyleBoxFlat.new()
	var fill := StyleBoxFlat.new()
	background.bg_color = Color.DARK_GRAY
	fill.bg_color = Color.INDIAN_RED
	health_bar.add_theme_stylebox_override("background", background)
	health_bar.add_theme_stylebox_override("fill", fill)
	
	add_child(health_bar)
	health_bar.set_deferred("disabled", false)
	health_bar.show()


func _update_health_bar(change: int, current: int, maximum: int) -> void:
	print("updated")
	health_bar.set_deferred("value", 1.0 * current_health / max_health)
	if is_dead():
		health_bar.set_deferred("disabled", true)
		health_bar.hide()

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
	health_changed.emit(-amount, current_health, max_health)
	if is_dead() and "died" in get_parent():
		$"../SFX".play()
		died.emit()

# Received healing
func heal(amount: int) -> void:
	if amount <= 0 or is_dead() or current_health == max_health: return
	current_health += min(amount, max_health - current_health)
	health_changed.emit(amount, current_health, max_health)
	
func _on_test(change: int, current: int, maximum: int) -> void:
	print("change: ", change, " current: ", current, " max: ", maximum)


func SFXCheck():
	$Shoot.volume_linear = $"../CanvasLayer/Control/Settings".SFXvolume
	$Gamble.volume_linear = $"../CanvasLayer/Control/Settings".SFXvolume

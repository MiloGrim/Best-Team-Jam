extends ProgressBar

#Connects the health bar to the player character
#@export var player: PlayerCharacter
@onready var player: PlayerCharacter = get_node("../..")

var maxValue: int

func _ready() -> void:
	print(player)
	#Check that a player has been assigned
	if player == null:
		push_error("No player assigned to the health bar!")
		return
	#Set up health bar's maximum value
	maxValue = player.maxHealth
	
	#Set initial health value
	value = player.currentHealth
	
	#Listen for any health changes
	player.healthChanged.connect(updateHealthBar)
	
	#Updates the health bar when it changes
func updateHealthBar(newHealth: int, newMaxHealth: int) -> void:
	maxValue = newMaxHealth
	value = newHealth
	

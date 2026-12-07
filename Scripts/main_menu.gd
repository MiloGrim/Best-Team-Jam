extends Control


# put code that runs when you start game here
func _ready() -> void:
	#make it pop and use the ui elements.
	$BG/VBoxContainer/Start.grab_focus()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


#on start pressed play this code
func Start() -> void:
	#switch the scene to main
	get_tree().change_scene_to_file("res://Scenes/complecated level test.tscn")

#on quit pressed play this code
func Quit() -> void:
	#quit game
	get_tree().quit()

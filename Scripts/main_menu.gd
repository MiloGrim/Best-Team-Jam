extends Control


# Put code that runs when you start game here
func _ready() -> void:
	# Make it pop and use the ui elements.
	$BG/ScrollContainer/VBoxContainer/Start.grab_focus()
	#hide scroll bar
	$BG/ScrollContainer.get_v_scroll_bar().scale.x = 0


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


# On start pressed play this code
func Start() -> void:
	SFXCheck()
	$Click.play()
	# Switch the scene to main
	get_tree().change_scene_to_file("res://Scenes/complecated level test.tscn")

# On quit pressed play this code
func Quit() -> void:
	SFXCheck()
	$Click.play()
	# Quit game
	get_tree().quit()
func Settings_Open() -> void:
	SFXCheck()
	$Click.play()
	$Settings.show()
	$Settings/ScrollContainer/VBoxContainer/Master.grab_focus()
	$Settings.initialise()
func _on_settings_settings_closed() -> void:
	SFXCheck()
	$Click.play()
	$BG/ScrollContainer/VBoxContainer/Settings.grab_focus()


func SFXCheck():
	$Click.volume_linear = $Settings.SFXvolume

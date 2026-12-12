extends Control


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if Input.is_action_just_pressed("menu"):
		print("yes")
		if !get_tree().paused:
			get_tree().paused = true
			$BG.show()
			$BG/VBoxContainer/Resume.grab_focus()
		else:
			get_tree().paused = false
			$BG.hide()
			
func _on_resume_button_up() -> void:
	Input.action_press("menu")
func _on_settings_button_up() -> void:
	$Settings.show()
	$Settings/ScrollContainer/VBoxContainer/Master.grab_focus()
	$Settings.initialise()
func _on_quit_button_up() -> void:
	get_tree().quit()


func _on_settings_settings_closed() -> void:
	$BG/VBoxContainer/Settings.grab_focus()

extends Node

signal settingsClosed
var SFXvolume = 10
const path = "user://SaveFile.json"

var data: Dictionary = {
	"Master": 10,
	"Music": 10,
	"SFX": 10
}

func saveData() -> void:
	var file = FileAccess.open(path, FileAccess.WRITE)
	file.store_string(JSON.stringify(data, "\t"))
	file.close()

func loadData() -> Dictionary:
	if not FileAccess.file_exists(path):
		saveData()
		return data 
	var file = FileAccess.open(path, FileAccess.READ)
	var tempData = JSON.parse_string(file.get_as_text())
	file.close()
	return tempData

func _ready() -> void:
	initialise()

func initialise() -> void:
	data = loadData()
	$ScrollContainer/VBoxContainer/Master.value = data["Master"]
	$ScrollContainer/VBoxContainer/SFX.value = data["SFX"]
	$ScrollContainer/VBoxContainer/Music.value = data["Music"]


func saveSliderValues():
	data["Master"] = $ScrollContainer/VBoxContainer/Master.value
	data["SFX"] = $ScrollContainer/VBoxContainer/SFX.value
	data["Music"] = $ScrollContainer/VBoxContainer/Music.value

func calculateLinearVolume(value, master):
	var volumeOutput = 0
	if value == 0: volumeOutput = 0.0
	if value == 1: volumeOutput = 0.1
	if value == 2: volumeOutput = 0.2
	if value == 3: volumeOutput = 0.3
	if value == 4: volumeOutput = 0.4
	if value == 5: volumeOutput = 0.5
	if value == 6: volumeOutput = 0.6
	if value == 7: volumeOutput = 0.7
	if value == 8: volumeOutput = 0.8
	if value == 9: volumeOutput = 0.0
	if value == 10: volumeOutput = 1.0
	volumeOutput = clampf((volumeOutput*1.1)*master, 0.0,2)
	return volumeOutput

func _on_music_value_changed(value: float) -> void:
	$"../Music".volume_linear = calculateLinearVolume(value, $ScrollContainer/VBoxContainer/Master.value)

func _on_master_value_changed(value: float) -> void:
	$"../Music".volume_linear = calculateLinearVolume($ScrollContainer/VBoxContainer/Music.value, value)
	SFXvolume = calculateLinearVolume(value, $ScrollContainer/VBoxContainer/Master.value)

func Settings_Close() -> void:
	$".".hide()
	saveSliderValues()
	saveData()
	settingsClosed.emit()


func _on_sfx_value_changed(value: float) -> void:
	SFXvolume = calculateLinearVolume(value, $ScrollContainer/VBoxContainer/Master.value)

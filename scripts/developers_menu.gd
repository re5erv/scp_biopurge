extends Control

@onready var back_button = $CenterContainer/PanelContainer/VBoxContainer/Button

func _ready():
	connect_buttons()

func connect_buttons():
	await get_tree().process_frame
	
	if back_button:
		if back_button.is_connected("pressed", Callable(self, "_on_back_pressed")):
			back_button.disconnect("pressed", Callable(self, "_on_back_pressed"))
		back_button.pressed.connect(_on_back_pressed)

func _on_back_pressed():
	get_tree().change_scene_to_file("res://scenes/MainMenu.tscn")

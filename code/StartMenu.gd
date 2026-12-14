extends Control

const MAIN_SCRIPT = preload("res://scripts/Main.gd")

func _ready() -> void:
	print("START MENU LOADED!")
	$CenterContainer/VBoxContainer/ButtPlayButton.grab_focus()

func _on_butt_play_button_pressed() -> void:
	MAIN_SCRIPT.round_number = 1
	MAIN_SCRIPT.skip_start_screen = true
	get_tree().change_scene_to_file("res://scenes/red_light_green_light.tscn")

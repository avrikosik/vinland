extends Control

class_name MainMenuUI

func _ready() -> void:
	# Center the VBoxContainer
	var vbox: VBoxContainer = get_node("VBoxContainer")
	vbox.anchor_left = 0.5
	vbox.anchor_top = 0.5
	vbox.anchor_right = 0.5
	vbox.anchor_bottom = 0.5
	vbox.offset_left = 0
	vbox.offset_top = 0
	
	# Increase title font size
	var title: Label = get_node("VBoxContainer/Title")
	title.font_size = 64
	title.offset_top = -80
	
	# Center and enlarge buttons
	var button_names: Array = ["PlayButton", "SettingsButton", "QuitButton"]
	for name in button_names:
		var btn: Button = get_node("VBoxContainer/" + name)
		btn.anchor_left = 0.5
		btn.anchor_top = 0.5
		btn.anchor_right = 0.5
		btn.anchor_bottom = 0.5
		btn.offset_left = 0
		btn.offset_top = 0
		btn.font_size = 48
		print("Centering and resizing: " + name)
	
	# Connect signals
	$PlayButton.pressed.connect(_on_play_pressed)
	$SettingsButton.pressed.connect(_on_settings_pressed)
	$QuitButton.pressed.connect(_on_quit_pressed)

func _on_play_pressed() -> void:
	var has_account = has_player_account()
	if has_account:
		print("Player has account - starting game...")
		enter_game()
	else:
		print("New player - showing character selection...")
		show_character_selection()

func _on_settings_pressed() -> void:
	print("Settings button pressed")

func _on_quit_pressed() -> void:
	get_tree().quit()

func has_player_account() -> bool:
	return false

func enter_game() -> void:
	get_tree().change_scene_to_file("res://vinland_3d.tscn")

func show_character_selection() -> void:
	var char_scene = preload("res://ui_character_selection.tscn")
	get_tree().root.get_node("Node2D").add_child(char_scene)

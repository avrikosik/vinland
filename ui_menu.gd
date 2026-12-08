extends Control

class_name MenuSystem

var main_menu_visible: bool = true
var character_selection_visible: bool = false

func _ready() -> void:
	# Initially show main menu
	show_main_menu()
	# Set as root viewport's fullscreen control
	get_viewport().gui_root.add_child(self)
	self.visible = true

func show_main_menu() -> void:
	main_menu_visible = true
	character_selection_visible = false
	visible = true
	# Hide any character selection UI if visible
	if character_selection_visible:
		hide_character_selection()
	# Create main menu buttons if not already created
	# This is where we'd set up the Play, Settings, Quit buttons

func hide_main_menu() -> void:
	main_menu_visible = false
	visible = false

func show_character_selection() -> void:
	main_menu_visible = false
	character_selection_visible = true
	visible = true
	# Create character selection UI
	# Classes 1-3 (Archer, Swordsman, Spearman) are available
	# Classes 4-8 are locked initially

func hide_character_selection() -> void:
	character_selection_visible = false
	visible = false

func on_play_pressed() -> void:
	# Check if player has account
	var has_account = false  # In real game, check saved data/login
	
	if has_account:
		# Enter game directly
		print("Player has account - starting game...")
		enter_game_directly()
	else:
		# Show character selection
		print("New player - showing character selection...")
		show_character_selection()

func on_settings_pressed() -> void:
	print("Settings button pressed")
	# TODO: Open settings menu

func on_quit_pressed() -> void:
	get_tree().quit()

func has_player_account() -> bool:
	# Check if player data exists
	# For now, return false (new player)
	# In a real game, this would check saved data, login status, etc.
	return false

func enter_game_directly() -> void:
	print("Entering game...")
	# Change to the game scene
	get_tree().change_scene_to_file("res://vinland_3d.tscn")

func unlock_remaining_classes() -> void:
	print("Classes 4-8 unlocked!")
	# In a real game, this would persist the unlock state
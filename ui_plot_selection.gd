extends Control
class_name PlotSelectionUI

const GAME_SCENE: String = "res://vinland_3d.tscn"
const CHARACTER_SELECTION_SCENE: String = "res://ui_character_selection.tscn"
const MENU_SCENE: String = "res://ui_main_menu.tscn"

@onready var _plots_list: VBoxContainer = $Center/VBoxContainer/PlotsList
@onready var _class_label: Label = $Center/VBoxContainer/ClassLabel

var _selected: int = 0
var _rows: Array = []

func _ready() -> void:
	var plots: Array = GameState.get_plots()
	_selected = GameState.get_selected_plot_index()
	for i: int in range(plots.size()):
		var plot: Dictionary = plots[i] as Dictionary
		var button: Button = Button.new()
		button.toggle_mode = true
		button.custom_minimum_size = Vector2(520, 54)
		button.add_theme_font_size_override("font_size", 24)
		button.text = "%s  -  %s" % [str(plot.get("name", "Plot")), GameState.twist_label(str(plot.get("twist", "clear")))]
		button.pressed.connect(_on_row_pressed.bind(i))
		_plots_list.add_child(button)
		_rows.append(button)
		button.set_pressed_no_signal(i == _selected)
	_update_class_label()
	($Center/VBoxContainer/ChangeClassButton as Button).pressed.connect(_on_change_class_pressed)
	($Center/VBoxContainer/ContinueButton as Button).pressed.connect(_on_continue_pressed)
	($Center/VBoxContainer/BackButton as Button).pressed.connect(_on_back_pressed)

func _on_row_pressed(index: int) -> void:
	_selected = index
	for j: int in range(_rows.size()):
		(_rows[j] as Button).set_pressed_no_signal(j == index)

func _on_continue_pressed() -> void:
	GameState.set_selected_plot_index(_selected)
	var plot: Dictionary = GameState.selected_plot()
	print("Starting plot: ", str(plot.get("name", "")), " (", str(plot.get("twist", "")), ")")
	# Choosing a plot also means choosing your profession anew.
	print("Choosing profession for this plot...")
	get_tree().change_scene_to_file(CHARACTER_SELECTION_SCENE)

func _update_class_label() -> void:
	var chosen: String = GameState.get_chosen_class()
	if chosen == "":
		_class_label.text = "You play as: — (pick a class)"
	else:
		_class_label.text = "You play as: " + chosen

func _on_change_class_pressed() -> void:
	GameState.set_selected_plot_index(_selected)
	print("Changing class...")
	get_tree().change_scene_to_file(CHARACTER_SELECTION_SCENE)

func _on_back_pressed() -> void:
	get_tree().change_scene_to_file(MENU_SCENE)

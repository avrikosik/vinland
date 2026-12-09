extends Control
class_name PlotTwistUI

const MENU_SCENE: String = "res://ui_main_menu.tscn"

@onready var _name_edit: LineEdit = $Center/VBoxContainer/NameEdit
@onready var _twist_option: OptionButton = $Center/VBoxContainer/TwistOption
@onready var _status: Label = $Center/VBoxContainer/StatusLabel
@onready var _plots_title: Label = $Center/VBoxContainer/PlotsTitle
@onready var _plots_list: VBoxContainer = $Center/VBoxContainer/PlotsList

func _ready() -> void:
	for i: int in range(GameState.TWIST_CHOICE_IDS.size()):
		_twist_option.add_item(GameState.twist_label(GameState.TWIST_CHOICE_IDS[i]), i)
	_twist_option.selected = 0
	($Center/VBoxContainer/AddButton as Button).pressed.connect(_on_add_pressed)
	($Center/VBoxContainer/BackButton as Button).pressed.connect(_on_back_pressed)
	_refresh_plots()

func _refresh_plots() -> void:
	for child: Node in _plots_list.get_children():
		_plots_list.remove_child(child)
		child.free()
	var plots: Array = GameState.get_plots()
	_plots_title.text = "YOUR PLOTS (%d/%d)" % [plots.size(), GameState.MAX_PLOTS]
	for i: int in range(plots.size()):
		var plot: Dictionary = plots[i] as Dictionary
		var row: HBoxContainer = HBoxContainer.new()
		row.add_theme_constant_override("separation", 10)
		var label: Label = Label.new()
		label.text = "- %s  (%s)" % [str(plot.get("name", "Plot")), GameState.twist_label(str(plot.get("twist", "clear")))]
		label.add_theme_font_size_override("font_size", 22)
		label.add_theme_color_override("font_color", Color(0.93, 0.9, 0.82))
		label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var delete_button: Button = Button.new()
		delete_button.text = "DELETE"
		delete_button.add_theme_font_size_override("font_size", 20)
		delete_button.custom_minimum_size = Vector2(130, 44)
		delete_button.disabled = plots.size() <= 1
		delete_button.pressed.connect(_on_delete_pressed.bind(i))
		row.add_child(label)
		row.add_child(delete_button)
		_plots_list.add_child(row)

func _set_status(text: String, color: Color) -> void:
	_status.text = text
	_status.add_theme_color_override("font_color", color)

func _on_add_pressed() -> void:
	var twist_id: String = GameState.TWIST_CHOICE_IDS[_twist_option.selected]
	if GameState.add_plot(_name_edit.text, twist_id):
		_set_status("Plot added! Press PLAY in the lobby to choose it.", Color(0.55, 0.95, 0.55))
		_name_edit.text = ""
	else:
		_set_status("Maximum %d plots! Delete an old plot first." % GameState.MAX_PLOTS, Color(1.0, 0.55, 0.45))
	_refresh_plots()

func _on_delete_pressed(index: int) -> void:
	if GameState.delete_plot(index):
		_set_status("Plot deleted.", Color(0.55, 0.95, 0.55))
	else:
		_set_status("You must keep at least one plot.", Color(1.0, 0.55, 0.45))
	_refresh_plots()

func _on_back_pressed() -> void:
	get_tree().change_scene_to_file(MENU_SCENE)

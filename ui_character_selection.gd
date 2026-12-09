extends Control
class_name CharacterSelectionUI

const SAVE_PATH: String = "user://save.cfg"
const GAME_SCENE: String = "res://vinland_3d.tscn"
const MENU_SCENE: String = "res://ui_main_menu.tscn"

const BUTTON_NAMES: Array[String] = ["ArcherButton", "SwordsmanButton", "SpearmanButton", "NinjaButton", "AxemanButton", "WizardButton", "ForestChildButton", "DragonKidButton"]
const CLASS_NAMES: Array[String] = ["Archer", "Swordsman", "Spearman", "Ninja", "Axeman", "Wizard", "Forest Child", "Dragon Kid"]
const CLASS_TEXTS: Array[String] = ["1. Archer", "2. Swordsman", "3. Spearman", "4. Ninja", "5. Axeman", "6. Wizard", "7. Forest Child", "8. Dragon Kid"]
const FIRST_LOCKED_INDEX: int = 3

var _save: ConfigFile = ConfigFile.new()

func _ready() -> void:
	_save.load(SAVE_PATH)
	var unlocked: bool = bool(_save.get_value("player", "classes_unlocked", false))
	for i: int in range(BUTTON_NAMES.size()):
		var button: Button = get_node("Center/VBoxContainer/" + BUTTON_NAMES[i]) as Button
		button.pressed.connect(_on_class_pressed.bind(CLASS_NAMES[i]))
		if i >= FIRST_LOCKED_INDEX and not unlocked:
			button.disabled = true
	($Center/VBoxContainer/BackButton as Button).pressed.connect(_on_back_pressed)

func _on_class_pressed(chosen: String) -> void:
	print("Selected: ", chosen)
	if chosen == "Spearman":
		unlock_remaining_classes()
	_save.set_value("player", "chosen_class", chosen)
	_save.save(SAVE_PATH)
	Engine.set_meta("selected_class", chosen)
	get_tree().change_scene_to_file(GAME_SCENE)

func unlock_remaining_classes() -> void:
	_save.set_value("player", "classes_unlocked", true)
	_save.save(SAVE_PATH)
	for i: int in range(FIRST_LOCKED_INDEX, BUTTON_NAMES.size()):
		var button: Button = get_node("Center/VBoxContainer/" + BUTTON_NAMES[i]) as Button
		button.disabled = false
		button.text = CLASS_TEXTS[i]
	print("Classes 4-8 unlocked!")

func _on_back_pressed() -> void:
	get_tree().change_scene_to_file(MENU_SCENE)

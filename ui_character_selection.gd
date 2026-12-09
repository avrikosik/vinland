extends Control
class_name CharacterSelectionUI

const GAME_SCENE: String = "res://vinland_3d.tscn"
const PLOT_SELECTION_SCENE: String = "res://ui_plot_selection.tscn"

const BUTTON_NAMES: Array[String] = ["ArcherButton", "SwordsmanButton", "SpearmanButton", "NinjaButton", "AxemanButton", "WizardButton", "ForestChildButton", "DragonKidButton"]
const CLASS_NAMES: Array[String] = ["Archer", "Swordsman", "Spearman", "Ninja", "Axeman", "Wizard", "Forest Child", "Dragon Kid"]
const CLASS_TEXTS: Array[String] = ["1. Archer", "2. Swordsman", "3. Spearman", "4. Ninja", "5. Axeman", "6. Wizard", "7. Forest Child", "8. Dragon Kid"]
const FIRST_LOCKED_INDEX: int = 3

func _ready() -> void:
	var unlocked: bool = GameState.are_classes_unlocked()
	for i: int in range(BUTTON_NAMES.size()):
		var button: Button = get_node("Center/VBoxContainer/" + BUTTON_NAMES[i]) as Button
		button.pressed.connect(_on_class_pressed.bind(CLASS_NAMES[i]))
		if i >= FIRST_LOCKED_INDEX and not unlocked:
			button.disabled = true
		elif i >= FIRST_LOCKED_INDEX:
			button.text = CLASS_TEXTS[i]
			button.disabled = false
		if CLASS_NAMES[i] == GameState.get_chosen_class() and GameState.get_chosen_class() != "":
			button.text = CLASS_TEXTS[i] + "  [current]"
	($Center/VBoxContainer/BackButton as Button).pressed.connect(_on_back_pressed)

func _on_class_pressed(chosen: String) -> void:
	print("Selected: ", chosen)
	if chosen == "Spearman":
		unlock_remaining_classes()
	# Chosen once: from now on PLAY continues with this class automatically.
	GameState.set_chosen_class(chosen)
	Engine.set_meta("selected_class", chosen)
	get_tree().change_scene_to_file(GAME_SCENE)

func unlock_remaining_classes() -> void:
	GameState.set_classes_unlocked(true)
	for i: int in range(FIRST_LOCKED_INDEX, BUTTON_NAMES.size()):
		var button: Button = get_node("Center/VBoxContainer/" + BUTTON_NAMES[i]) as Button
		button.disabled = false
		button.text = CLASS_TEXTS[i]
	print("Classes 4-8 unlocked!")

func _on_back_pressed() -> void:
	get_tree().change_scene_to_file(PLOT_SELECTION_SCENE)

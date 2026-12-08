extends Control

class_name CharacterSelectionUI

func _ready() -> void:
	# Set up class buttons with locked status
	# Classes 4-8 are locked initially (from third one others are closed)
	$NinjaButton.disabled = true
	$AxemanButton.disabled = true
	$WizardButton.disabled = true
	$ForestChildButton.disabled = true
	$DragonKidButton.disabled = true
	
	# Connect button signals
	$ArcherButton.pressed.connect(_on_archer_pressed)
	$SwordsmanButton.pressed.connect(_on_swordsman_pressed)
	$SpearmanButton.pressed.connect(_on_spearman_pressed)

func _on_archer_pressed() -> void:
	print("Selected: Archer")
	# TODO: Start game as Archer class

func _on_swordsman_pressed() -> void:
	print("Selected: Swordsman")
	# TODO: Start game as Swordsman class

func _on_spearman_pressed() -> void:
	print("Selected: Spearman")
	# TODO: Start game as Spearman class
	# After selecting Spearman, unlock remaining classes
	unlock_remaining_classes()

func unlock_remaining_classes() -> void:
	$NinjaButton.disabled = false
	$AxemanButton.disabled = false
	$WizardButton.disabled = false
	$ForestChildButton.disabled = false
	$DragonKidButton.disabled = false
	# Update button texts to show they're now available
	$NinjaButton.text = "4. Ninja"
	$AxemanButton.text = "5. Axeman"
	$WizardButton.text = "6. Wizard"
	$ForestChildButton.text = "7. Forest Child"
	$DragonKidButton.text = "8. Dragon Kid"
	
	print("Classes 4-8 unlocked!")
extends Control
class_name MainMenuUI

const SETTINGS_PATH: String = "user://settings.cfg"
const SAVE_PATH: String = "user://save.cfg"
const GAME_SCENE: String = "res://vinland_3d.tscn"
const CHARACTER_SELECTION_SCENE: String = "res://ui_character_selection.tscn"

@onready var _center: CenterContainer = $Center
@onready var _settings_panel: PanelContainer = $SettingsPanel
@onready var _twist_status: Label = $Center/VBoxContainer/TwistStatus
@onready var _fullscreen_check: CheckBox = $SettingsPanel/VBoxContainer/FullscreenCheck
@onready var _vsync_check: CheckBox = $SettingsPanel/VBoxContainer/VSyncCheck
@onready var _volume_slider: HSlider = $SettingsPanel/VBoxContainer/VolumeSlider
@onready var _sensitivity_slider: HSlider = $SettingsPanel/VBoxContainer/SensitivitySlider

var _settings: ConfigFile = ConfigFile.new()

func _ready() -> void:
	_load_settings()
	_apply_settings_to_controls()
	_apply_display_and_audio()
	_update_twist_status()
	($Center/VBoxContainer/PlayButton as Button).pressed.connect(_on_play_pressed)
	($Center/VBoxContainer/PlotTwistButton as Button).pressed.connect(_on_plot_twist_pressed)
	($Center/VBoxContainer/SettingsButton as Button).pressed.connect(_on_settings_pressed)
	($Center/VBoxContainer/QuitButton as Button).pressed.connect(_on_quit_pressed)
	($SettingsPanel/VBoxContainer/BackButton as Button).pressed.connect(_on_settings_back_pressed)
	_fullscreen_check.toggled.connect(_on_fullscreen_toggled)
	_vsync_check.toggled.connect(_on_vsync_toggled)
	_volume_slider.value_changed.connect(_on_volume_changed)
	_sensitivity_slider.value_changed.connect(_on_sensitivity_changed)

func _load_settings() -> void:
	var err: Error = _settings.load(SETTINGS_PATH)
	if err != OK:
		print("No saved settings yet, using defaults.")

func _apply_settings_to_controls() -> void:
	_fullscreen_check.set_pressed_no_signal(bool(_settings.get_value("display", "fullscreen", false)))
	_vsync_check.set_pressed_no_signal(bool(_settings.get_value("display", "vsync", true)))
	_volume_slider.set_value_no_signal(float(_settings.get_value("audio", "volume", 80.0)))
	_sensitivity_slider.set_value_no_signal(float(_settings.get_value("mouse", "sensitivity", 1.0)))

func _apply_display_and_audio() -> void:
	if _fullscreen_check.button_pressed:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	if _vsync_check.button_pressed:
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED)
	else:
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	var volume_linear: float = clampf(_volume_slider.value / 100.0, 0.001, 1.0)
	AudioServer.set_bus_volume_db(0, linear_to_db(volume_linear))

func _save_setting(section: String, key: String, value: Variant) -> void:
	_settings.set_value(section, key, value)
	_settings.save(SETTINGS_PATH)

func _on_fullscreen_toggled(on: bool) -> void:
	_apply_display_and_audio()
	_save_setting("display", "fullscreen", on)

func _on_vsync_toggled(on: bool) -> void:
	_apply_display_and_audio()
	_save_setting("display", "vsync", on)

func _on_volume_changed(value: float) -> void:
	_apply_display_and_audio()
	_save_setting("audio", "volume", value)

func _on_sensitivity_changed(value: float) -> void:
	_save_setting("mouse", "sensitivity", value)

func _on_play_pressed() -> void:
	if has_player_account():
		print("Player has account - starting game...")
		enter_game()
	else:
		print("New player - showing character selection...")
		get_tree().change_scene_to_file(CHARACTER_SELECTION_SCENE)

func _on_plot_twist_pressed() -> void:
	var current: bool = false
	if Engine.has_meta("plot_twist"):
		current = bool(Engine.get_meta("plot_twist"))
	Engine.set_meta("plot_twist", not current)
	_update_twist_status()
	print("Plot Twist ", "ON - the storm comes for Vinland" if not current else "OFF")

func _update_twist_status() -> void:
	var on: bool = false
	if Engine.has_meta("plot_twist"):
		on = bool(Engine.get_meta("plot_twist"))
	_twist_status.text = "Plot Twist: ON - the storm comes for Vinland" if on else "Plot Twist: OFF"

func _on_settings_pressed() -> void:
	_center.visible = false
	_settings_panel.visible = true

func _on_settings_back_pressed() -> void:
	_settings_panel.visible = false
	_center.visible = true

func _on_quit_pressed() -> void:
	get_tree().quit()

func has_player_account() -> bool:
	var save: ConfigFile = ConfigFile.new()
	if save.load(SAVE_PATH) != OK:
		return false
	return String(save.get_value("player", "chosen_class", "")) != ""

func enter_game() -> void:
	get_tree().change_scene_to_file(GAME_SCENE)

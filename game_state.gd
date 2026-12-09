class_name GameState
extends RefCounted

## Persistent player/story data shared by the lobby, plot selection,
## character selection and the 3D world. Everything lives in user://save.cfg.
## Plots (storylines): the first one is always "The Old Saga".
## The player can add new plots with the PLOT TWIST button, up to MAX_PLOTS.
## To add more than that, an old plot must be deleted first.

const SAVE_PATH: String = "user://save.cfg"
const MAX_PLOTS: int = 5

const TWIST_IDS: Array[String] = ["clear", "storm", "blood_moon", "winter", "dragon"]
const TWIST_CHOICE_IDS: Array[String] = ["storm", "blood_moon", "winter", "dragon"]

static func twist_label(twist_id: String) -> String:
	match twist_id:
		"storm":
			return "Storm over Vinland"
		"blood_moon":
			return "Blood Moon"
		"winter":
			return "Eternal Winter"
		"dragon":
			return "Dragon's Wrath"
		_:
			return "Clear Sky (Old Saga)"

static func default_plot_name(twist_id: String) -> String:
	match twist_id:
		"storm":
			return "Storm Saga"
		"blood_moon":
			return "Blood Moon Saga"
		"winter":
			return "Winter Saga"
		"dragon":
			return "Dragon Saga"
		_:
			return "New Saga"

static func _load_save() -> ConfigFile:
	var config: ConfigFile = ConfigFile.new()
	config.load(SAVE_PATH)
	return config

static func _string_array_value(config: ConfigFile, section: String, key: String, fallback: PackedStringArray) -> PackedStringArray:
	var value: Variant = config.get_value(section, key, fallback)
	if value is PackedStringArray:
		return value as PackedStringArray
	if value is Array:
		var source: Array = value as Array
		var result: PackedStringArray = PackedStringArray()
		for i: int in range(source.size()):
			result.append(str(source[i]))
		return result
	return fallback

static func get_plots() -> Array:
	var config: ConfigFile = _load_save()
	var names: PackedStringArray = _string_array_value(config, "plots", "names", PackedStringArray(["The Old Saga"]))
	var twists: PackedStringArray = _string_array_value(config, "plots", "twists", PackedStringArray(["clear"]))
	var result: Array = []
	var count: int = mini(names.size(), twists.size())
	for i: int in range(count):
		result.append({"name": names[i], "twist": twists[i]})
	if result.is_empty():
		result.append({"name": "The Old Saga", "twist": "clear"})
	return result

static func save_plots(plots: Array) -> void:
	var config: ConfigFile = _load_save()
	var names: PackedStringArray = PackedStringArray()
	var twists: PackedStringArray = PackedStringArray()
	var count: int = mini(plots.size(), MAX_PLOTS)
	for i: int in range(count):
		var plot: Dictionary = plots[i] as Dictionary
		names.append(str(plot.get("name", "New Saga")))
		twists.append(str(plot.get("twist", "clear")))
	if names.is_empty():
		names.append("The Old Saga")
		twists.append("clear")
	config.set_value("plots", "names", names)
	config.set_value("plots", "twists", twists)
	config.save(SAVE_PATH)

static func add_plot(plot_name: String, twist_id: String) -> bool:
	var plots: Array = get_plots()
	if plots.size() >= MAX_PLOTS:
		return false
	var clean_name: String = plot_name.strip_edges()
	if clean_name == "":
		clean_name = default_plot_name(twist_id)
	plots.append({"name": clean_name, "twist": twist_id})
	save_plots(plots)
	return true

static func delete_plot(index: int) -> bool:
	var plots: Array = get_plots()
	if plots.size() <= 1 or index < 0 or index >= plots.size():
		return false
	plots.remove_at(index)
	save_plots(plots)
	var selected: int = get_selected_plot_index()
	if selected >= plots.size():
		set_selected_plot_index(plots.size() - 1)
	elif selected == index:
		set_selected_plot_index(mini(index, plots.size() - 1))
	return true

static func get_selected_plot_index() -> int:
	var config: ConfigFile = _load_save()
	var index: int = int(config.get_value("plots", "selected_index", 0))
	return clampi(index, 0, get_plots().size() - 1)

static func set_selected_plot_index(index: int) -> void:
	var config: ConfigFile = _load_save()
	config.set_value("plots", "selected_index", clampi(index, 0, get_plots().size() - 1))
	config.save(SAVE_PATH)

static func selected_plot() -> Dictionary:
	var plots: Array = get_plots()
	return plots[get_selected_plot_index()] as Dictionary

static func get_chosen_class() -> String:
	return str(_load_save().get_value("player", "chosen_class", ""))

static func set_chosen_class(chosen: String) -> void:
	var config: ConfigFile = _load_save()
	config.set_value("player", "chosen_class", chosen)
	config.save(SAVE_PATH)

static func are_classes_unlocked() -> bool:
	return bool(_load_save().get_value("player", "classes_unlocked", false))

static func set_classes_unlocked(unlocked: bool) -> void:
	var config: ConfigFile = _load_save()
	config.set_value("player", "classes_unlocked", unlocked)
	config.save(SAVE_PATH)

static func reset_progress() -> void:
	DirAccess.remove_absolute(SAVE_PATH)

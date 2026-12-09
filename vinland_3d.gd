extends Node3D
class_name VinlandWorld

const WALL_HALF: float = 26.0
const OWN_HOME_CENTER: Vector2 = Vector2(-15.0, 17.0)
const OWN_HOME_SIZE: Vector2 = Vector2(6.4, 5.4)

func _ready() -> void:
	_build_world()
	_spawn_player()
	_apply_selected_twist()

func _apply_selected_twist() -> void:
	var plot: Dictionary = GameState.selected_plot()
	var twist_id: String = str(plot.get("twist", "clear"))
	var plot_name: String = str(plot.get("name", "The Old Saga"))
	# Backwards compatibility with the old storm toggle.
	if twist_id == "clear" and Engine.has_meta("plot_twist") and bool(Engine.get_meta("plot_twist")):
		twist_id = "storm"
	if twist_id == "clear":
		print("Plot: ", plot_name, " (clear sky)")
		return
	print("PLOT TWIST ACTIVE: ", plot_name, " - ", GameState.twist_label(twist_id))
	match twist_id:
		"storm":
			_apply_storm_twist()
		"blood_moon":
			_apply_blood_moon_twist()
		"winter":
			_apply_winter_twist()
		"dragon":
			_apply_dragon_twist()
		_:
			pass

func _set_sun(energy: float, color: Color) -> void:
	var sun: DirectionalLight3D = get_node_or_null("Northern sunlight") as DirectionalLight3D
	if sun != null:
		sun.light_energy = energy
		sun.light_color = color

func _set_atmosphere(ambient_energy: float, ambient_color: Color, fog_enabled: bool, fog_color: Color, fog_density: float, sky_top: Color, sky_horizon: Color, ground_bottom: Color, ground_horizon: Color) -> void:
	for child: Node in get_children():
		var world_env: WorldEnvironment = child as WorldEnvironment
		if world_env != null and world_env.environment != null:
			var env: Environment = world_env.environment
			env.ambient_light_energy = ambient_energy
			env.ambient_light_color = ambient_color
			env.fog_enabled = fog_enabled
			env.fog_light_color = fog_color
			env.fog_density = fog_density
			if env.sky != null and env.sky.sky_material is ProceduralSkyMaterial:
				var sky_mat: ProceduralSkyMaterial = env.sky.sky_material as ProceduralSkyMaterial
				sky_mat.sky_top_color = sky_top
				sky_mat.sky_horizon_color = sky_horizon
				sky_mat.ground_bottom_color = ground_bottom
				sky_mat.ground_horizon_color = ground_horizon
			break

func _apply_storm_twist() -> void:
	_set_sun(0.4, Color(0.55, 0.65, 0.85))
	_set_atmosphere(0.3, Color(0.3, 0.35, 0.45), true, Color(0.25, 0.3, 0.4), 0.015, Color(0.05, 0.08, 0.15), Color(0.25, 0.3, 0.42), Color(0.04, 0.06, 0.08), Color(0.18, 0.22, 0.3))

func _apply_blood_moon_twist() -> void:
	_set_sun(0.35, Color(0.9, 0.3, 0.22))
	_set_atmosphere(0.28, Color(0.42, 0.18, 0.16), true, Color(0.3, 0.12, 0.1), 0.012, Color(0.08, 0.02, 0.05), Color(0.45, 0.12, 0.1), Color(0.05, 0.02, 0.03), Color(0.25, 0.08, 0.08))
	_add_glowing_moon(Color(0.9, 0.15, 0.1))

func _apply_winter_twist() -> void:
	_set_sun(0.85, Color(0.85, 0.9, 1.0))
	_set_atmosphere(0.75, Color(0.65, 0.72, 0.85), true, Color(0.82, 0.87, 0.94), 0.02, Color(0.35, 0.45, 0.62), Color(0.85, 0.89, 0.95), Color(0.5, 0.55, 0.62), Color(0.78, 0.83, 0.9))
	var snow_mat: StandardMaterial3D = _mat(Color(0.86, 0.9, 0.95), 0.95)
	for node_name: String in ["Ground", "Village plaza"]:
		var node: Node = get_node_or_null(node_name)
		var mesh_instance: MeshInstance3D = node as MeshInstance3D
		if mesh_instance != null:
			mesh_instance.material_override = snow_mat

func _apply_dragon_twist() -> void:
	_set_sun(1.1, Color(1.0, 0.5, 0.25))
	_set_atmosphere(0.4, Color(0.55, 0.3, 0.18), true, Color(0.45, 0.22, 0.12), 0.01, Color(0.18, 0.05, 0.04), Color(0.85, 0.35, 0.12), Color(0.1, 0.04, 0.03), Color(0.4, 0.18, 0.1))

func _add_glowing_moon(color: Color) -> void:
	var moon: MeshInstance3D = MeshInstance3D.new()
	moon.name = "Blood moon"
	var mesh: SphereMesh = SphereMesh.new()
	mesh.radius = 5.0
	mesh.height = 10.0
	moon.mesh = mesh
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.albedo_color = color
	mat.emission_enabled = true
	mat.emission = color
	mat.emission_energy_multiplier = 2.0
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	moon.material_override = mat
	moon.position = Vector3(25, 38, -70)
	add_child(moon)

func _spawn_player() -> void:
	var player_scene: PackedScene = load("res://player.tscn")
	var player: Node3D = player_scene.instantiate() as Node3D
	player.name = "Player"
	# Spawn inside your own old house, facing the door (toward the village center).
	var forward2: Vector2 = (Vector2.ZERO - OWN_HOME_CENTER).normalized()
	var spawn: Vector3 = Vector3(OWN_HOME_CENTER.x, 0.25, OWN_HOME_CENTER.y) - Vector3(forward2.x, 0.0, forward2.y) * 0.8
	player.position = spawn
	player.rotation.y = atan2(-forward2.x, -forward2.y)
	add_child(player)

func _mat(color: Color, roughness: float = 0.9) -> StandardMaterial3D:
	var material: StandardMaterial3D = StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = roughness
	return material

func _box(parent: Node3D, object_name: String, object_position: Vector3, size: Vector3, material: Material, collide: bool = true, rot_y: float = 0.0) -> MeshInstance3D:
	var instance: MeshInstance3D = MeshInstance3D.new()
	instance.name = object_name
	var mesh: BoxMesh = BoxMesh.new()
	mesh.size = size
	instance.mesh = mesh
	instance.material_override = material
	instance.position = object_position
	instance.rotation.y = rot_y
	parent.add_child(instance)
	if collide:
		var body: StaticBody3D = StaticBody3D.new()
		body.name = "%s Collision" % object_name
		body.position = object_position
		body.rotation.y = rot_y
		var shape_node: CollisionShape3D = CollisionShape3D.new()
		var box_shape: BoxShape3D = BoxShape3D.new()
		box_shape.size = size
		shape_node.shape = box_shape
		body.add_child(shape_node)
		parent.add_child(body)
	return instance

func _cylinder(parent: Node3D, object_name: String, object_position: Vector3, radius: float, height: float, material: Material, radial_segments: int = 12, top_radius: float = -1.0, collide: bool = true) -> MeshInstance3D:
	var instance: MeshInstance3D = MeshInstance3D.new()
	instance.name = object_name
	var mesh: CylinderMesh = CylinderMesh.new()
	mesh.top_radius = radius if top_radius < 0.0 else top_radius
	mesh.bottom_radius = radius
	mesh.height = height
	mesh.radial_segments = radial_segments
	instance.mesh = mesh
	instance.material_override = material
	instance.position = object_position
	parent.add_child(instance)
	if collide:
		var body: StaticBody3D = StaticBody3D.new()
		body.name = "%s Collision" % object_name
		body.position = object_position
		var shape_node: CollisionShape3D = CollisionShape3D.new()
		var cyl_shape: CylinderShape3D = CylinderShape3D.new()
		cyl_shape.radius = radius
		cyl_shape.height = height
		shape_node.shape = cyl_shape
		body.add_child(shape_node)
		parent.add_child(body)
	return instance

func _prism_roof(parent: Node3D, object_name: String, object_position: Vector3, size: Vector3, material: Material) -> MeshInstance3D:
	var instance: MeshInstance3D = MeshInstance3D.new()
	instance.name = object_name
	var mesh: PrismMesh = PrismMesh.new()
	mesh.size = size
	mesh.left_to_right = 0.5
	instance.mesh = mesh
	instance.material_override = material
	instance.position = object_position
	parent.add_child(instance)
	return instance

func _tree(parent: Node3D, tree_position: Vector3, size: float, trunk: Material, leaves: Material) -> void:
	_cylinder(parent, "Pine trunk", tree_position + Vector3(0, size * 0.32, 0), size * 0.09, size * 0.65, trunk, 7)
	for tier: int in range(3):
		var tier_height: float = size * (0.52 + tier * 0.22)
		_cylinder(parent, "Evergreen crown", tree_position + Vector3(0, tier_height, 0), size * (0.39 - tier * 0.085), size * 0.68, leaves, 8, 0.02, false)

func _create_house(center2: Vector2, width: float, depth: float, wall_h: float, enterable: bool) -> Node3D:
	var root: Node3D = Node3D.new()
	root.name = "House" if enterable else "Closed house"
	var forward2: Vector2 = (-center2).normalized()
	root.position = Vector3(center2.x, 0.0, center2.y)
	root.rotation.y = atan2(forward2.x, forward2.y)
	add_child(root)

	var wood: StandardMaterial3D = _mat(Color(0.42, 0.29, 0.17))
	var wood_dark: StandardMaterial3D = _mat(Color(0.24, 0.16, 0.10))
	var roof_mat: StandardMaterial3D = _mat(Color(0.30, 0.17, 0.12))
	var floor_mat: StandardMaterial3D = _mat(Color(0.35, 0.25, 0.16))
	var stone_mat: StandardMaterial3D = _mat(Color(0.45, 0.44, 0.40))
	var dark_mat: StandardMaterial3D = _mat(Color(0.08, 0.07, 0.06))
	var thickness: float = 0.3

	# Floor (visual only; the ground below carries the player).
	_box(root, "House floor", Vector3(0, 0.06, 0), Vector3(width, 0.12, depth), floor_mat, false)
	if not enterable:
		_box(root, "Stone footing", Vector3(0, 0.15, 0), Vector3(width + 0.3, 0.3, depth + 0.3), stone_mat, true)

	# Back wall (-Z local) and side walls.
	_box(root, "Back wall", Vector3(0, wall_h * 0.5, -depth * 0.5 + thickness * 0.5), Vector3(width, wall_h, thickness), wood)
	_box(root, "Left wall", Vector3(-width * 0.5 + thickness * 0.5, wall_h * 0.5, 0), Vector3(thickness, wall_h, depth), wood)
	_box(root, "Right wall", Vector3(width * 0.5 - thickness * 0.5, wall_h * 0.5, 0), Vector3(thickness, wall_h, depth), wood)

	var front_z: float = depth * 0.5 - thickness * 0.5
	if enterable:
		# Front wall with a real doorway gap (1.5 wide, 2.4 high) + lintel above it.
		var door_w: float = 1.5
		var door_h: float = 2.4
		var seg_w: float = (width - door_w) * 0.5
		_box(root, "Front wall left", Vector3(-door_w * 0.5 - seg_w * 0.5, wall_h * 0.5, front_z), Vector3(seg_w, wall_h, thickness), wood)
		_box(root, "Front wall right", Vector3(door_w * 0.5 + seg_w * 0.5, wall_h * 0.5, front_z), Vector3(seg_w, wall_h, thickness), wood)
		_box(root, "Door lintel", Vector3(0, door_h + (wall_h - door_h) * 0.5, front_z), Vector3(door_w, wall_h - door_h, thickness), wood_dark)
		# Open door panel folded flat against the inside front wall.
		_box(root, "Open door", Vector3(-door_w * 0.5 - 0.75, 1.15, front_z - 0.28), Vector3(1.5, 2.3, 0.1), wood_dark, false)
	else:
		_box(root, "Front wall", Vector3(0, wall_h * 0.5, front_z), Vector3(width, wall_h, thickness), wood)
		# Locked door panel: looks like a door, but the wall collision keeps you out.
		_box(root, "Locked door", Vector3(0, 1.15, front_z + 0.22), Vector3(1.3, 2.3, 0.12), wood_dark, false)
		_box(root, "Door step", Vector3(0, 0.09, front_z + 0.7), Vector3(1.8, 0.18, 0.8), stone_mat, false)

	# Dark windows on the front wall.
	_box(root, "Front window left", Vector3(-width * 0.28, 1.7, front_z + 0.18), Vector3(0.9, 0.9, 0.08), dark_mat, false)
	_box(root, "Front window right", Vector3(width * 0.28, 1.7, front_z + 0.18), Vector3(0.9, 0.9, 0.08), dark_mat, false)

	# Gabled roof.
	var roof_h: float = 1.9
	_prism_roof(root, "House roof", Vector3(0, wall_h + roof_h * 0.5 - 0.02, 0), Vector3(width + 1.0, roof_h, depth + 1.0), roof_mat)

	if enterable:
		# Your old home: simple furniture, a fireplace and warm lamplight.
		_box(root, "Chimney", Vector3(width * 0.25, wall_h + 1.5, -depth * 0.2), Vector3(0.5, 1.4, 0.5), stone_mat, false)
		_box(root, "Fireplace", Vector3(0, 0.85, -depth * 0.5 + 0.45), Vector3(1.5, 1.7, 0.5), stone_mat)
		_box(root, "Fireplace opening", Vector3(0, 0.55, -depth * 0.5 + 0.72), Vector3(0.8, 0.8, 0.08), dark_mat, false)
		var lamp: OmniLight3D = OmniLight3D.new()
		lamp.name = "Hearth light"
		lamp.position = Vector3(0, 2.1, -depth * 0.5 + 1.5)
		lamp.light_color = Color(1.0, 0.72, 0.42)
		lamp.light_energy = 1.6
		lamp.omni_range = 8.0
		root.add_child(lamp)
		# Bed (back-left corner, clear of the door path).
		_box(root, "Bed frame", Vector3(-width * 0.5 + 1.0, 0.32, -depth * 0.5 + 1.25), Vector3(1.2, 0.4, 2.1), wood_dark)
		_box(root, "Bed mattress", Vector3(-width * 0.5 + 1.0, 0.62, -depth * 0.5 + 1.25), Vector3(1.1, 0.3, 2.0), _mat(Color(0.68, 0.62, 0.5)))
		_box(root, "Bed pillow", Vector3(-width * 0.5 + 1.0, 0.8, -depth * 0.5 + 0.55), Vector3(0.8, 0.16, 0.5), _mat(Color(0.8, 0.75, 0.65)), false)
		# Table and stool (back-right corner).
		_box(root, "Table top", Vector3(width * 0.5 - 1.1, 0.95, -depth * 0.5 + 1.1), Vector3(1.5, 0.1, 0.95), wood)
		_box(root, "Table leg", Vector3(width * 0.5 - 1.1, 0.47, -depth * 0.5 + 1.1), Vector3(0.25, 0.9, 0.25), wood_dark)
		_box(root, "Stool", Vector3(width * 0.5 - 2.0, 0.3, -depth * 0.5 + 1.15), Vector3(0.45, 0.6, 0.45), wood_dark)
		# Storage chest and a worn rug in the middle of the room.
		_box(root, "Chest", Vector3(width * 0.5 - 0.55, 0.35, depth * 0.5 - 0.6), Vector3(1.0, 0.7, 0.6), wood_dark)
		_box(root, "Rug", Vector3(0, 0.14, -0.4), Vector3(2.0, 0.04, 1.6), _mat(Color(0.45, 0.22, 0.16)), false)
	return root

func _build_castle() -> void:
	var stone: StandardMaterial3D = _mat(Color(0.43, 0.43, 0.40))
	var pale_stone: StandardMaterial3D = _mat(Color(0.59, 0.56, 0.48))
	var roof_mat: StandardMaterial3D = _mat(Color(0.28, 0.16, 0.12))
	var wood_dark: StandardMaterial3D = _mat(Color(0.20, 0.13, 0.08))
	var window_mat: StandardMaterial3D = _mat(Color(0.10, 0.12, 0.20), 0.4)

	_box(self, "Castle foundation", Vector3(0, 0.07, 0), Vector3(20, 0.15, 16), pale_stone, false)
	_box(self, "Great keep", Vector3(0, 4.15, 0), Vector3(12, 8, 9), pale_stone)
	_prism_roof(self, "Keep roof", Vector3(0, 9.65, 0), Vector3(13, 3.0, 10), roof_mat)
	for tx: float in [-6.0, 6.0]:
		for tz: float in [-4.5, 4.5]:
			_cylinder(self, "Keep turret", Vector3(tx, 5.0, tz), 1.7, 10.0, stone, 10)
			_cylinder(self, "Turret cone roof", Vector3(tx, 11.4, tz), 2.1, 2.8, roof_mat, 10, 0.15, false)
	# Gatehouse on the south face with a heavy (locked) door and a clan banner.
	_box(self, "Castle gatehouse", Vector3(0, 2.75, 5.1), Vector3(4.5, 5.5, 1.2), stone)
	_box(self, "Castle door", Vector3(0, 1.6, 5.78), Vector3(1.8, 3.2, 0.15), wood_dark, false)
	_box(self, "Castle door step", Vector3(0, 0.09, 6.15), Vector3(2.6, 0.18, 0.9), pale_stone, false)
	_box(self, "Clan banner", Vector3(0, 4.35, 5.78), Vector3(1.2, 1.8, 0.08), _mat(Color(0.55, 0.12, 0.10)), false)
	for wx: float in [-3.8, 3.8]:
		_box(self, "Keep window", Vector3(wx, 5.6, 4.56), Vector3(0.9, 1.3, 0.1), window_mat, false)
		_box(self, "Keep window", Vector3(wx, 5.6, -4.56), Vector3(0.9, 1.3, 0.1), window_mat, false)
		_box(self, "Keep window", Vector3(6.06, 5.6, wx * 0.6), Vector3(0.1, 1.3, 0.9), window_mat, false)
		_box(self, "Keep window", Vector3(-6.06, 5.6, wx * 0.6), Vector3(0.1, 1.3, 0.9), window_mat, false)

func _build_village_walls() -> void:
	var stone: StandardMaterial3D = _mat(Color(0.43, 0.43, 0.40))
	var pale_stone: StandardMaterial3D = _mat(Color(0.59, 0.56, 0.48))
	var roof_mat: StandardMaterial3D = _mat(Color(0.28, 0.16, 0.12))
	var wood_dark: StandardMaterial3D = _mat(Color(0.22, 0.14, 0.09))
	var wall_h: float = 5.0
	var wall_t: float = 1.4
	var half: float = WALL_HALF
	var span: float = half * 2.0 + wall_t

	# North, west and east walls (full runs).
	_box(self, "North village wall", Vector3(0, wall_h * 0.5, -half), Vector3(span, wall_h, wall_t), stone)
	_box(self, "West village wall", Vector3(-half, wall_h * 0.5, 0), Vector3(wall_t, wall_h, span), stone)
	_box(self, "East village wall", Vector3(half, wall_h * 0.5, 0), Vector3(wall_t, wall_h, span), stone)
	# South wall in two segments, leaving a 6 m gate opening in the middle.
	var gate_half_gap: float = 3.0
	var seg_len: float = (half + wall_t * 0.5) - gate_half_gap
	var seg_center: float = gate_half_gap + seg_len * 0.5
	_box(self, "South village wall left", Vector3(-seg_center, wall_h * 0.5, half), Vector3(seg_len, wall_h, wall_t), stone)
	_box(self, "South village wall right", Vector3(seg_center, wall_h * 0.5, half), Vector3(seg_len, wall_h, wall_t), stone)

	# Battlements along the wall tops.
	var bx: float = -half + 2.0
	while bx <= half - 2.0:
		_box(self, "North battlement", Vector3(bx, wall_h + 0.35, -half), Vector3(1.4, 0.7, 0.6), pale_stone, false)
		_box(self, "West battlement", Vector3(-half, wall_h + 0.35, bx), Vector3(0.6, 0.7, 1.4), pale_stone, false)
		_box(self, "East battlement", Vector3(half, wall_h + 0.35, bx), Vector3(0.6, 0.7, 1.4), pale_stone, false)
		if absf(bx) > 6.0:
			_box(self, "South battlement", Vector3(bx, wall_h + 0.35, half), Vector3(1.4, 0.7, 0.6), pale_stone, false)
		bx += 3.0

	# Corner towers.
	for cx: float in [-half, half]:
		for cz: float in [-half, half]:
			_cylinder(self, "Corner tower", Vector3(cx, 3.75, cz), 2.4, 7.5, pale_stone, 12)
			_cylinder(self, "Corner tower roof", Vector3(cx, 8.75, cz), 2.9, 2.5, roof_mat, 12, 0.2, false)

	# Gatehouse: flanking towers, a lintel beam over the opening, doors opened flat inside.
	for gx: float in [-4.3, 4.3]:
		_cylinder(self, "Gate tower", Vector3(gx, 3.5, half), 1.9, 7.0, pale_stone, 12)
		_cylinder(self, "Gate tower roof", Vector3(gx, 8.2, half), 2.3, 2.4, roof_mat, 12, 0.15, false)
	_box(self, "Gatehouse lintel", Vector3(0, 5.7, half), Vector3(10.5, 1.4, 2.2), pale_stone)
	_box(self, "Open gate door left", Vector3(-4.7, 1.8, half - 0.85), Vector3(3.0, 3.6, 0.18), wood_dark)
	_box(self, "Open gate door right", Vector3(4.7, 1.8, half - 0.85), Vector3(3.0, 3.6, 0.18), wood_dark)

func _build_world() -> void:
	var grass: StandardMaterial3D = _mat(Color(0.22, 0.36, 0.20))
	var dirt: StandardMaterial3D = _mat(Color(0.45, 0.38, 0.27))
	var road_mat: StandardMaterial3D = _mat(Color(0.52, 0.44, 0.31))
	var stone: StandardMaterial3D = _mat(Color(0.43, 0.43, 0.40))
	var roof_mat: StandardMaterial3D = _mat(Color(0.28, 0.16, 0.12))
	var wood: StandardMaterial3D = _mat(Color(0.36, 0.25, 0.15))
	var pine: StandardMaterial3D = _mat(Color(0.10, 0.23, 0.17))
	var water: StandardMaterial3D = _mat(Color(0.10, 0.31, 0.38), 0.25)
	var snow: StandardMaterial3D = _mat(Color(0.82, 0.85, 0.82))

	# Ground the whole map stands on (top surface at y = 0).
	_box(self, "Ground", Vector3(0, -1.0, 0), Vector3(240, 2, 240), grass)
	# Village plaza and roads (visual layers, no collision).
	_box(self, "Village plaza", Vector3(0, 0.025, 2), Vector3(40, 0.09, 34), dirt, false)
	_box(self, "Main road", Vector3(0, 0.05, 15.5), Vector3(5, 0.12, 21), road_mat, false)
	_box(self, "Cross road", Vector3(0, 0.05, 0), Vector3(44, 0.11, 5), road_mat, false)
	_box(self, "Road beyond the gate", Vector3(0, 0.05, 51), Vector3(5, 0.12, 50), road_mat, false)
	# Northern lake outside the walls.
	_box(self, "Northern lake", Vector3(0, 0.02, -58), Vector3(110, 0.1, 16), water, false)

	# Castle in the very center of the village.
	_build_castle()
	# Fortress walls around the village, big south gate.
	_build_village_walls()

	# Neighbors' wooden houses: doors locked, you cannot enter these.
	var closed_houses: Array = [
		[Vector2(-17, -8), 6.0, 5.0, 3.0],
		[Vector2(17, -8), 6.0, 5.0, 3.0],
		[Vector2(-18, 7), 5.5, 4.8, 2.9],
		[Vector2(18, 7), 5.5, 4.8, 2.9],
		[Vector2(-9, -17), 6.0, 5.0, 3.1],
		[Vector2(9, -17), 6.0, 5.0, 3.1],
		[Vector2(-18, -18), 5.5, 5.0, 3.0],
		[Vector2(18, -18), 5.5, 5.0, 3.0],
		[Vector2(14, 18), 6.0, 5.0, 3.0],
		[Vector2(-20, -2), 5.5, 4.8, 2.9],
		[Vector2(20, -2), 5.5, 4.8, 2.9],
		[Vector2(0, -20), 6.0, 5.0, 3.0],
		[Vector2(-6, 19.5), 5.5, 4.8, 2.9],
		[Vector2(7, 19), 6.0, 5.0, 3.0],
		[Vector2(21, 14), 5.5, 4.8, 2.9],
		[Vector2(-21, -13), 5.0, 4.4, 2.8],
		[Vector2(21, -13), 5.0, 4.4, 2.8],
	]
	for entry: Array in closed_houses:
		var c: Vector2 = entry[0] as Vector2
		_create_house(c, float(entry[1]), float(entry[2]), float(entry[3]), false)

	# Your own old house in the south-west of the village: enterable, you spawn here.
	_create_house(OWN_HOME_CENTER, OWN_HOME_SIZE.x, OWN_HOME_SIZE.y, 3.1, true)

	# Village well on the square south-east of the castle.
	_cylinder(self, "Well", Vector3(7, 0.55, 10), 1.0, 1.1, stone, 10)
	_box(self, "Well post left", Vector3(6.1, 1.7, 10), Vector3(0.18, 2.4, 0.18), wood)
	_box(self, "Well post right", Vector3(7.9, 1.7, 10), Vector3(0.18, 2.4, 0.18), wood)
	_prism_roof(self, "Well roof", Vector3(7, 3.2, 10), Vector3(2.6, 0.9, 1.8), roof_mat)
	_box(self, "Well bucket", Vector3(7, 1.35, 10), Vector3(0.45, 0.4, 0.45), wood, false)

	# A few barrels and crates around the village.
	var barrel_spots: Array[Vector3] = [Vector3(-11, 0.45, 6), Vector3(11.5, 0.45, -12), Vector3(-12, 0.45, -13), Vector3(12, 0.45, 14)]
	for spot: Vector3 in barrel_spots:
		_cylinder(self, "Barrel", spot, 0.45, 0.9, wood, 10)
	_box(self, "Crate", Vector3(-11.5, 0.4, 9), Vector3(0.8, 0.8, 0.8), wood)
	_box(self, "Crate", Vector3(13, 0.4, 12.5), Vector3(0.8, 0.8, 0.8), wood)

	# Trees: a few inside the village corners, forest outside the walls.
	var village_trees: Array[Vector3] = [Vector3(-22, 0, -21), Vector3(23, 0, 22), Vector3(-22, 0, 12), Vector3(16, 0, 23), Vector3(12, 0, -21)]
	for tp: Vector3 in village_trees:
		_tree(self, tp, 5.0, wood, pine)
	for i: int in range(46):
		var angle: float = float(i) * 2.399
		var radius: float = 36.0 + float((i * 13) % 45)
		var pos: Vector3 = Vector3(cos(angle) * radius, 0, sin(angle) * radius + 6.0)
		if absf(pos.x) < 30.0 and absf(pos.z) < 30.0:
			continue
		if absf(pos.x) < 7.0 and pos.z > 20.0:
			continue
		_tree(self, pos, 4.5 + float(i % 4), wood, pine)

	# Distant snow-capped mountains ringing the valley (gap at the south road).
	for i: int in range(10):
		var ang: float = float(i) * TAU / 10.0 + 0.3
		var mpos: Vector3 = Vector3(cos(ang) * 88.0, 0, sin(ang) * 88.0)
		if mpos.z > 30.0 and absf(mpos.x) < 16.0:
			continue
		var peak_h: float = 20.0 + float((i * 7) % 13)
		_cylinder(self, "Distant mountain", Vector3(mpos.x, peak_h * 0.5 - 1.0, mpos.z), 15.0, peak_h, stone, 7, 0.8, false)
		_cylinder(self, "Snow peak", Vector3(mpos.x, peak_h - 2.5, mpos.z), 5.5, 6.0, snow, 7, 0.3, false)

	# Northern daylight.
	var sun: DirectionalLight3D = DirectionalLight3D.new()
	sun.name = "Northern sunlight"
	sun.rotation_degrees = Vector3(-48, -28, 0)
	sun.light_energy = 1.25
	sun.shadow_enabled = true
	add_child(sun)
	var environment: WorldEnvironment = WorldEnvironment.new()
	var env: Environment = Environment.new()
	env.background_mode = Environment.BG_SKY
	var sky: Sky = Sky.new()
	var sky_material: ProceduralSkyMaterial = ProceduralSkyMaterial.new()
	sky_material.sky_top_color = Color(0.12, 0.23, 0.36)
	sky_material.sky_horizon_color = Color(0.78, 0.65, 0.46)
	sky_material.ground_bottom_color = Color(0.12, 0.18, 0.18)
	sky_material.ground_horizon_color = Color(0.43, 0.39, 0.31)
	sky.sky_material = sky_material
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.48, 0.56, 0.62)
	env.ambient_light_energy = 0.65
	environment.environment = env
	add_child(environment)

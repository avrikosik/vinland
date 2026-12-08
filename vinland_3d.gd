extends Node3D
class_name VinlandWorld

func _ready() -> void:
	_build_world()
	_spawn_player()

func _spawn_player() -> void:
	var player_scene: PackedScene = load("res://player.tscn")
	var player: Node3D = player_scene.instantiate() as Node3D
	player.name = "Player"
	player.position = Vector3(0, 0.2, 28)
	add_child(player)
	var old_camera: Camera3D = get_node_or_null("Valley overlook") as Camera3D
	if old_camera != null:
		old_camera.current = false

func _mat(color: Color, roughness: float = 0.9) -> StandardMaterial3D:
	var material: StandardMaterial3D = StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = roughness
	return material

func _box(parent: Node3D, object_name: String, object_position: Vector3, size: Vector3, material: Material) -> MeshInstance3D:
	var instance: MeshInstance3D = MeshInstance3D.new()
	instance.name = object_name
	var mesh: BoxMesh = BoxMesh.new()
	mesh.size = size
	instance.mesh = mesh
	instance.material_override = material
	instance.position = object_position
	parent.add_child(instance)
	if object_name == "Endless green valley" or object_name not in ["Broad fjord", "Castle approach path", "Open gateway clearance"] and not object_name.begins_with("North battlement") and not object_name.begins_with("South battlement") and not object_name.begins_with("East battlement") and not object_name.begins_with("West battlement"): 
		var obstacle: StaticBody3D = StaticBody3D.new()
		obstacle.name = "Walkable ground Collision" if object_name == "Endless green valley" else "%s Collision" % object_name
		obstacle.position = object_position
		var obstacle_shape: CollisionShape3D = CollisionShape3D.new()
		var box_shape: BoxShape3D = BoxShape3D.new()
		box_shape.size = size
		obstacle_shape.shape = box_shape
		obstacle.add_child(obstacle_shape)
		parent.add_child(obstacle)
	return instance

func _cylinder(parent: Node3D, object_name: String, object_position: Vector3, radius: float, height: float, material: Material, radial_segments: int = 12, top_radius: float = -1.0) -> MeshInstance3D:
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
	if object_name in ["Round watchtower", "Tower roof", "Keep turret", "Turret cap"]:
		instance.position *= 1.65
		instance.scale = Vector3.ONE * 1.65
	if object_name in ["Round watchtower", "Tower roof", "Keep turret", "Turret cap"]:
		var tower_body: StaticBody3D = StaticBody3D.new()
		tower_body.name = "%s Collision" % object_name
		tower_body.position = instance.position
		var tower_collision: CollisionShape3D = CollisionShape3D.new()
		var tower_shape: CylinderShape3D = CylinderShape3D.new()
		tower_shape.radius = radius * 1.65
		tower_shape.height = height * 1.65
		tower_collision.shape = tower_shape
		tower_body.add_child(tower_collision)
		parent.add_child(tower_body)
	if object_name == "Round watchtower":
		var base_block: MeshInstance3D = MeshInstance3D.new()
		base_block.name = "Tower grounded footing"
		var base_mesh: BoxMesh = BoxMesh.new()
		base_mesh.size = Vector3(9.5, 2.6, 9.5)
		base_block.mesh = base_mesh
		base_block.material_override = material
		base_block.position = Vector3(object_position.x, -0.35, object_position.z)
		parent.add_child(base_block)
		var base_body: StaticBody3D = StaticBody3D.new()
		base_body.name = "Tower footing collision"
		base_body.position = base_block.position
		var base_collision: CollisionShape3D = CollisionShape3D.new()
		var base_shape: BoxShape3D = BoxShape3D.new()
		base_shape.size = base_mesh.size
		base_collision.shape = base_shape
		base_body.add_child(base_collision)
		parent.add_child(base_body)
	parent.add_child(instance)
	return instance

func _sphere(parent: Node3D, object_name: String, object_position: Vector3, object_scale: Vector3, material: Material) -> MeshInstance3D:
	var instance: MeshInstance3D = MeshInstance3D.new()
	instance.name = object_name
	var mesh: SphereMesh = SphereMesh.new()
	mesh.radius = 1.0
	mesh.height = 2.0
	instance.mesh = mesh
	instance.material_override = material
	instance.position = object_position
	instance.scale = object_scale
	parent.add_child(instance)
	if object_name in ["Castle hill", "Fortress earth mound"]:
		var mound_body: StaticBody3D = StaticBody3D.new()
		mound_body.name = "%s Collision" % object_name
		mound_body.position = object_position
		mound_body.scale = object_scale
		var mound_collision: CollisionShape3D = CollisionShape3D.new()
		var mound_shape: SphereShape3D = SphereShape3D.new()
		mound_shape.radius = 1.0
		mound_collision.shape = mound_shape
		mound_body.add_child(mound_collision)
		parent.add_child(mound_body)
	return instance

func _tree(parent: Node3D, tree_position: Vector3, size: float, trunk: Material, leaves: Material) -> void:
	_cylinder(parent, "Pine trunk", tree_position + Vector3(0, size * 0.32, 0), size * 0.09, size * 0.65, trunk, 7)
	for tier: int in range(3):
		var tier_height: float = size * (0.52 + tier * 0.22)
		_cylinder(parent, "Evergreen crown", tree_position + Vector3(0, tier_height, 0), size * (0.39 - tier * 0.085), size * 0.68, leaves, 8, 0.02)

func _build_world() -> void:
	var grass: StandardMaterial3D = _mat(Color(0.22, 0.36, 0.20))
	var meadow: StandardMaterial3D = _mat(Color(0.34, 0.44, 0.24))
	var stone: StandardMaterial3D = _mat(Color(0.43, 0.43, 0.40))
	var pale_stone: StandardMaterial3D = _mat(Color(0.59, 0.56, 0.48))
	var roof: StandardMaterial3D = _mat(Color(0.28, 0.16, 0.12))
	var wood: StandardMaterial3D = _mat(Color(0.30, 0.20, 0.12))
	var pine: StandardMaterial3D = _mat(Color(0.10, 0.23, 0.17))
	var water: StandardMaterial3D = _mat(Color(0.10, 0.31, 0.38), 0.25)
	var snow: StandardMaterial3D = _mat(Color(0.82, 0.85, 0.82))
	_box(self, "Endless green valley", Vector3(0, -1.1, 0), Vector3(220, 2, 220), grass)
	_box(self, "Broad fjord", Vector3(0, -0.02, -27), Vector3(100, 0.18, 15), water)
	# A broad, gentle rise supports the enlarged fortress while keeping its approaches walkable.
	_sphere(self, "Castle hill", Vector3(0, 0.7, 3), Vector3(22, 2.5, 18), meadow)
	_box(self, "Fortress foundation", Vector3(0, 1.65, 4.95), Vector3(46.2, 2.0, 37.95), stone)
	# Raised terrain mound supports the complete fortress footprint.
	_sphere(self, "Fortress earth mound", Vector3(0, -5.7, 5), Vector3(27, 7.0, 24), meadow)
	# Main keep and enclosing curtain wall.
	_box(self, "North curtain wall", Vector3(0, 7.05, -8.55), Vector3(42.9, 8.8, 2.31), stone)
	_box(self, "South curtain wall", Vector3(0, 7.05, 24.45), Vector3(42.9, 8.8, 2.31), stone)
	_box(self, "East curtain wall", Vector3(20.3, 7.05, 7.95), Vector3(2.31, 8.8, 31.35), stone)
	_box(self, "West curtain wall", Vector3(-20.3, 7.05, 7.95), Vector3(2.31, 8.8, 31.35), stone)
	_box(self, "Front lower curtain wall left", Vector3(-13, 3.9, 24.45), Vector3(16.9, 7.5, 2.31), stone)
	_box(self, "Front lower curtain wall right", Vector3(13, 3.9, 24.45), Vector3(16.9, 7.5, 2.31), stone)
	_box(self, "Rear lower curtain wall", Vector3(0, 3.9, -8.55), Vector3(42.9, 7.5, 2.31), stone)
	_box(self, "East lower curtain wall", Vector3(20.3, 3.9, 7.95), Vector3(2.31, 7.5, 31.35), stone)
	_box(self, "West lower curtain wall", Vector3(-20.3, 3.9, 7.95), Vector3(2.31, 7.5, 31.35), stone)
	_box(self, "Castle ground-level foundation", Vector3(0, -0.35, 4.95), Vector3(46.2, 1.3, 37.95), stone)
	_box(self, "Fortress retaining hill", Vector3(0, -3.5, 5), Vector3(48, 7.0, 40), meadow)
	_box(self, "Fortress raised soil", Vector3(0, 0.7, 4.95), Vector3(46.0, 1.4, 37.7), meadow)
	_box(self, "Castle lower front left", Vector3(-13, 0.15, 24.45), Vector3(16.9, 4.0, 2.31), stone)
	_box(self, "Castle lower front right", Vector3(13, 0.15, 24.45), Vector3(16.9, 4.0, 2.31), stone)
	_box(self, "Castle lower back wall", Vector3(0, 0.15, -8.55), Vector3(42.9, 4.0, 2.31), stone)
	_box(self, "Castle lower east wall", Vector3(20.3, 0.15, 7.95), Vector3(2.31, 4.0, 31.35), stone)
	_box(self, "Castle lower west wall", Vector3(-20.3, 0.15, 7.95), Vector3(2.31, 4.0, 31.35), stone)
	_box(self, "Castle lower front left", Vector3(-13, 3.0, 24.45), Vector3(16.9, 4.0, 2.31), stone)
	_box(self, "Castle lower front right", Vector3(13, 3.0, 24.45), Vector3(16.9, 4.0, 2.31), stone)
	_box(self, "Castle lower back wall", Vector3(0, 3.0, -8.55), Vector3(42.9, 4.0, 2.31), stone)
	_box(self, "Castle lower east wall", Vector3(20.3, 3.0, 7.95), Vector3(2.31, 4.0, 31.35), stone)
	_box(self, "Castle lower west wall", Vector3(-20.3, 3.0, 7.95), Vector3(2.31, 4.0, 31.35), stone)
	_box(self, "Castle visual foundation base", Vector3(0, -0.45, 4.95), Vector3(46.2, 1.3, 37.95), stone)
	_box(self, "Keep visual foundation base", Vector3(0, -0.45, 3.3), Vector3(21, 1.3, 18), pale_stone)
	_box(self, "Castle tower base A", Vector3(-20.3, 0.0, -11.55), Vector3(9, 6.0, 9), stone)
	_box(self, "Castle tower base B", Vector3(20.3, 0.0, -11.55), Vector3(9, 6.0, 9), stone)
	_box(self, "Castle tower base C", Vector3(-20.3, 0.0, 21.45), Vector3(9, 6.0, 9), stone)
	_box(self, "Castle tower base D", Vector3(20.3, 0.0, 21.45), Vector3(9, 6.0, 9), stone)
	_box(self, "Great keep", Vector3(0, 9.275, 3.3), Vector3(19.8, 11.5, 16.5), pale_stone)
	_box(self, "Keep roof", Vector3(0, 15.77, 3.3), Vector3(21.78, 1.99, 18.48), roof)
	_box(self, "Open gateway clearance", Vector3(0, 2.4, 24.45), Vector3(9, 5.0, 2.5), grass)
	_box(self, "Gate tower left", Vector3(-6.0, 9.5, 24.45), Vector3(5.0, 19.0, 5.0), pale_stone)
	_box(self, "Gate tower right", Vector3(6.0, 9.5, 24.45), Vector3(5.0, 19.0, 5.0), pale_stone)
	_box(self, "Castle approach path", Vector3(0, -0.02, -35), Vector3(8, 0.15, 75), meadow)
	# Four huge corner towers, each capped by a steep conical roof.
	for x: float in [-12.3, 12.3]:
		for z: float in [-7.0, 13.0]:
			_cylinder(self, "Round watchtower", Vector3(x * 1.65, 9.5, z * 1.65), 5.2, 19.0, pale_stone, 12)
			_cylinder(self, "Tower roof", Vector3(x * 1.65, 20.225, z * 1.65), 6.02, 6.6, roof, 12, 0.08)
	# Additional tall central towers and crenellations.
	for x: float in [-5.2, 5.2]:
		_cylinder(self, "Keep turret", Vector3(x * 1.65, 19.31, 3.3), 2.97, 11.55, stone, 10)
		_cylinder(self, "Turret cap", Vector3(x * 1.65, 26.075, 3.3), 3.465, 5.775, roof, 10, 0.05)
	for x: float in range(-11, 12, 2):
		_box(self, "North battlement", Vector3(x, 9.45, -7), Vector3(0.8, 1.0, 1.5), pale_stone)
		_box(self, "South battlement", Vector3(x, 9.45, 13), Vector3(0.8, 1.0, 1.5), pale_stone)
	for z: float in range(-5, 13, 2):
		_box(self, "East battlement", Vector3(12.3, 9.45, z), Vector3(1.5, 1.0, 0.8), pale_stone)
		_box(self, "West battlement", Vector3(-12.3, 9.45, z), Vector3(1.5, 1.0, 0.8), pale_stone)
	_box(self, "Gatehouse", Vector3(0, 6.95, 21.6), Vector3(11.55, 4.2, 4.95), pale_stone)
	_box(self, "Dark gate", Vector3(0, 3.6, 24.34), Vector3(5.61, 4.0, 0.5), wood)
	_box(self, "Gate arch", Vector3(0, 10.0, 24.4), Vector3(8, 2, 4), pale_stone)
	_box(self, "Castle outer earth bank", Vector3(0, -0.8, 5), Vector3(50, 2.0, 42), meadow)
	# Distant mountain ridges and snow-capped peaks.
	for i: int in range(9):
		var x: float = -65.0 + float(i) * 16.0
		var z: float = -58.0 - float(i % 3) * 5.0
		var peak_height: float = 24.0 + float((i * 7) % 13)
		_cylinder(self, "Distant mountain", Vector3(x, peak_height * 0.36, z), 17.0, peak_height, stone, 7, 0.6)
		_cylinder(self, "Snow peak", Vector3(x, peak_height * 0.79, z), 7.0, peak_height * 0.38, snow, 7, 0.2)
	# Evergreen woodland around the approach and valley edges.
	for i: int in range(42):
		var angle: float = float(i) * 2.399
		var radius: float = 30.0 + float((i * 17) % 37)
		var pos: Vector3 = Vector3(cos(angle) * radius, 0, sin(angle) * radius + 6.0)
		if absf(pos.x) > 17.0 or absf(pos.z - 3.0) > 18.0:
			_tree(self, pos, 4.5 + float(i % 4), wood, pine)
	# Longhouse village by the fjord.
	for i: int in range(7):
		var x: float = -28.0 + float(i) * 9.0
		var z: float = -15.0 - float(i % 2) * 5.0
		_box(self, "Longhouse", Vector3(x, 1.3, z), Vector3(6, 2.6, 4), wood)
		_box(self, "Longhouse roof", Vector3(x, 3.0, z), Vector3(6.8, 0.55, 4.8), roof)
	# Dramatic northern daylight and a broad establishing camera.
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
	var camera: Camera3D = Camera3D.new()
	camera.name = "Valley overlook"
	camera.position = Vector3(0, 1.62, 28)
	camera.current = false
	camera.fov = 55.0
	add_child(camera)
	camera.look_at(Vector3(0, 10, 3), Vector3.UP)

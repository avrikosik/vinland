extends CharacterBody3D
class_name VinlandPlayer

var _pitch: float = 0.0
var _camera: Camera3D

const WALK_SPEED: float = 6.0
const RUN_SPEED: float = 10.0
const MOUSE_SENSITIVITY: float = 0.0025
const JUMP_HEIGHT: float = 5.0
const GRAVITY: float = 20.0
const MAX_STAMINA: float = 100.0
const STAMINA_DRAIN_RATE: float = 10.0
const STAMINA_REGEN_RATE: float = 5.0

var health: float = 100.0
var max_health: float = 100.0
var stamina: float = 100.0

func _ready() -> void:
	add_to_group("player")
	var capsule: CapsuleShape3D = CapsuleShape3D.new()
	capsule.radius = 0.42
	capsule.height = 1.8
	var collision: CollisionShape3D = CollisionShape3D.new()
	collision.shape = capsule
	collision.position.y = 0.9
	add_child(collision)
	_camera = Camera3D.new()
	_camera.name = "FirstPersonCamera"
	_camera.position = Vector3(0, 1.62, 0)
	_camera.current = true
	_camera.fov = 78.0
	add_child(_camera)
	_add_visible_hand()
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _add_visible_hand() -> void:
	var sleeve_material: StandardMaterial3D = StandardMaterial3D.new()
	sleeve_material.albedo_color = Color(0.30, 0.27, 0.22)
	var skin: StandardMaterial3D = StandardMaterial3D.new()
	skin.albedo_color = Color(0.66, 0.48, 0.36)
	var sleeve: MeshInstance3D = MeshInstance3D.new()
	sleeve.name = "Simple right sleeve"
	var sleeve_mesh: CylinderMesh = CylinderMesh.new()
	sleeve_mesh.top_radius = 0.075
	sleeve_mesh.bottom_radius = 0.075
	sleeve_mesh.height = 0.58
	sleeve.mesh = sleeve_mesh
	sleeve.material_override = sleeve_material
	sleeve.position = Vector3(0.25, -0.65, -0.75)
	sleeve.rotation_degrees = Vector3(18, 0, -18)
	sleeve.scale = Vector3(0.72, 1.0, 0.72)
	_camera.add_child(sleeve)
	var hand: MeshInstance3D = MeshInstance3D.new()
	hand.name = "Simple continuous hand and wrist"
	var hand_mesh: CapsuleMesh = CapsuleMesh.new()
	hand_mesh.radius = 0.07
	hand_mesh.height = 0.42
	hand.mesh = hand_mesh
	hand.material_override = skin
	hand.position = Vector3(0.25, -0.42, -0.81)
	hand.rotation_degrees = Vector3(20, 0, -18)
	hand.scale = Vector3(0.82, 0.72, 0.82)
	_camera.add_child(hand)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	elif event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		var motion: InputEventMouseMotion = event as InputEventMouseMotion
		rotation.y -= motion.relative.x * MOUSE_SENSITIVITY
		_pitch = clampf(_pitch - motion.relative.y * MOUSE_SENSITIVITY, deg_to_rad(-80.0), deg_to_rad(80.0))
		_camera.rotation.x = _pitch
	elif event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _physics_process(delta: float) -> void:
	# Input direction
	var input_vector: Vector2 = Vector2.ZERO
	input_vector.x = float(Input.is_key_pressed(KEY_D)) - float(Input.is_key_pressed(KEY_A))
	input_vector.y = float(Input.is_key_pressed(KEY_S)) - float(Input.is_key_pressed(KEY_W))
	input_vector = input_vector.normalized()
	
	# Movement direction
	var move_direction: Vector3 = global_basis * Vector3(input_vector.x, 0.0, input_vector.y)
	
	# Running: Shift increases speed
	var move_speed: float = RUN_SPEED if Input.is_key_pressed(KEY_SHIFT) else WALK_SPEED
	
	# Stamina depletion while running
	if Input.is_key_pressed(KEY_SHIFT):
		stamina = max(0.0, stamina - STAMINA_DRAIN_RATE * delta)
	else:
		stamina = min(MAX_STAMINA, stamina + STAMINA_REGEN_RATE * delta)
	
	# Apply movement
	velocity.x = move_direction.x * move_speed
	velocity.z = move_direction.z * move_speed
	
	# Gravity
	if not is_on_floor():
		velocity.y -= GRAVITY * delta
	else:
		velocity.y = 0.0
		
	# Jump: Space when on floor and has some stamina
	if is_on_floor() and Input.is_action_just_pressed("ui_accept"):
		if stamina > 5.0:
			velocity.y = JUMP_HEIGHT
			stamina -= 5.0
	
	move_and_slide()

func take_damage(amount: float) -> void:
	health = max(0.0, health - amount)
	print("Health: ", health, "/", max_health)

func heal(amount: float) -> void:
	health = min(max_health, health + amount)
	print("Healed +", amount, ". Current health:", health, "/", max_health)
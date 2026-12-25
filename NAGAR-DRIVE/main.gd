extends Node3D

# Procedural greybox city + simple arcade driving prototype.
# Replace primitive meshes with original 3D assets as production progresses.

var car: CharacterBody3D
var speed := 0.0
const MAX_SPEED := 34.0
const ACCEL := 18.0
const BRAKE := 28.0
const TURN_RATE := 1.8

func _ready() -> void:
	_build_environment()
	_build_city()
	_build_car()
	_add_hud()

func _physics_process(delta: float) -> void:
	if car == null:
		return
	var throttle := Input.get_action_strength("ui_up")
	var brake := Input.get_action_strength("ui_down")
	var steer := Input.get_action_strength("ui_left") - Input.get_action_strength("ui_right")
	speed = move_toward(speed, throttle * MAX_SPEED - brake * MAX_SPEED * 0.45, (ACCEL if throttle > 0.0 else BRAKE) * delta)
	car.rotation.y += steer * TURN_RATE * delta * clampf(absf(speed) / 8.0, 0.15, 1.0)
	var forward := -car.global_transform.basis.z
	car.velocity.x = forward.x * speed
	car.velocity.z = forward.z * speed
	car.velocity.y -= 24.0 * delta
	car.move_and_slide()

func _build_environment() -> void:
	var world := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = Sky.new()
	env.sky.sky_material = ProceduralSkyMaterial.new()
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.72, 0.78, 0.88)
	world.environment = env
	add_child(world)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48, -28, 0)
	sun.light_energy = 1.1
	add_child(sun)

func _box(parent: Node3D, size: Vector3, pos: Vector3, color: Color) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	var item := MeshInstance3D.new()
	item.mesh = mesh
	item.position = pos
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	item.material_override = mat
	parent.add_child(item)
	return item

func _build_city() -> void:
	_box(self, Vector3(220, 0.4, 220), Vector3(0, -0.25, 0), Color(0.20, 0.34, 0.22))
	# Main crossing roads and lane markings.
	_box(self, Vector3(220, 0.12, 18), Vector3(0, 0.02, 0), Color(0.12, 0.13, 0.15))
	_box(self, Vector3(18, 0.13, 220), Vector3(0, 0.03, 0), Color(0.12, 0.13, 0.15))
	for i in range(-9, 10):
		_box(self, Vector3(5, 0.03, 0.22), Vector3(i * 11, 0.11, 0), Color(0.92, 0.86, 0.62))
		_box(self, Vector3(0.22, 0.03, 5), Vector3(0, 0.12, i * 11), Color(0.92, 0.86, 0.62))
	# Two visual districts: warm low-rise Indian blocks and glassy modern towers.
	for x in range(-4, 5):
		for z in range(-4, 5):
			if absf(x) < 2 or absf(z) < 2:
				continue
			var h := 5.0 + float((abs(x * 7 + z * 3) % 5)) * 1.7
			var pos := Vector3(x * 22.0, h * 0.5, z * 22.0)
			var modern := x > 0 and z > 0
			var tint := Color(0.72, 0.48, 0.30) if not modern else Color(0.28, 0.55, 0.68)
			_box(self, Vector3(12, h, 12), pos, tint)
			_box(self, Vector3(12.3, 0.35, 12.3), Vector3(pos.x, h + 0.18, pos.z), Color(0.22, 0.23, 0.25))

func _build_car() -> void:
	car = CharacterBody3D.new()
	car.position = Vector3(0, 1.2, 12)
	add_child(car)
	_box(car, Vector3(2.1, 0.65, 4.0), Vector3(0, 0.55, 0), Color(0.05, 0.35, 0.95))
	_box(car, Vector3(1.65, 0.65, 1.8), Vector3(0, 1.15, -0.25), Color(0.12, 0.18, 0.24))
	var camera := Camera3D.new()
	camera.position = Vector3(0, 5.2, 10)
	camera.rotation_degrees = Vector3(-20, 0, 0)
	camera.current = true
	car.add_child(camera)
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(2.1, 1.5, 4.0)
	collision.shape = shape
	collision.position.y = 0.75
	car.add_child(collision)

func _add_hud() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var label := Label.new()
	label.text = "NAGAR DRIVE  |  SATYA GAMES\nWASD / Arrow Keys: Drive    |    Prototype"
	label.position = Vector2(24, 20)
	label.add_theme_font_size_override("font_size", 22)
	label.add_theme_color_override("font_color", Color.WHITE)
	layer.add_child(label)

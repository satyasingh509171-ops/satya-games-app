extends Node3D

# Procedural greybox city + arcade driving prototype.
# Original 3D vehicle and environment assets can replace these primitives later.

var car: CharacterBody3D
var speed := 0.0
var speed_label: Label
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
	if speed_label:
		speed_label.text = "NAGAR DRIVE  |  SATYA GAMES\nSPEED  %03d KM/H" % int(absf(speed) * 3.6)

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
	_box(self, Vector3(220, 0.12, 18), Vector3(0, 0.02, 0), Color(0.12, 0.13, 0.15))
	_box(self, Vector3(18, 0.13, 220), Vector3(0, 0.03, 0), Color(0.12, 0.13, 0.15))
	for i in range(-9, 10):
		_box(self, Vector3(5, 0.03, 0.22), Vector3(i * 11, 0.11, 0), Color(0.92, 0.86, 0.62))
		_box(self, Vector3(0.22, 0.03, 5), Vector3(0, 0.12, i * 11), Color(0.92, 0.86, 0.62))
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
	var panel := PanelContainer.new()
	panel.position = Vector2(20, 18)
	panel.custom_minimum_size = Vector2(300, 74)
	layer.add_child(panel)
	speed_label = Label.new()
	speed_label.text = "NAGAR DRIVE  |  SATYA GAMES\nSPEED  000 KM/H"
	speed_label.add_theme_font_size_override("font_size", 19)
	speed_label.add_theme_color_override("font_color", Color.WHITE)
	panel.add_child(speed_label)

	# Large touch targets for landscape Android screens.
	_add_touch_button(layer, "◀", "ui_left", Vector2(28, -126), Vector2(118, -28), false)
	_add_touch_button(layer, "▶", "ui_right", Vector2(154, -126), Vector2(244, -28), false)
	_add_touch_button(layer, "BRAKE", "ui_down", Vector2(-238, -126), Vector2(-132, -28), true)
	_add_touch_button(layer, "DRIVE", "ui_up", Vector2(-118, -126), Vector2(-20, -28), true)

func _add_touch_button(layer: CanvasLayer, caption: String, action: String, top_left: Vector2, bottom_right: Vector2, from_right: bool) -> void:
	var button := Button.new()
	button.text = caption
	button.focus_mode = Control.FOCUS_NONE
	button.add_theme_font_size_override("font_size", 22 if caption.length() < 3 else 16)
	button.modulate = Color(1, 1, 1, 0.82)
	button.custom_minimum_size = Vector2(90, 90)
	if from_right:
		button.anchor_left = 1.0
		button.anchor_right = 1.0
		button.offset_left = top_left.x
		button.offset_top = top_left.y
		button.offset_right = bottom_right.x
		button.offset_bottom = bottom_right.y
	else:
		button.anchor_left = 0.0
		button.anchor_right = 0.0
		button.offset_left = top_left.x
		button.offset_top = top_left.y
		button.offset_right = bottom_right.x
		button.offset_bottom = bottom_right.y
	layer.add_child(button)
	button.button_down.connect(func(): Input.action_press(action))
	button.button_up.connect(func(): Input.action_release(action))
	button.mouse_exited.connect(func():
		if Input.is_action_pressed(action):
			Input.action_release(action)
	)

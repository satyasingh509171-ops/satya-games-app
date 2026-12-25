extends Node3D

# NAGAR DRIVE — richer procedural city and arcade driving prototype.
# All vehicle/building shapes are original procedural placeholders, not licensed game assets.

var car: CharacterBody3D
var speed := 0.0
var speed_label: Label
var engine_player: AudioStreamPlayer
var engine_playback: AudioStreamGeneratorPlayback
var audio_phase := 0.0
var traffic: Array[Node3D] = []
const MAX_SPEED := 38.0
const ACCEL := 19.0
const BRAKE := 30.0
const TURN_RATE := 1.65

func _ready() -> void:
	_build_environment()
	_build_city()
	_build_traffic()
	_build_car()
	_build_engine_audio()
	_add_hud()

func _process(delta: float) -> void:
	_update_traffic(delta)
	_update_engine_audio()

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
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	world.environment = env
	add_child(world)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48, -28, 0)
	sun.light_energy = 1.15
	sun.shadow_enabled = true
	add_child(sun)

func _material(color: Color, roughness := 0.8, metallic := 0.0) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = roughness
	mat.metallic = metallic
	return mat

func _box(parent: Node3D, size: Vector3, pos: Vector3, color: Color, roughness := 0.8, metallic := 0.0) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	var item := MeshInstance3D.new()
	item.mesh = mesh
	item.position = pos
	item.material_override = _material(color, roughness, metallic)
	parent.add_child(item)
	return item

func _cylinder(parent: Node3D, radius: float, height: float, pos: Vector3, color: Color) -> MeshInstance3D:
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = height
	var item := MeshInstance3D.new()
	item.mesh = mesh
	item.position = pos
	item.material_override = _material(color)
	parent.add_child(item)
	return item

func _build_city() -> void:
	_box(self, Vector3(260, 0.5, 260), Vector3(0, -0.3, 0), Color(0.20, 0.34, 0.22))
	var ground_body := StaticBody3D.new()
	ground_body.position = Vector3(0, -0.3, 0)
	var ground_shape := CollisionShape3D.new()
	var ground_box := BoxShape3D.new()
	ground_box.size = Vector3(260, 0.5, 260)
	ground_shape.shape = ground_box
	ground_body.add_child(ground_shape)
	add_child(ground_body)
	# Main crossing, sidewalks and lane markings.
	_box(self, Vector3(260, 0.14, 22), Vector3(0, 0.02, 0), Color(0.10, 0.11, 0.13))
	_box(self, Vector3(22, 0.15, 260), Vector3(0, 0.03, 0), Color(0.10, 0.11, 0.13))
	_box(self, Vector3(260, 0.28, 2.2), Vector3(0, 0.12, 12.2), Color(0.48, 0.49, 0.46))
	_box(self, Vector3(260, 0.28, 2.2), Vector3(0, 0.12, -12.2), Color(0.48, 0.49, 0.46))
	_box(self, Vector3(2.2, 0.28, 260), Vector3(12.2, 0.12, 0), Color(0.48, 0.49, 0.46))
	_box(self, Vector3(2.2, 0.28, 260), Vector3(-12.2, 0.12, 0), Color(0.48, 0.49, 0.46))
	for i in range(-11, 12):
		_box(self, Vector3(5, 0.035, 0.22), Vector3(i * 11, 0.12, 0), Color(0.95, 0.87, 0.62))
		_box(self, Vector3(0.22, 0.035, 5), Vector3(0, 0.13, i * 11), Color(0.95, 0.87, 0.62))
	for x in range(-5, 6):
		for z in range(-5, 6):
			if absf(x) < 2 or absf(z) < 2:
				continue
			var height := 6.0 + float(abs(x * 7 + z * 3) % 6) * 2.0
			var center := Vector3(x * 23.0, height * 0.5, z * 23.0)
			var modern := x > 0 and z > 0
			var wall_color := Color(0.72, 0.48, 0.31) if not modern else Color(0.28, 0.48, 0.58)
			var width := 12.0 if not modern else 14.0
			_box(self, Vector3(width, height, width), center, wall_color)
			_box(self, Vector3(width + 0.5, 0.35, width + 0.5), Vector3(center.x, height + 0.18, center.z), Color(0.20, 0.22, 0.24))
			# Repeated window strips on two visible facades.
			for floor in range(1, int(height / 2.2)):
				for side in [-1, 1]:
					var glass := Color(0.15, 0.28, 0.35) if modern else Color(0.20, 0.30, 0.32)
					_box(self, Vector3(1.7, 0.9, 0.08), center + Vector3(side * width * 0.27, -height * 0.5 + floor * 2.0, -width * 0.5 - 0.045), glass, 0.25, 0.25)
					_box(self, Vector3(0.08, 0.9, 1.7), center + Vector3(width * 0.5 + 0.045, -height * 0.5 + floor * 2.0, side * width * 0.27), glass, 0.25, 0.25)
			if not modern:
				_box(self, Vector3(4.5, 2.2, 0.18), center + Vector3(0, -height * 0.5 + 1.4, -width * 0.5 - 0.1), Color(0.22, 0.16, 0.12))
			_add_tree(Vector3(center.x + 9, 0, center.z + 8))
	_add_street_lamps()

func _add_tree(pos: Vector3) -> void:
	var tree := Node3D.new()
	tree.position = pos
	add_child(tree)
	_cylinder(tree, 0.28, 2.8, Vector3(0, 1.4, 0), Color(0.30, 0.20, 0.12))
	var crown := SphereMesh.new()
	crown.radius = 1.45
	crown.height = 2.8
	var leaves := MeshInstance3D.new()
	leaves.mesh = crown
	leaves.position = Vector3(0, 3.2, 0)
	leaves.material_override = _material(Color(0.12, 0.34, 0.18))
	tree.add_child(leaves)

func _add_street_lamps() -> void:
	for i in range(-5, 6):
		for side in [-1, 1]:
			var pole := Node3D.new()
			pole.position = Vector3(i * 20.0, 0, side * 15.5)
			add_child(pole)
			_cylinder(pole, 0.09, 5.2, Vector3(0, 2.6, 0), Color(0.18, 0.20, 0.21))
			_box(pole, Vector3(1.1, 0.12, 0.16), Vector3(0.45, 5.15, 0), Color(0.18, 0.20, 0.21))
			_box(pole, Vector3(0.5, 0.16, 0.42), Vector3(0.9, 5.05, 0), Color(0.95, 0.83, 0.56), 0.3)

func _make_car_model(parent: Node3D, paint: Color, scale_factor := 1.0) -> void:
	var body := Node3D.new()
	body.scale = Vector3.ONE * scale_factor
	parent.add_child(body)
	_box(body, Vector3(2.05, 0.58, 4.1), Vector3(0, 0.63, 0), paint, 0.32, 0.35)
	_box(body, Vector3(1.66, 0.72, 2.0), Vector3(0, 1.22, -0.28), Color(0.10, 0.18, 0.23), 0.2, 0.25)
	_box(body, Vector3(1.72, 0.08, 1.9), Vector3(0, 1.60, -0.28), paint, 0.28, 0.25)
	_box(body, Vector3(1.7, 0.06, 0.18), Vector3(0, 1.57, -1.25), Color(0.08, 0.09, 0.10), 0.25, 0.2)
	for x in [-1.02, 1.02]:
		for z in [-1.35, 1.35]:
			var wheel := _cylinder(body, 0.43, 0.28, Vector3(x, 0.43, z), Color(0.035, 0.04, 0.045))
			wheel.rotation.z = PI * 0.5
			var hub := _cylinder(body, 0.19, 0.30, Vector3(x * 1.01, 0.43, z), Color(0.55, 0.59, 0.62))
			hub.rotation.z = PI * 0.5
	for x in [-0.68, 0.68]:
		_box(body, Vector3(0.42, 0.18, 0.08), Vector3(x, 0.75, -2.08), Color(1.0, 0.88, 0.62), 0.25)
		_box(body, Vector3(0.42, 0.18, 0.08), Vector3(x, 0.75, 2.08), Color(0.72, 0.08, 0.06), 0.25)

func _build_car() -> void:
	car = CharacterBody3D.new()
	car.position = Vector3(0, 0.2, 12)
	add_child(car)
	_make_car_model(car, Color(0.05, 0.35, 0.95))
	var camera := Camera3D.new()
	camera.position = Vector3(0, 5.8, 11.5)
	camera.rotation_degrees = Vector3(-22, 0, 0)
	camera.current = true
	camera.fov = 72
	car.add_child(camera)
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(2.1, 1.5, 4.0)
	collision.shape = shape
	collision.position.y = 0.75
	car.add_child(collision)

func _build_traffic() -> void:
	var paints := [Color(0.85, 0.22, 0.12), Color(0.83, 0.84, 0.80), Color(0.12, 0.48, 0.68), Color(0.18, 0.20, 0.22)]
	for i in range(4):
		var vehicle := Node3D.new()
		vehicle.position = Vector3(-5.5 + i * 3.6, 0.0, -70.0 - i * 34.0)
		add_child(vehicle)
		_make_car_model(vehicle, paints[i], 0.72)
		traffic.append(vehicle)

func _update_traffic(delta: float) -> void:
	for vehicle in traffic:
		vehicle.position.z += (10.0 + absf(speed) * 0.35) * delta
		if vehicle.position.z > 55.0:
			vehicle.position.z = -150.0 - randf() * 50.0

func _build_engine_audio() -> void:
	engine_player = AudioStreamPlayer.new()
	var generator := AudioStreamGenerator.new()
	generator.mix_rate = 22050
	generator.buffer_length = 0.25
	engine_player.stream = generator
	engine_player.volume_db = -17.0
	add_child(engine_player)
	engine_player.play()
	engine_playback = engine_player.get_stream_playback() as AudioStreamGeneratorPlayback

func _update_engine_audio() -> void:
	if engine_playback == null:
		return
	var frames := engine_playback.get_frames_available()
	var sample_rate := 22050.0
	var base_frequency := 48.0 + absf(speed) * 3.2
	for i in range(frames):
		var sample := sin(audio_phase) * (0.10 + absf(speed) / MAX_SPEED * 0.12)
		audio_phase += TAU * base_frequency / sample_rate
		if audio_phase > TAU:
			audio_phase -= TAU
		engine_playback.push_frame(Vector2(sample, sample))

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
	# Touch buttons for Android landscape screens.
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
	# Pin controls to the bottom edge so negative Y offsets place them ON screen.
	button.anchor_top = 1.0
	button.anchor_bottom = 1.0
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

extends Node3D

var player: Node3D
var camera: Camera3D
var character_sprite: AnimatedSprite3D
var vertical_speed := 0.0
var jump_was_pressed := false
var facing_left := false
var idle_phase := 0.0
var stick := Vector2.ZERO
var finger := -1
var touch_origin := Vector2.ZERO
var joystick_center := Vector2.ZERO
var joystick_visible := false
var hud: Control

func _build_character() -> void:
	var atlas := load("res://assets/pasquale_sprite.webp") as Texture2D
	if atlas == null:
		push_error("Atlante 2D di Pasquale non caricato")
		return
	var cell_size := Vector2(atlas.get_width() / 4.0, atlas.get_height() / 2.0)
	var frames := SpriteFrames.new()
	frames.add_animation("idle")
	frames.set_animation_speed("idle", 2.0)
	frames.set_animation_loop("idle", true)
	frames.add_animation("walk")
	frames.set_animation_speed("walk", 8.0)
	frames.set_animation_loop("walk", true)
	for frame_index in range(4):
		var idle_frame := AtlasTexture.new()
		idle_frame.atlas = atlas
		idle_frame.region = Rect2(Vector2(frame_index * cell_size.x, 0), cell_size)
		idle_frame.filter_clip = true
		frames.add_frame("idle", idle_frame)
		var walk_frame := AtlasTexture.new()
		walk_frame.atlas = atlas
		walk_frame.region = Rect2(Vector2(frame_index * cell_size.x, cell_size.y), cell_size)
		walk_frame.filter_clip = true
		frames.add_frame("walk", walk_frame)
	character_sprite = AnimatedSprite3D.new()
	character_sprite.name = "Pasquale2D"
	character_sprite.sprite_frames = frames
	character_sprite.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
	character_sprite.pixel_size = 0.018
	character_sprite.position.y = cell_size.y * character_sprite.pixel_size * 0.5
	character_sprite.shaded = false
	player.add_child(character_sprite)
	character_sprite.play("idle")

func _ready():
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR
	env.environment.background_color = Color("#83d1ff")
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color.WHITE
	env.environment.ambient_light_energy = 1.15
	add_child(env)
	var sun := DirectionalLight3D.new()
	add_child(sun)
	sun.rotation_degrees = Vector3(-45,-35,0)
	sun.light_color = Color("#fff1d2")
	sun.light_energy = 1.35
	sun.shadow_enabled = true
	var floor_mesh := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(500,500)
	floor_mesh.mesh = plane
	var floor_material := StandardMaterial3D.new()
	floor_material.albedo_color = Color("#6eaa4f")
	floor_material.roughness = 0.95
	floor_mesh.material_override = floor_material
	add_child(floor_mesh)
	player = Node3D.new()
	player.name = "Pasquale"
	add_child(player)
	_build_character()
	camera = Camera3D.new()
	add_child(camera)
	camera.current = true
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = 7.0
	camera.position = Vector3(0,2.4,14.0)
	camera.look_at(Vector3(0,1.4,0))
	var layer := CanvasLayer.new()
	add_child(layer)
	hud = Control.new()
	layer.add_child(hud)
	hud.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.draw.connect(draw_hud)

func draw_hud():
	var center := joystick_center if joystick_visible else Vector2(115,hud.size.y-115)
	var knob_offset := stick*60 if joystick_visible else Vector2.ZERO
	hud.draw_circle(center,85,Color(0,0,0,.32))
	hud.draw_arc(center,85,0,TAU,64,Color(1,1,1,.85),4)
	hud.draw_circle(center+knob_offset,32,Color(1,1,1,.82))

func _input(event):
	var screen_width := get_viewport().get_visible_rect().size.x
	if event is InputEventScreenTouch:
		if event.pressed and finger == -1 and event.position.x < screen_width*0.5:
			finger = event.index
			touch_origin = event.position
			joystick_center = touch_origin
			joystick_visible = true
		elif not event.pressed and event.index == finger:
			finger = -1
			stick = Vector2.ZERO
			joystick_visible = false
			hud.queue_redraw()
	elif event is InputEventScreenDrag and event.index == finger:
		stick = ((event.position-touch_origin)/75.0).limit_length()
		hud.queue_redraw()
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed and finger == -1 and event.position.x < screen_width*0.5:
			finger = -2
			touch_origin = event.position
			joystick_center = touch_origin
			joystick_visible = true
		elif not event.pressed and finger == -2:
			finger = -1
			stick = Vector2.ZERO
			joystick_visible = false
			hud.queue_redraw()
	elif event is InputEventMouseMotion and finger == -2:
		stick = ((event.position-touch_origin)/75.0).limit_length()
		hud.queue_redraw()

func _process(delta):
	var horizontal := clampf(stick.x + Input.get_axis("ui_left", "ui_right"), -1.0, 1.0)
	var jump_input := stick.y < -0.65 or Input.is_action_pressed("ui_up") or Input.is_action_pressed("ui_accept")
	var grounded := player.position.y <= 0.001
	if jump_input and not jump_was_pressed and grounded:
		vertical_speed = 6.2
	jump_was_pressed = jump_input
	if not grounded or vertical_speed > 0.0:
		vertical_speed -= 16.0 * delta
		player.position.y = maxf(0.0, player.position.y + vertical_speed * delta)
		if player.position.y == 0.0:
			vertical_speed = 0.0
	else:
		player.position.y = 0.0
	var movement_amount := absf(horizontal)
	if movement_amount > 0.05:
		player.position.x += horizontal * 4.0 * delta
		facing_left = horizontal < 0.0
		character_sprite.flip_h = facing_left
		if character_sprite.animation != "walk":
			character_sprite.play("walk")
	else:
		if character_sprite.animation != "idle":
			character_sprite.play("idle")
	camera.position = camera.position.lerp(Vector3(player.position.x, 2.4, 14.0), minf(delta * 5.0, 1.0))
	camera.look_at(Vector3(player.position.x, 1.4, 0.0))
	hud.queue_redraw()

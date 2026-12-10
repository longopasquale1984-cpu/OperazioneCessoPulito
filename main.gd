extends Node3D
var player: Node3D
var camera: Camera3D
var character_sprite: Sprite3D
var phase := 0.0
var stick := Vector2.ZERO
var finger := -1
var origin := Vector2.ZERO
var joystick_center := Vector2.ZERO
var joystick_visible := false
var idle_phase := 0.0
var hud: Control

func _ready():
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR
	env.environment.background_color = Color("#a9bdce")
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color.WHITE
	env.environment.ambient_light_energy = 0.7
	add_child(env)
	var sun := DirectionalLight3D.new()
	add_child(sun)
	sun.rotation_degrees = Vector3(-55,-35,0)
	sun.shadow_enabled = true
	var floor_mesh := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(200,200)
	floor_mesh.mesh = plane
	var floor_material := StandardMaterial3D.new()
	floor_material.albedo_color = Color("#82949b")
	floor_mesh.material_override = floor_material
	add_child(floor_mesh)
	player = Node3D.new()
	player.name = "Pasquale"
	add_child(player)
	character_sprite = Sprite3D.new()
	character_sprite.name = "PasqualeSprite"
	character_sprite.texture = load("res://assets/pasquale.webp")
	character_sprite.pixel_size = 2.45 / 384.0
	character_sprite.position = Vector3(0,1.225,0)
	character_sprite.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
	character_sprite.shaded = false
	character_sprite.double_sided = true
	character_sprite.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	player.add_child(character_sprite)
	camera = Camera3D.new()
	add_child(camera)
	camera.current = true
	camera.position = Vector3(5,6,5)
	camera.look_at(Vector3(0,1,0))
	var layer := CanvasLayer.new()
	add_child(layer)
	hud = Control.new()
	layer.add_child(hud)
	hud.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.draw.connect(draw_hud)

func draw_hud():
	if not joystick_visible:
		return
	hud.draw_circle(joystick_center,85,Color(0,0,0,.25))
	hud.draw_arc(joystick_center,85,0,TAU,64,Color(1,1,1,.6),3)
	hud.draw_circle(joystick_center+stick*60,32,Color(1,1,1,.7))

func _input(event):
	if event is InputEventScreenTouch:
		if event.pressed and finger == -1 and event.position.x < get_viewport().get_visible_rect().size.x*.5:
			finger = event.index
			origin = event.position
			joystick_center = origin
			joystick_visible = true
		elif not event.pressed and event.index == finger:
			finger = -1
			stick = Vector2.ZERO
			joystick_visible = false
			hud.queue_redraw()
	elif event is InputEventScreenDrag and event.index == finger:
		stick = ((event.position-origin)/75.0).limit_length()
		hud.queue_redraw()

func _process(delta):
	var input := stick + Input.get_vector("ui_left","ui_right","ui_up","ui_down")
	input = input.limit_length()
	var direction := Vector3(input.x+input.y,0,input.y-input.x)/sqrt(2.0)
	var movement_amount := direction.length()
	idle_phase += delta
	if movement_amount > .05:
		player.position += direction*3.5*delta
		player.rotation.y = lerp_angle(player.rotation.y,atan2(direction.x,direction.z),min(delta*12,1.0))
		phase += delta*10
		character_sprite.position.y = 1.225 + abs(sin(phase*2.0))*.035*movement_amount
		character_sprite.rotation.z = sin(phase)*.025*movement_amount
	else:
		player.position.y = sin(idle_phase*2.0)*.018
		character_sprite.position.y = 1.225 + sin(idle_phase*2.0)*.01
		character_sprite.rotation.z = sin(idle_phase*1.6)*.006
	camera.position = camera.position.lerp(player.position+Vector3(5,6,5),min(delta*5.0,1.0))
	camera.look_at(player.position+Vector3(0,1,0))
	hud.queue_redraw()

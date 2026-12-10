extends Node3D

var player: Node3D
var camera: Camera3D
var legs: Array[Node3D] = []
var arms: Array[Node3D] = []
var walk_phase := 0.0
var idle_phase := 0.0
var stick := Vector2.ZERO
var finger := -1
var touch_origin := Vector2.ZERO
var joystick_center := Vector2.ZERO
var joystick_visible := false
var hud: Control

func _material(color: Color, roughness: float = 0.82) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = roughness
	material.metallic = 0.0
	material.shading_mode = BaseMaterial3D.SHADING_MODE_PER_PIXEL
	return material

func _sphere(parent: Node3D, node_name: String, pos: Vector3, size: Vector3, color: Color) -> MeshInstance3D:
	var item := MeshInstance3D.new()
	item.name = node_name
	var mesh := SphereMesh.new()
	mesh.radius = 0.5
	mesh.height = 1.0
	item.mesh = mesh
	item.material_override = _material(color)
	parent.add_child(item)
	item.position = pos
	item.scale = size
	return item

func _capsule(parent: Node3D, node_name: String, pos: Vector3, width: float, height: float, color: Color) -> MeshInstance3D:
	var item := MeshInstance3D.new()
	item.name = node_name
	var mesh := CapsuleMesh.new()
	mesh.radius = width * 0.5
	mesh.height = height
	item.mesh = mesh
	item.material_override = _material(color)
	parent.add_child(item)
	item.position = pos
	return item

func _cylinder(parent: Node3D, node_name: String, pos: Vector3, radius: float, height: float, color: Color) -> MeshInstance3D:
	var item := MeshInstance3D.new()
	item.name = node_name
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = height
	item.mesh = mesh
	item.material_override = _material(color)
	parent.add_child(item)
	item.position = pos
	return item

func _box(parent: Node3D, node_name: String, pos: Vector3, size: Vector3, color: Color) -> MeshInstance3D:
	var item := MeshInstance3D.new()
	item.name = node_name
	var mesh := BoxMesh.new()
	mesh.size = size
	item.mesh = mesh
	item.material_override = _material(color)
	parent.add_child(item)
	item.position = pos
	return item

func _build_character() -> void:
	var model_scene := load("res://assets/pasquale.glb") as PackedScene
	if model_scene == null:
		push_error("Modello 3D di Pasquale non caricato")
		return
	var model := model_scene.instantiate() as Node3D
	model.name = "Pasquale3D"
	model.rotation.y = PI # il modello glTF ha il volto orientato verso +Z dopo la conversione assi
	player.add_child(model)
	for node_name in ["LeftLegPivot", "RightLegPivot"]:
		var leg := model.find_child(node_name, true, false) as Node3D
		if leg != null:
			legs.append(leg)
	for node_name in ["LeftArmPivot", "RightArmPivot"]:
		var arm := model.find_child(node_name, true, false) as Node3D
		if arm != null:
			arms.append(arm)
	if legs.size() != 2 or arms.size() != 2:
		push_error("Il modello 3D non contiene i quattro snodi animabili")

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
	plane.size = Vector2(200,200)
	floor_mesh.mesh = plane
	var floor_material := _material(Color("#83bd55"))
	floor_mesh.material_override = floor_material
	add_child(floor_mesh)
	var grid_color := Color("#65993f")
	for grid_index in range(-10,11):
		var grid_offset := float(grid_index)*10.0
		_box(floor_mesh, "GrigliaX"+str(grid_index), Vector3(grid_offset,0.012,0), Vector3(0.055,0.01,200), grid_color)
		_box(floor_mesh, "GrigliaZ"+str(grid_index), Vector3(0,0.012,grid_offset), Vector3(200,0.01,0.055), grid_color)
	player = Node3D.new()
	player.name = "Pasquale"
	player.rotation.y = PI/4.0
	add_child(player)
	_build_character()
	camera = Camera3D.new()
	add_child(camera)
	camera.current = true
	camera.position = Vector3(3.8,5.4,3.8)
	camera.fov = 55.0
	camera.look_at(Vector3(0,1.25,0))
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
	var input := stick + Input.get_vector("ui_left","ui_right","ui_up","ui_down")
	input = input.limit_length()
	var direction := Vector3(input.x+input.y,0,input.y-input.x)/sqrt(2.0)
	var movement_amount := direction.length()
	idle_phase += delta
	if movement_amount > 0.05:
		player.position.x += direction.x*3.5*delta
		player.position.z += direction.z*3.5*delta
		player.rotation.y = lerp_angle(player.rotation.y,atan2(direction.x,direction.z),min(delta*12.0,1.0))
		walk_phase += delta*10.0
		player.position.y = abs(sin(walk_phase*2.0))*0.04*movement_amount
	else:
		player.position.y = sin(idle_phase*2.0)*0.012
	for i in range(legs.size()):
		var swing := sin(walk_phase+float(i)*PI)*0.62*movement_amount
		var idle_sway := sin(idle_phase*1.6+float(i)*PI)*0.025*(1.0-movement_amount)
		legs[i].rotation.x = swing + idle_sway
		arms[i].rotation.x = -swing*0.65 + idle_sway
	camera.position = camera.position.lerp(player.position+Vector3(3.8,5.4,3.8),min(delta*5.0,1.0))
	camera.look_at(player.position+Vector3(0,1.25,0))
	hud.queue_redraw()


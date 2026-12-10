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
	var skin := Color("#e0a078")
	var skin_light := Color("#f0ad84")
	var beard := Color("#4b413a")
	var black := Color("#11151c")
	var pants_color := Color("#293845")
	var tattoo := Color("#211d1a")
	var straw := Color("#e7bd60")
	var bead_colors := [Color("#f0d08b"), Color("#b97835"), Color("#ffe4ac")]

	_sphere(player, "Pantaloni", Vector3(0,0.77,0), Vector3(0.74,0.46,0.48), pants_color)
	_sphere(player, "Canottiera", Vector3(0,1.38,0), Vector3(0.91,0.91,0.54), black)
	_sphere(player, "Collo", Vector3(0,1.93,0.02), Vector3(0.27,0.30,0.27), skin)
	_sphere(player, "Testa", Vector3(0,2.18,0.03), Vector3(0.79,0.91,0.70), skin_light)
	_sphere(player, "Barba", Vector3(0,1.98,0.29), Vector3(0.73,0.48,0.43), beard)
	_sphere(player, "Basette", Vector3(-0.31,2.15,0.22), Vector3(0.17,0.38,0.18), beard)
	_sphere(player, "Basette2", Vector3(0.31,2.15,0.22), Vector3(0.17,0.38,0.18), beard)
	_sphere(player, "BaffoSinistro", Vector3(-0.105,2.16,0.46), Vector3(0.22,0.10,0.10), beard)
	_sphere(player, "BaffoDestro", Vector3(0.105,2.16,0.46), Vector3(0.22,0.10,0.10), beard)
	_sphere(player, "Naso", Vector3(0,2.23,0.46), Vector3(0.13,0.17,0.16), skin_light)
	_sphere(player, "OrecchioSinistro", Vector3(-0.42,2.22,0.02), Vector3(0.15,0.22,0.14), skin)
	_sphere(player, "OrecchioDestro", Vector3(0.42,2.22,0.02), Vector3(0.15,0.22,0.14), skin)

	_sphere(player, "OcchialeSinistro", Vector3(-0.18,2.34,0.36), Vector3(0.27,0.18,0.07), Color("#101316"))
	_sphere(player, "OcchialeDestro", Vector3(0.18,2.34,0.36), Vector3(0.27,0.18,0.07), Color("#101316"))
	_box(player, "PonteOcchiali", Vector3(0,2.35,0.42), Vector3(0.12,0.045,0.04), Color("#252628"))
	_box(player, "AstaOcchialiSinistra", Vector3(-0.39,2.34,0.15), Vector3(0.25,0.035,0.04), Color("#252628"))
	_box(player, "AstaOcchialiDestra", Vector3(0.39,2.34,0.15), Vector3(0.25,0.035,0.04), Color("#252628"))

	_cylinder(player, "TesaCappello", Vector3(0,2.62,0.02), 0.58, 0.09, straw)
	_cylinder(player, "CoronaCappello", Vector3(0,2.82,0.02), 0.39, 0.39, straw)
	_cylinder(player, "FasciaCappello", Vector3(0,2.72,0.02), 0.405, 0.07, Color("#a17d49"))
	_sphere(player, "BottoneCappello", Vector3(0.30,2.75,0.37), Vector3(0.10,0.10,0.05), Color("#e0c995"))

	_sphere(player, "SpallaSinistra", Vector3(-0.43,1.67,0), Vector3(0.38,0.42,0.43), skin)
	_sphere(player, "SpallaDestra", Vector3(0.43,1.67,0), Vector3(0.38,0.42,0.43), skin)
	for side in [-1.0, 1.0]:
		var arm := Node3D.new()
		arm.name = "Braccio" if side < 0 else "Braccio2"
		arm.position = Vector3(side*0.46,1.63,0)
		player.add_child(arm)
		arms.append(arm)
		_capsule(arm, "BraccioSuperiore", Vector3(0,-0.27,0), 0.30, 0.58, skin)
		_capsule(arm, "Avambraccio", Vector3(0,-0.68,0.015), 0.255, 0.52, skin_light)
		_sphere(arm, "Mano", Vector3(0,-0.96,0.04), Vector3(0.25,0.27,0.20), skin_light)
		_cylinder(arm, "TatuaggioFascia", Vector3(0,-0.40,0), 0.158, 0.10, tattoo)
		_cylinder(arm, "TatuaggioPolso", Vector3(0,-0.78,0.01), 0.135, 0.055, tattoo)
		for mark in range(3):
			_box(arm, "SegnoTatuaggio"+str(mark), Vector3(side*0.018,-0.52-float(mark)*0.07,0.135), Vector3(0.19,0.025,0.018), tattoo)

	for side in [-1.0, 1.0]:
		var leg := Node3D.new()
		leg.name = "Gamba" if side < 0 else "Gamba2"
		leg.position = Vector3(side*0.22,0.88,0)
		player.add_child(leg)
		legs.append(leg)
		_capsule(leg, "Coscia", Vector3(0,-0.25,0), 0.31, 0.55, pants_color)
		_capsule(leg, "Polpaccio", Vector3(0,-0.59,0.015), 0.27, 0.48, pants_color)
		_sphere(leg, "Stivale", Vector3(0,-0.81,0.12), Vector3(0.34,0.17,0.48), Color("#171819"))
		_box(leg, "Suola", Vector3(0,-0.90,0.13), Vector3(0.34,0.045,0.46), Color("#08090a"))

	for strand in range(2):
		for bead_index in range(19):
			var t := float(bead_index) / 18.0
			var x: float = lerpf(-0.31,0.31,t)
			var y := 1.83 - sin(t*PI)*(0.42 + float(strand)*0.12)
			var z := 0.38 + float(strand)*0.025
			_sphere(player, "Perla"+str(strand)+"_"+str(bead_index), Vector3(x,y,z), Vector3.ONE*0.055, bead_colors[(bead_index+strand)%bead_colors.size()])
	_sphere(player, "Ciondolo", Vector3(0,1.27,0.47), Vector3(0.16,0.19,0.06), Color("#d3a83c"))
	_sphere(player, "IncisioneCiondolo", Vector3(0,1.28,0.515), Vector3(0.065,0.075,0.025), Color("#f0cf69"))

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

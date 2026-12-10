extends Node3D
var player: Node3D
var camera: Camera3D
var legs: Array[Node3D] = []
var arms: Array[Node3D] = []
var phase := 0.0
var stick := Vector2.ZERO
var finger := -1
var origin := Vector2.ZERO
var joystick_center := Vector2.ZERO
var joystick_visible := false
var idle_phase := 0.0
var hud: Control
func part(parent: Node3D, pos: Vector3, scale_v: Vector3, color: Color) -> MeshInstance3D:
	var n := MeshInstance3D.new()
	n.mesh = SphereMesh.new()
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	n.material_override = mat
	parent.add_child(n)
	n.position = pos
	n.scale = scale_v
	return n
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
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color("#82949b")
	floor_mesh.material_override = mat
	add_child(floor_mesh)
	player = Node3D.new()
	add_child(player)
	var skin := Color("#c69270")
	var shirt := Color("#42484e")
	part(player,Vector3(0,1.25,0),Vector3(.85,1.0,.55),shirt)
	part(player,Vector3(0,1.94,0),Vector3(.58,.68,.56),skin)
	part(player,Vector3(0,2.14,-.025),Vector3(.57,.30,.55),Color("#77716b"))
	part(player,Vector3(0,1.78,.15),Vector3(.48,.33,.40),Color("#514b45"))
	for s in [-1,1]:
		part(player,Vector3(s*.12,1.99,.26),Vector3(.055,.04,.025),Color("#292929"))
		var leg := Node3D.new()
		player.add_child(leg)
		leg.position = Vector3(s*.20,.87,0)
		legs.append(leg)
		part(leg,Vector3(0,-.34,0),Vector3(.32,.75,.32),Color("#283748"))
		part(leg,Vector3(0,-.76,.10),Vector3(.34,.20,.49),Color("#282828"))
		var arm := Node3D.new()
		player.add_child(arm)
		arm.position = Vector3(s*.46,1.55,0)
		arms.append(arm)
		part(arm,Vector3(0,-.16,0),Vector3(.25,.39,.25),shirt)
		part(arm,Vector3(0,-.44,0),Vector3(.22,.40,.22),skin)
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
	else:
		player.position.y = sin(idle_phase*2.0)*.018
	for i in range(2):
		var swing := sin(phase+i*PI)*.65*movement_amount
		var idle_sway := sin(idle_phase*1.6+i*PI)*.025*(1.0-movement_amount)
		legs[i].rotation.x = swing + idle_sway*.35
		arms[i].rotation.x = -swing + idle_sway
	camera.position = camera.position.lerp(player.position+Vector3(5,6,5),min(delta*5.0,1.0))
	camera.look_at(player.position+Vector3(0,1,0))
	hud.queue_redraw()

extends Node3D
const Fauna = preload("res://fauna.gd")
var body := {}
var metal := StandardMaterial3D.new()
var glow := OmniLight3D.new()
var halo:MeshInstance3D
var clock := 0.
var previous := "-"

func setup(stage):
	visible = false
	body = Fauna.rig(stage,self,"deer")
	body.step = 0.
	body.root.scale = Vector3.ONE*1.72
	metal.metallic = .48
	metal.roughness = .33
	metal.emission_enabled = true
	for side in [-1,1]:
		var start = Vector3(side*.081,.12,-.02)
		var fork = Vector3(side*.26,.34,-.11)
		var knee = Vector3(side*.38,.51,-.22)
		tine(start,fork,.045,.031)
		tine(fork,knee,.031,.023)
		tine(fork,Vector3(side*.21,.55,.09),.026,.004)
		tine(knee,Vector3(side*.31,.75,-.15),.023,.003)
		tine(knee,Vector3(side*.53,.66,-.32),.018,.003)
		tine(Vector3(side*.11,.07,.07),Vector3(0,.01,.17),.014,.01)
	halo = stage.model("orbit",body.root)
	halo.position.y = .07
	halo.scale = Vector3.ONE*.57
	halo.material_override = metal
	glow.omni_range = 3.8
	glow.position.y = 1.18
	body.root.add_child(glow)

func tine(start:Vector3,end:Vector3,wide:float,thin:float):
	var twig := MeshInstance3D.new()
	var shape := CylinderMesh.new()
	shape.height = start.distance_to(end)
	shape.bottom_radius = wide
	shape.top_radius = thin
	shape.radial_segments = 7
	shape.rings = 1
	twig.mesh = shape
	twig.material_override = metal
	body.head.add_child(twig)
	twig.position = (start+end)*.5
	twig.quaternion = Quaternion(Vector3.UP,start.direction_to(end))

func update(stage,sim,dt:float):
	var b = sim.s.brack
	visible = b.awake
	if not visible:
		return
	clock += dt
	var walking:bool = b.order!=""
	var age:float = dt*12.
	body.p = b.p
	body.root.rotation.y = lerp_angle(body.root.rotation.y,b.angle,minf(1,age))
	if walking:
		body.step += age
	Fauna.pose(body,sim,clock,walking,false)
	body.head.rotation.x *= .48
	var key:String = b.habit
	if previous!=key:
		previous = key
		var tint = {"mercy":Color("60ebc1"),"tithe":Color("ff5936")}.get(key,Color("f7c169"))
		metal.albedo_color = tint
		metal.emission = tint
		glow.light_color = tint
	metal.emission_energy_multiplier = .48+(.46 if walking else .12)*sin(clock*3.)+.32
	glow.light_energy = (1.45 if walking else .54)+.12*sin(clock*3.)
	halo.rotation.y += dt*(.6 if key!="tithe" else -1.)

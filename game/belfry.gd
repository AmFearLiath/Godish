extends Node3D

# The village keeps the recovered bell on the original offering circle.
var pivot := Node3D.new()
var tongue := Node3D.new()
var bronze := StandardMaterial3D.new()
var age := 10.
var memory := ""
var grain:Texture2D

func part(parent:Node3D,shape:Mesh,at:Vector3,metal:Material):
	var piece := MeshInstance3D.new()
	piece.mesh = shape
	piece.material_override = metal
	piece.position = at
	parent.add_child(piece)
	return piece

func beam(at:Vector3,dimensions:Vector3,mat:Material):
	var wood := BoxMesh.new()
	wood.size = dimensions
	return part(self,wood,at,mat)

func _ready():
	var oak := StandardMaterial3D.new()
	oak.albedo_color = Color("73482f")
	oak.albedo_texture = grain
	oak.uv1_scale = Vector3(3.2,.35,1.)
	oak.uv1_triplanar = true
	var lintel = oak.duplicate()
	lintel.uv1_scale = Vector3(.35,3.2,1.)
	var brass := StandardMaterial3D.new()
	brass.albedo_color = Color("efbd71")
	brass.metallic = .55
	brass.roughness = .33
	bronze.albedo_color = Color("d7a158")
	bronze.albedo_texture = grain
	bronze.uv1_triplanar = true
	bronze.uv1_scale = Vector3.ONE*.65
	bronze.metallic = .52
	bronze.roughness = .38
	bronze.emission_enabled = true
	for side in [-1,1]:
		var x = side*.73
		beam(Vector3(x,1,0),Vector3(.17,2.,.18),oak)
		beam(Vector3(x,.13,0),Vector3(.25,.26,.88),oak)
		for y in [.34,1.58,1.93]:
			beam(Vector3(x,y,0),Vector3(.19,.084,.2),bronze)
		beam(Vector3(side*.92,1.78,0),Vector3(.06,.22,.25),brass)
		beam(Vector3(side*.58,1.58,0),Vector3(.095,.41,.095),oak).rotation.z = side*.76
		for z in [-.125,.125]:
			beam(Vector3(x,1.78,z),Vector3(.085,.085,.025),brass).rotation.z = PI/4.
	beam(Vector3(0,1.78,0),Vector3(2.06,.19,.23),lintel)
	add_child(pivot)
	pivot.position.y = 1.73
	# Revolve the shoulder, waist, flared lip and hollow inner wall.
	var profile := PackedVector2Array([Vector2(.01,-.02),Vector2(.13,-.02),Vector2(.13,-.15),Vector2(.29,-.19),Vector2(.34,-.26),Vector2(.37,-.53),Vector2(.42,-.72),Vector2(.53,-.84),Vector2(.54,-.88),Vector2(.47,-.88),Vector2(.34,-.69),Vector2(.28,-.32),Vector2(.01,-.24)])
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 32:
		for j in range(1,profile.size()):
			for k in [0,1,2,2,1,3]:
				var p := profile[j-1+(k%2)]
				var angle := (i+(int(k)/2))*TAU/32.
				surface.add_vertex(Vector3(p.x*cos(angle),p.y,p.x*sin(angle)))
	surface.index()
	surface.generate_normals()
	bronze.cull_mode = BaseMaterial3D.CULL_DISABLED
	part(pivot,surface.commit(),Vector3.ZERO,bronze)
	for band in [Vector2(.346,-.29),Vector2(.4,-.64),Vector2(.415,-.69),Vector2(.534,-.86)]:
		var rim := TorusMesh.new()
		rim.inner_radius = band.x-.015
		rim.outer_radius = band.x+.015
		rim.rings = 32
		rim.ring_segments = 8
		part(pivot,rim,Vector3.UP*band.y,brass)
	pivot.add_child(tongue)
	var rod := CylinderMesh.new()
	rod.top_radius = .025
	rod.bottom_radius = .025
	rod.height = .75
	part(tongue,rod,Vector3.DOWN*.59,brass)
	var knob := SphereMesh.new()
	knob.radius = .1
	knob.height = .2
	part(tongue,knob,Vector3.DOWN*.98,brass)

func update(sim,dt:float):
	visible = sim.toll.bell(sim.s)
	if not visible:
		memory = ""
		return
	var state = sim.s.toll
	var key := str([sim.s.seed,state.ending,state.next])
	if memory!=key:
		memory = key
		age = 0. if state.next>0 and state.next-sim.s.time>=sim.cfg.day-1. else 10.
		bronze.emission = Color("ff6329") if state.ending=="levy" else Color("ffcb77")
	age += dt
	var power := exp(-age*1.35)
	pivot.rotation.x = sin(age*10.)*power*1.1
	tongue.rotation.x = -sin(age*10.-.45)*power*.65
	bronze.emission_energy_multiplier = .09+power*.65

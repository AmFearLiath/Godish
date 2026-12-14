extends Node3D
var ship:MeshInstance3D
var rafts := []
var fire := MeshInstance3D.new()
var light := OmniLight3D.new()
var rain := CPUParticles3D.new()
var gale := AudioStreamPlayer.new()
var flash := 0.
var wind_time := 0.
var volume := 1.
var marker:MeshInstance3D
var passengers := []

func lantern(target:Node3D,p:Vector3):
	var mesh := SphereMesh.new()
	mesh.radius = .112
	mesh.height = .27
	mesh.radial_segments = 10
	var glass := StandardMaterial3D.new()
	glass.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	glass.albedo_color = Color(4.,1.76,.36)
	mesh.material = glass
	var glow := MeshInstance3D.new()
	glow.mesh = mesh
	target.add_child(glow)
	glow.position = p
	var lamp := OmniLight3D.new()
	glow.add_child(lamp)
	lamp.light_color = Color("ffae51")
	lamp.omni_range = 3.2
	lamp.light_energy = 2.8

func setup(stage,grain):
	ship = stage.model("cutter",self)
	lantern(ship,Vector3(0,1.09,1.91))
	marker = stage.model("orbit",self)
	marker.scale = Vector3.ONE*1.5
	for i in 3:
		var raft = stage.model("flotsam",self)
		lantern(raft,Vector3(.34,1.94,0))
		rafts.append(raft)
		var castaway = stage.puppet(i+1)
		castaway.reparent(raft,false)
		castaway.position = Vector3(-.25,.16,.29)
		castaway.scale = Vector3.ONE*.82
		var rider = stage.puppet(i+1)
		rider.reparent(ship,false)
		rider.position = Vector3(.26 if i==1 else -.26,.53,[-1.,-.6,1.04][i])
		rider.scale = Vector3.ONE*.73
		passengers.append(rider)
	add_child(fire)
	var curtain := QuadMesh.new()
	curtain.size = Vector2(2.15,2.1)
	fire.mesh = curtain
	var flame := ShaderMaterial.new()
	flame.shader = preload("res://fire.gdshader")
	flame.set_shader_parameter("grain",grain)
	fire.material_override = flame
	fire.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	fire.add_child(light)
	light.light_color = Color("ff9331")
	light.omni_range = 10
	light.position.y = -.48
	add_child(rain)
	rain.emitting = false
	rain.amount = 1400
	rain.lifetime = .95
	rain.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	rain.emission_box_extents = Vector3(12,1,12)
	rain.gravity = Vector3(2,-4,0)
	rain.direction = Vector3(.32,-1.,-.1)
	rain.spread = 3
	rain.initial_velocity_min = 16
	rain.initial_velocity_max = 21
	rain.particle_flag_align_y = true
	rain.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var drop := BoxMesh.new()
	drop.size = Vector3(.012,.29,.012)
	var water := StandardMaterial3D.new()
	water.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	water.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	water.albedo_color = Color(.68,.76,.81,.21)
	drop.material = water
	rain.mesh = drop
	add_child(gale)
	gale.stream = preload("res://assets/gale.wav")
	gale.volume_db = -60.
	gale.finished.connect(gale.play)
	gale.play()

func afloat(node:Node3D,p:Vector2,t:float,wind:float):
	var phase := p.dot(Vector2(.72,.58))-t*1.9
	node.position = Vector3(p.x,wind*(.145*sin(phase)+.064*sin(p.y*1.86+t*2.7)),p.y)
	node.rotation.z = wind*.123*cos(phase)
	node.rotation.x = wind*.062*sin(t*1.8+p.x)

func update(stage,sim,dt:float):
	var w = sim.s.watch
	var t:float = stage.time
	var wind:float = w.wind
	var env = stage.env
	flash = maxf(0,flash-dt*1.8)
	stage.sun.light_energy *= 1.-wind*.52+flash*1.7
	stage.sun.light_color = stage.sun.light_color.lerp(Color("afcde1"),wind)
	env.fog_density += wind*.026
	env.fog_light_color = Color("93a7aa").lerp(Color("73879a"),wind)
	env.ambient_light_energy += wind*.08+flash*.52
	gale.volume_db = linear_to_db(maxf(.0001,.76*wind*volume))
	rain.emitting = wind>.17 and env.ssao_enabled
	if rain.emitting:
		rain.position = stage.camera.position-stage.camera.global_basis.z*8.+Vector3(-3,9,1)
	var b = sim.watch.tower(sim)
	fire.visible = not b.is_empty() and b.progress>=1. and (w.mode!="active" or w.fuel>0.)
	if fire.visible:
		fire.position = sim.land.world(b.p)+Vector3.UP*5.04
		light.light_energy = 8.6+1.12*sin(t*11.)+.53*cos(t*22.)
	wind_time += dt*wind
	stage.sea.set_shader_parameter("drift",wind_time)
	stage.sea.set_shader_parameter("clock",t)
	stage.sea.set_shader_parameter("storm",wind)
	var underway:bool = w.mode=="active" and not w.course.is_empty() and w.fuel>0
	stage.sea.set_shader_parameter("speed",1. if underway else 0.)
	marker.visible = w.mode=="active"
	if marker.visible:
		marker.position = Vector3(w.port.x,.21,w.port.y)
	var prev := Vector2(ship.position.x,ship.position.z)
	var pos:Vector2 = prev.lerp(w.ship,1.-exp(-dt*13.)) if prev.distance_to(w.ship)<3 else w.ship
	ship.visible = w.mode=="active" or (w.mode=="home" and sim.land.height(w.ship)<0)
	if ship.visible:
		afloat(ship,pos,t,wind)
		ship.rotation.y = lerp_angle(ship.rotation.y,w.angle,1.-exp(-dt*6.))
		stage.sea.set_shader_parameter("vessel",pos)
		stage.sea.set_shader_parameter("bow",Vector2(sin(ship.rotation.y),cos(ship.rotation.y)))
	for i in 3:
		var index:int = w.manifest.find(i)
		passengers[i].visible = w.mode=="active" and index>=w.rafts.size()
		var raft = rafts[i]
		raft.visible = w.mode=="active" and index>=0 and index<w.rafts.size()
		if raft.visible:
			var p:Vector2 = w.rafts[index]
			afloat(raft,p,t,wind)
			var dir:Vector2 = w.ship-p
			stage.animate(raft.get_child(1),{id=i,angle=atan2(dir.x,dir.y),state="wave",carry=false},minf(dt,.1))

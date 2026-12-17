extends Node3D
const Land = preload("res://land.gd")
var land: Land
var meshes := {}
var canopies := []
var chunks := {}
var bushes := {}
var plants := {}
var wilderness
var turn := 0
var improved_preview := false
var dolls := {}
var sun := DirectionalLight3D.new()
var bounce := DirectionalLight3D.new()
var env := Environment.new()
var camera := Camera3D.new()
var spirit = preload("res://spirit.gd").new()
var vault := ShaderMaterial.new()
var eye: MeshInstance3D
var ring: MeshInstance3D
var lamp := OmniLight3D.new()
var soil := ShaderMaterial.new()
var weather = preload("res://seascape.gd").new()
var sea := ShaderMaterial.new()
var aim := Vector2.ZERO
var distance := 19.0
var yaw := 0.0
var pitch := .69
var time := 0.0
var kick := 0.
var last_count := -1
var road_map
var road_revision := -1
var moving := false
var brush_size := 1.
var last_sites := []

func _ready():
	var noise := FastNoiseLite.new()
	noise.frequency = .038
	noise.fractal_octaves = 6
	noise.seed = 72613
	var tile := noise.get_seamless_image(512,512)
	tile.generate_mipmaps()
	var grain := ImageTexture.create_from_image(tile)
	for statue in [idol,phantom]:
		add_child(statue)
		statue.grain = grain
		statue.visible = false
	belfry.grain = grain
	belfry.visible = false
	add_child(belfry)
	var library = preload("res://assets/kiln.glb").instantiate()
	for obj in library.get_children():
		var mat := ShaderMaterial.new()
		mat.shader = preload("res://glaze.gdshader")
		mat.set_shader_parameter("grain",grain)
		mat.set_shader_parameter("mineral",obj.name in ["stone","sun","moon","beacon"])
		mat.set_shader_parameter("thatch",obj.name in ["hut","mill","wood","yard","herbs","school","forge","garden","baths","pennant"])
		if obj.name.begins_with("tree"):
			mat.set_shader_parameter("canopy",true)
			canopies.append(mat)
		mat.set_shader_parameter("wind",obj.name.begins_with("tree") or obj.name.begins_with("bloom") or obj.name=="tuft")
		if obj.name.ends_with("_ii"):
			mat.set_shader_parameter("thatch",true)
		if obj.name=="stone":
			mat.set_shader_parameter("boulder",true)
			canopies.append(mat)
		if obj.name in ["hare_ear","deer_head"]:
			mat.set_shader_parameter("faerie",true)
		if obj.name=="deer_tail":
			mat.set_shader_parameter("glow",1.65)
		if obj.name in ["eye","orbit"]:
			mat.set_shader_parameter("glow",1.24)
		obj.mesh.surface_set_material(0,mat)
		meshes[str(obj.name)] = obj.mesh
	library.free()
	add_child(stag)
	stag.setup(self)
	var leaves = meshes.tuft.surface_get_material(0).duplicate()
	leaves.set_shader_parameter("orchard",true)
	var tree = preload("res://pip_tree.gd").new()
	for kind in ["fruit","plum","wood"]:
		meshes["orch."+kind] = tree.grow(kind,leaves)
	soil.shader = preload("res://earth.gdshader")
	sea.shader = preload("res://sea.gdshader")
	soil.set_shader_parameter("grain",grain)
	sea.set_shader_parameter("grain",grain)
	var ocean := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(700,700)
	plane.subdivide_width = 191
	plane.subdivide_depth = 191
	ocean.mesh = plane
	ocean.material_override = sea
	ocean.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(ocean)
	var horizon = preload("res://skerries.gd").new()
	add_child(horizon)
	horizon.build()
	add_child(camera)
	camera.fov = 39
	camera.far = 400
	camera.environment = env
	add_child(spirit)
	spirit.setup(self)
	vault.shader = preload("res://vault.gdshader")
	vault.set_shader_parameter("grain",grain)
	env.sky = Sky.new()
	env.sky.radiance_size = Sky.RADIANCE_SIZE_64
	env.sky.sky_material = vault
	env.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED
	env.background_mode = Environment.BG_SKY
	env.background_color = Color("a4dded")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("ffe9f4")
	env.ambient_light_energy = .59
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.tonemap_exposure = 1.02
	camera.attributes = CameraAttributesPractical.new()
	env.tonemap_white = 4.8
	env.ssao_enabled = true
	env.ssao_radius = .72
	env.ssao_intensity = 2.
	env.glow_enabled = true
	env.glow_intensity = .46
	env.fog_enabled = true
	env.fog_density = .0042
	env.fog_sky_affect = .15
	env.fog_sun_scatter = .1
	env.fog_light_color = Color("93a7aa")
	add_child(sun)
	sun.rotation_degrees = Vector3(-39,-34,0)
	add_child(bounce)
	bounce.rotation_degrees = Vector3(-26,38,0)
	bounce.light_color = Color("ffe6c5")
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 88
	sun.shadow_blur = 1.65
	eye = model("eye")
	ring = model("orbit")
	eye.add_child(lamp)
	lamp.omni_range = 4
	lamp.light_energy = 2.4
	add_child(weather)
	weather.setup(self,grain)

func model(id:String,parent:Node=self)->MeshInstance3D:
	var m := MeshInstance3D.new()
	m.mesh = meshes[id]
	parent.add_child(m)
	return m

func start(terrain:Land):
	throws.clear()
	spirit.stop(self)
	land = terrain
	pigment = null
	plants.clear()
	if wilderness:
		wilderness.queue_free()
	wilderness = preload("res://wild_view.gd").new()
	add_child(wilderness)
	wilderness.setup(self)
	for i in land.flora.size():
		if land.scenery.has(i):
			continue
		var f = land.flora[i]
		var region := Vector2i((f[1]+Land.OFFSET)/(Land.STEP*Land.SIDE))
		if not plants.has(region):
			plants[region] = {}
		if not plants[region].has(f[0]):
			plants[region][f[0]] = []
		plants[region][f[0]].append(f)
	for old in bushes.values():
		old.queue_free()
	bushes.clear()
	road_map = null
	road_revision = -1
	beacon_at = Vector2.INF
	look_height = .64
	for m in dolls.values():
		m.queue_free()
	dolls.clear()
	last_count = -1
	sea.set_shader_parameter("field",land.texture)
	# Refresh every visual batch without clearing obstacles from a restored world.
	for y in Land.N/Land.SIDE:
		for x in Land.N/Land.SIDE:
			land.dirty[Vector2i(x,y)] = true
	rebuild([])
	orbit(1.0)

var pigment
var paint_revision := -1

func rebuild(houses:Array,paint_only:=false):
	for k in land.dirty:
		if not chunks.has(k):
			var part := MeshInstance3D.new()
			add_child(part)
			part.material_override = soil
			var body := StaticBody3D.new()
			part.add_child(body)
			body.add_child(CollisionShape3D.new())
			chunks[k] = part
		var m = chunks[k]
		m.mesh = land.surface(k)
		m.get_child(0).get_child(0).shape = m.mesh.create_trimesh_shape()
	# Rebuild only the affected vegetation batches for a local brush stroke.
	var refresh_all:bool = houses.size()!=last_count or (road_map and road_map.revision!=road_revision) or (not paint_only and land.dirty.is_empty())
	if pigment:
		land.dirty.merge(pigment.dirty)
		pigment.dirty.clear()
	var regions = plants.keys() if refresh_all else land.dirty.keys()
	land.dirty.clear()
	for region in regions:
		for key in plants.get(region,{}):
			var batch_key := Vector3i(region.x,region.y,meshes.keys().find(key))
			if not bushes.has(batch_key):
				var m := MultiMeshInstance3D.new()
				add_child(m)
				m.multimesh = MultiMesh.new()
				m.multimesh.transform_format = MultiMesh.TRANSFORM_3D
				m.multimesh.mesh = meshes[key]
				if key=="tuft" or key.begins_with("bloom"):
					m.visibility_range_end = 48.
					m.visibility_range_end_margin = 4.
				bushes[batch_key] = m
			var batch = bushes[batch_key].multimesh
			var transforms := []
			for f in plants[region][key]:
				var pos := land.world(f[1])
				if pigment and pigment.sample(f[1]) in [1,2,5,6,7,8,11]:
					continue
				if road_map and road_map.covers(f[1]):
					continue
				if pos.y<.34 or houses.any(func(b):return b.p.distance_to(f[1])<2.1):
					continue
				transforms.append(Transform3D(Basis(Vector3.UP,f[3]).scaled(Vector3.ONE*f[2]),pos))
			batch.instance_count = transforms.size()
			for i in transforms.size():
				batch.set_instance_transform(i,transforms[i])
	last_count = houses.size()

func orbit(delta:float):
	camera.fov = lerpf(camera.fov,39.,1.-exp(-delta*8.))
	aim = aim.limit_length(51.)
	distance = clampf(distance,4.2,114)
	pitch = clampf(pitch,.34,1.34)
	var target := land.world(aim)
	var height := 1.93 if sailing else .64
	height = lerpf(height,2.52,1.-smoothstep(.2,4.2,beacon_at.distance_to(aim)))
	look_height = lerpf(look_height,height,1.-exp(-delta*8))
	target.y = maxf(target.y,.1)+look_height
	var pos := target+Vector3(sin(yaw)*cos(pitch),sin(pitch),cos(yaw)*cos(pitch))*distance
	pos.y = maxf(pos.y,land.height(Vector2(pos.x,pos.z))+1.1)
	for i in range(1,13):
		var fraction := i/12.
		var along := target.lerp(pos,fraction)
		var clip := land.height(Vector2(along.x,along.z))+.22-along.y
		if clip>0:
			pos.y += clip/fraction
	camera.position = camera.position.lerp(pos,1-exp(-delta*11))
	if absf(camera.position.y-target.y)>0. and Vector2(camera.position.x-target.x,camera.position.z-target.z).length()<.001:
		camera.position.z += .001
	var desired := Basis.looking_at(target-camera.position,Vector3.UP)
	camera.basis = camera.basis.slerp(desired,1.-exp(-delta*15.) if camera.fov>39.1 else 1.).orthonormalized()
	var lens := camera.attributes as CameraAttributesPractical
	lens.dof_blur_far_enabled = distance<11 and env.ssao_enabled
	lens.dof_blur_far_distance = distance+1.35
	lens.dof_blur_far_transition = 6.
	lens.dof_blur_amount = .18
	for material in canopies:
		material.set_shader_parameter("observer",camera.position)
		material.set_shader_parameter("focus",target)
	camera.v_offset = kick*sin(time*48.)
	kick *= exp(-delta*9.)

func lighting(hour:float):
	var day := smoothstep(-.38,.46,cos(hour*TAU))
	sun.light_energy = lerpf(.56,2.06,day)
	bounce.light_energy = lerpf(.18,.77,day)
	env.fog_density = .006*clampf(15./distance,.32,1.)
	sun.light_color = Color("8ca1d1").lerp(Color("ffddae"),day)
	env.ambient_light_color = Color("7188b9").lerp(Color("b4ccdf"),day)
	env.ambient_light_energy = lerpf(.42,.71,day)
	env.fog_light_energy = lerpf(.14,.83,day)
	var star := Vector3(-.77*cos(hour*TAU),.638*cos(hour*TAU),sin(hour*TAU)).normalized()
	var light_dir := star if star.y>=0. else -star
	light_dir.y = maxf(.105,light_dir.y)
	sun.look_at(-light_dir,Vector3.UP)
	sun.light_energy *= .12+.88*smoothstep(.0,.13,absf(star.y))
	sea.set_shader_parameter("daylight",day)
	vault.set_shader_parameter("star",star)
	vault.set_shader_parameter("daylight",day)
	vault.set_shader_parameter("clock",time)
	if spirit.active:
		env.fog_density = .0095

func puppet(n:int)->Node3D:
	var root := Node3D.new()
	add_child(root)
	var body := model("pip"+str(3 if n==6 else n%6),root)
	if n>=6:
		# Salt-stained blue wool. Duplicate materials only for the new arrival.
		for index in body.mesh.get_surface_count():
			var base = body.mesh.surface_get_material(index)
			if base is StandardMaterial3D:
				var coat = base.duplicate()
				coat.albedo_color *= Color("87caff") if n==6 else Color.from_hsv(fposmod(n*.618,1.),.38,.98)
				body.set_surface_override_material(index,coat)
		body.scale = Vector3(1.05,1.08,1.05) if n==6 else Vector3(1.+.045*(n%3),.95+.04*(n%4),1.)
	for s in [-1,1]:
		var shoulder := model("mitt",body)
		shoulder.position = Vector3(s*.258,1.392,0)
		model("glove",shoulder).position.y = -.278
		var hip := model("thigh",body)
		hip.position = Vector3(s*.099,.863,0)
		hip.scale.x = .79
		model("boot",hip).position.y = -.402
	model("wood",body).visible = false
	return root

func animate(node:Node3D,m:Dictionary,dt:float):
	var body = node.get_child(0)
	var running:bool = m.state=="flee"
	var walk:bool = m.state in ["walk","fetch","flee","seek"] or ((m.state.begins_with("life.") or m.state.begins_with("craft.")) and not m.path.is_empty())
	var t:float = time*(12. if running else 6.7)+m.id
	var dancing:bool = m.state=="town.dance" and m.wait>0.
	var swing := sin(t) if walk or dancing else 0.
	var sleep:bool = m.state=="sleep"
	var bob := -.009+.022*absf(swing)+.003*sin(t*.4)
	if dancing:
		bob += .13*maxf(0.,sin(t*2.))
	var smooth_factor := 1.-exp(-dt*12)
	body.position.y = lerpf(body.position.y,-.32 if sleep else bob,smooth_factor)
	body.rotation.z = .016*sin(t*.5)+swing*(.18 if dancing else .031)
	var bow := .39 if sleep else (.16 if running else 0.)
	if m.state in ["pray","build","eat"]:
		bow = .095+.051*sin(t)
	body.rotation.x = lerpf(body.rotation.x,bow,smooth_factor)
	for i in 2:
		var s := i*2-1
		var arm = body.get_child(i*2)
		var leg = body.get_child(i*2+1)
		var raised:bool = dancing or (m.state=="wave" and s==1) or m.state in ["joy","pray"]
		var angle := 1.43+.28*sin(t+s*.71) if raised else .21+.031*sin(t*.54)
		arm.rotation.z = lerpf(arm.rotation.z,s*angle,smooth_factor)
		arm.rotation.x = lerpf(arm.rotation.x,-.89 if m.carry or m.state in ["eat","life.bring","craft.haul"] else (-.47 if raised else swing*s*.43),smooth_factor)
		arm.get_child(0).rotation.z = lerpf(arm.get_child(0).rotation.z,s*1.03 if raised else 0.,smooth_factor)
		arm.get_child(0).rotation.x = lerpf(arm.get_child(0).rotation.x,-.86 if raised or m.state=="eat" else (-.94 if m.carry or running else -.21),smooth_factor)
		leg.rotation.x = lerpf(leg.rotation.x,-1.28 if sleep else -swing*s*.48,smooth_factor)
		leg.get_child(0).rotation.x = lerpf(leg.get_child(0).rotation.x,1.55 if sleep else maxf(0,cos(t)*s)*.57*float(walk or dancing),smooth_factor)
	body.get_child(4).visible = m.carry or m.state in ["life.bring","craft.haul"]
	body.get_child(4).mesh = meshes[("plum" if m.get("ingredient")=="plum" else "fruit") if m.state=="life.bring" else "wood"]
	body.get_child(4).position = Vector3(0,1.04,.42)
	body.get_child(4).scale = Vector3.ONE*.65
	body.get_child(4).rotation.y = PI*.5
	node.rotation.y = lerp_angle(node.rotation.y,.64*sin(t*.5) if dancing else m.angle,dt*9)

var visitor:MeshInstance3D
var centre:MeshInstance3D
var draft := {}
var idol = preload("res://idol.gd").new()
var phantom = preload("res://idol.gd").new()
var stag = preload("res://moor_stag.gd").new()
var belfry = preload("res://belfry.gd").new()
var sailing := false
var look_height := .64
var beacon_at := Vector2.INF
var focus_id := -1
var point := Vector2.ZERO
var hover := -1
var resident := -1
var valid := false
var ghost:MeshInstance3D
var ghost_glass := StandardMaterial3D.new()
var courier:MeshInstance3D
var rider:Node3D
var lantern:OmniLight3D
var last_brush := 0

func pick(mouse:Vector2):
	var start_ray := camera.project_ray_origin(mouse)
	var ray := camera.project_ray_normal(mouse)
	var query := PhysicsRayQueryParameters3D.create(start_ray,start_ray+ray*160)
	var space := get_world_3d().direct_space_state
	var hit := space.intersect_ray(query)
	# Exact shared mesh edges can miss both adjacent triangles. Retry just
	# off the seam before interpreting an empty ray as open water.
	if hit.is_empty():
		var offset := Vector3(.0013,0.,.0021)
		query.from += offset
		query.to += offset
		hit = space.intersect_ray(query)
	var at = hit.get("position",Vector3.ZERO)
	if hit.is_empty() or at.y<0:
		at = Plane(Vector3.UP,0).intersects_ray(start_ray,ray)
	if at!=null:
		point = Vector2(at.x,at.z)
	var edge := 35. if sailing else float(land.LIMIT)
	valid = at!=null and absf(point.x)<=edge and absf(point.y)<=edge

func on_monument(sim,mouse:Vector2)->bool:
	var b = sim.s.monument
	if not b:
		return false
	var base = land.world(b.p)
	var top = base+Vector3.UP*(.45+b.done*.77)
	if camera.is_position_behind(base) or camera.is_position_behind(top):
		return false
	var a = camera.unproject_position(base)
	var end = camera.unproject_position(top)
	var width = a.distance_to(camera.unproject_position(base+camera.global_basis.x*.77))
	return mouse.distance_to(Geometry2D.get_closest_point_to_segment(mouse,a,end))<maxf(14.,width)

func on_stag(sim,mouse:Vector2)->bool:
	return sim.s.brack.awake and near_screen(sim.land.world(sim.s.brack.p)+Vector3.UP*1.64,mouse,.86)<INF

func near_screen(pos:Vector3,mouse:Vector2,radius:float)->float:
	if camera.is_position_behind(pos) or (spirit.active and camera.position.distance_to(pos)>24.):
		return INF
	var at := camera.unproject_position(pos)
	var width := at.distance_to(camera.unproject_position(pos+camera.global_basis.x*radius))
	var d := mouse.distance_to(at)
	return d if d<maxf(19,width) else INF

func update_hover(sim,mouse:Vector2):
	hover = -1
	resident = -1
	var closest := INF
	for x in sim.s.items:
		var d := near_screen(land.world(x.p)+Vector3.UP*(.66 if x.kind=="relic" else .4),mouse,.58)
		if d<closest:
			closest = d
			hover = x.id
	for m in sim.s.folk:
		var d := near_screen(land.world(m.p)+Vector3.UP*1.04,mouse,1.04)
		if d<closest:
			closest = d
			resident = m.id
			hover = -1

var throws := {}

func toss(id:int,p:Vector2):
	if not dolls.has(-id-1):
		return
	var end := land.world(p)
	var water := end.y<.12
	if water:
		end.y = -.88
	throws[id] = {start=dolls[-id-1].position,end=end,wet=water,time=time,splash=false}

func carry(d,m,sim,dt:float):
	if sim.settlers.held==m.id:
		throws.erase(m.id)
		var up := land.world(point)
		up.y = maxf(up.y,0.)+1.3+.08*sin(time*5.)
		if valid:
			d.position = d.position.lerp(up,1.-exp(-dt*24.))
		d.rotation.z = .13*sin(time*6.)
		return
	d.rotation.z = 0.
	if m.id in throws:
		var arc = throws[m.id]
		var phase:float = (time-arc.time)/.52
		if phase<1.:
			d.position = arc.start.lerp(arc.end,phase)+Vector3.UP*sin(phase*PI)*1.5
			d.rotation.z = sin(phase*PI)*.57
			return
		if arc.wet and phase<4.8:
			if not arc.splash:
				arc.splash = true
				burst(Vector2(arc.end.x,arc.end.z),Color("8ceeff"),1.8)
			d.position = arc.end.lerp(land.world(m.p),smoothstep(1.,4.8,phase))
			d.position.y = maxf(land.height(Vector2(d.position.x,d.position.z)),-.92+.08*sin(time*12.))
			return
		throws.erase(m.id)
	d.position = d.position.lerp(land.world(m.p),minf(1,dt*14))

func show_world(sim,dt:float,actor:String,tool:String,held:int,playing:bool,net):
	time += dt
	if spirit.active and not playing:
		spirit.hide()
	lighting(sim.s.hour)
	weather.update(self,sim,dt)
	beacon_at = sim.watch.tower(sim).get("p",Vector2.INF)
	road_map = sim.roads
	var repaint:bool = pigment!=sim.ground or paint_revision!=sim.ground.revision
	if repaint:
		if pigment!=sim.ground:
			last_count = -1
		pigment = sim.ground
		paint_revision = pigment.revision
		soil.set_shader_parameter("cover_map",pigment.texture)
	soil.set_shader_parameter("routes",road_map.texture)
	var coast = sim.s.coast
	soil.set_shader_parameter("frontier",Vector3(Land.COASTS[coast.settled].x,Land.COASTS[coast.settled].y,sim.coast.RADIUS) if coast.settled<coast.opened else Vector3(99.,99.,0.))
	var plots = sim.s.orchard.values()
	if sim.s.monument:
		plots.append(sim.s.monument)
	var sites = plots.map(func(tree):return tree.p)
	var dirty:bool = not land.dirty.is_empty() or sim.s.houses.size()+plots.size()!=last_count or sites!=last_sites or road_revision!=road_map.revision
	wilderness.advance(self,sim,dt if playing else 0.,dirty)
	if dirty or repaint:
		if last_sites!=sites:
			last_count = -1
		rebuild(sim.s.houses+plots,not dirty)
		road_revision = road_map.revision
		last_sites = sites
	if not centre:
		ghost = model("hut")
		ghost_glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		ghost_glass.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		ghost.material_override = ghost_glass
		ghost.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		centre = model("orbit")
		belfry.reparent(centre,false)
		centre.scale = Vector3.ONE*1.22
		visitor = model("eye")
		var jewel := OmniLight3D.new()
		jewel.light_color = Color("98a2ff")
		jewel.light_energy = 4
		visitor.add_child(jewel)
	centre.position = land.world(Vector2.ZERO)+Vector3.UP*.12
	belfry.update(sim,dt)
	stag.update(self,sim,dt if playing else 0.)
	visitor.visible = net.remote!=0
	if visitor.visible:
		visitor.position = land.world(net.other)+Vector3.UP*1.62
		visitor.rotation.y = yaw+time
		visitor.scale = Vector3.ONE*.72
	var profile = sim.s.players[actor]
	var color:Color = {"kind":Color("ffb838"),"dread":Color("be59ff"),"both":Color("ff6c92"),"neutral":Color("78ffe0")}[profile.title]
	lamp.light_color = lamp.light_color.lerp(color,dt*4)
	var a = sim.effective(sim.book.actions[tool])
	ring.visible = playing and valid
	eye.visible = ring.visible and sim.settlers.held<0 and (not spirit.active or held>=0)
	lamp.visible = eye.visible
	var planting:bool = a.get("context")=="plot"
	var built = sim.s.monument
	idol.visible = not built.is_empty()
	if idol.visible:
		idol.position = land.world(built.p)
		idol.rotation.y = built.turn*TAU/16.
		idol.display(built,built.done)
	phantom.visible = not draft.is_empty() and ring.visible
	if phantom.visible:
		phantom.position = land.world(point)
		phantom.rotation.y = turn*TAU/16.
		phantom.display(draft,draft.parts.size(),true,sim.Monument.reason(sim,point,draft)=="")
		eye.hide()
		lamp.hide()
		ring.hide()
	ghost.visible = ring.visible and (a.type=="build" or planting)
	if ring.visible:
		var ground := land.world(sim.s.folk[resident].p if resident>=0 and a.get("context")=="resident" else point)
		ground.y = maxf(ground.y,0)
		ring.position = ground+Vector3.UP*.114
		ring.scale = Vector3.ONE*(brush_size if a.type=="land" or tool in sim.wild.BRUSH else (a.radius if a.type!="hand" else .46))
		eye.position = ground+Vector3.UP*(1.55+sin(time*4)*.085+(.67 if held>=0 else 0.))
		eye.rotation = Vector3(-pitch*.7,yaw,.21*sin(time*3))
		eye.scale = Vector3.ONE*clampf(distance/18.,.55,2.4)*(1+profile.b*.002)
		lamp.light_energy = 4. if hover>=0 or resident>=0 else 1.8
		if ghost.visible:
			var allowed:bool = sim.orchard.clear_site(sim,profile.patron,point) if planting else sim.s.wood>=(3 if moving else a.cost) and sim.foundation(point)
			if allowed and tool==sim.watch.TOWER:
				allowed = point.length()>=8 and sim.watch.tower(sim).is_empty()
			var crop := "fruit"
			if planting and profile.patron>=0:
				crop = sim.orchard.crop(sim,sim.s.folk[profile.patron],actor)
			ghost.mesh = meshes["orch."+crop if planting else a.asset+("_ii" if improved_preview else "")]
			ghost.rotation.y = 0. if planting else turn*TAU/16.
			ghost.scale = Vector3.ONE*(.45 if planting else 1.)
			ghost.position = ground
			ghost_glass.albedo_color = Color("77ffe74a") if allowed else Color("ff534449")
			if not allowed:
				lamp.light_color = Color("ff4233")
	show_courier(sim.s.post,dt)
	var keep := {}
	for id in sim.s.orchard:
		var tree = sim.s.orchard[id]
		var key = "tree"+str(id)
		keep[key] = true
		if not dolls.has(key):
			dolls[key] = model("orbit")
		var plant = dolls[key]
		var age = sim.s.time-tree.planted
		var kind = tree.kind if tree.kind!="" else sim.orchard.crop(sim,sim.s.folk[id],tree.actor)
		plant.mesh = meshes["orbit" if tree.planted<0 else "orch."+kind]
		plant.position = land.world(tree.p)
		if tree.get("grafted",false) and plant.get_child_count()==0:
			var band := model("orbit",plant)
			band.position.y = .34
			band.scale = Vector3.ONE*.28
		if plant.get_child_count()>0:
			plant.get_child(0).visible = tree.get("grafted",false) and tree.planted>=0
		plant.rotation.y = float(id)*1.73
		plant.scale = Vector3.ONE*(.72 if tree.planted<0 else lerpf(.15,1.,smoothstep(0.,sim.cfg.ripen,age)))
		if tree.planted<0:
			plant.position.y += .14
			plant.rotation.y += time*.7
	for m in sim.s.folk:
		var key = -m.id-1
		keep[key] = true
		if not dolls.has(key):
			dolls[key] = puppet(m.id)
			dolls[key].position = land.world(m.p)
		var d = dolls[key]
		var mark:bool = playing and a.get("context")=="resident" and a.type=="grove" and (tool=="core:invite" or sim.orchard.candidate(sim,actor,m.id)=="")
		if mark and d.get_child_count()==1:
			var halo := model("orbit",d)
			halo.position.y = .12
			halo.scale = Vector3.ONE*.53
		if d.get_child_count()>1:
			d.get_child(1).visible = mark
		carry(d,m,sim,dt)
		animate(d,m,dt)
	for x in sim.s.items:
		keep[x.id] = true
		if not dolls.has(x.id):
			dolls[x.id] = model("eye" if x.kind=="relic" else x.kind)
		var obj = dolls[x.id]
		var flying:bool = held==x.id or sim.locks.has(x.id)
		obj.position = land.world((point if held==x.id else net.other) if flying else x.p)
		if flying:
			obj.position.y = maxf(obj.position.y,0.)+1.13
		elif x.kind=="relic":
			obj.position.y += 1.65+.21*sin(time*3)
			obj.rotation.z = .18*sin(time*2.)
		obj.rotation.y = yaw+sin(time+x.id)*.42
		obj.scale = Vector3.ONE*(1.36 if x.id==hover or x.kind=="relic" else 1.)*clampf((sim.s.time-x.born)*3.,.12,1.)
	for b in sim.s.houses:
		keep[b.id] = true
		var asset:String = sim.book.actions[b.plan].asset
		var owner = sim.s.players[b.actor]
		var shrine := asset=="sun"
		if shrine and owner.f>owner.r:
			asset = "moon"
		if not dolls.has(b.id):
			dolls[b.id] = model(asset)
			if shrine:
				var light := OmniLight3D.new()
				dolls[b.id].add_child(light)
				light.position.y = 2.
				light.omni_range = 6.
		var home = dolls[b.id]
		home.mesh = meshes[asset+("_ii" if b.get("improved",false) else "")]
		home.rotation.y = b.get("turn",0)*TAU/16.
		if b.has("kitchen"):
			if not home.has_node("Kitchen"):
				var kitchen = preload("res://hearth.gd").new()
				kitchen.name = "Kitchen"
				home.add_child(kitchen)
				kitchen.build(self)
			home.get_node("Kitchen").animate(b.kitchen,time,env.ssao_enabled)
		if b.get("improved",false) and not home.has_node("Pennant"):
			var flag = model("pennant",home)
			flag.name = "Pennant"
			var glow := OmniLight3D.new()
			glow.light_color = Color("ffaf53")
			glow.light_energy = 1.3
			glow.omni_range = 3.2
			glow.position = Vector3(1.23,1.36,1.45)
			flag.add_child(glow)
		home.position = land.world(b.p)
		home.scale.y = lerpf(home.scale.y,.17+.83*b.progress,minf(1,dt*6))
		if shrine:
			var light = home.get_child(0)
			light.light_energy = 2.4+.34*sin(time*3)
			light.light_color = Color("e777ff") if asset=="moon" else Color("ffaf32")
	for key in dolls.keys():
		if not keep.has(key):
			dolls[key].queue_free()
			dolls.erase(key)

func show_courier(post:Dictionary,dt:float):
	if not courier:
		courier = model("post")
		rider = puppet(3)
		rider.reparent(courier)
		rider.position = Vector3(0,1.24,-.16)
		rider.scale = Vector3.ONE*.82
		lantern = OmniLight3D.new()
		courier.add_child(lantern)
		lantern.position = Vector3(0,2,.4)
		lantern.omni_range = 4.
		lantern.light_color = Color("ffc264")
		lantern.light_energy = 2.
	courier.visible = post.mode!="asleep"
	if not courier.visible:
		return
	var moving:bool = post.mode=="travel"
	courier.position = land.world(post.p)
	courier.rotation.y = lerp_angle(courier.rotation.y,post.angle,dt*7)
	courier.scale.z = 1.+(.085 if moving else .024)*sin(time*6.)
	courier.scale.y = 1./sqrt(courier.scale.z)
	animate(rider,{id=3,state="sleep" if moving else "wave",angle=0.,carry=false},dt)

func burst(where:Vector2,color:Color,radius:float):
	if Time.get_ticks_msec()-last_brush<110:
		return
	last_brush = Time.get_ticks_msec()
	var fx := CPUParticles3D.new()
	add_child(fx)
	fx.position = land.world(where)+Vector3.UP*.25
	fx.position.y = maxf(.1,fx.position.y)
	fx.amount = 32
	fx.lifetime = .95
	fx.one_shot = true
	fx.explosiveness = .94
	fx.direction = Vector3.UP
	fx.spread = 66
	fx.initial_velocity_min = 2
	fx.initial_velocity_max = 4+radius*.59
	fx.gravity = Vector3.DOWN*7
	var gem := SphereMesh.new()
	gem.radius = .024
	gem.height = .091
	gem.radial_segments = 6
	gem.rings = 3
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.emission_enabled = true
	mat.emission = color
	mat.emission_energy_multiplier = 2.
	gem.material = mat
	fx.mesh = gem
	fx.finished.connect(fx.queue_free)
	fx.restart()

extends Node3D
# One model for the architect's turntable, placement hologram and real site.
var rock := StandardMaterial3D.new()
var gilt := StandardMaterial3D.new()
var ember := StandardMaterial3D.new()
var timber := StandardMaterial3D.new()
var height := 0.
var identity := ""
var displayed := -1
var layers := []
var cap:OmniLight3D
var grain:Texture2D

func piece(parent,mesh,at,mat,rot:=Vector3.ZERO):
	var node := MeshInstance3D.new()
	node.mesh = mesh
	node.material_override = mat
	node.position = at
	node.rotation = rot
	parent.add_child(node)
	return node

func box(parent,at:Vector3,extent:Vector3,mat,angle:=0.):
	var block := BoxMesh.new()
	block.size = extent
	return piece(parent,block,at,mat,Vector3(0,0,angle))

func drum(parent,y:float,low:float,high:float,h:float,mat,sides:=8):
	var shape := CylinderMesh.new()
	shape.bottom_radius = low
	shape.top_radius = high
	shape.height = h
	shape.radial_segments = sides
	shape.rings = 1
	return piece(parent,shape,Vector3.UP*(y+h*.5),mat,Vector3(0,PI/sides,0))

func jewel(parent,at:Vector3,r:float,mat):
	var orb := SphereMesh.new()
	orb.radius = r
	orb.height = r*2.
	orb.radial_segments = 20
	orb.rings = 10
	return piece(parent,orb,at,mat)

func ring(parent,at:Vector3,r:float,mat):
	var hoop := TorusMesh.new()
	hoop.inner_radius = r-.048
	hoop.outer_radius = r+.048
	hoop.ring_segments = 8
	hoop.rings = 40
	piece(parent,hoop,at,mat,Vector3(PI*.5,0,0))

func carve(layer,id:String)->float:
	match id:
		"steps","roots","bastion":
			var edges := 12 if id=="steps" else (6 if id=="roots" else 4)
			var mat = timber if id=="roots" else rock
			var radius := 1.15 if edges>4 else 1.28
			drum(layer,-.35,radius,radius,.49,mat,edges)
			drum(layer,.14,radius*.92,.95,.16,mat,edges)
			drum(layer,.30,.93,.87,.13,gilt,edges)
			drum(layer,.43,.83,.68,.14,rock,edges)
			for i in edges:
				var p := Vector3.FORWARD.rotated(Vector3.UP,i*TAU/edges)*.84
				jewel(layer,p+Vector3.UP*.38,.065,ember)
			return .57
		"drum":
			drum(layer,0,.66,.55,.11,gilt)
			drum(layer,.11,.52,.52,.51,rock,12)
			for i in 12:
				var p := Vector3.FORWARD.rotated(Vector3.UP,i*TAU/12)*.51
				box(layer,p+Vector3.UP*.365,Vector3(.06,.32,.06),gilt)
		"pillars":
			drum(layer,0,.68,.64,.11,rock)
			for i in 6:
				var p := Vector3.FORWARD.rotated(Vector3.UP,i*TAU/6)*.46
				var post = drum(layer,.11,.103,.08,.51,timber)
				post.position += p
				jewel(layer,p+Vector3.UP*.18,.11,gilt)
			jewel(layer,Vector3.UP*.36,.16,ember)
		"obelisk":
			drum(layer,0,.71,.46,.62,rock,4)
			for side in [-1,1]:
				box(layer,Vector3(0,.31,side*.415),Vector3(.18,.18,.08),gilt,PI/4.)
			drum(layer,.54,.49,.59,.08,gilt,4)
		"lantern":
			drum(layer,0,.66,.42,.18,gilt)
			drum(layer,.18,.34,.34,.29,ember,12)
			drum(layer,.47,.42,.66,.15,gilt)
			for i in 8:
				var p := Vector3.FORWARD.rotated(Vector3.UP,i*TAU/8)*.385
				box(layer,p+Vector3.UP*.32,Vector3(.067,.37,.067),rock)
		"wings":
			drum(layer,0,.58,.48,.62,rock)
			for side in [-1,1]:
				for i in 3:
					box(layer,Vector3(side*(.48+i*.16),.32+i*.086,0),Vector3(.19,.62-i*.08,.2),gilt,side*(-.54-i*.18))
		"sun","eye","spire","crescent":
			drum(layer,0,.68,.34,.22,gilt)
			if id=="spire":
				drum(layer,.22,.46,.035,1.3,rock,5)
				drum(layer,.94,.24,.0,.78,gilt,5)
				jewel(layer,Vector3.UP*1.63,.105,ember)
				return 1.75
			var center := Vector3.UP*.9
			if id=="crescent":
				var arc := SurfaceTool.new()
				arc.begin(Mesh.PRIMITIVE_TRIANGLES)
				for i in 36:
					for j in 10:
						for corner in [0,2,1,1,2,3]:
							var u := (float(i)+float(int(corner)%2))/36.
							var a := lerpf(-2.44,2.44,u)
							var angle := (j+int(corner)/2)*TAU/10.
							var normal := Vector3(sin(a)*cos(angle),-cos(a)*cos(angle),sin(angle))
							arc.set_normal(normal)
							arc.add_vertex(Vector3(sin(a),-cos(a),0)*.55+normal*(.003+.183*sin(u*PI)))
				arc.index()
				piece(layer,arc.commit(),center,gilt)
				jewel(layer,center,.18,ember)
			else:
				ring(layer,center,.59,gilt)
				jewel(layer,center,.32,ember)
				if id=="eye":
					for side in [-1,1]:
						jewel(layer,center+Vector3(0,0,side*.307),.14,rock).scale = Vector3(.43,1.65,.42)
						for tilt in [-1,1]:
							box(layer,center+Vector3(side*.45,tilt*.28,0),Vector3(1.07,.08,.09),gilt,-tilt*side*.53)
				else:
					for i in 12:
						var a := i*TAU/12
						box(layer,center+Vector3(-sin(a),cos(a),0)*.71,Vector3(.066,.24,.09),gilt,a)
			return 1.74
	drum(layer,.62,.56,.67,.085,gilt)
	drum(layer,.705,.68,.68,.085,rock)
	return .79

func display(plan:Dictionary,count:int,ghost:=false,allowed:=true):
	visible = not plan.is_empty()
	if not visible:
		return
	var key := str([plan.parts,plan.vow,ghost])
	if identity==key and not ghost and count==displayed:
		return
	displayed = count
	var warm:bool = plan.vow=="haven"
	var light := Color("78ffe2") if warm else Color("ff5834")
	if identity!=key:
		identity = key
		for child in get_children():
			remove_child(child)
			child.queue_free()
		layers.clear()
		height = 0.
		rock.albedo_color = Color("c2b9a2") if warm else Color("554e58")
		timber.albedo_color = Color("995f3e")
		gilt.albedo_color = Color("dea455") if warm else Color("c77a46")
		gilt.metallic = .62
		gilt.roughness = .33
		for mat in [rock,timber]:
			mat.albedo_texture = grain
			mat.uv1_triplanar = true
			mat.uv1_scale = Vector3.ONE*.65
		ember.emission_enabled = true
		ember.emission = light
		ember.emission_energy_multiplier = 1.75
		ember.albedo_color = light
		for id in plan.parts:
			var layer := Node3D.new()
			add_child(layer)
			layer.position.y = height
			layer.name = "Course"+str(layers.size())
			layers.append(layer)
			height += carve(layer,id)
		cap = OmniLight3D.new()
		cap.light_color = light
		cap.position.y = height-.75
		cap.omni_range = 5.
		cap.light_energy = 1.25
		add_child(cap)
		if not ghost:
			var ground := Node3D.new()
			add_child(ground)
			drum(ground,-.25,1.06,1.06,.31,timber)
			for i in 8:
				var p := Vector3.FORWARD.rotated(Vector3.UP,i*TAU/8)*1.12
				box(ground,p+Vector3.UP*.17,Vector3(.09,.43,.09),timber)
			ground.name = "Site"
	if ghost:
		for mat in [rock,timber,gilt,ember]:
			mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			mat.albedo_color = Color("6cfeca90") if allowed else Color("ff432c88")
			mat.emission_enabled = false
	else:
		get_node("Site").visible = count==0
	cap.visible = not ghost and count==layers.size()
	for i in layers.size():
		layers[i].visible = i<count

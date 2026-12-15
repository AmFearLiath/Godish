extends Node3D
# Merge the timber frame, striped canvas, pot, brass hoops and lamp into one mesh.
var flame := OmniLight3D.new()
var stove := SurfaceTool.new()
var vapour := CPUParticles3D.new()
var bread:MeshInstance3D

func part(mesh:PrimitiveMesh,at:Vector3,tint:Color,rotation:=Vector3.ZERO):
	var arrays = mesh.get_mesh_arrays()
	var basis := Basis.from_euler(rotation)
	for i in arrays[Mesh.ARRAY_INDEX]:
		stove.set_color(tint.srgb_to_linear())
		stove.set_normal(basis*arrays[Mesh.ARRAY_NORMAL][i])
		stove.add_vertex(at+basis*arrays[Mesh.ARRAY_VERTEX][i])

func beam(at:Vector3,extent:Vector3,tint:Color,angle:=0.):
	var board := BoxMesh.new()
	board.size = extent
	part(board,at,tint,Vector3(angle,0,0))

func wheel(y:float,h:float,top:float,bottom:float,tint:Color):
	var roundel := CylinderMesh.new()
	roundel.radial_segments = 16
	roundel.rings = 1
	roundel.top_radius = top
	roundel.bottom_radius = bottom
	roundel.height = h
	part(roundel,Vector3(.14,y,0),tint)

func build(stage):
	position = Vector3(.94,0.,1.62)
	stove.begin(Mesh.PRIMITIVE_TRIANGLES)
	var oak := Color("754526")
	var brass := Color("cb9341")
	var iron := Color("332e2b")
	for x in [-.52,.52]:
		for z in [-.25,.25]:
			beam(Vector3(x,.3,z),Vector3(.1,1.05,.1),oak)
		beam(Vector3(x,1.2,-.25),Vector3(.083,1.94,.085),oak)
		beam(Vector3(x,2.,0),Vector3(.075,.085,1.17),oak,.26)
		beam(Vector3(x,1.72,.0),Vector3(.06,.064,.66),oak,-.72)
	for z in [-.26,0.,.26]:
		beam(Vector3(0,.745,z),Vector3(1.23,.093,.245),oak.lightened(.08*z))
	for i in 7:
		var tint := Color("8f3022") if i%2==0 else Color("debc7d")
		beam(Vector3((i-3)*.188,2.079,0),Vector3(.189,.046,1.14),tint,.26)
		beam(Vector3((i-3)*.188,1.87,.55),Vector3(.188,.14 if i%2==0 else .19,.031),tint)
	beam(Vector3(0,.61,.27),Vector3(1.18,.15,.044),oak)
	for x in [-.5,-.35,.35,.5]:
		beam(Vector3(x,.62,.3),Vector3.ONE*.044,brass)
	wheel(.865,.13,.21,.15,iron)
	wheel(.997,.135,.188,.21,iron)
	wheel(1.055,.024,.205,.205,brass)
	wheel(1.07,.008,.176,.176,Color("d97126"))
	beam(Vector3(.24,1.176,.015),Vector3(.03,.41,.035),brass,-.39)
	beam(Vector3(-.4,1.74,.22),Vector3(.024,.38,.024),iron)
	for y in [1.32,1.57]:
		beam(Vector3(-.4,y,.22),Vector3(.17,.043,.17),brass)
	beam(Vector3(-.4,1.446,.22),Vector3(.116,.219,.116),Color("ffb64b"))
	var counter := MeshInstance3D.new()
	add_child(counter)
	counter.mesh = stove.commit()
	counter.material_override = stage.meshes.hut.surface_get_material(0)
	stove.clear()
	bread = stage.model("fruit",self)
	bread.scale = Vector3.ONE*.44
	bread.position = Vector3(-.29,.82,.1)
	add_child(flame)
	flame.position = Vector3(-.4,1.42,.39)
	flame.light_color = Color("ffac51")
	flame.omni_range = 3.4
	add_child(vapour)
	vapour.position = Vector3(.14,1.09,0)
	vapour.amount = 12
	vapour.lifetime = 1.2
	vapour.gravity = Vector3(.1,.34,0.)
	vapour.direction = Vector3.UP
	vapour.initial_velocity_min = .19
	vapour.initial_velocity_max = .33
	var mote := SphereMesh.new()
	mote.radial_segments = 6
	mote.rings = 3
	mote.radius = .04
	mote.height = .12
	var mat := StandardMaterial3D.new()
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_color = Color("fff5d932")
	mote.material = mat
	vapour.mesh = mote

func animate(k,time:float,rich:bool):
	var active:bool = not k.job.is_empty()
	flame.light_energy = (1.6 if active else .96)+.17*sin(time*9.)
	vapour.emitting = rich and active
	bread.visible = k.meals>0 or active

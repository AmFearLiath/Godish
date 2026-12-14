extends RefCounted

# Three seasons of the same crooked apple tree. Shared vertex-colour meshes,
# seeded independently of gameplay. Twigs carry folded leaves and hanging fruit.
var rng := RandomNumberGenerator.new()
var surface := SurfaceTool.new()

func vertex(v:Vector3,c:Color,n:Vector3):
	surface.set_color(c)
	surface.set_normal(n)
	surface.add_vertex(v)

func triangle(a:Vector3,b:Vector3,c:Vector3,color:Color):
	var normal := (c-a).cross(b-a).normalized()
	vertex(a,color,normal)
	vertex(b,color,normal)
	vertex(c,color,normal)

func limb(a:Vector3,b:Vector3,r:float,end:float):
	var axis := (b-a).normalized()
	var side := axis.cross(Vector3.FORWARD).normalized()
	for i in 7:
		var u := side.rotated(axis,i*TAU/7.)
		var v := side.rotated(axis,(i+1)*TAU/7.)
		var tint := Color("64402c").srgb_to_linear()*rng.randf_range(.62,1.35)
		triangle(a+r*u,a+r*v,b+end*v,tint)
		triangle(a+r*u,b+end*v,b+end*u,tint)

func cluster(centre:Vector3,colour:Color,kind:String):
	for i in 81:
		var d := Vector3.RIGHT.rotated(Vector3.UP,rng.randf()*TAU)
		var offset := d*rng.randf_range(.03,.46)+Vector3.UP*rng.randf_range(-.19,.25)
		var a := centre+offset
		var b := a+d*rng.randf_range(.10,.23)+Vector3.UP*rng.randf_range(-.17,.23)
		var side := d.cross(Vector3.UP)*rng.randf_range(.033,.081)
		var mid := a.lerp(b,.49)+Vector3.UP*.046
		var tint := colour*rng.randf_range(.42,1.42)*(1.+offset.y)
		triangle(a,mid-side,b,tint)
		triangle(a,b,mid+side,tint*.83)
	if kind=="wood":
		return
	var tint = Color("df3419" if kind=="fruit" else "974bb7").srgb_to_linear()
	var p := centre-Vector3.UP*.32
	limb(centre,p,.015,.009)
	var r := .105
	for i in 7:
		var a := Vector3.RIGHT.rotated(Vector3.UP,TAU*i/7.)*r
		var b := Vector3.RIGHT.rotated(Vector3.UP,TAU*(i+1)/7.)*r
		var y := Vector3.UP*.052
		triangle(p+2*y,p+y+a,p+y+b,tint)
		triangle(p+y+a,p-y+a,p-y+b,tint)
		triangle(p+y+a,p-y+b,p+y+b,tint)
		triangle(p-y+b,p-y+a,p-2*y,tint*.81)

func grow(kind:String,material:Material)->ArrayMesh:
	rng.seed = 7213
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	surface.set_material(material)
	var colour := Color({"fruit":"617b3d","plum":"a45579","wood":"cc722e"}[kind]).srgb_to_linear()
	var elbow := Vector3(.13,.74,.03)
	var fork := Vector3(-.09,1.36,-.05)
	limb(Vector3.DOWN*.2,elbow,.21,.128)
	limb(elbow,fork,.144,.105)
	for i in 8:
		var d := Vector3.RIGHT.rotated(Vector3.UP,i*2.399)
		var root := d*rng.randf_range(.19,.32)+Vector3.UP*.09
		limb(elbow*rng.randf_range(.26,.64),root,.104,.073)
		limb(root,d*rng.randf_range(.47,.81)-Vector3.UP*.095,.074,.022)
		var start := elbow.lerp(fork,clampf(i*.23,.38,1.))
		var joint := start+d*(.72-.045*i)+Vector3.UP*(.31+.073*i+rng.randf_range(-.18,.21))
		limb(start,joint,.076,.044)
		for j in 4:
			var end := joint+d.rotated(Vector3.UP,(j-1.6)*1.12)*rng.randf_range(.29,.83)+Vector3.UP*rng.randf_range(.36,.86)
			limb(joint,end,.045,.009)
			cluster(end,colour,kind)
	return surface.commit()

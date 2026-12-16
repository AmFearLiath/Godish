extends RefCounted

const N = 128
const LIMIT = 30
const HOLM = Vector2(22,-22)
const COASTS = [Vector2(22,22),Vector2(-22,22),Vector2(-22,-22)]
const KEYS = [Vector2(20,6), Vector2(-20,5), Vector2(1,-21)]
const STEP = 0.5
const SIDE = 16
const OFFSET = Vector2(32,32)
var structures := {}
var scenery := {}
var heights := PackedFloat32Array()
var grid := AStarGrid2D.new()
var dirty := {}
var revision := 0
var last_area := Rect2i()
var flora: Array = []
var texture: ImageTexture
var pixels := Image.create_empty(N+1,N+1,false,Image.FORMAT_RF)

func generate(number:int):
	var noise := FastNoiseLite.new()
	noise.seed = number
	noise.frequency = 0.094
	noise.fractal_octaves = 3
	heights.resize((N+1)*(N+1))
	for z in N+1:
		for x in N+1:
			var p := point(Vector2i(x,z))
			var d := p.length()
			var n := noise.get_noise_2dv(p)
			var r := d + n*3.1 + sin(p.angle()*4+number)*1.25
			var h := minf(1.22, (18.9-r)*.48) + n*.72
			h += smoothstep(7,14,d)*smoothstep(18,13,r)*maxf(0,-p.y*.19+n*3)
			for centre in KEYS:
				var distance:float = p.distance_to(centre)
				if distance<5.:
					var islet := lerpf(.84,-.83,smoothstep(.72,2.95,distance))
					h = lerpf(islet,h,smoothstep(3.,5.,distance))
			heights[z*(N+1)+x] = maxf(-12.,lerpf(1.16+n*.19,h,smoothstep(5,10,d)))
	grid.region = Rect2i(0,0,N+1,N+1)
	grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	grid.update()
	refresh()
	var rng := RandomNumberGenerator.new()
	rng.seed = number
	for i in 14300:
		var p := Vector2(rng.randf_range(-21,21),rng.randf_range(-21,21))
		var h := height(p)
		var d := p.length()
		var key := "tuft"
		var size := rng.randf_range(.48,1.35)
		if i<228 and d>8.7 and d<18.5 and (p.y<1 or absf(p.x)>11) and h>.61:
			key = "tree"+str(rng.randi_range(0,2))
			size = rng.randf_range(.54,1.39)
		elif i<970 and d>7.5 and h>-.24 and (h<.82 or h>1.92 or i<396):
			key = "stone"
			size *= rng.randf_range(.36,1.36) if h<2.1 else rng.randf_range(.76,2.2)
		elif i<1650 and h>0. and d>2.:
			key = "stone"
			size *= .19
		elif h<.47 or d<1.6 or noise.get_noise_2dv(p*1.6)<-.32:
			continue
		elif i%28==0 and d>4.5:
			key = "bloom2"
		elif i%3==0:
			key = "bloom"+str(i%2)
		if KEYS.any(func(k):return k.distance_to(p)<2.25):
			continue
		if d<6.:
			size *= .46
		flora.append([key,p,size,rng.randf()*TAU])

	# Precompute vegetation with a separate stream. Submerged batches stay invisible.
	rng.seed = number+8243
	# Append the shoal last so all prior generator indices remain stable.
	for i in COASTS.size()+1:
		var centre:Vector2 = HOLM if i==3 else COASTS[i]
		for j in 2900:
			var p:Vector2 = centre+Vector2(rng.randf_range(-8,8),rng.randf_range(-8,8))
			var d:float = p.distance_to(centre)
			if d>8. or p.length()<23.:
				continue
			var key := "tuft"
			var size := rng.randf_range(.55,1.18)
			if j<74 and d>4.8 and noise.get_noise_2dv(p*1.5)>-.26:
				if i==1 or j%4==0:
					key = "stone"
					size *= 1.32 if i==1 else .8
				else:
					key = "tree"+str(i%3 if j%3 else rng.randi_range(0,2))
					size *= .9
			elif j%4==0:
				key = "bloom"+str(i%3)
			elif j%6==0:
				key = "bloom"+str(rng.randi_range(0,2))
			flora.append([key,p,size,rng.randf()*TAU])

	for i in flora.size():
		var f = flora[i]
		if f[0].begins_with("tree") or (f[0]=="stone" and f[2]>=.3):
			scenery[i] = f

func emerge(index:int,number:int,protected_sites:Array):
	var centre:Vector2 = HOLM if index==3 else COASTS[index]
	var direction := centre.normalized()
	var noise := FastNoiseLite.new()
	noise.seed = number+index*17
	noise.frequency = .24
	var area := footprint(centre*.78,15.5)
	for y in range(area.position.y,area.end.y):
		for x in range(area.position.x,area.end.x):
			var q := point(Vector2i(x,y))
			var along := direction.dot(q)
			if along<11.:
				continue
			var crossway := absf(direction.cross(q)+.73*sin((along-11.)*.38))
			var n := noise.get_noise_2dv(q)
			var radius := centre.distance_to(q)
			var angle := (q-centre).angle()
			var shore := radius+1.23*n+.58*sin(angle*5.+index)
			# Each coastline has its own bays, preserving broad, level building sites.
			if index==0:
				shore -= 1.65*cos(2.*angle+.42)
			elif index==1:
				shore -= 1.45*sin(angle*3.+.24)
			else:
				shore += 1.44*cos(2.*angle-.65)
			shore = maxf(shore, maxf(absf(q.x),absf(q.y))-22.5)
			shore = minf(shore,radius+smoothstep(4.,6.,radius)*3.)
			var high := 1.14+n*.25
			if index==1:
				high += 1.8*smoothstep(4.,6.,radius)*smoothstep(0.,2.8,-(q-centre).x)
			var hill := minf(high,(7.9-shore)*.74)
			var neck := minf(.92+.13*n,(2.25+.4*n-crossway)*.91) if along<28. else -9.
			var level := minf(maxf(hill,neck),(30.35-maxf(absf(q.x),absf(q.y)))*.9)
			if level<=-3.6 or level<=sample(x,y) or protected_sites.any(func(b):return q.distance_to(b.p)<1.9):
				continue
			heights[y*(N+1)+x] = level
	refresh(area)

func point(cell:Vector2i)->Vector2:
	return Vector2(cell)*STEP-OFFSET

func cell(p:Vector2)->Vector2i:
	return Vector2i(((p+OFFSET)/STEP).round().clamp(Vector2.ZERO,Vector2.ONE*N))

func sample(x:int,z:int)->float:
	return heights[clampi(z,0,N)*(N+1)+clampi(x,0,N)]

func height(p:Vector2)->float:
	var t := ((p+OFFSET)/STEP).clamp(Vector2.ZERO,Vector2.ONE*N)
	var x := int(t.x)
	var z := int(t.y)
	var a := t.x-x
	var b := t.y-z
	if a+b<=1:
		return sample(x,z)*(1-a-b)+sample(x+1,z)*a+sample(x,z+1)*b
	return sample(x+1,z+1)*(a+b-1)+sample(x+1,z)*(1-b)+sample(x,z+1)*(1-a)

func world(p:Vector2)->Vector3:
	return Vector3(p.x,height(p),p.y)

func refresh(area:=Rect2i(0,0,N+1,N+1)):
	revision += 1
	area = area.grow(1).intersection(grid.region)
	last_area = area
	for z in range(area.position.y,area.end.y):
		for x in range(area.position.x,area.end.x):
			var h := sample(x,z)
			pixels.set_pixel(x,z,Color(h,0,0))
			var steep := maxf(absf(sample(x+1,z)-sample(x-1,z)),absf(sample(x,z+1)-sample(x,z-1)))
			grid.set_point_solid(Vector2i(x,z),h<.25 or steep>1.08)
			dirty[Vector2i(mini(x,N-1)/SIDE,mini(z,N-1)/SIDE)] = true
	if texture:
		texture.update(pixels)
	else:
		texture = ImageTexture.create_from_image(pixels)

func walk(p:Vector2)->bool:
	return absf(p.x)<31 and absf(p.y)<31 and not grid.is_point_solid(cell(p))

func safe(p:Vector2)->Vector2:
	if walk(p):
		return p
	var c := cell(p)
	for r in range(1,N+1):
		for i in range(-r,r+1):
			for off in [Vector2i(i,r),Vector2i(i,-r),Vector2i(r,i),Vector2i(-r,i)]:
				if walk(point(c+off)):
					return point(c+off)
	return Vector2.ZERO

# Use the same height samples for the ghost grid and the authoritative stroke.
func footprint(p:Vector2,radius:float)->Rect2i:
	var cells := ceili(radius/STEP)
	return Rect2i(cell(p)-Vector2i.ONE*cells,Vector2i.ONE*(2*cells+1)).intersection(Rect2i(1,1,N-1,N-1))

func plan(p:Vector2,radius:float,power:float,level:bool,foundations:Array,grade:=INF,terrace:=false,bank:=false)->Dictionary:
	var box := footprint(p,radius)
	var target := height(p) if grade==INF else grade
	var result := {}
	for z in range(box.position.y,box.end.y):
		for x in range(box.position.x,box.end.x):
			var c := Vector2i(x,z)
			var q := point(c)
			var weight := smoothstep(radius,0,q.distance_to(p))
			if weight<=0 or q.length()<1.25 or KEYS.any(func(k):return k.distance_to(q)<1.) or foundations.any(func(b):return b.p.distance_to(q)<1.9):
				continue
			var h := sample(x,z)
			var desired := snappedf(h,.75) if terrace else target
			if bank:
				desired = maxf(h,.88)
				weight = smoothstep(radius,radius*.57,q.distance_to(p))
			var change := (desired-h)*minf(power,1.) if bank or level or terrace or grade!=INF else power
			var after := clampf(h+weight*change,-2,7)
			if absf(after-h)>.00001:
				result[c] = after
	return result

func sculpt(p:Vector2,radius:float,power:float,level:bool,foundations:Array,grade:=INF,terrace:=false,bank:=false)->bool:
	var result := plan(p,radius,power,level,foundations,grade,terrace,bank)
	if result.is_empty():
		return false
	for c in result:
		heights[c.y*(N+1)+c.x] = result[c]
	refresh(footprint(p,radius))
	return true

func surface(chunk:Vector2i)->ArrayMesh:
	var vertices := PackedVector3Array()
	var normals := PackedVector3Array()
	var indices := PackedInt32Array()
	var stride := SIDE+1
	for j in stride:
		for i in stride:
			var x := chunk.x*SIDE+i
			var z := chunk.y*SIDE+j
			vertices.append(world(point(Vector2i(x,z))))
			normals.append(Vector3(sample(x-1,z)-sample(x+1,z),2*STEP,sample(x,z-1)-sample(x,z+1)).normalized())
			if i<SIDE and j<SIDE:
				var k := j*stride+i
				indices.append_array([k,k+1,k+stride,k+stride,k+1,k+stride+1])
	var a := []
	a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX] = vertices
	a[Mesh.ARRAY_NORMAL] = normals
	a[Mesh.ARRAY_INDEX] = indices
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,a)
	return mesh

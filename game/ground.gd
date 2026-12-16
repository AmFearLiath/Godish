extends RefCounted

# One byte per quarter metre. Road surfacing always takes visual priority.
const SIDE = 256
const COLORS = ["928879","dabc88","a59986","669043","bb903f","765034","b07749","797b77","a3663a","b795c2","3a6146","444956"]
var mask := Image.create_empty(SIDE,SIDE,false,Image.FORMAT_R8)
var texture := ImageTexture.create_from_image(mask)
var dirty := {}
var revision := 0
var history := []
var future := []
var last := Vector2.INF

static func valid(data)->bool:
	if not data is PackedByteArray or data.size()!=SIDE*SIDE:
		return false
	for id in data:
		if id>=COLORS.size():
			return false
	return true

func load_mask(data:PackedByteArray):
	mask.set_data(SIDE,SIDE,false,Image.FORMAT_R8,data)
	dirty.clear()
	for z in 8:
		for x in 8:
			dirty[Vector2i(x,z)] = true
	texture.update(mask)
	last = Vector2.INF
	revision += 1

func sample(p:Vector2)->int:
	return roundi(mask.get_pixelv(Vector2i(((p+Vector2.ONE*32.)*4.).clamp(Vector2.ZERO,Vector2.ONE*(SIDE-1)))).r*255.)

func unlocked(sim,id:int)->bool:
	if id<0 or id>=COLORS.size():
		return false
	if id>=10:
		return sim.s.watch.won>0
	return id<7 or sim.s.built>=1

func restore(redo:bool)->bool:
	var source = future if redo else history
	if source.is_empty():
		return false
	var other = history if redo else future
	other.append(mask.get_data())
	load_mask(source.pop_back())
	return true

func paint(sim,p:Vector2,id:int,radius:float,begin:bool)->String:
	if not unlocked(sim,id):
		return "locked"
	if not p.is_finite() or maxf(absf(p.x),absf(p.y))>30 or not sim.book.number(radius,.5,sim.brush_limit()):
		return "invalid"
	var end := (p+Vector2.ONE*32.)*4.
	if begin or not last.is_finite():
		history.append(mask.get_data())
		if history.size()>24:
			history.pop_front()
		future.clear()
		last = end
	var r := radius*4.
	var lo := Vector2i((last.min(end)-Vector2.ONE*r).floor().max(Vector2.ZERO))
	var hi := Vector2i((last.max(end)+Vector2.ONE*r).ceil().min(Vector2.ONE*SIDE))
	var ink := Color(float(id)/255.,0,0)
	var changed := false
	for y in range(lo.y,hi.y):
		for x in range(lo.x,hi.x):
			var q := Vector2(x+.5,y+.5)
			var nearest := last if last==end else Geometry2D.get_closest_point_to_segment(q,last,end)
			if q.distance_squared_to(nearest)<=r*r and mask.get_pixel(x,y).r8!=id:
				mask.set_pixel(x,y,ink)
				dirty[Vector2i(x/32,y/32)] = true
				changed = true
	last = end
	if not changed:
		return ""
	texture.update(mask)
	revision += 1
	return ""

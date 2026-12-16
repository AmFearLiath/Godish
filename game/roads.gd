extends RefCounted

const LIMIT = 32
const MAX_POINTS = 12
var ramps := {}
var planner := AStarGrid2D.new()
var woods := {}
var weights := {}
var paths := {}
var revision := 0
var stamp := -1
var buildings := []
var trees := []
var materials := {}
var stamps := {}
var mask := Image.create_empty(512,512,false,Image.FORMAT_RGBA8)
var texture := ImageTexture.create_from_image(mask)

func setup(land):
	planner.region = land.grid.region
	planner.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	planner.update()
	for f in land.flora:
		if f[0].begins_with("tree") or (f[0]=="stone" and f[2]>.5):
			var c = land.cell(f[1])
			for offset in [Vector2i.ZERO,Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]:
				woods[c+offset] = 9. if offset==Vector2i.ZERO else 3.

func prepare(sim):
	var land = sim.land
	var homes = sim.s.houses.map(func(b):return [b.p,b.has("kitchen")])
	var plots = sim.s.orchard.values().map(func(tree):return tree.p)
	var same:bool = homes==buildings and plots==trees
	if stamp==land.revision and same:
		return
	var area:Rect2i = land.last_area if same and stamp+1==land.revision else land.grid.region
	buildings = homes
	trees = plots
	stamp = land.revision
	for y in range(area.position.y,area.end.y):
		for x in range(area.position.x,area.end.x):
			var c := Vector2i(x,y)
			var grade := maxf(absf(land.sample(x+1,y)-land.sample(x-1,y)),absf(land.sample(x,y+1)-land.sample(x,y-1)))
			planner.set_point_solid(c,c in land.structures or land.sample(x,y)<.25 or grade>2.05)
			var slope := absf(land.sample(x+1,y)-land.sample(x-1,y))+absf(land.sample(x,y+1)-land.sample(x,y-1))
			planner.set_point_weight_scale(c,woods.get(c,1.)+slope*2.7)
	for tree in sim.s.orchard.values():
		planner.set_point_weight_scale(land.cell(tree.p),10.)

func valid_points(pts)->bool:
	if not pts is PackedVector2Array or pts.size()<2 or pts.size()>MAX_POINTS:
		return false
	for p in pts:
		if not p.is_finite() or maxf(absf(p.x),absf(p.y))>30:
			return false
	return true

func path(sim,pts:PackedVector2Array)->PackedVector2Array:
	var line := PackedVector2Array()
	if not valid_points(pts):
		return line
	prepare(sim)
	for i in range(1,pts.size()):
		var first = sim.land.cell(pts[i-1])
		var last = sim.land.cell(pts[i])
		if planner.is_point_solid(first) or planner.is_point_solid(last):
			return PackedVector2Array()
		var cells := planner.get_id_path(first,last)
		if cells.size()<2 or line.size()+cells.size()>320:
			return PackedVector2Array()
		for j in range(0 if i==1 else 1,cells.size()):
			line.append(sim.land.point(cells[j]))
	return line

# Sample a quadratic bend inside each walkable grid cell for paint and preview.
func curve(line:PackedVector2Array)->PackedVector2Array:
	var samples := PackedVector2Array()
	for i in line.size():
		var p := line[i]
		var before := line[maxi(0,i-1)].lerp(p,.5)
		var after := line[mini(i+1,line.size()-1)].lerp(p,.5)
		for j in 4:
			var t := j*.25
			samples.append(before.lerp(p,t).lerp(p.lerp(after,t),t))
	if not line.is_empty():
		samples.append(line[-1])
	return samples

func snap(sim,p:Vector2,free:bool)->Vector2:
	var best:Vector2 = sim.land.point(sim.land.cell(p))
	if free:
		return best
	var d := 1.18
	var hubs := [Vector2.ZERO]
	hubs.append_array(sim.land.KEYS)
	for b in sim.s.houses:
		hubs.append(sim.land.safe(sim.craft.outside(b,Vector2(0,1.8))))
		if b.plan==sim.watch.TOWER:
			hubs.append(sim.land.safe(b.p-b.p.normalized()*2.))
	for r in sim.s.roads:
		hubs.append_array(r.points)
	for h in hubs:
		if h.distance_to(p)<d and sim.land.walk(h):
			best = h
			d = h.distance_to(p)
	if d>=1.18:
		d = .82
		for line in paths.values():
			for q in line:
				if q.distance_to(p)<d:
					best = q
					d = q.distance_to(p)
	return sim.land.point(sim.land.cell(best))

func nearest(sim,p:Vector2)->Dictionary:
	var best := {}
	var d := .92
	for r in sim.s.roads:
		for q in paths.get(r.id,PackedVector2Array()) if paths.get(r.id,[]).size()>0 else r.points:
			if p.distance_to(q)<d:
				best = r
				d = p.distance_to(q)
	return best

func commit(sim,actor:String,plan:String,id:int,options:Dictionary)->String:
	var old := {}
	for r in sim.s.roads:
		if r.id==id:
			old = r
	if id>=0 and (old.is_empty() or (actor!="host" and old.actor!=actor)):
		return "denied"
	if options.get("erase")==true:
		if not old:
			return "invalid"
		sim.s.roads.erase(old)
	else:
		var pts = options.get("points")
		if not valid_points(pts) or path(sim,pts).is_empty():
			return "road.blocked"
		if not old:
			if sim.s.roads.size()>=LIMIT:
				return "full"
			sim.s.serial += 1
			old = {id=sim.s.serial,actor=actor}
			sim.s.roads.append(old)
		old.plan = plan
		old.points = pts.duplicate()
		if grade_path(sim,path(sim,pts)):
			sim.history.clear()
			sim.future.clear()
			sim.adapt(actor,false)
	rebuild(sim)
	for m in sim.s.folk:
		m.path.clear()
	sim.mail.redirect(sim)
	sim.event("road.changed",old.points[0],actor,plan)
	return ""

# Cut and fill from a single snapshot, only after confirmation, never in preview.
func grade_path(sim,line:PackedVector2Array)->bool:
	var land = sim.land
	var changes := {}
	var protected_sites = sim.s.houses+sim.s.orchard.values()
	for i in range(1,line.size()-1):
		var c = land.cell(line[i])
		var target:float = (land.height(line[i-1])+land.height(line[i+1]))*.5
		for off in [Vector2i.ZERO,Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]:
			var q:Vector2i = c+off
			var p = land.point(q)
			var h = land.sample(q.x,q.y)
			if h<.38 or p.length()<2. or p.distance_to(sim.s.post.p)<1. or protected_sites.any(func(b):return p.distance_to(b.p)<2.):
				continue
			var index:int = q.y*(land.N+1)+q.x
			if off==Vector2i.ZERO or not changes.has(index):
				changes[index] = maxf(.38,h+clampf(target-h,-.25,.25)*(.78 if off==Vector2i.ZERO else .26))
	if changes.is_empty():
		return false
	for index in changes:
		land.heights[index] = changes[index]
	land.refresh()
	return true

func rebuild(sim):
	if sim.s.roads.is_empty() and paths.is_empty():
		return
	var lines := {}
	var surfaces := {}
	for road in sim.s.roads:
		lines[road.id] = path(sim,road.points)
		var a = sim.book.actions[road.plan]
		surfaces[road.id] = [road.plan,a.radius,a.power]
	# Reapply ramp walkability even if only the terrain revision changed.
	var land = sim.land
	for c in ramps:
		var grade := maxf(absf(land.sample(c.x+1,c.y)-land.sample(c.x-1,c.y)),absf(land.sample(c.x,c.y+1)-land.sample(c.x,c.y-1)))
		land.grid.set_point_solid(c,c in land.structures or land.sample(c.x,c.y)<.25 or grade>1.08)
	ramps.clear()
	for line in lines.values():
		for p in line:
			var c = land.cell(p)
			if land.grid.is_point_solid(c) and not c in land.structures:
				land.grid.set_point_solid(c,false)
				ramps[c] = true
	if lines==paths and surfaces==materials:
		return
	paths = lines
	materials = surfaces
	weights.clear()
	mask.fill(Color.BLACK)
	# Blit cached soft stamps in material order so a crossing keeps its paving.
	for paved in [false,true]:
		for road in sim.s.roads:
			var a = sim.book.actions[road.plan]
			if ("pave" in a.effects)!=paved:
				continue
			var radius := roundi(a.radius*512./64.)
			var key := radius if paved else -radius
			if not stamps.has(key):
				var stamp_image := Image.create_empty(radius*2+1,radius*2+1,false,Image.FORMAT_RGBA8)
				for y in range(-radius,radius+1):
					for x in range(-radius,radius+1):
						var d := sqrt(x*x+y*y)/radius
						stamp_image.set_pixel(x+radius,y+radius,Color(1.,1. if paved else 0.,0.,1.-smoothstep(.31,1.,d)))
				stamps[key] = stamp_image
			var ink:Image = stamps[key]
			var box := Rect2i(Vector2i.ZERO,ink.get_size())
			var line:PackedVector2Array = paths[road.id]
			for i in line.size():
				var p := line[i]
				var c = land.cell(p)
				weights[c] = maxf(weights.get(c,1.),a.power)
			for v in curve(line):
				var px := Vector2i((v+Vector2.ONE*32.)*(512./64.))
				mask.blend_rect(ink,box,px-Vector2i.ONE*radius)
	for y in land.N+1:
		for x in land.N+1:
			var cell := Vector2i(x,y)
			land.grid.set_point_weight_scale(cell,1.65/weights.get(cell,1.) if not weights.is_empty() else 1.)
	texture.update(mask)
	revision += 1

func covers(p:Vector2)->bool:
	return not weights.is_empty() and mask.get_pixelv(Vector2i((p+Vector2.ONE*32.)*(512./64.))).r>.21

func speed(land,p:Vector2)->float:
	return weights.get(land.cell(p),1.)

func valid(s,book)->bool:
	if not s.get("roads") is Array or s.roads.size()>LIMIT:
		return false
	var seen := {}
	for r in s.roads:
		if not r is Dictionary or not r.get("id") is int or seen.has(r.id) or r.id<=0 or r.id>s.serial:
			return false
		if not s.players.has(r.get("actor")) or book.actions.get(r.get("plan"),{}).get("type")!="road" or not valid_points(r.get("points")):
			return false
		seen[r.id] = true
	return true

extends RefCounted

# Voyage state belongs to the host. The chart and the pilot both use this same
# depth test. An offshore margin keeps a route round the editable coast.
const ORIGIN = Vector2i(27,27)
const TOWER = "watch:beacon"
const GUIDE = "watch:guide"
const HAVEN = "watch:haven"
const ORDERS = ["watch.start","watch.logs","watch.spark","watch.abort"]
var chart := AStarGrid2D.new()
var revision := -1
var rules:Dictionary
var chapters:Array

func configure(book):
	rules = book.watch_rules
	chapters = book.voyages
	revision = -1
	chart.region = Rect2i(0,0,55,55)
	chart.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	chart.update()

static func initial()->Dictionary:
	return {won=0,mode="idle",ship=Vector2.ZERO,port=Vector2.ZERO,course=PackedVector2Array(),
		rafts=PackedVector2Array(),manifest=PackedInt32Array(),rescued=0,fuel=0.,captain="",angle=0.,elapsed=0.,wind=0.,
		logs=0,sparks=0,record=0.,blocked=false}

func chapter(w:Dictionary)->Dictionary:
	return chapters[mini(w.won,chapters.size()-1)]

func tower(sim)->Dictionary:
	for b in sim.s.houses:
		if b.plan==TOWER:
			return b
	return {}

func available(sim)->bool:
	var c = chapter(sim.s.watch)
	return sim.s.built>=c.built and sim.s.shards>=c.shards and sim.s.post.index>=c.post

func deep(land,p:Vector2)->bool:
	if maxf(absf(p.x),absf(p.y))>=25.:
		return true
	var cell = land.cell(p)
	for offset in [Vector2i.ZERO,Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN,Vector2i(-1,-1),Vector2i(1,-1),Vector2i(-1,1),Vector2i(1,1)]:
		if land.sample(cell.x+offset.x,cell.y+offset.y)>-rules.depth:
			return false
	return true

func refresh(land):
	if revision==land.revision:
		return
	# Dilate shoals by one metre so a turning hull clears rocks near the waterline.
	chart.fill_solid_region(chart.region,false)
	for z in 55:
		for x in 55:
			var key := Vector2i(x,z)
			if not deep(land,Vector2(key-ORIGIN)):
				chart.fill_solid_region(Rect2i(key-Vector2i.ONE,Vector2i(3,3)),true)
	revision = land.revision

func open(p:Vector2)->bool:
	var key := Vector2i(p.round())+ORIGIN
	return chart.is_in_boundsv(key) and not chart.is_point_solid(key)

func route(start:Vector2,end:Vector2)->PackedVector2Array:
	var points := PackedVector2Array()
	if not open(start) or not open(end):
		return points
	var path := chart.get_id_path(Vector2i(start.round())+ORIGIN,Vector2i(end.round())+ORIGIN)
	for cell in path:
		points.append(Vector2(cell-ORIGIN))
	if points.size()>1 and start.distance_to(points[0])<.03:
		points.remove_at(0)
	return points

func anchorage(land,p:Vector2)->Vector2:
	refresh(land)
	var best := Vector2.ZERO
	var minimum:float = rules.reach
	var centre := Vector2i(p.round())
	var span := ceili(minimum)
	for z in range(-span,span+1):
		for x in range(-span,span+1):
			var q := Vector2(centre+Vector2i(x,z))
			var d := q.distance_to(p)
			if d<minimum and open(q):
				if not route(q,Vector2(27,27)).is_empty():
					best = q
					minimum = d
	return best

func build_error(sim,p:Vector2)->String:
	if not tower(sim).is_empty():
		return "watch.unique"
	if p.length()<8.:
		return "watch.coast"
	if anchorage(sim.land,p)==Vector2.ZERO:
		return "watch.shallow"
	return ""

func order(sim,actor:String,id:String)->String:
	if chapters.is_empty() or not sim.s.players.has(actor):
		return "invalid"
	if actor!="host" and not sim.rights.get("sail",false):
		return "denied"
	var w = sim.s.watch
	var b := tower(sim)
	if not b or b.progress<1:
		return "watch.need"
	if id=="watch.start":
		if w.mode=="active" or not available(sim):
			return "locked"
		var port := anchorage(sim.land,b.p)
		if port==Vector2.ZERO:
			return "watch.shallow"
		var c = chapter(w)
		var heading:float = port.angle()
		var signum:int = 1 if (int(sim.s.seed)+w.won)%2==0 else -1
		var rafts := PackedVector2Array()
		for i in int(c.rafts):
			var angle:float = heading+signum*(.82+.76*i+.12*(w.won%4))
			var dir := Vector2.RIGHT.rotated(angle)
			for k in range(20,40):
				var q := (dir*k).round()
				if open(q) and not route(port,q).is_empty():
					rafts.append(q)
					break
		if rafts.size()!=int(c.rafts):
			return "watch.shallow"
		w.port = port
		w.ship = port
		w.angle = atan2(port.x,port.y)
		w.rafts = rafts
		w.mode = "active"
		w.manifest = PackedInt32Array(range(int(c.rafts)))
		w.fuel = rules.burn
		w.rescued = 0
		w.elapsed = 0.
		w.sparks = 0
		w.logs = 0
		w.captain = actor
		w.course.clear()
		w.blocked = false
		sim.event("watch.depart",port,actor,c.key)
		return ""
	if w.mode!="active":
		return "watch.inactive"
	if id=="watch.abort":
		if actor!="host":
			return "denied"
		w.mode = "idle"
		w.rafts.clear()
		w.course.clear()
		sim.event("watch.aborted",b.p,actor)
		return ""
	if w.fuel>rules.burn*.68:
		return "watch.full"
	if id=="watch.logs":
		if sim.s.wood<rules.logs:
			return "poor"
		sim.s.wood -= rules.logs
		w.logs += 1
	elif id=="watch.spark":
		if sim.s.players[actor].e<rules.spark:
			return "tired"
		sim.s.players[actor].e -= rules.spark
		w.sparks += 1
		for m in sim.s.folk:
			if m.p.distance_to(b.p)<rules.crew:
				sim.belief.notice(m,actor,"f","watch.shock")
	else:
		return "invalid"
	w.fuel = minf(w.fuel+rules.burn,rules.burn*1.5)
	sim.event(id,b.p,actor)
	return ""

func snap(w:Dictionary,p:Vector2)->Vector2:
	for target in w.rafts:
		if p.distance_to(target)<2.35:
			return target
	if p.distance_to(w.port)<2.35:
		return w.port
	return p.round()

func pilot(sim,actor:String,p:Vector2)->String:
	var w = sim.s.watch
	if w.mode!="active":
		return "watch.inactive"
	refresh(sim.land)
	var end := snap(w,p)
	if not open(w.ship):
		return "watch.stranded"
	if not open(end):
		return "watch.shallow"
	var path := route(w.ship,end)
	if path.is_empty():
		return "watch.blocked"
	w.course = path
	w.blocked = false
	w.captain = actor
	sim.event("watch.course",end,actor)
	return ""

func redirect(sim):
	var w = sim.s.watch
	if w.mode!="active":
		return
	refresh(sim.land)
	if not w.course.is_empty():
		w.course = route(w.ship,w.course[-1])
		w.blocked = w.course.is_empty()
		if w.blocked:
			sim.event("watch.blocked",w.ship,w.captain)

func tick(sim,dt:float):
	if chapters.is_empty():
		return
	var w = sim.s.watch
	var active:bool = w.mode=="active"
	w.wind = move_toward(w.wind,chapter(w).wind if active else 0.,dt*.19)
	if not active:
		return
	w.elapsed += dt
	if w.course.is_empty() or w.fuel<=0:
		return
	# Consumption follows time under sail only. Waiting to make a plan is free.
	var rate := .82 if sim.tradition("sea","oil") else 1.
	var step := minf(w.fuel/rate,dt)
	w.fuel = maxf(0.,w.fuel-step*rate)
	var budget:float = step*rules.speed*(1.25 if w.won>=2 else 1.)*(1. if sim.celebrating("tide") else 1.-w.wind*.22)
	while budget>0 and not w.course.is_empty():
		var target:Vector2 = w.course[0]
		var d:Vector2 = target-w.ship
		if d.length()>.001:
			w.angle = atan2(d.x,d.y)
		w.ship = w.ship.move_toward(target,budget)
		budget -= d.length()
		if w.ship==target:
			w.course.remove_at(0)
	for i in range(w.rafts.size()-1,-1,-1):
		if w.ship.distance_to(w.rafts[i])<1.12:
			w.rafts.remove_at(i)
			# The first entries correspond to rafts at sea, the rest to rescued passengers.
			var survivor:int = w.manifest[i]
			w.manifest.remove_at(i)
			w.manifest.append(survivor)
			w.rescued += 1
			sim.event("watch.saved",w.ship,w.captain,w.rescued)
			if sim.tradition("sea","pilot"):
				w.course = route(w.ship,next_target(w))
				w.blocked = w.course.is_empty()
				if w.blocked:
					sim.event("watch.blocked",w.ship,w.captain)
	if w.rafts.is_empty() and w.ship.distance_to(w.port)<.85:
		arrive(sim)
	elif w.fuel<=0:
		sim.event("watch.dark",w.ship,w.captain)

func arrive(sim):
	var w = sim.s.watch
	var b := tower(sim)
	var reward = chapter(w)
	w.mode = "home"
	w.course.clear()
	w.ship = w.port
	w.won += 1
	if w.won>=chapters.size() and (w.record<=0. or w.elapsed<w.record):
		w.record = w.elapsed
	sim.s.wood += reward.wood
	if sim.tradition("sea","mercy") and w.sparks==0:
		var user = sim.s.players[w.captain]
		user.e = minf(sim.cfg.cap,user.e+6*w.rescued)
	for m in sim.s.folk:
		if m.p.distance_to(b.p)<rules.crew or m.p.length()<3.:
			sim.belief.notice(m,w.captain,"r","watch.return")
	for actor in sim.s.players:
		sim.belief.review(actor)
	sim.event("watch.arrive",b.p,w.captain,w.won)

func keeper(sim)->Dictionary:
	return sim.s.folk[sim.s.watch.won%sim.s.folk.size()]

func tend(sim,m:Dictionary)->bool:
	if sim.s.watch.mode!="active" or m.id!=keeper(sim).id:
		return false
	var b := tower(sim)
	if m.p.distance_to(b.p)>2.6:
		var approach:Vector2 = b.p-b.p.normalized()*2.
		return sim.mind.route(m,approach,"walk")
	sim.react(m,"watch.keeper",1.)
	var look:Vector2 = sim.s.watch.ship-m.p
	m.angle = atan2(look.x,look.y)
	return true

func next_target(w:Dictionary)->Vector2:
	if w.rafts.is_empty():
		return w.port
	var nearest:Vector2 = w.rafts[0]
	for p in w.rafts:
		if w.ship.distance_squared_to(p)<w.ship.distance_squared_to(nearest):
			nearest = p
	return nearest

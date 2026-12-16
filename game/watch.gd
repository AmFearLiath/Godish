extends RefCounted

# Voyage state belongs to the host. The chart and the pilot both use this same
# depth test. An offshore margin keeps a route round the editable coast.
const ORIGIN = Vector2i(35,35)
const TOWER = "watch:beacon"
const GUIDE = "watch:guide"
const HAVEN = "watch:haven"
const ORDERS = ["watch.provision","watch.start","watch.logs","watch.spark","watch.abort"]
var chart := AStarGrid2D.new()
var revision := -1
var rules:Dictionary
var chapters:Array

func configure(book):
	rules = book.watch_rules
	chapters = book.voyages
	revision = -1
	chart.region = Rect2i(0,0,71,71)
	chart.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	chart.update()

static func initial()->Dictionary:
	return {donor=-1,cargo=0,velocity=0.,won=0,mode="idle",ship=Vector2.ZERO,port=Vector2.ZERO,course=PackedVector2Array(),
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
	if maxf(absf(p.x),absf(p.y))>=33.:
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
	for z in 71:
		for x in 71:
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
	# Round each bend entirely inside its already approved navigation cell.
	var smooth := PackedVector2Array()
	var last := start
	for i in points.size():
		var p := points[i]
		var incoming := p-last
		if i+1<points.size() and incoming.length()>.72:
			var outgoing := points[i+1]-p
			if incoming.normalized().dot(outgoing.normalized())<.999:
				var a := p-incoming.normalized()*.38
				var b := p+outgoing.normalized()*.38
				for j in 5:
					var f := j*.25
					smooth.append(a.lerp(p,f).lerp(p.lerp(b,f),f))
				last = p
				continue
		smooth.append(p)
		last = p
	return smooth

func anchorage(land,p:Vector2)->Vector2:
	refresh(land)
	var best := Vector2.ZERO
	var minimum := INF
	# Include the guaranteed shipping lane beyond even a completely filled map.
	for z in range(-35,36):
		for x in range(-35,36):
			var q := Vector2(x,z)
			var d := q.distance_to(p)
			if d<minimum and open(q):
				if not route(q,Vector2(ORIGIN)).is_empty():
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

func order(sim,actor:String,id:String,automatic:=false)->String:
	if chapters.is_empty() or not sim.s.players.has(actor):
		return "invalid"
	if actor!="host" and not sim.rights.get("sail",false):
		return "denied"
	var w = sim.s.watch
	var b := tower(sim)
	if not b or b.progress<1:
		return "watch.need"
	if id in ["watch.start","watch.provision"]:
		if id=="watch.provision" and sim.s.supplies.is_empty():
			return "locked"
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
			for k in range(20,51):
				var q := (dir*k).round()
				if open(q) and not route(port,q).is_empty():
					rafts.append(q)
					break
		if rafts.size()!=int(c.rafts):
			return "watch.shallow"
		sim.s.seat.used = false
		w.cargo = int(id=="watch.provision")
		w.donor = -1
		if w.cargo==1:
			w.donor = sim.s.supplies[0]
			sim.s.supplies.remove_at(0)
		w.port = port
		w.velocity = 0.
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
		if w.cargo==1:
			sim.s.supplies.insert(0,w.donor)
		w.donor = -1
		w.cargo = 0
		w.velocity = 0.
		w.mode = "idle"
		w.rafts.clear()
		w.course.clear()
		sim.event("watch.aborted",b.p,actor)
		return ""
	if w.fuel>rules.burn*.68:
		return "watch.full"
	if id=="watch.logs":
		if automatic and sim.s.freight.phase=="full":
			sim.s.freight.phase = "pending"
		else:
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

func redirect(sim,restoring:=false):
	var w = sim.s.watch
	if w.mode=="idle":
		return
	refresh(sim.land)
	var old:Vector2 = w.port
	var changed := false
	if route(old,Vector2(ORIGIN)).is_empty():
		changed = true
		w.port = anchorage(sim.land,tower(sim).p)
		if w.mode=="home" or w.ship.distance_to(old)<.6:
			w.ship = w.port
		if w.course and w.course[-1].distance_to(old)<.1:
			w.course[-1] = w.port
	for i in w.rafts.size():
		var raft:Vector2 = w.rafts[i]
		if route(raft,Vector2(ORIGIN)).is_empty():
			changed = true
			w.rafts[i] = anchorage(sim.land,raft)
			if w.course and w.course[-1].distance_to(raft)<.1:
				w.course[-1] = w.rafts[i]
	if (changed or not restoring) and not w.course.is_empty():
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
	sim.hearth.tend(sim)
	if w.course.is_empty() or w.fuel<=0:
		w.velocity = 0.
		return
	# Consumption follows time under sail only. Waiting to make a plan is free.
	var rate := .82 if sim.tradition("sea","oil") else 1.
	var step := minf(w.fuel/rate,dt)
	w.fuel = maxf(0.,w.fuel-step*rate)
	var cruise:float = rules.speed*(1.25 if w.won>=2 else 1.)*(1. if sim.celebrating("tide") else 1.-w.wind*.22)
	var look:Vector2 = w.course[0]
	for p in w.course:
		look = p
		if p.distance_to(w.ship)>=1.25:
			break
	var delta:Vector2 = look-w.ship
	if delta.length()>.01:
		w.angle = wrapf(rotate_toward(w.angle,atan2(delta.x,delta.y),step*2.6),-PI,PI)
	var remaining:float = w.ship.distance_to(w.course[-1])
	var limit := minf(cruise,sqrt(7.*remaining))
	w.velocity = move_toward(w.velocity,limit,step*3.5)
	var budget:float = step*maxf(.14,w.velocity)
	while budget>0 and not w.course.is_empty():
		var target:Vector2 = w.course[0]
		var d:Vector2 = target-w.ship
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
			if w.cargo==1:
				w.cargo = 2
				w.fuel = minf(rules.burn*1.5,w.fuel+8.)
				sim.event("cargo.served",w.ship,w.captain,w.donor)
			sim.event("watch.saved",w.ship,w.captain,w.rescued)
			if sim.tradition("sea","pilot"):
				w.course = route(w.ship,next_target(w))
				w.blocked = w.course.is_empty()
				if w.blocked:
					sim.event("watch.blocked",w.ship,w.captain)
	if w.rafts.is_empty() and w.ship.distance_to(w.port)<.025:
		arrive(sim)
	elif w.fuel<=0:
		sim.event("watch.dark",w.ship,w.captain)

func arrive(sim):
	var w = sim.s.watch
	var b := tower(sim)
	var reward = chapter(w)
	w.velocity = 0.
	w.mode = "home"
	w.course.clear()
	w.ship = w.port
	w.won += 1
	if w.won>=chapters.size() and (w.record<=0. or w.elapsed<w.record):
		w.record = w.elapsed
	if w.cargo==2:
		var tree = sim.s.orchard[w.donor]
		tree.served = tree.get("served",0)+1
	sim.s.wood += reward.wood+(4 if w.cargo==2 else 0)
	if sim.tradition("sea","mercy") and w.sparks==0:
		var user = sim.s.players[w.captain]
		user.e = minf(sim.cfg.cap,user.e+6*w.rescued)
	for m in sim.s.folk:
		if m.p.distance_to(b.p)<rules.crew or m.p.length()<3.:
			sim.belief.notice(m,w.captain,"r","watch.return")
	for actor in sim.s.players:
		sim.belief.review(actor)
	sim.event("watch.arrive",b.p,w.captain,w.won)
	sim.hearth.welcome(sim,b.p)
	sim.settlers.voyage(sim)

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

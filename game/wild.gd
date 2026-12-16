extends RefCounted

# Indices below BASE are stable within the generator version. Only changes travel.
const BASE = 50000
const MAX_ADDED = 320
const TABLE = {"tree0":"wood","tree1":"wood","tree2":"wood","stone":"stone"}
const BRUSH = ["core:forest","core:rocks"]
const TOOLS = ["core:liftwild","core:harvest","core:erasewild"]
const GROW = 2.2

static func initial()->Dictionary:
	return {changes={},revision=0,stone=0,next=BASE}

static func valid(s,book)->bool:
	var w = s.get("wild")
	if not w is Dictionary or not w.get("changes") is Dictionary or w.changes.size()>2600:
		return false
	for k in ["revision","next","stone"]:
		if not w.get(k) is int or w[k]<0 or w[k]>100000000:
			return false
	if w.next<BASE:
		return false
	for id in w.changes:
		if not id is int or id<0 or id>=w.next:
			return false
		var f = w.changes[id]
		if not f is Array:
			return false
		if f.is_empty() and id<BASE:
			continue
		if f.size()!=5 or not f[0] in TABLE or not f[1] is Vector2 or not f[1].is_finite() or absf(f[1].x)>30 or absf(f[1].y)>30:
			return false
		if not book.number(f[2],.1,4.) or not book.number(f[3],0,TAU+.001) or not book.number(f[4],-3,s.time):
			return false
	return true

func get_object(sim,id:int)->Array:
	return sim.s.wild.changes.get(id,sim.land.scenery.get(id,[]))

func visible(sim,f:Array)->bool:
	if f.is_empty() or sim.land.height(f[1])<.34 or sim.roads.covers(f[1]):
		return false
	for b in sim.s.houses:
		if b.p.distance_squared_to(f[1])<4.41:
			return false
	for b in sim.s.orchard.values():
		if b.p.distance_squared_to(f[1])<4.41:
			return false
	return true

func objects(sim)->Dictionary:
	var all = sim.land.scenery.duplicate()
	all.merge(sim.s.wild.changes,true)
	return all

func extent(key:String,size:float)->float:
	return (.32 if key=="stone" else .62)*size

func site(sim,p:Vector2,all:Dictionary,skip:=-1,radius:=.6)->bool:
	if maxf(absf(p.x),absf(p.y))>30 or p.length()<2.3 or not sim.land.walk(p) or not visible(sim,["",p]) or sim.land.KEYS.any(func(k):return k.distance_to(p)<2.):
		return false
	for i in all:
		var f = all[i]
		if i!=skip and f and p.distance_squared_to(f[1])<6. and p.distance_to(f[1])<radius+extent(f[0],f[2]) and visible(sim,f):
			return false
	return true

func order(sim,id:String,p:Vector2,target:int,options:Dictionary)->String:
	var s = sim.s
	var w = s.wild
	var spec = sim.book.actions[id]
	var user = s.players.host
	if id in BRUSH:
		var r = options.get("radius",spec.radius)
		if not sim.book.number(r,.4,6.):
			return "invalid"
		if s.time-sim.last.get("wild",-1.)<.18:
			return "wait"
		var count = w.changes.keys().filter(func(n):return n>=BASE).size()
		var all = objects(sim)
		var total := 0
		for i in clampi(ceili(r*r*.68),1,18):
			if count+total>=MAX_ADDED or user.e<spec.cost:
				break
			var pos = p if i==0 else p+Vector2.RIGHT.rotated(i*2.4+w.next)*r*sqrt(i/ceilf(r*r*.68))
			var key = "stone" if id=="core:rocks" else "tree"+str(sim.rng.randi_range(0,2))
			var size = sim.rng.randf_range(.68,1.14)
			if not site(sim,pos,all,-1,extent(key,size)):
				continue
			var f = [key,pos,size,sim.rng.randf()*TAU,s.time]
			all[w.next] = f
			w.changes[w.next] = f
			w.next += 1
			user.e -= spec.cost
			total += 1
		if total==0:
			return "full" if count>=MAX_ADDED else ("tired" if user.e<spec.cost else "wild.site")
		sim.last.wild = s.time
		w.revision += 1
		sim.event("wild.grow",p,"host",total)
		return ""
	var f = get_object(sim,target)
	if not visible(sim,f) or id not in TOOLS:
		return "wild.target"
	var resource = TABLE[f[0]]
	if id=="core:liftwild":
		if not site(sim,p,objects(sim),target,extent(f[0],f[2])):
			return "wild.site"
		w.changes[target] = [f[0],p,f[2],f[3],f[4] if f.size()>4 else -GROW]
		w.revision += 1
		sim.event("wild.moved",p,"host",target)
		return ""
	if id=="core:harvest":
		if f.size()>4 and s.time-f[4]<GROW:
			return "wild.young"
		if resource=="wood":
			if not sim.spawn("wood",f[1]):
				return "full"
		else:
			w.stone += 1
	if target>=BASE:
		w.changes.erase(target)
	else:
		w.changes[target] = []
	w.revision += 1
	sim.event("wild.erase" if id=="core:erasewild" else ("wild.wood" if resource=="wood" else "wild.stone"),f[1],"host",f.slice(0,4))
	return ""

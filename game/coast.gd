extends RefCounted

const Land = preload("res://land.gd")
const SITES = Land.COASTS
const COST = [6,12,18]
const PLANS_EXTRA = ["core:garden","core:forge","core:baths"]
const TOOLS = ["core:bank","core:chorus","core:ripen"]
const RADIUS = 6.5
const PLANS = ["core:hut","core:mill","core:shrine"]

static func initial()->Dictionary:
	return {opened=0,settled=0}

func valid(s)->bool:
	var c = s.get("coast")
	if not c is Dictionary or not c.get("opened") is int or not c.get("settled") is int:
		return false
	return c.settled>=0 and c.settled<=c.opened and c.opened<=SITES.size() and c.opened-c.settled<=1

func gate(sim,i:int)->String:
	var s = sim.s
	if i<0 or i>=SITES.size() or s.coast.opened!=i:
		return "locked"
	if s.coast.settled<i:
		return "coast.settle"
	if i==0 and s.built<1:
		return "coast.first"
	if i==1 and s.post.index<1 and sim.village.guests(s)<3:
		return "coast.second"
	if i==2 and s.watch.won<1 and s.council.owned.size()<2:
		return "coast.third"
	if s.watch.mode=="active":
		return "coast.sailing"
	return "poor" if s.wood<COST[i] else ""

func open(sim,actor:String,i:int)->String:
	if actor!="host":
		return "denied"
	var error := gate(sim,i)
	if error!="":
		return error
	var s = sim.s
	var old = sim.land.heights.duplicate()
	sim.land.emerge(i,s.seed,sim.sites()+s.orchard.values())
	sim.obstacles()
	var grid = sim.land.grid
	var entry = sim.land.safe(SITES[i])
	if entry.distance_to(SITES[i])>RADIUS or grid.get_id_path(sim.land.cell(Vector2.ZERO),sim.land.cell(entry)).is_empty():
		sim.land.heights = old
		sim.land.refresh()
		sim.obstacles()
		return "coast.cut"
	s.wood -= COST[i]
	s.coast.opened += 1
	sim.history.clear()
	sim.future.clear()
	sim.adapt(actor,false)
	for who in s.players:
		sim.belief.review(who)
	sim.event("coast.opened",SITES[i],actor,i)
	for b in s.houses:
		if b.progress>=1. and qualifies(i,b.plan) and region(b.p)==i:
			complete(sim,b.p,b.plan)
			break
	return ""

func qualifies(i:int,task:String)->bool:
	return (i==0 and task!="harvest") or (i==2 and task=="harvest") or PLANS[i]==task

func complete(sim,p:Vector2,task:String):
	var c = sim.s.coast
	if c.settled<c.opened and qualifies(c.settled,task) and p.distance_to(SITES[c.settled])<=RADIUS:
		c.settled += 1
		sim.event("coast.union" if c.settled==SITES.size() else "coast.settled",p,"host",c.settled-1)

func region(p:Vector2)->int:
	for i in SITES.size():
		if SITES[i].distance_to(p)<=RADIUS:
			return i
	return -1

func caption(sim)->String:
	var c = sim.s.coast
	if c.settled==SITES.size():
		return "coast.union.title"
	if c.settled<c.opened:
		return "coast.build"
	return "coast.ready" if gate(sim,c.opened)=="" else "coast.title"

func miracle(sim,actor:String,p:Vector2,a:Dictionary)->bool:
	var changed := false
	var s = sim.s
	if "chorus" in a.effects:
		for b in s.houses:
			if b.p.distance_to(p)<=a.radius and b.progress<.9:
				b.progress = minf(.9,b.progress+a.power*.1)
				changed = true
	elif "ripen" in a.effects:
		for tree in s.orchard.values():
			if tree.actor==actor and not tree.blocked and tree.planted>=0 and tree.next>s.time and tree.p.distance_to(p)<=a.radius:
				tree.next = s.time
				changed = true
	return changed

extends RefCounted

var ref:WeakRef
var sim:
	get: return ref.get_ref()

func setup(world):
	ref = weakref(world)

func route(m:Dictionary,p:Vector2,state:String,target:=-1)->bool:
	var land = sim.land
	var path = land.grid.get_id_path(land.cell(m.p),land.cell(land.safe(p)))
	if path.is_empty():
		return false
	m.path.clear()
	for i in range(1,path.size()):
		m.path.append(land.point(path[i]))
	m.state = state
	m.target = target
	return true

func step(m:Dictionary,dt:float):
	var cfg = sim.cfg
	m.hunger = minf(100,m.hunger+cfg.hunger*dt*m.nature.appetite)
	m.energy = maxf(0,m.energy-cfg.energy*dt)
	m.prayer += dt
	if m.wait>0:
		m.wait -= dt
		if m.state=="flee" and m.path.is_empty():
			route(m,m.p+Vector2.RIGHT.rotated(m.id+sim.s.time)*3.,"flee")
		elif m.state=="sleep":
			m.energy = minf(100,m.energy+dt*(18.9 if sim.tradition("village","hearth") else 14.))
		if m.state!="flee":
			return
	if not m.path.is_empty():
		var p:Vector2 = m.path[0]
		var v:Vector2 = p-m.p
		m.angle = atan2(v.x,v.y)
		var pace := 1.4 if sim.s.coast.settled==sim.coast.SITES.size() and m.p.length()>14. else 1.
		m.p = m.p.move_toward(p,cfg.walk*pace*dt*(2. if m.state=="flee" else sim.roads.speed(sim.land,m.p)))
		if m.p==p:
			m.path.remove_at(0)
		return
	if m.state in sim.village.DUTY or m.state in sim.craft.DUTY:
		return
	if m.state in ["seek","fetch"]:
		var x = sim.item(m.target)
		if x and x.kind=="wood" and sim.timber_needed() and x.id==sim.bundle().get("id"):
			x = {}
		if x and not sim.locks.has(x.id) and not sim.village.reserved(sim.s,x.id) and m.p.distance_to(x.p)<.91:
			sim.s.items.erase(x)
			if x.kind=="wood":
				m.carry = true
			else:
				var food = sim.book.plants.values().filter(func(d):return d.asset==x.kind)[0]
				m.hunger = maxf(0,m.hunger-food.food)
				sim.react(m,"eat",2)
				if x.gift!="":
					sim.belief.notice(m,x.gift,"r","gift")
				return
	if m.carry:
		if m.p.length()<1.2:
			m.carry = false
			sim.s.wood += 2 if sim.s.watch.won>=1 else 1
			sim.react(m,"joy",1)
			return
		if route(m,Vector2.ZERO,"walk"):
			return
		m.carry = false
		sim.spawn("wood",m.p)
	if m.energy<15:
		var home = sim.craft.house(sim.s,m.get("home",-1))
		for b in ([home] if home else sim.s.houses):
			if "rest" in sim.book.actions[b.plan].effects and b.progress>=1:
				if b.p.distance_to(m.p)>2.35 and route(m,sim.craft.outside(b,Vector2(0,1.8)),"walk"):
					return
				sim.react(m,"sleep",7)
				return
		sim.react(m,"sleep",4)
		return
	if m.hunger>=40 and find_item(m,false):
		return
	if sim.orchard.tend(sim,m):
		return
	for b in sim.s.houses:
		if b.progress>=1:
			continue
		if m.p.distance_to(b.p)>2.3:
			if route(m,b.p+(m.p-b.p).normalized()*1.55,"walk"):
				return
			continue
		sim.react(m,"build",1.3)
		var speed := 1.25 if sim.tradition("village","guild") else 1.
		if m.get("rush",0.)>sim.s.time:
			speed += .75
		if m.get("builder",false):
			speed += .4
		if sim.craft.has(sim.s,"core:forge"):
			speed += .2
		b.progress = minf(1,b.progress+speed/cfg.work)
		if b.progress>=1:
			sim.s.built += 1
			for other in sim.s.folk:
				if other.p.distance_to(b.p)<5:
					sim.belief.notice(other,b.actor,"r","home")
			for actor in sim.s.players:
				sim.belief.review(actor)
			sim.event("done",b.p,b.actor,b.plan)
			sim.coast.complete(sim,b.p,b.plan)
		return
	if sim.Monument.work(sim,m):
		return
	if m.prayer>26:
		for actor in m.links:
			var bond = m.links[actor]
			if bond.b>0:
				var player = sim.s.players[actor]
				player.e = minf(cfg.cap,player.e+cfg.prayer+int(sim.tradition("divine","prayer"))+int(sim.celebrating("festival")))
				m.prayer = 0.
				sim.react(m,"pray",2.5)
				return
	if sim.settlers.work(sim,m) or sim.watch.tend(sim,m):
		return
	if sim.s.wood<24 and sim.rng.randf()<(.29+.003*m.nature.genes[2]) and find_item(m,true):
		return
	var dest:Vector2 = Vector2.RIGHT.rotated(sim.rng.randf()*TAU)*sim.rng.randf_range(1,8)
	if not route(m,dest,"walk") and not route(m,m.p+dest*.35,"walk"):
		m.stuck = minf(3.,m.stuck+1.)
		sim.react(m,"idle",1.+m.stuck*.5)
	else:
		m.stuck = 0

func appetite(m,x)->float:
	var distance:float = m.p.distance_to(x.p)
	if x.kind=="plum":
		distance -= m.nature.plum
	return distance

func find_item(m:Dictionary,wood:bool)->bool:
	var options = sim.s.items.filter(func(x):return not sim.locks.has(x.id) and x.kind!="relic" and (x.kind=="wood")==wood and not sim.village.reserved(sim.s,x.id))
	if wood and sim.timber_needed():
		options.erase(sim.bundle())
	options.sort_custom(func(a,b):return appetite(m,a)<appetite(m,b))
	for x in options:
		if route(m,x.p,"fetch" if wood else "seek",x.id):
			return true
	return false

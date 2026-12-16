extends RefCounted

const PEOPLE = ["craft.gift","craft.heal","craft.teach","craft.poke"]
const COST = {"craft.gift":5,"craft.heal":8,"craft.teach":12}
const DUTY = ["craft.fetch","craft.haul"]

static func initial()->Dictionary:
	return {mill=-1,yard=-1,carrier=-1,phase="off",next=0.,due=0.}

func house(s,id:int)->Dictionary:
	for b in s.houses:
		if b.id==id:
			return b
	return {}

func has(s,plan:String)->bool:
	return s.houses.any(func(b):return b.plan==plan and b.progress>=1.)

func outside(b,local:Vector2)->Vector2:
	return b.p+local.rotated(-b.get("turn",0)*TAU/16.)

func service(sim,b):
	var s = sim.s
	if b.get("improved",false) or b.plan=="core:baths":
		for m in s.folk:
			if m.p.distance_to(b.p)<(6. if b.plan=="core:baths" else 4.):
				m.energy = minf(100.,m.energy+(18. if b.plan=="core:baths" else 5.))
	if b.plan in ["core:yard","core:garden"]:
		var kind := "wood" if b.plan=="core:yard" else "fruit"
		if not s.items.any(func(x):return x.kind==kind and x.p.distance_to(b.p)<3.):
			sim.spawn(kind,outside(b,Vector2(0,1.9)))

func reason(sim,id:String,m)->String:
	var s = sim.s
	if id=="craft.poke":
		return ""
	if id=="craft.gift" and s.built==0:
		return "craft.first"
	if id=="craft.heal" and not has(s,"core:herbs"):
		return "craft.clinic"
	if id=="craft.teach":
		if not has(s,"core:school"):
			return "craft.class"
		if m.get("builder",false):
			return "craft.learned"
	if m.get("care",0.)>s.time:
		return "craft.cool"
	return "tired" if s.players.host.e<COST[id] else ""

func person(sim,id:String,index:int)->String:
	var s = sim.s
	if index<0 or index>=s.folk.size():
		return "invalid"
	var m = s.folk[index]
	var code := reason(sim,id,m)
	if code!="":
		return code
	if id=="craft.poke":
		if s.time-m.links.host.last<sim.cfg.cooldown:
			return "wait"
		sim.belief.notice(m,"host","f","poke")
		return ""
	m.care = s.time+24.
	s.players.host.e -= COST[id]
	if id=="craft.gift":
		sim.toll.remember(sim,m,id)
		m.hunger = maxf(0,m.hunger-18.)
		m.links.host.r = minf(100,m.links.host.r+4.)
		m.links.host.b = minf(100,m.links.host.b+2.)
	elif id=="craft.heal":
		m.energy = minf(100,m.energy+50.)
		m.links.host.f = maxf(0,m.links.host.f-10.)
	else:
		m.builder = true
	m.links.host.memory = id
	sim.belief.review("host")
	if sim.village.available(m):
		sim.react(m,"joy",1.3)
	sim.event(id,m.p,"host",index)
	return ""

func order(sim,actor:String,id:String,index:int,p:Vector2,options:Dictionary)->String:
	if actor!="host":
		return "denied"
	if id in PEOPLE:
		return person(sim,id,index)
	var s = sim.s
	var b = house(s,index)
	if not b or b.progress<1.:
		return "invalid"
	match id:
		"craft.improve":
			if s.built<2 or b.get("improved",false):
				return "locked"
			if options.get("stone")==true:
				if s.wild.stone<3:
					return "poor"
				s.wild.stone -= 3
			elif s.wood>=6:
				s.wood -= 6
			else:
				return "poor"
			b.improved = true
		"craft.move":
			if s.built<3 or b.plan==sim.watch.TOWER:
				return "locked"
			if s.wood<3:
				return "poor"
			if not sim.foundation(p) or absf(p.x)>sim.land.LIMIT or absf(p.y)>sim.land.LIMIT:
				return "uneven"
			if b.has("kitchen"):
				if not b.kitchen.job.is_empty():
					return "busy"
				for offset in [Vector2(-.5,2.),Vector2(1.,2.5)]:
					if not sim.land.walk(p+offset.rotated(-options.get("turn",b.get("turn",0))*TAU/16.)):
						return "uneven"
			b.p = p
			b.turn = options.get("turn",b.get("turn",0))
			s.wood -= 3
			sim.history.clear()
			sim.future.clear()
			sim.land.refresh()
			sim.adapt(actor,false)
			sim.coast.complete(sim,p,b.plan)
		"craft.reserve":
			if b.plan!="core:mill" or not b.get("improved",false) or s.seat.phase!="ready":
				return "locked"
			if s.freight.mill==b.id:
				stop(sim)
			else:
				var yards = s.houses.filter(func(x):return x.plan=="core:yard" and x.progress>=1.)
				if yards.is_empty():
					return "craft.noyard"
				yards.sort_custom(func(a,c):return a.p.distance_squared_to(b.p)<c.p.distance_squared_to(b.p))
				stop(sim)
				s.freight.mill = index
				s.freight.yard = yards.front().id
				s.freight.phase = "pending"
		_: return "invalid"
	sim.event(id,b.p,actor,index)
	return ""

func stop(sim):
	var f = sim.s.freight
	if f.phase in ["carry","full"]:
		sim.s.wood += sim.watch.rules.logs
	if f.carrier>=0:
		var m = sim.s.folk[f.carrier]
		if m.state in DUTY:
			sim.react(m,"idle",0.)
	sim.s.freight = initial()

func tick(sim):
	var s = sim.s
	var f = s.freight
	if f.phase in ["off","full"] or s.time<f.next:
		return
	f.next = s.time+.6
	var mill = house(s,f.mill)
	var yard = house(s,f.yard)
	var start = sim.land.safe(outside(mill,Vector2(0,1.8)))
	var end = sim.land.safe(outside(yard,Vector2(0,1.8)))
	if f.carrier>=0:
		var m = s.folk[f.carrier]
		var pickup:bool = f.phase=="fetch"
		var at:Vector2 = start if pickup else end
		if m.state not in DUTY or s.time>f.due or (m.path.is_empty() and m.p.distance_to(at)>.55):
			retry(sim,"path")
		elif m.p.distance_to(at)<.55:
			if pickup:
				if s.wood<sim.watch.rules.logs:
					retry(sim,"pending")
				elif sim.mind.route(m,end,"craft.haul"):
					f.phase = "carry"
					s.wood -= sim.watch.rules.logs
					sim.event("craft.load",start,"host",m.id)
				else:
					retry(sim,"path")
			else:
				f.phase = "full"
				f.carrier = -1
				sim.react(m,"joy",1.)
				sim.toll.stocked(sim,end)
				sim.event("craft.stored",end,"host",m.id)
		return
	if s.wood<sim.watch.rules.logs:
		f.phase = "pending"
		return
	if sim.land.grid.get_id_path(sim.land.cell(start),sim.land.cell(end)).is_empty():
		f.phase = "path"
		f.next += 2.
		return
	f.phase = "waiting"
	for m in s.folk:
		if m.id!=sim.settlers.held and sim.village.available(m) and m.hunger<40. and sim.mind.route(m,start,"craft.fetch"):
			f.phase = "fetch"
			f.carrier = m.id
			f.due = s.time+120.
			break

func retry(sim,phase:String):
	var f = sim.s.freight
	stop(sim)
	sim.s.freight.mill = f.mill
	sim.s.freight.yard = f.yard
	sim.s.freight.phase = phase
	sim.s.freight.next = sim.s.time+3.

func valid(s,book)->bool:
	var f = s.get("freight")
	if not f is Dictionary or f.get("phase") not in ["off","pending","waiting","path","fetch","carry","full"] or not book.number(f.get("next"),0,s.time+5) or not book.number(f.get("due"),0,s.time+121):
		return false
	for k in ["mill","yard","carrier"]:
		if not f.get(k) is int:
			return false
	for b in s.houses:
		if not b.get("improved",false) is bool:
			return false
	for m in s.folk:
		if not m.get("builder",false) is bool or not book.number(m.get("care",0.),0,s.time+25):
			return false
		if m.state in DUTY and f.carrier!=m.id:
			return false
	if f.phase in ["carry","fetch"]:
		if f.carrier<0 or f.carrier>=s.folk.size():
			return false
	elif f.carrier!=-1:
		return false
	if f.phase=="off":
		return f.mill==-1 and f.yard==-1
	var mill = house(s,f.mill)
	var yard = house(s,f.yard)
	return s.seat.phase=="ready" and mill.get("plan")=="core:mill" and mill.progress>=1. and mill.get("improved",false) and yard.get("plan")=="core:yard" and yard.progress>=1.

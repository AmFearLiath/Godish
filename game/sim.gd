extends RefCounted
const Land = preload("res://land.gd")
const OWNER = "host"
const GUEST = "guest"
var land := Land.new()
var coast = preload("res://coast.gd").new()
var ground
const Monument = preload("res://monument.gd")
var brack = preload("res://brack.gd").new()
var toll = preload("res://toll.gd").new()
var settlers = preload("res://settlers.gd").new()
var wild = preload("res://wild.gd").new()
var craft = preload("res://craft.gd").new()
var village = preload("res://village.gd").new()
var belief = preload("res://belief.gd").new()
var orchard = preload("res://orchard.gd").new()
var mind = preload("res://mind.gd").new()
var book
var cfg:Dictionary
var s:Dictionary
var locks := {}
var rights := {}
var rng := RandomNumberGenerator.new()
var last := {}
var history := []
var future := []
var roads
var watch = preload("res://watch.gd").new()
var mail = preload("res://mail.gd").new()
signal happened(entry:Dictionary)

var hearth = preload("res://seventh.gd").new()

func resident(i:int,p:Vector2)->Dictionary:
	return {id=i,nature=toll.profile(s.seed,i),p=p,angle=0.,hunger=78. if i==0 else 31.+i*5,energy=88.-i*4,
		state="wave" if i==0 else "idle",wait=14. if i==0 else 1.+i*.6,links={},target=-1,
		path=PackedVector2Array(),carry=false,prayer=0.,stuck=0.}

func new_world(catalog,number:int,population:=3):
	book = catalog
	cfg = book.tuning
	land = Land.new()
	ground = preload("res://ground.gd").new()
	land.generate(number)
	roads = preload("res://roads.gd").new()
	roads.setup(land)
	future.clear()
	rng.seed = number
	watch.configure(book)
	s = {watch=watch.initial(),schema=13,monument={},brack=brack.initial(),toll=toll.initial(),town=settlers.initial(),wild=wild.initial(),freight=craft.initial(),seat=hearth.initial(),coast=coast.initial(),life=village.initial(population),roads=[],supplies=PackedInt32Array(),orchard={},council=book.council.initial(),gen=1,seed=number,uid=Crypto.new().generate_random_bytes(12).hex_encode(),owner=OWNER,
		time=0.,hour=0.,wood=cfg.timber,players={},folk=[],items=[],houses=[],built=0,serial=0,
		post=mail.initial(),events=[],sequence=0,packages=book.versions.duplicate(),test=false,shards=0,steps=0}
	locks.clear()
	last.clear()
	rights.clear()
	history.clear()
	belief.setup(self)
	mind.setup(self)
	for i in population:
		var p := Vector2.ZERO if i==0 else Vector2.RIGHT.rotated(i*TAU/5)*4.1
		s.folk.append(resident(i,p))
	belief.join(OWNER)
	spawn("fruit",Vector2(-2,1.3))
	for i in 12:
		spawn("wood" if i%2 else "fruit",Vector2.RIGHT.rotated(i*TAU/12)*rng.randf_range(5.5,8.2))
	for i in 3:
		spawn("relic",Vector2.RIGHT.rotated(i*TAU/3+.51)*13.)

func spawn(kind:String,p:Vector2):
	# Carried ingredients retain their place until served or dropped.
	var occupied:int = s.items.size()
	if occupied+s.houses.size()>=cfg.max_objects:
		for house in s.houses:
			if house.has("kitchen") and house.kitchen.job.get("packed",false):
				occupied += 1
		if occupied>=cfg.max_objects:
			return false
	s.serial += 1
	s.items.append({id=s.serial,kind=kind,p=land.safe(p),gift="",born=s.time})
	return true

func event(kind:String,p:Vector2,actor:String=OWNER,detail=null):
	s.sequence += 1
	var e := {v=1,id=s.sequence,kind=kind,actor=actor,p=p,detail=detail,time=s.time}
	s.events.append(e)
	if s.events.size()>48:
		s.events.pop_front()
	happened.emit(e)
	book.council.observe(self,e)

func react(m:Dictionary,state:String,seconds:float):
	m.state = state
	m.wait = seconds
	m.angle = 0.
	m.target = -1
	m.path.clear()

func item(id:int)->Dictionary:
	for x in s.items:
		if x.id==id:
			return x
	return {}

func release(actor:String):
	for id in locks.keys():
		if locks[id]==actor:
			locks.erase(id)

func grant(cap:String,enabled:bool):
	rights[cap] = enabled
	if not enabled:
		release(GUEST)
	event("rights",Vector2.ZERO,OWNER,cap)

func greet(actor:String,p:Vector2)->String:
	if actor!=OWNER and not rights.get("hand",false):
		return "denied"
	if p.length()>43 or s.time-last.get("light."+actor,-10.)<.48:
		return ""
	last["light."+actor] = s.time
	for m in s.folk:
		var key := "greeting."+str(m.id)
		if m.state not in ["idle","walk","wave"] or m.carry or m.hunger>65 or m.energy<15 or m.p.distance_to(p)>3. or s.time-last.get(key,-50.)<32.:
			continue
		var bond = m.links[actor]
		var state := "wave"
		if bond.f>bond.r:
			state = "flee"
		elif bond.memory=="gift":
			state = "joy"
		elif bond.b>0 or m.id%3==2:
			state = "pray"
		react(m,state,1.35)
		var dir:Vector2 = p-m.p
		m.angle = atan2(dir.x,dir.y)
		if state=="flee":
			mind.route(m,m.p-dir.normalized()*2.5,"flee")
		last[key] = s.time
		event("presence",m.p,actor,{state=state,id=m.id})
		break
	return ""

func act(actor:String,id:String,p:Vector2,target:=-1,options:Dictionary={})->String:
	if not s.players.has(actor) or not p.is_finite():
		return "invalid"
	var turn = options.get("turn",0)
	if not turn is int or turn<0 or turn>15:
		return "invalid"
	if id.begins_with("mon."):
		return Monument.order(self,actor,id,p,options)
	if id.begins_with("brack."):
		return brack.order(self,actor,id,target)
	if id.begins_with("toll."):
		return toll.order(self,actor,id,target,options)
	if id.begins_with("town."):
		return settlers.order(self,actor,id,p,target,options)
	if id.begins_with("craft."):
		return craft.order(self,actor,id,target,p,options)
	if id in hearth.ORDERS:
		return hearth.order(self,actor,id)
	if id=="coast.claim":
		return coast.open(self,actor,target)
	if id.begins_with("life."):
		return village.order(self,actor,id,target)
	if id=="presence":
		return greet(actor,p)
	if id.begins_with("council."):
		return book.council.order(self,actor,id)
	if id in watch.ORDERS:
		return watch.order(self,actor,id)
	var limit := 35 if id==watch.GUIDE else land.LIMIT
	if not book.actions.has(id) or absf(p.x)>limit or absf(p.y)>limit:
		return "invalid"
	var a = effective(book.actions[id])
	var user = s.players[actor]
	if a.type=="view":
		return "invalid"
	if actor!=OWNER and not rights.get(a.type,false):
		return "denied"
	if not id in user.known:
		return "locked"
	if a.type=="wild":
		return wild.order(self,id,p,target,options) if actor==OWNER else "denied"
	if a.type=="road":
		return roads.commit(self,actor,id,target,options)
	if "invite" in a.effects:
		return village.invite(self,actor,options.get("chef"),target)
	if "graft" in a.effects:
		return orchard.graft(self,actor,p,target)
	if a.type=="grove":
		return orchard.act(self,actor,a,p,target)
	if a.type=="sail":
		return watch.pilot(self,actor,p)
	if a.type=="hand":
		return hand(actor,p,target,a.radius)
	if s.time-last.get(actor,-10.)<(.075 if a.type=="land" else .32):
		return "wait"
	if a.type=="land":
		var old = land.heights.duplicate()
		var radius = options.get("radius",a.radius)
		var strength = options.get("strength",1.)
		var height = options.get("height",clampf(land.height(p),-2.,7.))
		if not book.number(radius,.4,maxf(a.radius,brush_limit())) or not book.number(strength,.05,2.) or not book.number(height,-2,7):
			return "invalid"
		if not land.sculpt(p,radius,(-a.power if "sink" in a.effects else a.power)*strength,"level" in a.effects,sites(),height if "grade" in a.effects else INF,"terrace" in a.effects,"bank" in a.effects):
			return "protected"
		future.clear()
		history.append(old)
		if history.size()>10:
			history.pop_front()
		adapt(actor,true)
		s.steps += 1
	elif a.type=="build":
		if s.houses.size()>=64:
			return "full"
		if s.wood<a.cost:
			return "poor"
		if id==watch.TOWER:
			var err = watch.build_error(self,p)
			if err!="":
				return err
		if not foundation(p):
			return "uneven"
		s.wood -= a.cost
		s.serial += 1
		s.houses.append({id=s.serial,plan=id,p=p,turn=turn,progress=0.,actor=actor,clock=0.})
		history.clear()
		future.clear()
		obstacles()
		adapt(actor,false)
	elif a.type=="spell":
		if user.e<a.cost:
			return "tired"
		if "chorus" in a.effects or "ripen" in a.effects:
			if not coast.miracle(self,actor,p,a):
				return "coast.no_build" if "chorus" in a.effects else "coast.no_tree"
		elif not land.walk(p):
			return "uneven"
		elif not cast(actor,p,a):
			return "empty"
		user.e -= a.cost
		if tradition("divine","echo"):
			s.council.echo[actor] = (s.council.echo[actor]+1)%3
			if s.council.echo[actor]==0:
				user.e += a.cost*.5
	last[actor] = s.time
	event("action",p,actor,id)
	return ""

func recycle(actor:String,p:Vector2)->String:
	if actor!=OWNER or not p.is_finite():
		return "denied"
	for b in s.houses:
		if b.p.distance_to(p)>1.65:
			continue
		if b.actor!=actor:
			return "denied"
		if b.plan==watch.TOWER:
			if s.watch.mode=="active":
				return "watch.busy"
			s.watch.mode = "idle"
			s.watch.cargo = 0
			s.watch.donor = -1
		if b.id in [s.freight.yard,s.freight.mill]:
			craft.stop(self)
		village.cancel(self,b)
		for m in s.folk:
			for role in ["job","home"]:
				if m.get(role,-1)==b.id:
					m.erase(role)
		s.houses.erase(b)
		s.wood += floorf(book.actions[b.plan].cost*.5)
		history.clear()
		future.clear()
		land.refresh(Rect2i(land.cell(b.p)-Vector2i(5,5),Vector2i(11,11)))
		adapt(actor,false)
		event("recycle",b.p,actor,b.plan)
		return ""
	return "empty"

func brush_limit()->float:
	return 7. if s.council.owned.size()>=3 else 4.

func restore_ground(actor:String,redo:bool)->bool:
	var source = future if redo else history
	if actor!=OWNER or source.is_empty():
		return false
	var other = history if redo else future
	other.append(land.heights.duplicate())
	land.heights = source.pop_back()
	land.refresh()
	adapt(actor,false)
	return true

func sites()->Array:
	return s.houses if s.monument.is_empty() else s.houses+[s.monument]

func foundation(p:Vector2)->bool:
	for tree in s.orchard.values():
		if tree.p.distance_to(p)<2.7:
			return false
	if p.length()<2.3 or land.KEYS.any(func(k):return k.distance_to(p)<3.2) or not land.walk(p) or sites().any(func(b):return b.p.distance_to(p)<3.35):
		return false
	for i in 12:
		var q := p+Vector2.RIGHT.rotated(i*TAU/12)*1.5
		if not land.walk(q) or absf(land.height(q)-land.height(p))>.48:
			return false
	return not land.grid.get_id_path(land.cell(Vector2.ZERO),land.cell(p)).is_empty()

func obstacles():
	land.structures.clear()
	for b in sites():
		var c := land.cell(b.p)
		for y in range(-2,3):
			for x in range(-2,3):
				if x*x+y*y<=5:
					land.structures[c+Vector2i(x,y)] = true
					land.grid.set_point_solid(c+Vector2i(x,y))
		if b.has("kitchen"):
			for x in [1,2,3]:
				for y in [3,4]:
					var offset = Vector2(x,y).rotated(-b.get("turn",0)*TAU/16.)
					land.structures[c+Vector2i(offset.round())] = true
					land.grid.set_point_solid(c+Vector2i(offset.round()))

func adapt(actor:String,observed:bool):
	obstacles()
	roads.rebuild(self)
	mail.redirect(self)
	watch.redirect(self)
	for m in s.folk:
		var before = m.p
		m.p = land.safe(before)
		m.path.clear()
		if observed and before!=m.p:
			belief.notice(m,actor,"f","blocked")
	for x in s.items:
		x.p = land.safe(x.p)
	orchard.redirect(self)

func timber_needed()->bool:
	var requests = book.council.requests(s.council)
	return requests.has("stock") and book.council.count(s.council,"stock")<requests.stock

func bundle()->Dictionary:
	var best := {}
	for x in s.items:
		if x.kind=="wood" and not locks.has(x.id) and (best.is_empty() or x.p.length_squared()<best.p.length_squared()):
			best = x
	return best

func hand(actor:String,p:Vector2,target:int,radius:float)->String:
	if target<0:
		for m in s.folk:
			if p.distance_to(m.p)<radius:
				if m.state=="flee":
					return "wait"
				belief.notice(m,actor,"f","poke")
				event("action",m.p,actor,"core:hand")
				return ""
		return "empty"
	var x := item(target)
	if x.is_empty():
		return "empty"
	if not locks.has(target):
		if x.p.distance_to(p)>radius:
			return "invalid"
		release(actor)
		locks[target] = actor
		event("pick",p,actor,target)
		return ""
	if locks[target]!=actor:
		return "busy"
	locks.erase(target)
	if x.kind=="wood" and s.houses.any(func(b):return b.plan=="core:yard" and b.progress>=1 and b.p.distance_to(p)<2.):
		s.wood += 2
		s.items.erase(x)
		toll.stocked(self,p)
		event("stock",p,actor)
		event("drop",p,actor,target)
		return ""
	if not land.walk(p):
		return "uneven"
	var old:Vector2 = x.p
	x.p = p
	if mail.feed(self,x,actor):
		s.items.erase(x)
	elif x.kind=="wood" and p.length()<2.:
		s.wood += 2
		s.items.erase(x)
		event("stock",p,actor)
	elif x.kind=="relic" and p.length()<2.:
		s.shards += 1
		s.items.erase(x)
		s.players[actor].e = minf(cfg.cap,s.players[actor].e+12)
		s.wood += 5
		event("found",p,actor)
	elif x.kind in ["fruit","plum"]:
		x.gift = actor
		for m in s.folk:
			if m.hunger<40:
				continue
			if old.distance_to(m.p)<2 and p.distance_to(m.p)>5:
				belief.notice(m,actor,"f","lost")
			elif p.distance_to(m.p)<2.6:
				react(m,"idle",0)
	event("drop",p,actor,target)
	return ""

func tradition(path:String,id:String)->bool:
	return s.council.active.get(path)==id

func celebrating(id:String)->bool:
	return s.council.until>s.time and s.council.festival==id

func effective(action:Dictionary)->Dictionary:
	if action.type=="build" and celebrating("harvest"):
		var plan = action.duplicate()
		plan.cost = roundf(action.cost*.8)
		return plan
	if action.type=="spell" and tradition("divine","circle"):
		var boosted = action.duplicate()
		boosted.radius *= 1.25
		return boosted
	return action

func cast(actor:String,p:Vector2,a:Dictionary)->bool:
	var hit := false
	for effect in a.effects:
		match effect:
			"shelter":
				for m in s.folk:
					if p.distance_to(m.p)>=a.radius:
						continue
					var link = m.links[actor]
					if m.energy>=100 and m.state!="flee" and link.f<=0:
						continue
					m.energy = minf(100,m.energy+a.power*10)
					link.f = maxf(0,link.f-a.power*2)
					if m.state=="flee":
						react(m,"idle",1)
					belief.notice(m,actor,"r","watch.calm")
					hit = true
				belief.review(actor)
			"scare":
				for m in s.folk:
					if p.distance_to(m.p)<a.radius and m.state!="flee":
						belief.notice(m,actor,"f","panic")
						hit = true
			"grow":
				for x in s.items:
					if x.kind in ["fruit","plum"] and x.p.distance_to(p)<a.radius and not locks.has(x.id):
						x.gift = actor
			"fruit","wood","plum":
				for i in int(a.power):
					if spawn(effect,p+Vector2.RIGHT.rotated(i*TAU/a.power)*a.radius*.44):
						s.items.back().gift = actor
						hit = true
	return hit

func tick(dt:float):
	var old:float = s.time
	s.time += dt
	s.hour = fposmod(s.hour+dt/cfg.day,1.)
	orchard.tick(self)
	mail.tick(self,dt)
	watch.tick(self,dt)
	if int(old)!=int(s.time) and timber_needed() and not s.items.any(func(x):return x.kind=="wood"):
		spawn("wood",Vector2(-3,2))
	if int(old/cfg.regrow)!=int(s.time/cfg.regrow):
		for kind in ["wood","fruit"]:
			if s.items.filter(func(x):return x.kind==kind).size()<7:
				spawn(kind,Vector2.RIGHT.rotated(rng.randf()*TAU)*rng.randf_range(3.,9.))
	for b in s.houses:
		if b.progress<1:
			continue
		b.clock += dt
		if b.clock>(16. if b.get("improved",false) else 22.):
			b.clock = 0.
			craft.service(self,b)
			if "produce" in book.actions[b.plan].effects:
				s.wood += 2
				if tradition("village","table"):
					var hungry = s.folk[0]
					for m in s.folk:
						if m.hunger>hungry.hunger:
							hungry = m
					if hungry.hunger>=65:
						hungry.hunger -= 24.
				if not s.items.any(func(x):return x.kind=="fruit" and x.p.distance_to(b.p)<3):
					spawn("fruit",craft.outside(b,Vector2(0,2)))
			if "pray" in book.actions[b.plan].effects:
				for player in s.players.values():
					player.e = minf(cfg.cap,player.e+cfg.prayer)
	Monument.tick(self)
	brack.tick(self,dt)
	craft.tick(self)
	village.tick(self)
	if int(old)!=int(s.time):
		settlers.tick(self)
	for m in s.folk:
		if m.id!=settlers.held:
			mind.step(m,dt)

func admin(actor:String,key:String,value:float)->bool:
	if actor!=OWNER or not OS.is_debug_build() or not is_finite(value) or value<0 or value>(99999 if key=="wood" else 100):
		return false
	match key:
		"r","f","b":
			for m in s.folk:
				m.links[actor][key] = value
			belief.review(actor)
		"e": s.players[actor].e = value
		"wood": s.wood = value
		"hour": s.hour = value/100.
		"hunger":
			for m in s.folk:
				m.hunger = value
		"undo":
			if not restore_ground(actor,false):
				return false
		"fruit","plum":
			if not spawn(key,Vector2(1,1)):
				return false
		_: return false
	s.test = true
	event("admin",Vector2.ZERO,actor,[key,value])
	return true

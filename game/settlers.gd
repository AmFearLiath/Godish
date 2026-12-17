extends RefCounted

const HOLM = preload("res://land.gd").HOLM
# Stable resident IDs match the portrait and dialogue indices.
const FAVORITES = ["core:herbs","core:trough","core:forge","core:school","core:mill","core:garden",
	"watch:beacon","core:yard","watch:beacon","core:herbs","core:school","core:shrine",
	"core:yard","core:mill","core:forge","core:coop","core:shrine","core:baths"]
const SERVICE = ["core:school","core:herbs","core:forge","watch:beacon","core:trough"]
const SHIFTS = ["town.nap","town.shift","town.dance","town.tax"]
var held := -1

static func initial()->Dictionary:
	return {next=0.,holm=false,friend=-1,feeds=0,eggs=0,due=0.,bed=-1,layer=-1}

func beds(b)->int:
	return 3 if b.get("improved",false) else 2

func capacity(sim)->int:
	var count := 3+int(sim.s.seat.phase in ["guest","ready"])
	for b in sim.village.homes(sim.s):
		count += beds(b)
	return count

func opening(s,b,role:String,who:int)->bool:
	if b.progress<1 or (b.plan=="core:hut")!=(role=="home"):
		return false
	var count := 0
	for m in s.folk:
		if m.id!=who and m.get(role,-1)==b.id:
			count += 1
	return count<(beds(b) if role=="home" else 1)

func meal_goal(sim)->String:
	if sim.village.homes(sim.s).is_empty():
		return "town.lunch"
	return "town.familiar" if sim.village.known(sim.s)<2 else "town.meal"

func goal(sim)->String:
	var s = sim.s
	var n:int = s.folk.size()
	if n>=sim.book.names.size():
		return "town.full"
	if n==6:
		return "town.welcome" if s.seat.phase=="sent" else "town.seventh"
	if s.seat.phase=="guest":
		return "town.dinner"
	if n>=capacity(sim):
		return "town.room"
	if n==4 and not s.life.meals and not s.post.index:
		return meal_goal(sim)
	if n==5 and not s.watch.won:
		return "town.rescue"
	if n>=7:
		var level := n-7
		if s.watch.won<2+level/3:
			return "town.sea"
		if s.life.meals<4+level*2:
			return "town.table"
		if level>=3 and not s.town.eggs:
			return "town.farm"
		if level>=6 and s.post.index<3:
			return "town.mail"
	return "town.coming"

func census(sim)->String:
	var n:int = sim.s.folk.size()
	var slots := capacity(sim)
	return sim.book.t("town.census" if slots>=n else "town.crowded",{n=n,beds=slots})

func report(sim)->String:
	var key := goal(sim)
	var level:int = sim.s.folk.size()-7
	var note = sim.book.t(key)
	if key=="town.table":
		note += "   %d / %d"%[sim.s.life.meals,4+level*2]
	if key=="town.sea":
		note += "   %d / %d"%[sim.s.watch.won,2+level/3]
	return note

func invite(sim):
	var s = sim.s
	if s.time<s.town.next or goal(sim)!="town.coming":
		return
	var index = s.folk.size()
	var b = sim.watch.tower(sim) if index==5 else {}
	var m = sim.resident(index,sim.land.safe(sim.craft.outside(b,Vector2(0,2)) if b else Vector2.ZERO))
	m.hunger = 30.
	m.energy = 86.
	m.state = "wave"
	m.wait = 4.
	for house in sim.village.homes(s):
		if opening(s,house,"home",index):
			m.home = house.id
			break
	s.folk.append(m)
	s.life.people.append(sim.village.person())
	s.town.next = s.time+32.
	for actor in s.players:
		m.links[actor] = sim.belief.bond()
		sim.belief.review(actor)
	sim.event("town.arrive",m.p,"host",index)

func available(sim,m)->bool:
	return m.state not in sim.craft.DUTY and m.state not in sim.village.DUTY and not m.carry and m.get("landing",0.)<=sim.s.time

func reason(sim,m,id:String)->String:
	if not available(sim,m):
		return "town.busy"
	if id=="town.drop":
		return ""
	if sim.s.built<1:
		return "craft.first"
	if id=="town.shift" and (m.energy<36 or not sim.s.houses.any(func(b):return b.progress<1)):
		return "town.site"
	if id=="town.tax" and (sim.s.watch.won<1 or sim.s.players.host.e>=sim.cfg.cap):
		return "town.levy"
	if id=="town.dance" and not sim.s.life.meals:
		return meal_goal(sim)
	if m.get("orders",0.)>sim.s.time:
		return "craft.cool"
	return ""

func order(sim,actor:String,id:String,p:Vector2,index:int,options:Dictionary)->String:
	var s = sim.s
	if actor!="host":
		return "denied"
	if id=="town.feed":
		return feed(sim,index)
	if index<0 or index>=s.folk.size():
		return "invalid"
	var m = s.folk[index]
	if id=="town.help":
		var site = options.get("house")
		if not site is int:
			return "invalid"
		var workplace = sim.craft.house(s,site)
		if not workplace or workplace.progress<1. or workplace.plan=="core:hut":
			return "town.break"
		if not available(sim,m) or m.energy<25 or m.get("shift_at",0.)>s.time:
			return "town.break"
		m.p = sim.land.safe(sim.craft.outside(workplace,Vector2(0,2)))
		m.energy -= 10.
		shift(sim,m,workplace)
		sim.event(id,m.p,actor,index)
		return ""
	if id in ["town.home","town.job"]:
		var role := id.get_slice(".",1)
		var dest = options.get("house")
		if not dest is int:
			return "invalid"
		var b = sim.craft.house(s,dest)
		if dest!=-1 and (not b or not opening(s,b,role,index)):
			return "town.occupied"
		m[role] = dest
		sim.event(id,m.p,actor,index)
		return ""
	if id not in SHIFTS and id!="town.drop":
		return "invalid"
	var code = reason(sim,m,id)
	if code!="":
		return code
	if id=="town.drop":
		if maxf(absf(p.x),absf(p.y))>31:
			return "invalid"
		var wet:bool = sim.land.height(p)<.12
		m.p = sim.land.safe(p)
		m.landing = s.time+(2.6 if wet else .55)
		if wet:
			m.energy = maxf(0.,m.energy-22.)
			sim.belief.notice(m,actor,"f","town.splash")
		sim.react(m,"wave",m.landing-s.time)
		sim.event("town.drop",p,actor,index)
		return ""
	m.orders = s.time+38.
	match id:
		"town.nap":
			sim.react(m,"sleep",5.)
		"town.shift":
			m.energy -= 20.
			m.rush = s.time+32.
			sim.react(m,"idle",0.)
			m.links.host.f = minf(100.,m.links.host.f+4.)
		"town.dance":
			for other in s.folk:
				if other.id!=index and other.p.distance_to(m.p)<4.:
					other.energy = minf(100.,other.energy+7.)
					sim.village.shift(s,other.id,index,1)
			sim.react(m,"town.dance",4.)
		"town.tax":
			s.players.host.e = minf(sim.cfg.cap,s.players.host.e+6.)
			m.links.host.f = minf(100.,m.links.host.f+8.)
			m.links.host.r = maxf(0.,m.links.host.r-5.)
			sim.react(m,"flee",2.)
	m.links.host.memory = id
	sim.belief.review(actor)
	sim.event(id,m.p,actor,index)
	return ""

func interval(m,b)->int:
	return 15 if b.plan==FAVORITES[m.id] else 19

func benefit(b)->String:
	match b.plan:
		"core:hut": return "town.sleep"
		"core:coop": return "town.poultry"
		"core:trough": return "town.keeper"
	return "town.service" if b.plan in SERVICE else "town.duty"

func work(sim,m)->bool:
	if m.get("job",-1)<0 or m.get("shift_at",0.)>sim.s.time:
		return false
	var b = sim.craft.house(sim.s,m.job)
	if not b:
		return false
	if m.p.distance_to(b.p)>2.6:
		if sim.mind.route(m,sim.craft.outside(b,Vector2(0,2)),"walk"):
			return true
		m.shift_at = sim.s.time+10.
		return false
	shift(sim,m,b)
	return true

func shift(sim,m,b):
	m.shift_at = sim.s.time+interval(m,b)
	b.clock = minf(99.,b.clock+5.)
	if b.plan=="core:coop" and sim.s.town.due>sim.s.time:
		sim.s.town.due = maxf(sim.s.time,sim.s.town.due-4.)
	if b.plan in SERVICE:
		m.energy = minf(100.,m.energy+8.)
		sim.s.players.host.e = minf(sim.cfg.cap,sim.s.players.host.e+1.)
	sim.react(m,"build",2.)

func voyage(sim):
	var s = sim.s
	if s.town.holm or s.watch.won<2 or not s.life.meals:
		return
	s.town.holm = true
	sim.land.emerge(3,s.seed,sim.sites()+s.orchard.values())
	sim.history.clear()
	sim.future.clear()
	sim.adapt("host",false)
	for actor in s.players:
		sim.belief.review(actor)
	sim.event("town.holm",HOLM)

func farm_goal(sim)->String:
	var s = sim.s
	if not s.watch.won:
		return "town.begin"
	if not s.life.meals:
		return meal_goal(sim)
	if not sim.craft.has(s,"core:trough"):
		return "town.trough"
	if not s.town.feeds:
		return "town.first" if apple(sim) else "town.fruit"
	if not s.town.holm:
		return "town.chart"
	if not sim.craft.has(s,"core:coop"):
		return "town.coop"
	if s.town.due>0.:
		if not sim.village.homes(s):
			return "town.cook"
		return "town.nest"
	if s.town.eggs>0:
		return "town.again"
	return "town.more" if apple(sim) else "town.fruit"

func apple(sim)->Dictionary:
	for x in sim.s.items:
		if x.kind=="fruit" and x.id not in sim.locks and not sim.village.reserved(sim.s,x.id):
			return x
	return {}

func feed(sim,index:int)->String:
	var s = sim.s
	var b = sim.craft.house(s,index)
	if not b or b.plan!="core:trough" or b.progress<1. or s.town.due>0.:
		return "locked"
	if not s.life.meals:
		return meal_goal(sim)
	var fruit := apple(sim)
	if not fruit:
		return "town.fruit"
	var t = s.town
	if t.feeds>=1 and not sim.craft.has(s,"core:coop"):
		return "town.coop" if t.holm else "town.chart"
	s.items.erase(fruit)
	if t.friend<0:
		var nearest := INF
		for m in s.folk:
			var d = m.p.distance_squared_to(b.p)
			if m.get("job",-1)==index:
				d = -1.
			if d<nearest:
				t.friend = m.id
				nearest = d
	t.feeds += 1
	t.due = s.time+(9. if t.feeds==1 else 34.)
	t.layer = index
	sim.event("town.feed",b.p,"host",t.friend)
	return ""

func tick(sim):
	invite(sim)
	var s = sim.s
	var t = s.town
	if t.due<=0. or t.due>s.time:
		return
	if t.feeds==1:
		t.due = 0.
		return
	if not sim.craft.has(s,"core:coop"):
		return
	var cook := 0
	for m in s.folk:
		if s.life.people[m.id].cooked>s.life.people[cook].cooked:
			cook = m.id
	var chef = s.folk[cook]
	t.bed = chef.get("home",-1)
	var b = sim.craft.house(s,t.bed)
	if not b:
		var homes = sim.village.homes(s)
		if not homes:
			return
		b = homes.front()
		t.bed = b.id
	t.due = 0.
	t.eggs += 1
	chef.hunger = maxf(0.,chef.hunger-35.)
	s.folk[t.friend].energy = minf(100.,s.folk[t.friend].energy+18.)
	if cook!=t.friend:
		sim.village.shift(s,cook,t.friend,1)
	sim.event("town.egg",b.p,"host",cook)

func valid(s,book)->bool:
	var t = s.get("town")
	if not t is Dictionary or not t.get("holm") is bool:
		return false
	for key in ["feeds","eggs","friend","bed","layer"]:
		if not t.get(key) is int or t[key]<(-1 if key in ["friend","bed","layer"] else 0):
			return false
	if not book.number(t.get("due"),0.,1e10) or not book.number(t.get("next"),0.,1e10):
		return false
	if t.friend>=s.folk.size() or (t.friend>=0)!=(t.feeds>0) or (t.due>0 and t.feeds==0) or t.eggs>t.feeds:
		return false
	for m in s.folk:
		for key in ["orders","landing","shift_at","rush"]:
			if not book.number(m.get(key,0.),0.,1e10):
				return false
		for role in ["job","home"]:
			if not m.get(role,-1) is int:
				return false
			if m.get(role,-1)!=-1:
				var found := false
				for b in s.houses:
					if b.id==m[role] and opening(s,b,role,m.id):
						found = true
				if not found:
					return false
	return true

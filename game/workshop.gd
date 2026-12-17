extends RefCounted

const Archive = preload("res://archive.gd")
const Sim = preload("res://sim.gd")
# Every route opens a playable situation, never a forged event notification.
const ROUTES = {
	"seat":["seat.send","seat.arrive"],
	"dinner":["seat.refuse","seat.learn","seat.toggle"],
	"fire":["seat.fire"],
	"coast":["coast.opened","coast.settled","coast.union","done","home","recycle","blocked"],
	"kitchen":["life.open","life.unlock","life.invited","life.expire","life.served","life.rule","life.tribute","life.truce"],
	"orchard":["orch.pick","orch.plan","orch.planted","orch.fruit","orch.wood","orch.plum"],
	"cargo":["cargo.grafted","cargo.free","cargo.box","cargo.served","road.changed"],
	"council":["c.adopt","c.seal","c.next"],
	"festival":["c.festival"],
	"palette":[],
	"roster":["town.arrive"],
	"monument":["mon.plan","mon.piece","mon.complete","mon.haven","mon.rule","mon.remove"],
	"brack":["brack.arrive","brack.seek","brack.mercy","brack.tithe","brack.trust","brack.missed"],
	"guard":["brack.shelter"],
	"drive":["brack.drive"],
	"shaft":["toll.store","toll.rock","toll.cache","toll.nest","toll.bell","toll.offer","toll.retreat"],
	"ring":["toll.end","toll.rung"],
	"firstlight":["unlock","done","watch.depart"],
	"haven":["town.arrive","town.home","town.job","town.help","town.drop","town.splash","town.shift","town.nap","town.dance","town.tax"],
	"farm":["town.holm","town.feed","town.egg"],
	"wild":["wild.grow","wild.moved","wild.wood","wild.stone","wild.erase"],
	"logs":["stock"],
	"hamlet":["craft.improve","craft.move","craft.teach","craft.gift","craft.heal"],
	"freight":["craft.reserve","craft.load","craft.stored"],
	"shortage":["craft.reserve"],
	"full":["craft.stored"],
	"blocked":["craft.load"],
	"gift":["toll.witness","pick","drop","found","gift","lost","unlock","action","presence"],
	"storm":["poke","panic","watch.calm"],
	"dark":["watch.dark","watch.logs","watch.spark","watch.shock","watch.blocked"],
	"mail":["postwake","postmeal","postride","parade","letter","postdone"],
	"voyage":["watch.depart","watch.saved","watch.aborted","watch.course","watch.arrive","watch.return"],
	"visit":["rights"],
	"blank":["admin"]
}
const REACTIONS = {"gift":"r","poke":"f","panic":"f","lost":"f","blocked":"f","home":"r","parade":"r","watch.calm":"r","watch.shock":"f","watch.return":"r"}
const FIELDS = {"hunger":"hunger","energy":"ui.energy","r":"r","f":"f","b":"b"}
const TOOLS = {"wild":["radius","cost"],"land":["radius","power"],"spell":["cost","radius","power"],"hand":["radius"],"build":["cost"],"sail":[],"view":[],"road":["radius","power"],"grove":["radius"]}
var checkpoint := {}
var person := 0
var seed := 73
var history := []
var quiet := false

func cases(book)->Dictionary:
	var list := {}
	for key in ROUTES:
		if key=="mail":
			for i in Sim.Land.KEYS.size():
				list["mail/"+str(i)] = book.t("lab.mail")+"   "+str(i+1)
		elif key=="voyage":
			for i in book.voyages.size():
				list["voyage/"+str(i)] = book.t("watch."+book.voyages[i].key)
		else:
			list[key] = book.t("lab."+key)
	return list

func allowed(app)->bool:
	return OS.is_debug_build() and app.lab and app.playing and app.actor=="host" and not app.net.peer and app.sim.s.test

func log_entry(e):
	history.push_front(e.duplicate(true))
	if history.size()>300:
		history.pop_back()

func record(sim,id:String,detail=null):
	sim.event("admin",Vector2.ZERO,"host",[id,detail])

func unlock(sim,id:String)->bool:
	if not sim.s.test or not OS.is_debug_build() or (id!="*" and not sim.book.actions.has(id)):
		return false
	var known = sim.s.players.host.known
	for key in sim.book.actions:
		if (id=="*" or id==key) and key not in known:
			known.append(key)
			sim.event("unlock",Vector2.ZERO,"host",key)
	record(sim,"unlock",id)
	return true

func change(sim,index:int,key:String,value:float)->bool:
	if not sim.s.test or not OS.is_debug_build() or index<0 or index>=sim.s.folk.size() or not sim.book.number(value,0,100):
		return false
	var m = sim.s.folk[index]
	if key in sim.toll.TRAITS:
		m.nature.genes[sim.toll.TRAITS.find(key)] = int(value)
	elif key in FIELDS:
		if key in ["energy","hunger"]:
			m[key] = value
		else:
			m.links.host[key] = value
			sim.belief.review("host")
	elif key in REACTIONS:
		m.links.host.last = sim.s.time-sim.cfg.cooldown-1.
		sim.belief.notice(m,"host",REACTIONS[key],key)
	elif key in ["fruit","plum","wood","relic"]:
		if not sim.spawn(key,m.p):
			return false
	else:
		return false
	record(sim,key,[index,value])
	return true

func command(app,id:String,arg=null)->bool:
	if not allowed(app):
		return false
	var sim = app.sim
	match id:
		"mark":
			checkpoint = {snapshot=Archive.snapshot(sim),actions=app.book.actions.duplicate(true),rate=app.rate,last=sim.last.duplicate()}
		"back","reset":
			if id=="back" and checkpoint.is_empty():
				return false
			var data = checkpoint.snapshot.duplicate(true) if id=="back" else Archive.snapshot(app.original)
			var before = app.book.actions
			app.book.actions = (checkpoint.actions if id=="back" else app.definitions).duplicate(true)
			var copy = Archive.restore(data,app.book)
			if not copy:
				app.book.actions = before
				return false
			copy.s.test = true
			app.rate = checkpoint.rate if id=="back" else 1.
			copy.last = checkpoint.last.duplicate() if id=="back" else app.original.last.duplicate()
			app.activate(copy)
		"step":
			if arg not in [1,10,100,600]:
				return false
			quiet = true
			for i in arg:
				sim.tick(.1)
			quiet = false
		"unlock":
			quiet = true
			var result = unlock(sim,arg)
			quiet = false
			return result
		"masonry":
			sim.s.wild.stone = 3
		"stock":
			sim.s.wild.stone = 100
			sim.s.wood = 9999.
			sim.s.players.host.e = sim.cfg.cap
		"seals":
			credit(sim)
		"redo","undo":
			if not sim.restore_ground("host",id=="redo"):
				return false
		"fuel":
			if sim.s.watch.mode!="active" or not sim.book.number(arg,0,150):
				return false
			sim.s.watch.fuel = sim.watch.rules.burn*arg/100.
		"scenario","trial":
			if not arg is String:
				return false
			var world = trial(app.book,arg) if id=="trial" else prepare(app.book,arg)
			if not world or not Archive.valid(Archive.snapshot(world),app.book):
				return false
			app.rate = 1.
			person = 0
			app.activate(world)
			history.clear()
			for e in world.s.events:
				log_entry(e)
			if id=="scenario":
				open_scene(app,arg.get_slice("/",0))
			else:
				app.ui.use(arg)
				if app.book.actions[arg].type=="sail":
					app.follow_ship()
		_: return false
	record(app.sim,id,arg)
	return true

# Give a tool its actual context without weakening the gameplay validators.
func trial(book,id:String):
	if not OS.is_debug_build() or not book.actions.has(id):
		return null
	var a = book.actions[id]
	var key := "gift"
	if a.get("context") in ["course","ship"]:
		key = "voyage/0"
	elif id=="core:coop":
		key = "farm"
	elif id=="core:trough" or "invite" in a.effects:
		key = "kitchen"
	elif "sow" in a.effects or "appoint" in a.effects:
		key = "orchard"
	elif "graft" in a.effects or "ripen" in a.effects:
		key = "cargo"
	elif "shelter" in a.effects:
		key = "storm"
	var sim = prepare(book,key)
	if not sim:
		return null
	sim.s.wood = 9999.
	sim.s.players.host.e = sim.cfg.cap
	if id=="core:coop":
		sim.s.watch.won = 2
		sim.settlers.voyage(sim)
		if sim.act("host","town.feed",Vector2.ZERO,sim.s.houses.back().id)!="":
			return null
		sim.spawn("fruit",Vector2(3,0))
	elif id=="core:trough":
		sim.s.watch.won = 1
		sim.spawn("fruit",Vector2(3,0))
	unlock(sim,"*")
	if "sow" in a.effects and sim.act("host","core:patron",sim.s.folk[0].p,0)!="":
		return null
	if "chorus" in a.effects and sim.act("host","core:hut",Vector2(-4,-3))!="":
		return null
	return sim

func open_scene(app,id:String):
	var s = app.sim.s
	match id:
		"seat","coast": app.ui.show_page("atlas")
		"kitchen","dinner":
			app.ui.house_id = s.houses.front().id
			app.ui.show_page("life")
		"cargo": app.ui.show_page("watch")
		"voyage","dark","fire": app.follow_ship()
		"orchard": app.appoint(0)
		"festival","council": app.ui.show_page("council")
		"storm": app.equip("core:boo")
		"visit": app.ui.show_page("rights")
		"mail": app.stage.aim = s.post.p
		"roster":
			app.ui.person = s.folk.size()-1
			app.ui.show_page("island")
		"palette":
			app.equip("core:up")
			app.ui.hud.works.toggle_paint()
		"wild":
			app.equip("core:forest")
			app.stage.distance = 33.
		"logs": app.show_timber()
		"firstlight": app.stage.distance = 27.
		"monument": app.ui.show_page("monument")
		"brack":
			app.stage.aim = s.brack.p
			app.stage.distance = 16.
			app.ui.show_page("brack")
		"shaft","guard","drive": app.ui.show_page("mine")
		"ring": app.ui.show_page("story")
		"hamlet": app.stage.distance = 25.
		"freight","full","shortage","blocked":
			app.ui.house_id = s.freight.mill
			app.stage.aim = app.sim.craft.house(s,s.freight.mill).p
			app.ui.show_page("inspect")
		"blank": app.ui.show_page("game")

func credit(sim):
	# A test round has three completed requests. Preserve the accounting
	# invariant that marks plus purchases match all completed requests.
	var finished = sim.book.council.completed(sim.s.council)
	sim.s.council.round += 1
	sim.s.council.banked += 3
	sim.s.council.marks += 3-finished
	sim.s.council.progress.clear()

func build(sim,id:String,p:Vector2)->bool:
	if sim.act("host",id,p)!="":
		return false
	for i in 1500:
		sim.tick(.1)
		if sim.s.houses.back().progress>=1.:
			return true
	return false

func stag_trial(book,key:String):
	var sim = prepare(book,"shaft")
	if not sim:
		return null
	var s = sim.s
	sim.brack.wake(sim)
	var b = s.brack
	var m = s.folk[0]
	m.p = sim.land.safe(Vector2(0,2))
	m.hunger = 77.
	b.p = sim.land.safe(Vector2(3,2))
	s.players.host.e = 90.
	if key=="brack":
		return sim
	var id = "brack.shelter" if key=="guard" else "brack.drive"
	# Stage each demonstration at arm's length and skip the rest in this test copy.
	for i in 2:
		b.p = m.p
		if sim.act("host","brack.mercy" if id=="brack.shelter" else "brack.tithe",m.p,0)!="":
			return null
		sim.brack.tick(sim,.1)
		b.next = 0.
	for tile in [13,14,8,9]:
		if sim.act("host","toll.dig",Vector2.ZERO,tile,{crew=sim.toll.suggest(sim)})!="":
			return null
	return sim

func prepare(book,key:String):
	if not OS.is_debug_build() or not cases(book).has(key):
		return null
	if key=="monument":
		return prepare(book,"shaft")
	if key in ["brack","guard","drive"]:
		return stag_trial(book,key)
	var sim = Sim.new()
	var id = key.get_slice("/",0)
	var number = int(key.get_slice("/",1))
	sim.new_world(book,seed if id=="blank" else 73,3 if id in ["blank","haven","firstlight"] else 6)
	var s = sim.s
	s.test = true
	s.hour = .15
	var m = s.folk[0]
	match id:
		"palette":
			s.built = 2
			s.watch.won = 1
			sim.belief.review("host")
			return sim
		"wild":
			unlock(sim,"*")
			s.players.host.e = 100.
			return sim
		"blank","gift","logs": return sim
		"visit":
			sim.belief.join("guest")
			return sim
		"storm":
			sim.admin("host","f",50)
			sim.admin("host","e",100)
			unlock(sim,"*")
			return sim
		"orchard":
			sim.act("host","core:hand",sim.item(1).p,1)
			sim.act("host","core:hand",m.p,1)
			for i in 12:
				sim.tick(.1)
			return sim
	s.wood = 100.
	if not build(sim,"core:hut",Vector2(-4,-3)):
		return null
	sim.admin("host","b",12)
	if id in ["firstlight","shaft","ring"]:
		m.links.host.last = -100.
		sim.belief.notice(m,"host","r","gift")
	if id=="firstlight":
		return sim
	if id=="haven":
		unlock(sim,"*")
		if not build(sim,"core:mill",Vector2(4,-3)):
			return null
		s.watch.won = 1
		sim.act("host","life.open",Vector2.ZERO,s.houses[0].id)
		return sim
	if id=="hamlet":
		for spec in [["yard",Vector2(4,-3)],["herbs",Vector2(4,3)],["school",Vector2(-4,3)]]:
			if not build(sim,"core:"+spec[0],spec[1]):
				return null
		s.players.host.e = 100.
		return sim
	if id=="coast":
		s.post.index = 1
		s.watch.won = 1
		return sim
	if id=="kitchen":
		sim.act("host","life.open",Vector2.ZERO,s.houses[0].id)
		for i in 6000:
			sim.tick(.1)
			if sim.village.guests(s)==s.folk.size() and s.life.renown>0:
				break
		s.hour = .18
		return sim
	if id=="mail":
		s.built = 3
		s.shards = 3
		s.post.index = number
		sim.tick(.1)
		unlock(sim,"core:bank")
		sim.spawn("fruit",s.post.p)
		return sim
	if id in ["council","festival"]:
		s.built = 3
		s.post.index = 3
		s.watch.won = 3
		s.shards = 3
		for i in 12:
			credit(sim)
		if id=="festival":
			for path in book.council.data.paths:
				for level in path.levels:
					if sim.act("host","council."+level.id,Vector2.ZERO)!="":
						return null
		sim.belief.review("host")
		return sim
	if not build(sim,sim.watch.TOWER,Vector2(0,10)):
		return null
	s.hour = .15
	if id in ["shaft","ring"]:
		s.wood = 180.
		if not seventh(sim,id=="ring"):
			return null
		if id=="ring":
			for i in 1800:
				sim.tick(.1)
				if s.seat.phase=="ready":
					break
			if s.seat.phase!="ready":
				return null
			s.post.index = 3
			s.post.mode = "delivered"
		if not build(sim,"core:yard",Vector2(4,-3)):
			return null
		sim.spawn("wood",Vector2.ZERO)
		var x = sim.bundle()
		if not x or sim.act("host","core:hand",x.p,x.id)!="" or sim.act("host","core:hand",s.houses.back().p,x.id)!="":
			return null
		for worker in s.folk:
			if worker.state not in sim.village.DUTY:
				worker.energy = 99.
				worker.hunger = 12.
				worker.carry = false
				sim.react(worker,"idle",0.)
		return sim
	if id=="roster":
		return roster(sim)
	if id=="farm":
		s.watch.won = 1
		s.shards = 3
		s.post.index = 1
		sim.belief.review("host")
		if not build(sim,"core:trough",Vector2(4,-3)):
			return null
		sim.act("host","life.open",Vector2.ZERO,s.houses[0].id)
		for i in 2000:
			sim.tick(.1)
			if s.life.meals:
				break
		sim.spawn("fruit",Vector2(3,0))
		return sim
	if id=="cargo":
		for i in 2:
			credit(sim)
		for lid in ["guild","prayer","oil"]:
			sim.act("host","council."+lid,Vector2.ZERO)
		s.post.index = 1
		m.links.host.last = -100.
		sim.belief.notice(m,"host","r","gift")
		sim.act("host","core:patron",m.p,0)
		m.p = Vector2(-3,1)
		sim.act("host","core:plant",m.p)
		sim.orchard.tend(sim,m)
		sim.act("host","core:graft",m.p,0)
		s.time += sim.cfg.ripen
		sim.orchard.tick(sim)
		sim.act("host","core:paved",Vector2.ZERO,-1,{points=PackedVector2Array([Vector2(-4,-1),Vector2(-2,3),Vector2(0,8)])})
		return sim
	if id in ["fire","freight","full","shortage","blocked"]:
		if not seventh(sim,true):
			return null
		for i in 1200:
			sim.tick(.1)
			if s.seat.phase=="ready":
				break
		if id!="fire":
			return delivery(sim,id)
		if sim.act("host","seat.toggle",Vector2.ZERO)!="" or sim.act("host","watch.start",Vector2.ZERO)!="":
			return null
		s.watch.fuel = 8.
		if sim.watch.pilot(sim,"host",sim.watch.next_target(s.watch))!="":
			return null
		return sim
	if id in ["seat","dinner"]:
		return seventh(sim,id=="dinner")
	var chapter = book.voyages[number]
	s.watch.won = number
	s.built = maxi(s.built,int(chapter.built))
	s.shards = int(chapter.shards)
	s.post.index = int(chapter.post)
	sim.belief.review("host")
	if sim.act("host","watch.start",Vector2.ZERO)!="":
		return null
	if id=="dark":
		s.watch.fuel = 1.
		sim.watch.pilot(sim,"host",sim.watch.next_target(s.watch))
	return sim

# A late campaign fixture. Build real workplaces and beds, then stage the
# completed journeys and past suppers. The last arrival still uses island time.
func roster(sim):
	var s = sim.s
	s.wood = 500.
	if not seventh(sim,true):
		return null
	for i in 1500:
		sim.tick(.1)
		if s.seat.phase=="ready":
			break
	if s.seat.phase!="ready":
		return null
	s.watch.won = 5
	s.post.index = 3
	sim.settlers.voyage(sim)
	for p in [Vector2(4,-3),Vector2(-4,3),Vector2(4,3),Vector2(0,-5),Vector2(0,5)]:
		if not build(sim,"core:hut",p):
			return null
	for plan in ["core:trough","core:coop"]:
		var placed := false
		for i in 48:
			var spot := Vector2.RIGHT.rotated(i*TAU/48.)*7.5
			if sim.foundation(spot) and build(sim,plan,spot):
				placed = true
				break
		if not placed:
			return null
	sim.act("host","town.job",Vector2.ZERO,1,{house=s.houses[-2].id})
	sim.act("host","town.job",Vector2.ZERO,2,{house=s.houses[-1].id})
	for delay in [110,360]:
		sim.spawn("fruit",Vector2(2,1))
		if sim.act("host","town.feed",Vector2.ZERO,s.houses[-2].id)!="":
			return null
		for i in delay:
			sim.tick(.1)
	for i in range(s.life.meals,24):
		s.life.people[i%6].ate += 1
		s.life.people[(i+1)%6].cooked += 1
		s.life.meals += 1
	while s.folk.size()<sim.book.names.size()-1:
		if sim.settlers.goal(sim)!="town.coming":
			return null
		s.town.next = s.time
		sim.settlers.invite(sim)
	s.town.next = s.time+5.
	s.hour = .16
	return sim

func delivery(sim,id:String):
	var s = sim.s
	s.wood = 50.
	var site = Vector2(4,3)
	if not build(sim,"core:yard",site):
		return null
	var mill = s.houses.filter(func(x):return x.plan=="core:mill").front()
	for cmd in ["craft.improve","craft.reserve"]:
		if sim.act("host",cmd,mill.p,mill.id)!="":
			return null
	match id:
		"shortage":
			s.wood = 0.
		"blocked":
			var land = sim.land
			for z in land.N+1:
				for x in land.N+1:
					var d = (Vector2(x,z)*land.STEP-land.OFFSET).distance_to(site)
					if d>=3. and d<4.2:
						land.heights[z*(land.N+1)+x] = -2.
			land.refresh()
			sim.adapt("host",false)
			sim.craft.tick(sim)
		"full":
			for i in 2000:
				sim.tick(.1)
				if s.freight.phase=="full":
					break
	return sim

func seventh(sim,dinner:bool):
	var s = sim.s
	s.shards = 3
	s.post.index = 1
	s.watch.won = 1
	sim.admin("host","b",50)
	for i in sim.coast.SITES.size():
		if sim.act("host","coast.claim",Vector2.ZERO,i)!="":
			return null
		if not build(sim,sim.coast.PLANS[i],sim.coast.SITES[i]):
			return null
	var hut = s.houses.front()
	sim.act("host","life.open",hut.p,hut.id)
	for i in 6000:
		sim.tick(.1)
		if sim.village.guests(s)>=sim.book.founders and hut.kitchen.job.is_empty():
			break
	if not dinner:
		return sim
	if sim.act("host","seat.send",Vector2.ZERO)!="":
		return null
	s.watch.won += 1
	sim.hearth.welcome(sim,sim.watch.tower(sim).p)
	var chef = s.folk[0]
	chef.energy = 95.
	chef.hunger = 10.
	chef.p = sim.land.safe(Vector2(-3,0))
	sim.react(chef,"idle",0.)
	sim.spawn("fruit",chef.p)
	sim.act("host","core:invite",Vector2.ZERO,s.folk.back().id,{chef=0})
	hut.kitchen.due = s.time+6.
	return sim

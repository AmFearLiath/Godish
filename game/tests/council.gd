extends SceneTree

const Sim = preload("res://sim.gd")
const Archive = preload("res://archive.gd")
var book = preload("res://catalog.gd").new()
var sim = Sim.new()
var failures := 0

func check(ok,label:String):
	if ok:
		print("PASS ",label)
	else:
		failures += 1
		printerr("FAIL ",label)

func act(key:String,actor:="host"):
	return sim.act(actor,"council."+key,Vector2.ZERO)

func give(x,p):
	var id = x.id
	return sim.act("host","core:hand",x.p,id)=="" and sim.act("host","core:hand",p,id)==""

func _initialize():
	var lib = preload("res://assets/kiln.glb").instantiate()
	var assets = {}
	for m in lib.get_children():
		assets[str(m.name)] = m.mesh
	lib.free()
	check(book.start(assets),"council data")
	sim.new_world(book,73)
	var legacy = Archive.snapshot(sim)
	legacy.state.schema = 2
	legacy.state.erase("orchard")
	legacy.state.erase("council")
	var migrated = Archive.restore(legacy,book)
	check(migrated and migrated.s.schema==11 and migrated.s.council.marks==0,"format two migration")
	var real = "res://../.run/pre-council.world"
	if FileAccess.file_exists(real):
		var old = Archive.read(real,book)
		check(old and old.s.built==1 and old.s.schema==11,"real v2 save")
	for i in 36000:
		sim.tick(.1)
	check(sim.s.council.marks==0,"idle hour earns nothing")
	for seed_value in [1,73,9103,9999999]:
		opening(seed_value)
	tasks()
	for n in [2,3]:
		campaign(n)
	effects()
	print("RESULT ",failures)
	quit(failures)

func opening(seed_value):
	sim.new_world(book,seed_value)
	var c = sim.s.council
	sim.belief.join("guest")
	check(act("guild")=="c.insufficient" and act("next")=="c.two","no advances without proof")
	check(give(sim.item(1),Vector2.ZERO),"gift")
	for i in 50:
		sim.tick(.1)
		if c.marks>0:
			break
	check(c.marks==1 and act("guild","guest")=="denied","early reward and host decision")
	check(act("guild")=="" and c.marks==0 and act("guild")=="c.active","buy once")
	for x in sim.s.items.duplicate():
		if x.kind=="wood":
			give(x,Vector2.ZERO)
	check(c.marks==1,"one seal despite extra timber")
	check(sim.act("host","core:hut",Vector2(-4,-3))=="","real house")
	for i in 600:
		sim.tick(.1)
		if c.marks==2:
			break
	print("OPENING seed=",seed_value," all three simulated seconds=",snappedf(sim.s.time,.1))
	check(c.marks==2 and sim.s.built==1,"construction credit")
	var loaded = Archive.restore(Archive.snapshot(sim),book)
	check(loaded and loaded.s.council==c,"ledger restored")
	check(act("next")=="" and act("next")=="c.two" and c.round==1,"no duplicate advance")
	check(give(sim.s.items.filter(func(x):return x.kind=="relic")[0],Vector2.ZERO) and c.marks==3,"sun eye in second round")

func tasks():
	sim.new_world(book,73)
	var c = sim.s.council
	c.round = 2
	var p = sim.s.players.host
	sim.admin("host","r",50)
	sim.admin("host","b",50)
	p.e = 50
	for point in [Vector2.ZERO,Vector2(1,0),Vector2(-6,0)]:
		sim.act("host","core:feast",point)
		sim.tick(.5)
	check(c.marks==1 and c.progress.ritual.size()==2,"miracle spacing")
	c.round = 4
	c.progress.clear()
	c.marks = 0
	for i in 12:
		sim.event("poke",Vector2.ZERO,"host",0)
		sim.event("done",Vector2.ZERO,"host","core:hut")
	check(c.marks==0 and c.progress.witness.size()==1 and c.progress.construction.size()==1,"unique people and plans")
	c.round = 3
	c.progress.clear()
	sim.s.watch.sparks = 1
	sim.event("watch.arrive",Vector2.ZERO)
	check(c.marks==0,"lightning disqualifies quiet voyage")
	sim.s.watch.sparks = 0
	sim.event("watch.arrive",Vector2.ZERO)
	check(c.marks==1,"quiet voyage")
	c.round = 5
	c.progress.clear()
	sim.s.watch.logs = 1
	sim.event("watch.arrive",Vector2.ZERO)
	check(c.marks==1,"timber disqualifies dry voyage")

# Supply the exact number of distinct proofs. This measures reward economy,
# independently of player speed or the time needed to reach story milestones.
func complete(limit:int):
	var c = sim.s.council
	var tasks = book.council.requests(c)
	for key in tasks:
		if book.council.completed(c)>=limit:
			break
		for i in int(tasks[key]):
			var proof = i
			if key=="ritual":
				proof = Vector2(i*6,0)
			if key=="construction":
				proof = ["core:hut","core:mill"][i]
			book.council.record(sim,key,proof)

func campaign(limit:int):
	sim.new_world(book,73)
	var c = sim.s.council
	var path = book.council.data.paths
	complete(limit)
	check(act("table")=="c.previous" and act("oil")=="c.need","prerequisite gates")
	sim.s.built = 3
	sim.s.shards = 3
	sim.s.watch.won = 3
	sim.s.post.index = 3
	for n in 40:
		complete(limit)
		for j in 3:
			for i in 3:
				var id = path[i].levels[j].id
				if id not in c.owned and act(id)=="":
					print("PACE ",limit," requests ",id," round=",c.round+1)
		if not Archive.valid(Archive.snapshot(sim),book):
			check(false,"campaign save")
			return
		if c.owned.size()==9:
			break
		if act("next")!="":
			break
	check(c.owned.size()==9 and c.round+1==30/limit and c.marks==0,"all traditions in "+str(30/limit)+" rounds")
	check(act("guild")=="" and c.marks==0 and sim.tradition("village","guild") and not sim.tradition("village","table"),"one active per path and free switch")
	check(act("festival")=="locked","festival needs extra seals")
	for i in 2:
		act("next")
		complete(limit)
	check(act("festival")=="" and act("festival")=="locked" and Archive.valid(Archive.snapshot(sim),book),"festival timing and accounting")
	var forged = Archive.snapshot(sim)
	forged.state.council.marks += 1
	check(not Archive.valid(forged,book),"forged balance")
	forged = Archive.snapshot(sim)
	forged.state.council.active.sea = "guild"
	check(not Archive.valid(forged,book),"bad active tradition")

func effects():
	var c = sim.s.council
	var m = sim.s.folk[0]
	sim.react(m,"sleep",2.)
	m.energy = 20.
	act("hearth")
	sim.mind.step(m,1.)
	check(m.energy>38.,"sleep bonus")
	act("table")
	sim.s.houses.append({id=456,p=Vector2(5,-3),plan="core:mill",progress=1.,clock=22.,actor="host"})
	m.hunger = 100.
	sim.tick(.1)
	check(m.hunger<77.,"mill meal")
	var spell = book.actions["core:feast"]
	act("circle")
	check(sim.effective(spell).radius==3.75 and spell.radius==3.,"radius isolated")
	act("echo")
	sim.admin("host","r",50)
	sim.admin("host","b",50)
	sim.s.players.host.e = 40.
	for j in 3:
		sim.tick(.4)
		sim.act("host","core:feast",Vector2.ZERO)
	check(sim.s.players.host.e==25. and c.echo.host==0,"third spell refund")
	sim.s.houses.append({id=457,p=Vector2(0,10),plan="watch:beacon",progress=1.,clock=0.,actor="host"})
	sim.belief.review("host")
	for level in ["oil","pilot","mercy"]:
		act(level)
		var w = sim.s.watch
		var goal = sim.act("host","watch.start",Vector2.ZERO)
		check(goal=="" and sim.tradition("sea",level) and act("sea")=="invalid","launch "+level)
		if goal!="":
			return
		check(act("pilot") in ["c.docked","c.active"],"sea locked outside port")
		sim.act("host","watch:guide",w.rafts[0])
		var fuel = w.fuel
		sim.watch.tick(sim,1.)
		check(is_equal_approx(fuel-w.fuel,.82 if level=="oil" else 1.),"fuel rate")
		if level=="pilot":
			sim.s.wood = 100
			for i in 2000:
				if w.mode=="home":
					break
				if w.fuel<=0:
					sim.act("host","watch.logs",Vector2.ZERO)
				sim.watch.tick(sim,.1)
			check(w.mode=="home" and w.rescued==3,"pilot rescue and return without redirect")
		elif level=="mercy":
			sim.s.players.host.e = 10.
			w.rescued = 3
			w.rafts.clear()
			sim.watch.arrive(sim)
			check(sim.s.players.host.e==28.,"quiet return essence")
		else:
			sim.act("host","watch.abort",Vector2.ZERO)
	festivals()

func festivals():
	var c = sim.s.council
	for key in ["harvest","tide"]:
		sim.s.time = c.until
		for i in 2:
			act("next")
			complete(3)
		check(act(key)=="" and sim.celebrating(key) and act("festival")=="locked","one festival "+key)
		var hut = book.actions["core:hut"]
		if key=="harvest":
			var total = sim.s.wood
			check(sim.act("host","core:hut",Vector2(-4,-3))=="" and sim.s.wood==total-3 and hut.cost==4,"harvest actual build cost")
		else:
			check(sim.effective(hut).cost==4 and not sim.celebrating("harvest"),"festival expires")
			var w = sim.s.watch
			sim.act("host","watch.start",Vector2.ZERO)
			w.wind = 1.
			sim.act("host","watch:guide",w.rafts[0])
			for step in 10:
				sim.watch.tick(sim,.1)
			var before:Vector2 = w.ship
			sim.watch.tick(sim,.1)
			check(before!=w.ship and is_equal_approx(w.velocity,book.watch_rules.speed*1.25),"tide cancels storm slowdown")
	check(book.council.valid(sim.s,book),"festival ledger")

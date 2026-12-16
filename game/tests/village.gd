extends SceneTree
const Sim = preload("res://sim.gd")
const Archive = preload("res://archive.gd")
var book = preload("res://catalog.gd").new()
var failures := 0

func check(ok,label:String):
	if not ok:
		failures += 1
		printerr("FAIL ",label)
	else:
		print("PASS ",label)

func _initialize():
	var lib = preload("res://assets/kiln.glb").instantiate()
	var assets = {}
	for m in lib.get_children():
		assets[str(m.name)] = m.mesh
	lib.free()
	check(book.start(assets),"village rules")
	var sim = Sim.new()
	sim.new_world(book,73,6)
	var legacy = Archive.snapshot(sim)
	legacy.state.schema = 5
	legacy.state.erase("life")
	var old = Archive.restore(legacy,book)
	check(old and old.s.life.meals==0 and legacy.state.schema==5,"migrate schema 5")
	sim.s.wood = 50
	check(sim.act("host","core:hut",Vector2(-4,-3))=="","real house")
	var b = sim.s.houses.front()
	check(sim.act("host","life.open",Vector2.ZERO,b.id)=="invalid","no hearth on building site")
	for i in 400:
		sim.tick(.1)
	sim.belief.join("guest")
	sim.grant("build",true)
	check(sim.act("guest","life.open",b.p,b.id)=="denied","kitchen mandate host only")
	for m in sim.s.folk:
		m.links.host.b = 0.
	check(sim.act("host","life.open",b.p,b.id)=="locked","two acquaintances required")
	sim.s.folk[0].links.host.b = 9.
	sim.s.folk[1].links.host.b = 9.
	var wood = sim.s.wood
	check(sim.act("host","life.open",b.p,b.id)=="" and sim.s.wood==wood-4 and b.plan=="core:hut" and b.progress==1.,"optional retrofit preserves house")
	check(not sim.land.walk(b.p+Vector2(1.,1.5)) and sim.land.walk(sim.village.door(sim,b)),"counter collision and usable entrance")
	check(sim.act("host","life.open",b.p,b.id)=="locked" and sim.act("host","life.levy",b.p,b.id)=="locked","prevent duplicate expense or premature tithe")
	var one = sim.s.folk[0]
	var two = sim.s.folk[1]
	var three = sim.s.folk[2]
	var life = sim.village
	for lang in book.LANGS:
		book.language = lang
		var lines := {}
		for id in book.names.size():
			var line = life.tell(book,{a=(id+1)%book.names.size(),b=id,kind="share"})
			lines[line.replace(book.names[id],"").replace(book.names[(id+1)%book.names.size()],"")] = true
		check(lines.size()==book.names.size() and book.missing.is_empty(),"distinct diner voices "+lang)
	book.language = "de"
	life.shift(sim.s,2,0,9)
	one.p = Vector2.ZERO
	three.p = Vector2(.5,.4)
	three.state = "idle"
	two.p = Vector2(6,0)
	life.shift(sim.s,1,0,9)
	var fear = three.links.host.f
	var distant = two.links.host.f
	sim.belief.notice(one,"host","f","poke")
	check(three.links.host.f==fear+4 and two.links.host.f==distant,"local witness protects friend")
	var stored := false
	var early := false
	var peace := false
	for i in 6000:
		sim.tick(.1)
		if not stored and b.kitchen.job.get("packed",false):
			stored = true
			var copy = Archive.restore(Archive.snapshot(sim),book)
			check(copy and copy.s.life==sim.s.life and copy.s.houses==sim.s.houses,"save in the middle of delivery")
			var interrupted = Archive.restore(Archive.snapshot(sim),book)
			var cook = interrupted.s.folk[b.kitchen.job.chef]
			interrupted.react(cook,"flee",4.)
			interrupted.village.advance(interrupted,interrupted.s.houses[0])
			check(interrupted.s.houses[0].kitchen.job.is_empty() and interrupted.s.items.size()==sim.s.items.size()+1,"panic releases diner and drops ingredient")
			var flood = Archive.restore(Archive.snapshot(sim),book)
			var house = flood.s.houses.front()
			var old_land = flood.land.heights.duplicate()
			flood.land.sculpt(life.door(flood,house),5.,-6.,false,[])
			flood.adapt("host",false)
			life.advance(flood,house)
			check(house.kitchen.job.is_empty() and flood.s.items.size()==sim.s.items.size()+1 and flood.s.folk.all(func(m):return not m.state in life.DUTY),"flood releases both seats and ingredient")
			flood.land.heights = old_land
			flood.land.refresh()
			flood.adapt("host",false)
			for j in 900:
				flood.tick(.1)
			check(house.kitchen.meals>b.kitchen.meals and not flood.land.walk(house.p+Vector2(1.,1.5)),"route around restored counter after flood")
			for j in int(copy.cfg.max_objects):
				copy.spawn("wood",Vector2.ZERO)
			var amount = copy.s.items.size()
			check(amount==copy.cfg.max_objects-1,"packed fruit reserves a slot even at object cap")
			check(copy.recycle("host",b.p)=="" and copy.s.items.size()==amount+1 and copy.s.folk.all(func(m):return not m.state in life.DUTY),"return unused fruit on demolition")
		if not early and life.learned(sim.s,"levy"):
			early = true
			print("TRIBUTE ",sim.s.time)
			check(sim.act("host","life.levy",b.p,b.id)=="","unlock tithe")
		if life.learned(sim.s,"peace") and not peace:
			peace = true
			print("PEACE ",sim.s.time)
			check(sim.act("host","life.peace",b.p,b.id)=="","unlock peace")
	print("SUPPERS ",sim.s.life.meals," GUESTS ",life.guests(sim.s)," STATUS ",b.kitchen.status)
	check(stored and early and peace and b.kitchen.meals>=6 and life.guests(sim.s)==6,"autonomous table and progression")
	check(sim.s.life.news.size()<=18 and Archive.valid(Archive.snapshot(sim),book),"bounded history and valid save")
	check(sim.act("host","core:invite",two.p,1,{chef=1})=="life.pair","no self invitations")
	check(sim.act("host","core:invite",two.p,1,{chef=0})=="" and sim.s.life.invite.get("chef")==0,"invite two residents")
	check(Archive.restore(Archive.snapshot(sim),book).s.life.invite.get("guest")==1,"persist invitation")
	var party = Archive.restore(Archive.snapshot(sim),book)
	var hut = party.s.houses[0]
	life.cancel(party,hut)
	for m in party.s.folk:
		party.react(m,"idle",0.)
		m.hunger = 0.
		m.energy = 80.
		m.carry = false
		party.s.life.people[m.id].ties.clear()
	party.spawn("fruit",life.door(party,hut))
	life.plan(party,hut)
	check(hut.kitchen.job.get("chef")==0 and hut.kitchen.job.get("guest")==1,"priority for nominated pair")
	for j in 420:
		party.tick(.1)
		if party.s.life.invite.is_empty():
			break
	check(party.s.life.invite.is_empty() and hut.kitchen.meals>b.kitchen.meals,"invitation consumed upon serving")
	life.plan(party,hut)
	check(hut.kitchen.job.is_empty(),"no peace feast for full friends")
	var corrupt = Archive.snapshot(sim)
	corrupt.state.life.people[0].ties[100] = 4
	check(not Archive.valid(corrupt,book),"unknown neighbour refused")
	for mode in ["offer","levy","peace"]:
		sim.s.players.host.e = 0.
		var old_tie = life.tie(sim.s,1,0)
		b.kitchen.job = {mode=mode,kind="fruit"}
		life.serve(sim,b,one,two)
		check(sim.s.players.host.e=={"offer":6.,"levy":11.,"peace":0.}[mode],"offering "+mode)
		if mode=="levy":
			check(life.tie(sim.s,1,0)<old_tie,"resentment against cook")
		if mode=="peace":
			check(life.tie(sim.s,1,0)>old_tie,"reconcile")
	for seed_value in [1,73,9103,9999999]:
		soak(seed_value)
	print("RESULT ",failures)
	quit(failures)

func soak(seed_value:int):
	var sim = Sim.new()
	sim.new_world(book,seed_value,6)
	sim.s.wood = 80
	for p in [Vector2(-4,-3),Vector2(4,3)]:
		sim.act("host","core:hut",p)
		for i in 400:
			sim.tick(.1)
	for m in sim.s.folk:
		m.links.host.b = 9.
	sim.belief.review("host")
	for home in sim.s.houses:
		sim.act("host","life.open",home.p,home.id)
	var count := 0
	var blocked := 0
	var failures_in_hour := 0
	var unlocked := -1.
	for tick in 36000:
		sim.tick(.1)
		if tick%600==0:
			count += 1
			var copy = Archive.restore(Archive.snapshot(sim),book)
			if not copy or not sim.s.folk.all(func(m):return sim.land.walk(m.p)):
				failures_in_hour += 1
			if tick==1800:
				for home in sim.s.houses:
					sim.act("host","life.levy",home.p,home.id)
			if tick==3600:
				for home in sim.s.houses:
					sim.act("host","life.peace",home.p,home.id)
		if unlocked<0 and "core:invite" in sim.s.players.host.known:
			unlocked = sim.s.time
		if tick%50==0:
			for home in sim.s.houses:
				if home.kitchen.status=="path":
					blocked += 1
	print("TABLE ",seed_value," meals=",sim.s.life.meals," bell=",snappedf(unlocked,.1)," saves=",count," blocked=",blocked)
	check(sim.s.houses.size()==2 and unlocked>0 and failures_in_hour==0 and sim.s.life.meals>30,"hour with two kitchens "+str(seed_value))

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
	check(book.start(assets),"workshop catalog")
	var lab = preload("res://workshop.gd").new()
	coverage(lab)
	var scenarios = lab.cases(book)
	for key in scenarios:
		var sim = lab.prepare(book,key)
		check(sim and sim.s.test and Archive.valid(Archive.snapshot(sim),book),"scenario "+key)
		if sim and key=="fire":
			for i in 45:
				sim.tick(.1)
			check(sim.s.seat.used and sim.s.watch.logs==1,"fire watch demo under sail")
		if sim and key=="cargo":
			check(sim.s.supplies.size()==1 and sim.s.roads.size()==1,"working supply route")
		if sim and key=="seat":
			check(sim.hearth.goal(sim)=="seat.ask","letter and kitchen ready")
			story(sim)
		if sim and key=="dinner":
			check(sim.s.folk.size()==7 and sim.s.life.invite.get("guest")==6,"reserved dinner")
			dinner(sim,"levy")
			dinner(lab.prepare(book,key),"share")
	check(book.missing.is_empty(),"no missing keys")
	print("RESULT ",failures)
	quit(failures)

func coverage(lab):
	var sim = Sim.new()
	sim.new_world(book,73)
	var legacy = Archive.snapshot(sim)
	legacy.state.schema = 7
	legacy.state.erase("seat")
	var restored = Archive.restore(legacy,book)
	check(restored and restored.s.seat.phase=="free" and restored.s.folk.size()==6 and legacy.state.schema==7,"format 7 without changing source")
	check(not lab.unlock(sim,"*") and not lab.change(sim,0,"poke",0),"guard live worlds")
	sim.s.test = true
	check(not lab.change(sim,0,"b",NAN) and not lab.change(sim,6,"r",1) and not lab.unlock(sim,"unknown"),"guard invalid commands")
	for id in book.actions:
		check(lab.TOOLS.has(book.actions[id].type) and lab.unlock(sim,id) and id in sim.s.players.host.known,"admin access "+id)
		var world = lab.trial(book,id)
		check(world and world.s.test and id in world.s.players.host.known and Archive.valid(Archive.snapshot(world),book),"playable tool scene "+id)
	var routes := {}
	for key in lab.ROUTES:
		check(book.translated("lab.desc."+key),"scenario guide "+key)
		for event in lab.ROUTES[key]:
			routes[event] = key
	for key in lab.REACTIONS:
		check(key in routes and book.translated(key) and lab.change(sim,1,key,0) and sim.s.folk[1].links.host.memory==key,"response "+key)
	for field in lab.FIELDS:
		check(lab.change(sim,2,field,42) and sim.s.folk[2].get(field,sim.s.folk[2].links.host.get(field))==42,"resident field "+field)
	for kind in ["wood","fruit","plum","relic"]:
		check(lab.change(sim,0,kind,0) and sim.s.items.back().kind==kind,"place item "+kind)
	lab.credit(sim)
	check(Archive.valid(Archive.snapshot(sim),book),"test credit preserves accounts")
	# Static event names, including both branches of a conditional.
	# Dynamic names are enumerated by the producers below.
	var missing := []
	var pattern := RegEx.create_from_string('(?:\\bnotice\\([^\\n]*?,\\s*"[fr]",\\s*|\\bevent\\()"([\\w.]+)"')
	var other := RegEx.create_from_string('\\bevent\\("[\\w.]+" if .+? else "([\\w.]+)"')
	for file in DirAccess.get_files_at("res://"):
		if not file.ends_with(".gd"):
			continue
		var code = FileAccess.get_file_as_string("res://"+file)
		for regex in [pattern,other]:
			for hit in regex.search_all(code):
				var id = hit.get_string(1)
				if id!="orch." and not routes.has(id):
					missing.append(file+" "+id)
	for event in sim.hearth.ORDERS+["watch.logs","watch.spark","orch.fruit","orch.wood","orch.plum"]:
		if not routes.has(event):
			missing.append(event)
	check(missing.is_empty(),"workshop event routes "+str(routes.size())+" missing "+str(missing))

func story(sim):
	var s = sim.s
	sim.belief.join("guest")
	var p = Vector2.ZERO
	check(sim.act("guest","seat.send",p)=="denied","guest cannot reserve")
	s.post.index = 0
	check(sim.act("host","seat.send",p)=="locked","requires snail mail")
	s.post.index = 1
	check(sim.act("host","seat.send",p)=="" and sim.act("host","seat.send",p)=="locked","single reservation")
	check(sim.act("host","watch.start",p)=="" and sim.act("host","watch.abort",p)=="" and s.seat.phase=="sent","aborting keeps reservation")
	sim = Archive.restore(Archive.snapshot(sim),book)
	s = sim.s
	check(sim.act("host","watch.start",p)=="","rescue departs")
	var w = s.watch
	for i in 2000:
		if w.mode!="active":
			break
		if w.course.is_empty() and sim.watch.pilot(sim,"host",sim.watch.next_target(w))!="":
			break
		if w.fuel<=0:
			sim.act("host","watch.logs",p)
		sim.tick(.1)
	check(w.mode=="home" and s.seat.phase=="guest" and s.folk.size()==7 and s.folk.back().links.has("guest"),"real voyage recruits Yrsa with visitor bonds")
	sim.hearth.welcome(sim,p)
	check(s.folk.size()==7 and Archive.restore(Archive.snapshot(sim),book)!=null,"arrival is permanent and unique")
	var invalid = Archive.snapshot(sim)
	invalid.state.seat.phase = "free"
	check(not Archive.valid(invalid,book),"reject unaccounted villager")
	check(sim.act("host","seat.toggle",p)=="locked","fire watch needs dinner")
	for i in 6000:
		sim.tick(.1)
		if s.seat.phase=="ready":
			break
	check(s.seat.phase=="ready" and s.life.people[6].ate>0,"newcomer finds dinner unassisted")
	if s.seat.phase!="ready":
		return
	check(sim.act("guest","seat.toggle",p)=="denied" and sim.act("host","seat.toggle",p)=="","only host enables fire watch")
	check(sim.act("host","watch.start",p)=="" and sim.watch.pilot(sim,"host",sim.watch.next_target(w))=="","sail with Yrsa")
	w.fuel = 1.
	s.wood = 0
	sim.tick(.1)
	check(not s.seat.used and w.logs==0,"no timber debt")
	s.wood = 10
	sim.tick(.1)
	check(s.wood==7 and w.logs==1 and s.seat.used,"automatic fuel costs real timber")
	sim = Archive.restore(Archive.snapshot(sim),book)
	sim.s.watch.fuel = 1.
	sim.tick(.1)
	check(sim.s.watch.logs==1 and sim.s.seat.used,"reload cannot grant a second refill")
	sim.act("host","watch.abort",p)
	check(sim.act("host","watch.start",p)=="" and not sim.s.seat.used,"new voyage resets duty")
	check(sim.act("host","seat.toggle",p)=="" and not sim.s.seat.enabled,"disable fire watch")

func dinner(sim,rule:String):
	var hut = sim.s.houses.front()
	sim.act("host","life."+rule,hut.p,hut.id)
	for i in 1200:
		sim.tick(.1)
		if sim.s.life.people[6].ate>0:
			break
	var refused := rule=="levy"
	check(sim.s.life.people[6].ate>0 and sim.s.seat.phase==("guest" if refused else "ready"),"actual seventh supper "+rule)
	check(sim.s.events.any(func(e):return e.kind==("seat.refuse" if refused else "seat.learn")),"supper outcome "+rule)
	check(Archive.valid(Archive.snapshot(sim),book),"save after dinner "+rule)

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
		if sim and key=="wild":
			landscape(sim)
		if sim and key=="hamlet":
			craftsmanship(sim,lab)
		if sim and key=="freight":
			logistics(sim)
		if sim and key=="blocked":
			check(sim.s.freight.phase=="path","disconnected yard waits")
		if sim and key=="shortage":
			sim.craft.tick(sim)
			check(sim.s.freight.phase=="pending","shortage leaves timber untouched")
		if sim and key=="full":
			check(sim.s.freight.phase=="full","stocked yard")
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

func landscape(sim):
	var w = sim.s.wild
	var legacy = Archive.snapshot(sim)
	legacy.state.schema = 9
	legacy.state.erase("wild")
	var old = Archive.restore(legacy,book)
	check(old and old.s.wild.changes.is_empty() and legacy.state.schema==9,"old island keeps seeded stands")
	var trees = sim.wild.objects(sim)
	var id = trees.keys().filter(func(n):return trees[n][0].begins_with("tree") and sim.wild.visible(sim,trees[n])).front()
	var stone = trees.keys().filter(func(n):return trees[n][0]=="stone" and sim.wild.visible(sim,trees[n])).front()
	var free := Vector2(4,1)
	var before = sim.s.items.size()
	check(sim.act("host","core:liftwild",Vector2.ZERO,id)=="wild.site" and w.revision==0,"protect village square")
	check(sim.act("host","core:liftwild",free,id)=="" and sim.wild.get_object(sim,id)[1]==free,"transplant seeded pine")
	check(sim.act("host","core:harvest",free,id)=="" and sim.s.items.size()==before+1 and sim.s.items.back().kind=="wood","harvest timber")
	check(sim.act("host","core:harvest",free,id)=="wild.target","felled pine cannot be harvested again")
	check(sim.act("host","core:erasewild",trees[stone][1],stone)=="" and w.stone==0,"erase natural boulder without stock")
	var first = w.next
	check(sim.act("host","core:rocks",free,-1,{radius=3.5})=="" and w.next-first>=3,"paint area")
	check(sim.act("host","core:harvest",free,first)=="wild.young","wait for growth")
	for i in 25:
		sim.tick(.1)
	for n in range(first,first+3):
		check(sim.act("host","core:harvest",free,n)=="","crush stone "+str(n))
	check(w.stone==3 and sim.act("host","core:forest",free,-1,{radius=9.})=="invalid","stone yield and brush bounds")
	var snap = Archive.snapshot(sim)
	var restored = Archive.restore(snap,book)
	check(restored and restored.s.wild.stone==3 and restored.wild.get_object(restored,id).is_empty() and restored.wild.get_object(restored,stone).is_empty(),"preserve edits on reload")
	snap.state.wild.changes[id] = ["unknown",free,1.,1.,0.]
	check(not Archive.valid(snap,book),"invalid scenery rejected")
	check(sim.act("host","core:hut",Vector2(4,-3),-1,{turn=16})=="invalid","reject invalid rotation")

func craftsmanship(sim,lab):
	var s = sim.s
	var m = s.folk[0]
	var school = s.houses.back()
	var cost = s.wood
	s.wild.stone = 3
	var hut = s.houses.front()
	check(sim.act("host","craft.improve",hut.p,hut.id,{stone=true})=="" and s.wild.stone==0 and s.wood==cost,"stone instead of wood")
	check(sim.act("host","craft.move",Vector2.ZERO,school.id)=="uneven" and s.wood==cost,"invalid destination free")
	check(sim.act("host","craft.improve",school.p,school.id)=="" and sim.act("host","craft.improve",school.p,school.id)=="locked" and s.wood==cost-6,"single upgrade")
	check(sim.act("host","craft.move",Vector2(0,4),school.id,{turn=4})=="" and school.turn==4 and school.improved and s.wood==cost-9,"move keeps upgrade and rotates")
	m.hunger = 65.
	check(sim.act("host","craft.gift",m.p,0)=="" and m.hunger==47. and sim.act("host","craft.heal",m.p,0)=="craft.cool","personal cooldown")
	s.folk[1].energy = 12.
	check(sim.act("host","craft.heal",m.p,1)=="" and s.folk[1].energy==62.,"herbalist restores energy")
	check(sim.act("host","craft.teach",m.p,2)=="" and sim.act("host","craft.teach",m.p,2)=="craft.learned" and s.players.host.e==75.,"tuition paid once")
	var loaded = Archive.restore(Archive.snapshot(sim),book)
	check(loaded and loaded.s.folk[2].builder and loaded.s.houses.back().improved and loaded.s.houses.back().turn==4,"restore rotated school and builder")
	var fresh = lab.prepare(book,"blank")
	check(fresh.act("host","craft.teach",m.p,0)=="craft.class" and fresh.act("host","craft.heal",m.p,0)=="craft.clinic" and fresh.act("host","craft.gift",m.p,0)=="craft.first","early interactions gated")
	fresh.belief.join("guest")
	check(fresh.act("guest","craft.poke",m.p,0)=="denied","village management is local")
	var old = Archive.snapshot(fresh)
	old.state.schema = 8
	old.state.erase("freight")
	var upgraded = Archive.restore(old,book)
	check(upgraded and upgraded.s.freight.phase=="off" and old.state.schema==8,"legacy village migrates without edits")
	for group in [["yard","herbs","school"],["garden","forge","baths"]]:
		for i in 3:
			var id = "core:"+group[i]
			var known = fresh.s.players.host.known
			var locked = not known.has(id)
			if group[0]=="yard":
				fresh.s.built += 1
			else:
				fresh.s.coast.opened += 1
			fresh.belief.review("host")
			check(locked and fresh.s.players.host.known.has(id),"progressive plan "+id)

func logistics(sim):
	for i in 2000:
		sim.tick(.1)
		if sim.s.freight.phase=="carry":
			break
	check(sim.s.freight.phase=="carry","porter leaves mill")
	var loaded = Archive.restore(Archive.snapshot(sim),book)
	var f = sim.s.freight
	var original = sim.s.wood
	check(sim.act("host","craft.reserve",Vector2.ZERO,f.mill)=="" and sim.s.wood==original+3 and sim.s.freight.phase=="off","cancel returns in-flight load")
	check(loaded and loaded.s.freight.phase=="carry","save in transit")
	if not loaded:
		return
	for i in 2000:
		loaded.tick(.1)
		if loaded.s.freight.phase=="full":
			break
	check(loaded.s.freight.phase=="full","restored delivery arrives")
	var s = loaded.s
	check(loaded.act("host","seat.toggle",Vector2.ZERO)=="" and loaded.act("host","watch.start",Vector2.ZERO)=="","fire watch enabled")
	s.watch.fuel = loaded.watch.rules.burn*.2
	s.wood = 0.
	loaded.watch.pilot(loaded,"host",loaded.watch.next_target(s.watch))
	loaded.hearth.tend(loaded)
	check(s.watch.logs==1 and s.seat.used and s.wood==0 and s.freight.phase=="pending","Yrsa uses reserve without charging twice")
	var broken = Archive.snapshot(loaded)
	broken.state.freight.carrier = 999
	check(not Archive.valid(broken,book),"reject invalid porter")

func coverage(lab):
	var sim = Sim.new()
	sim.new_world(book,73,6)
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
	for event in sim.hearth.ORDERS+["watch.logs","watch.spark","orch.fruit","orch.wood","orch.plum","craft.gift","craft.teach","craft.heal","craft.improve","craft.move","craft.reserve","wild.stone","wild.wood","wild.erase"]:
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

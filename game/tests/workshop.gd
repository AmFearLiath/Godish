extends SceneTree
const Guide = preload("res://interface/guidance.gd")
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
	growth(lab)
	surfaces(lab)
	hills(lab)
	flock(lab)
	var scenarios = lab.cases(book)
	for key in scenarios:
		var sim = lab.prepare(book,key)
		check(sim and sim.s.test and Archive.valid(Archive.snapshot(sim),book),"scenario "+key)
		if sim and key=="gift":
			var witness = sim.s.folk[0]
			witness.links.host.last = -100.
			check(sim.toll.chapter(sim.s)==0 and sim.act("host","craft.poke",Vector2.ZERO,0)=="" and sim.s.toll.deed=="fear","first poke makes a fearful witness")
			sim.toll.remember(sim,sim.s.folk[1],"gift")
			var saved = Archive.restore(Archive.snapshot(sim),book)
			check(saved and saved.s.toll.witness==0 and saved.s.toll.deed=="fear","later gifts never overwrite the first witness")
		if sim and key=="monument":
			monuments(sim)
		if sim and key=="brack":
			teaching(sim)
		if sim and key in ["guard","drive"]:
			mine_lesson(sim,key)
		if sim and key=="shaft":
			mine(sim,lab)
		if sim and key=="ring":
			finale(sim)
		if sim and key=="firstlight":
			firstlight(sim,lab)
		if sim and key=="roster":
			for i in book.names.size():
				check(book.translated("cargo.reply"+str(i)),"provision dialogue "+book.names[i])
			check(sim.s.folk.size()==17 and sim.settlers.capacity(sim)==18,"late village with one free bed")
			for i in 400:
				sim.tick(.1)
			check(sim.s.folk.size()==18 and sim.settlers.goal(sim)=="town.full" and Archive.restore(Archive.snapshot(sim),book)!=null,"all eighteen residents survive a save")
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

func mine(sim,lab):
	var s = sim.s
	var rules = sim.toll
	var crew:int = rules.suggest(sim)
	check(crew>=0 and rules.unlocked(s) and rules.chapter(s)==4,"yard delivery opens the mine before the verdict")
	if crew<0:
		return
	var m = s.folk[crew]
	var p := Vector2.ZERO
	var options = {crew=crew}
	var start = s.wild.stone
	var cost = rules.effort(m)
	check(sim.act("guest","toll.dig",p,13,options)=="invalid","unknown visitor cannot mine")
	sim.belief.join("guest")
	check(sim.act("guest","toll.dig",p,13,options)=="denied","visitor cannot spend a shift")
	check(sim.act("host","toll.dig",p,11,options)=="locked" and sim.act("host","toll.dig",p,6,options)=="","frontier never wraps across rows")
	check(s.wild.stone==start+1 and rules.effort(m)<cost and sim.act("host","toll.dig",p,6,options)=="locked","practice and stone paid once")
	var wood = s.wood
	for i in [13,14,8,9]:
		check(sim.act("host","toll.dig",p,i,options)=="","excavate "+str(i))
	check(s.wood==wood+5 and s.toll.alarm==9 and sim.act("host","toll.dig",p,10,options)=="locked","cache and surprise stop further digging")
	var snapshot = Archive.snapshot(sim)
	var fallback = Archive.restore(snapshot.duplicate(true),book)
	check(fallback and fallback.act("host","toll.retreat",p)=="" and fallback.s.toll.alarm==-1 and fallback.s.folk[crew].nature.impression<0,"alarm survives reload and retreat leaves a memory")
	var before = s.wild.stone
	check(sim.act("host","toll.offer",p)=="" and s.wild.stone==before+2 and m.nature.impression>0 and sim.act("host","toll.offer",p)=="locked","light saves cargo once")
	for i in [10,11]:
		check(sim.act("host","toll.dig",p,i,{crew=rules.suggest(sim)})=="","advance to bell "+str(i))
	check(rules.bell(s) and Archive.restore(Archive.snapshot(sim),book)!=null,"bell survives a save")
	var invalid = Archive.snapshot(sim)
	invalid.state.toll.crew = -1
	check(not Archive.valid(invalid,book),"mine report must have a real crew member")
	snapshot.state.toll.opened.append(9)
	check(not Archive.valid(snapshot,book),"corrupt duplicate seam rejected")
	check(lab.change(sim,crew,"curious",99) and m.nature.genes[0]==99,"workshop edits inherited trait")
	var old = Archive.snapshot(sim)
	old.state.schema = 11
	old.state.erase("toll")
	for person in old.state.folk:
		person.erase("nature")
	var migrated = Archive.restore(old,book)
	check(migrated and migrated.s.toll.deed=="legacy" and old.state.schema==11 and not old.state.has("toll"),"old village gains profiles without touching the old save")

func finale(sim):
	var p := Vector2.ZERO
	var snapshot = Archive.snapshot(sim)
	check(sim.toll.chapter(sim.s)==6 and sim.s.toll.opened.size()==1,"third letter offers a peaceful alternative to mining")
	for ending in ["share","levy"]:
		var world = Archive.restore(snapshot.duplicate(true),book)
		var s = world.s
		var m = s.folk[0]
		m.energy = 30.
		var wood = s.wood
		check(world.act("host","toll."+ending,p)=="" and world.toll.chapter(s)==7,"verdict "+ending)
		check((m.energy==50. and s.wood==wood) if ending=="share" else (m.energy==30. and s.wood==wood+6),"ending has real effect "+ending)
		var copy = Archive.restore(Archive.snapshot(world),book)
		check(copy and copy.act("host","toll.ring",p)=="locked" and copy.act("host","toll.share",p)=="locked","verdict and cooldown survive restart")
		s.time = s.toll.next
		check(world.act("host","toll.ring",p)=="" and s.toll.ending==ending,"daily call in free play")

func firstlight(sim,lab):
	var s = sim.s
	var tower = sim.watch.TOWER
	var known = s.players.host.known
	check(s.built==1 and tower in known and "watch:guide" not in known and "watch:track" not in known,"first cottage offers a beacon without pilot controls")
	var original = Archive.snapshot(sim)
	var old = original.duplicate(true)
	old.state.players.host.known.append_array(["watch:guide","watch:track"])
	var restored = Archive.restore(old,book)
	check(restored and "watch:guide" in restored.s.players.host.known and "watch:track" in restored.s.players.host.known,"grandfather previously learned navigation")
	var draft = book.actions["watch:guide"].duplicate(true)
	draft.need.beacon = 2
	check(not book.valid("watch:guide",draft),"beacon is a binary requirement")
	s.wood = 1.
	check(Guide.island(sim)==book.t("guide.wood",{name=book.t("guide.kitchen"),n=int(sim.cfg.kitchen)-1}),"fund kitchen before cooking")
	var items = s.items
	s.items = items.filter(func(x):return x.kind!="wood")
	check(Guide.island(sim)==book.t("guide.harvest",{name=book.t("guide.kitchen"),n=int(sim.cfg.kitchen)-1}),"harvest a tree when bundles run out")
	s.items = items
	s.wood = 99.
	check(Guide.island(sim)==book.t("guide.meal",{n=int(sim.cfg.kitchen)}),"ready for a meal")
	sim.belief.join("guest")
	check(sim.act("host",tower,Vector2(0,10))=="" and Guide.island(sim)==book.t("guide.work",{name=book.t(tower)}),"guide respects the player's early beacon choice")
	for i in 1500:
		sim.tick(.1)
		if sim.craft.has(s,tower):
			break
	check(Guide.island(sim)==book.t("watch.ready") and "watch:guide" in known and "watch:track" in s.players.guest.known,"crew learns navigation together")
	check(rescue(sim),"sail directly after learning")
	check(Guide.sailing(sim,"town.chart")==book.t("guide.shards",{n=0,total=1}),"reef requires only one sun eye")
	check(Archive.restore(Archive.snapshot(sim),book)!=null,"first voyage survives reload")

func growth(lab):
	var sim = lab.prepare(book,"blank")
	var s = sim.s
	var p := Vector2.ZERO
	check(s.folk.size()==3 and sim.settlers.capacity(sim)==3 and sim.settlers.goal(sim)=="town.room","three founders and a visible housing goal")
	s.wood = 150.
	check(lab.build(sim,"core:hut",Vector2(-4,-3)),"first cottage")
	for i in 30:
		sim.tick(.1)
	var hut = s.houses.front()
	check(s.folk.size()==4 and s.folk[3].home==hut.id and sim.settlers.goal(sim)=="town.meal","Runa takes first vacant bed")
	check(sim.act("host","town.home",p,0,{house=hut.id})=="" and sim.act("host","town.home",p,1,{house=hut.id})=="town.occupied","respect two beds")
	sim.admin("host","b",12)
	check(sim.act("host","life.open",p,hut.id)=="","open founder kitchen")
	for i in 1400:
		sim.tick(.1)
		if s.folk.size()==5:
			break
	check(s.life.meals>0 and s.folk.size()==5 and sim.settlers.goal(sim)=="town.room","first meal brings fifth villager")
	check(lab.build(sim,sim.watch.TOWER,Vector2(0,10)) and sim.act("host","craft.improve",p,hut.id)=="","upgrade grants a third bed")
	check(sim.settlers.goal(sim)=="town.rescue" and rescue(sim),"first rescue completes")
	for i in 340:
		sim.tick(.1)
	check(s.folk.size()==6 and s.watch.won==1 and s.seat.phase=="free","rescued sixth settler, seventh remains reserved")
	var tower = sim.watch.tower(sim)
	check(sim.act("host","town.job",p,0,{house=tower.id})=="" and sim.act("host","town.job",p,1,{house=tower.id})=="town.occupied","one worker per site")
	sim.belief.join("guest")
	check(sim.act("guest","town.home",p,0,{house=-1})=="denied" and sim.act("guest","town.drop",p,0)=="denied","guest cannot move villagers")
	var worker = s.folk[0]
	check(sim.settlers.FAVORITES.size()==book.names.size() and sim.settlers.interval(worker,tower)==19 and sim.settlers.interval({id=6},tower)==15,"favorite work shortens shifts")
	var copy = Archive.restore(Archive.snapshot(sim),book)
	check(copy and copy.s.folk[0].job==tower.id and copy.s.folk[0].home==hut.id,"assignments survive reload")
	check(sim.recycle("host",tower.p)=="" and s.folk[0].get("job",-1)==-1,"demolition releases worker")
	var old = Archive.snapshot(sim)
	old.state.schema = 10
	old.state.erase("town")
	old.erase("paint")
	check(Archive.restore(old,book).s.folk.size()==6 and old.state.schema==10,"format 10 keeps founders")
	var island = lab.prepare(book,"haven")
	var m = island.s.folk[0]
	m.carry = false
	island.react(m,"idle",0.)
	m.links.host.last = -100.
	m.energy = 80.
	check(island.act("host","town.drop",Vector2(29,0),0)=="" and island.land.walk(m.p) and m.energy==58. and m.links.host.memory=="town.splash","water landing and swim to shore")
	check(island.act("host","town.drop",p,0)=="town.busy","cannot throw twice in flight")
	for i in 29:
		island.tick(.1)
	check(island.act("host","town.nap",p,0)=="" and m.state=="sleep" and island.act("host","town.nap",p,0)=="craft.cool","decree and cooldown")
	var early = lab.prepare(book,"blank")
	var leader = early.s.folk[0]
	check(early.act("host","town.tax",p,0)=="craft.first","tax held back at founding")
	early.s.wood = 90.
	check(lab.build(early,"core:hut",Vector2(-4,-3)) and early.act("host","core:mill",Vector2(4,3))=="","prepare construction shift")
	leader.energy = 80.
	leader.carry = false
	check(early.act("host","town.shift",p,0)=="" and leader.rush>early.s.time and leader.energy==60.,"shift trades stamina for speed")
	early.s.watch.won = 1
	early.s.players.host.e = 40.
	early.s.folk[1].carry = false
	check(early.act("host","town.tax",p,1)=="" and early.s.players.host.e==46. and early.s.folk[1].links.host.f>=8.,"tax has social cost")

func rescue(sim)->bool:
	var w = sim.s.watch
	if sim.act("host","watch.start",Vector2.ZERO)!="":
		return false
	for i in 2400:
		if w.mode=="home":
			return true
		if w.course.is_empty() and sim.watch.pilot(sim,"host",sim.watch.next_target(w))!="":
			return false
		if w.fuel<=0 and sim.act("host","watch.logs",Vector2.ZERO)!="":
			return false
		sim.tick(.1)
	return false

func flock(lab):
	var sim = lab.prepare(book,"farm")
	var p := Vector2.ZERO
	var trough = sim.s.houses.back()
	var t = sim.s.town
	check(Guide.island(sim)==book.t("town.first"),"first apple before the second voyage")
	check(sim.act("host","town.job",p,1,{house=trough.id})=="" and sim.act("host","town.feed",p,trough.id)=="" and t.friend==1,"keeper bonds with Hilde")
	check("core:coop" not in sim.s.players.host.known and sim.act("host","watch.start",p)=="" and sim.act("host","watch.abort",p)=="" and not t.holm,"aborting does not reveal shoal")
	check(rescue(sim) and t.holm and sim.land.walk(sim.settlers.HOLM) and "core:coop" in sim.s.players.host.known,"second rescue opens Hen Shoal")
	check(lab.build(sim,"core:coop",Vector2(4,2)),"henhouse completed")
	sim.spawn("fruit",p)
	check(sim.act("host","town.feed",p,trough.id)=="" and sim.act("host","town.feed",p,trough.id)=="locked","one apple per laying cycle")
	var dancer = sim.s.folk.filter(func(person):return sim.settlers.available(sim,person)).front()
	var witness = sim.s.folk[(dancer.id+1)%sim.s.folk.size()]
	sim.react(dancer,"idle",0.)
	dancer.carry = false
	witness.p = dancer.p
	witness.energy = 40.
	check(sim.act("host","town.dance",p,dancer.id)=="" and witness.energy==47. and dancer.state=="town.dance","dance refreshes witnesses")
	var copy = Archive.restore(Archive.snapshot(sim),book)
	check(copy and copy.s.town==t,"nest timer and friendship saved")
	for i in 380:
		copy.tick(.1)
	check(copy.s.town.eggs==1 and copy.s.town.bed==sim.s.houses[0].id and copy.s.events.any(func(e):return e.kind=="town.egg"),"first egg in cook's bed")
	var bad = Archive.snapshot(copy)
	bad.state.town.friend = 500
	check(not Archive.valid(bad,book),"unknown keeper rejected")

func surfaces(lab):
	var sim = lab.prepare(book,"palette")
	var ground = sim.ground
	var p := Vector2(3,3)
	var before = sim.land.heights.duplicate()
	for i in ground.COLORS.size():
		check(ground.paint(sim,p,i,.6,true)=="" and ground.sample(p)==i,"surface "+str(i))
	check(ground.paint(sim,p,0,.5,true)=="" and ground.restore(false) and ground.sample(p)==11 and ground.restore(true) and ground.sample(p)==0,"eraser and stroke undo redo")
	ground.paint(sim,p,9,.5,true)
	ground.paint(sim,-p,9,.5,false)
	var copy = Archive.restore(Archive.snapshot(sim),book)
	check(copy and copy.ground.sample(Vector2.ZERO)==9 and copy.land.heights==before,"continuous painted stroke preserves elevation")
	var bad = Archive.snapshot(sim)
	bad.paint[4] = 128
	check(not Archive.valid(bad,book),"bad ground rejected")
	var blank = lab.prepare(book,"blank")
	check(blank.ground.paint(blank,p,7,.6,true)=="locked" and blank.ground.paint(blank,p,11,.6,true)=="locked","late surfaces locked at founding")
	var wild = lab.prepare(book,"wild")
	var id = wild.s.wild.next
	check(wild.act("host","core:rocks",p,-1,{radius=.4})=="","first boulder")
	wild.tick(.2)
	check(wild.act("host","core:rocks",p+Vector2(.8,0),-1,{radius=.4})=="" and wild.s.wild.next==id+2,"place adjacent boulders")
	wild.tick(.2)
	check(wild.act("host","core:rocks",p,-1,{radius=.4})=="wild.site","prevent direct overlap")

func hills(lab):
	var sim = lab.prepare(book,"wild")
	var land = sim.land
	var point := Vector2(4,4)
	var c = land.cell(point)
	for y in range(-4,5):
		for x in range(-6,7):
			land.heights[(c.y+y)*(land.N+1)+c.x+x] = 1.+clampf(x*.71,0.,2.84)
	land.refresh()
	var pts := PackedVector2Array([point-Vector2(2,0),point+Vector2(1,0),point+Vector2(2.5,0)])
	var before = land.heights.duplicate()
	check(not land.walk(pts[1]) and not sim.roads.path(sim,pts).is_empty() and before==land.heights,"preview over grade leaves terrain untouched")
	check(sim.act("host","core:trail",point,-1,{points=pts})=="" and land.walk(pts[1]) and land.heights!=before,"confirmed road grades shoulders and opens slope")
	var saved = Archive.restore(Archive.snapshot(sim),book)
	check(saved and saved.land.walk(pts[1]),"ramp survives loading")
	check(not sim.s.roads.is_empty() and sim.act("host","core:trail",point,sim.s.roads[0].id,{erase=true})=="" and not land.walk(pts[1]),"remove steep road closes ramp")
	var port = lab.prepare(book,"farm")
	port.land.heights.fill(1.)
	port.land.refresh()
	port.adapt("host",false)
	check(port.act("host","watch.start",Vector2.ZERO)=="" and port.s.watch.port.length()>=33. and rescue_course(port),"ship can leave an entirely raised coast")

func rescue_course(sim)->bool:
	return sim.watch.pilot(sim,"host",sim.watch.next_target(sim.s.watch))=="" and not sim.s.watch.course.is_empty()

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
		if id=="core:coop":
			check(world and world.s.town.holm and world.s.town.feeds==1,"coop trial includes Hilde and shoal")
		if id=="core:trough":
			check(world and world.s.life.meals>0 and world.s.watch.won>0,"trough trial after dinner and rescue")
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
	for event in sim.brack.LESSONS+sim.brack.RESPONSES+["brack.trust"]+sim.hearth.ORDERS+sim.settlers.SHIFTS+["town.home","town.job"]+["watch.logs","watch.spark","orch.fruit","orch.wood","orch.plum","craft.gift","craft.teach","craft.heal","craft.improve","craft.move","craft.reserve","wild.stone","wild.wood","wild.erase"]:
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

func teaching(sim):
	var s = sim.s
	var b = s.brack
	var p := Vector2.ZERO
	var m = s.folk[0]
	check(b.awake and b.habit=="mercy" and not b.trusted,"first witness influences Brack without forcing a contract")
	sim.belief.join("guest")
	check(sim.act("guest","brack.tithe",p,0)=="denied","visitor cannot teach Brack")
	check(sim.act("host","brack.trust",p)=="locked","no unsupervised work before two lessons")
	var old = Archive.snapshot(sim)
	old.state.schema = 12
	old.state.erase("brack")
	var migrated = Archive.restore(old,book)
	if migrated:
		migrated.tick(.1)
	check(migrated and migrated.s.brack.awake and not old.state.has("brack"),"migrate format 12 and find stag at existing hut")
	var energy = s.players.host.e
	check(sim.act("host","brack.mercy",p,0)=="" and s.players.host.e==energy-3,"order paid once")
	var pending = Archive.snapshot(sim)
	var saved = Archive.restore(pending.duplicate(true),book)
	check(saved and saved.s.brack.order=="mercy","save while Brack is running")
	pending.state.brack.target = 900
	check(not Archive.valid(pending,book),"corrupt stag destination rejected")
	check(sim.act("host","brack.stop",p)=="" and s.players.host.e==energy and b.order=="","recall refunds one pending lesson")
	check(sim.act("host","brack.stop",p)=="" and s.players.host.e==energy,"cannot repeat refund")
	if not saved:
		return
	s = saved.s
	b = s.brack
	m = s.folk[0]
	var before = m.hunger
	for j in 35:
		saved.brack.tick(saved,.1)
	check(b.mercy==1 and m.hunger==before-25 and saved.act("host","brack.tithe",p,0)=="brack.busy","saved lesson completes once and shares cooldown")
	for way in ["mercy","tithe","tithe"]:
		s.time = b.next
		m.energy = 84.
		m.hunger = 60.
		var wood = s.wood
		saved.react(m,"idle",0.)
		check(saved.act("host","brack."+way,p,0)=="","teach "+way)
		saved.brack.tick(saved,.1)
		if way=="tithe":
			check(m.energy==70 and s.wood==wood+3 and b.habit=="tithe","tribute costs labour and switches path")
		if b[way]==2:
			check(saved.act("host","brack.trust",p)=="" and b.trusted,"opt into "+way)
			s.time = b.next
			var who = saved.brack.pick(saved,way)
			if who>=0:
				b.p = s.folk[who].p
			var balance = s.players.host.e
			saved.brack.tick(saved,.1)
			check(who>=0 and b.last==who and b.next==s.time+90 and s.players.host.e==balance,"independent choice "+way)
			b.p = m.p
			check(saved.act("host","brack.stop",p)=="" and not b.trusted,"disable "+way)
	check(Archive.restore(Archive.snapshot(saved),book)!=null,"both lessons and final path survive a save")

func mine_lesson(sim,key):
	var s = sim.s
	var m = s.folk[s.toll.crew]
	var stone = s.wild.stone
	var strength = m.energy
	var action = "brack.shelter" if key=="guard" else "brack.drive"
	var other = "brack.drive" if key=="guard" else "brack.shelter"
	var p := Vector2.ZERO
	check(s.toll.alarm==9 and sim.act("host",other,p)=="locked","opposite response unavailable "+key)
	check(sim.act("host",action,p)=="" and s.toll.alarm==-1 and sim.act("host",action,p)=="locked","one intervention per attack "+key)
	if key=="guard":
		check(s.wild.stone==stone and m.energy==minf(100.,strength+12.) and m.nature.impression>0,"Brack saves the crew")
	else:
		check(s.wild.stone==stone+4 and m.energy==strength-10 and m.nature.impression<0,"Brack forces the haul")
	check(Archive.restore(Archive.snapshot(sim),book)!=null,"mine response saved "+key)

func monuments(source):
	for vow in source.Monument.VOWS:
		var sim = Archive.restore(Archive.snapshot(source),book)
		var s = sim.s
		var plan = {vow=vow,parts=["roots","lantern","wings","drum","eye"]}
		var where := Vector2(0,5)
		var options = {plan=plan,turn=4}
		var wood = s.wood
		check(sim.act("host","mon.plan",Vector2.ZERO,-1,options)=="uneven" and s.wood==wood,"protect offering circle "+vow)
		check(sim.act("host","mon.plan",where,-1,{plan={vow=vow,parts=["sun","eye","spire"]}})=="invalid","reject malformed layers "+vow)
		sim.belief.join("guest")
		check(sim.act("guest","mon.plan",where,-1,options)=="denied","guest cannot commission "+vow)
		var code = sim.act("host","mon.plan",where,-1,options)
		check(code=="" and s.wood==wood-10 and not sim.foundation(where),"pay and reserve monument footprint "+vow+" "+code)
		if code!="":
			continue
		plan.parts[0] = "steps"
		check(s.monument.parts[0]=="roots" and sim.act("host","mon.plan",Vector2(7,2),-1,options)=="mon.only","single independent blueprint "+vow)
		var seen := []
		for step in 1600:
			sim.tick(.1)
			if s.monument.done>seen.size():
				seen.append(s.monument.done)
				if seen.size()==2:
					var snap = Archive.snapshot(sim)
					var copy = Archive.restore(snap,book)
					check(copy and copy.s.monument==s.monument and not copy.land.walk(where),"restore partial monument "+vow)
					snap.state.monument.parts[0] = "eye"
					check(not Archive.valid(snap,book),"reject broken saved foundation "+vow)
					if not copy:
						return
					sim = copy
					s = sim.s
			if seen.size()==5:
				break
		check(seen==[1,2,3,4,5] and s.monument.builder>=0 and s.monument.turn==4,"workers install all five pieces "+vow)
		if seen.size()!=5:
			continue
		s.folk[0].hunger = 60.
		var stone = s.wild.stone
		s.time = s.monument.next
		sim.Monument.tick(sim)
		sim.Monument.tick(sim)
		check((s.folk[0].hunger==52. and s.wild.stone==stone) if vow=="haven" else (s.wild.stone==stone+2 and s.folk[0].hunger==60.),"one daily blessing "+vow)
		wood = s.wood
		check(sim.act("host","mon.remove",where)=="" and s.wood==wood+5 and sim.foundation(where) and sim.act("host","mon.remove",where)=="invalid","clear monument and refund once "+vow)

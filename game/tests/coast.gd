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
	check(book.start(assets),"coast catalog")
	var sim = Sim.new()
	sim.new_world(book,73)
	var legacy = Archive.snapshot(sim)
	legacy.state.schema = 6
	legacy.state.erase("coast")
	legacy.heights = PackedFloat32Array()
	for y in 97:
		for x in 97:
			legacy.heights.append(sim.land.sample(x+16,y+16))
	legacy.heights[37*97+21] = 4.875
	var loaded = Archive.restore(legacy,book)
	var same:bool = loaded and loaded.s.schema==13 and loaded.s.coast.opened==0
	if loaded:
		for y in 97:
			for x in 97:
				if loaded.land.sample(x+16,y+16)!=legacy.heights[y*97+x]:
					same = false
	check(same and legacy.state.schema==6 and not legacy.state.has("coast"),"preserve every legacy height at its former position")
	var zero = Vector2.ZERO
	check(sim.act("host","coast.claim",zero,0)=="coast.first" and sim.act("host","core:bank",zero)=="locked","first building gate")
	sim.s.built = 1
	sim.belief.review("host")
	sim.belief.join("guest")
	sim.grant("land",true)
	check(sim.act("guest","coast.claim",zero,0)=="denied","guest cannot claim even with terrain rights")
	sim.s.wood = 5
	check(sim.act("host","coast.claim",zero,0)=="poor" and sim.s.coast.opened==0,"no debt")
	sim.s.wood = 90
	check(sim.act("host","coast.claim",zero,1)=="locked","cannot skip a coast")
	sim.s.watch.mode = "active"
	check(sim.act("host","coast.claim",zero,0)=="coast.sailing","no change of coast during a voyage")
	sim.s.watch.mode = "idle"
	var virgin = sim.land.heights.duplicate()
	sim.act("host","core:up",Vector2(7,3))
	sim.tick(.4)
	check(sim.act("host","coast.claim",zero,0)=="" and sim.s.wood==84 and sim.land.heights!=virgin and sim.history.is_empty(),"raise new land and protect it from old undo")
	check(sim.act("host","coast.claim",zero,0)=="locked" and sim.s.wood==84,"no double charge")
	check(sim.coast.gate(sim,1)=="coast.settle","settlement gate")
	var water = Vector2(26.,7.)
	var raised = sim.land.heights.duplicate()
	check(not sim.land.walk(water) and sim.act("host","core:bank",water)=="" and sim.land.walk(water),"bank works outside former bounds")
	check(sim.restore_ground("host",false) and sim.land.heights==raised,"undo the bank only")
	sim.s.coast.settled = 1
	check(sim.coast.gate(sim,1)=="coast.second","letter or dinner gate")
	sim.s.post.index = 1
	check(sim.act("host","coast.claim",zero,1)=="" and "core:chorus" in sim.s.players.guest.known,"shared hymn unlock")
	sim.tick(.4)
	var site = sim.coast.SITES[1]
	sim.s.players.host.e = 100.
	check(sim.act("host","core:chorus",zero)=="coast.no_build" and sim.s.players.host.e==100,"missed hymn is free")
	sim.coast.complete(sim,site,"core:hut")
	check(sim.s.coast.settled==1,"a second hut cannot replace a windmill")
	check(sim.act("host","core:mill",site)=="","place remote mill")
	for i in 3:
		sim.tick(.4)
		check(sim.act("host","core:chorus",site)=="","hymn "+str(i))
	check(is_equal_approx(sim.s.houses.front().progress,.9) and sim.s.players.host.e==58.,"villagers finish construction")
	for i in 1400:
		sim.tick(.1)
		if sim.s.coast.settled==2:
			break
	check(sim.s.coast.settled==2 and sim.coast.gate(sim,2)=="coast.third","remote work and voyage gate")
	sim.s.watch.won = 1
	check(sim.act("host","coast.claim",zero,2)=="" and "core:ripen" in sim.s.players.host.known,"grove unlock")
	sim.s.orchard[0] = {p=sim.coast.SITES[2],actor="host",planted=sim.s.time,blocked=false,kind="",count=0,first="",since=sim.s.time,next=sim.s.time+40.,grafted=true}
	sim.s.players.host.e = 100.
	check(sim.act("host","core:ripen",sim.coast.SITES[2])=="" and sim.s.players.host.e==80,"early harvest costs essence")
	sim.tick(.1)
	check(sim.s.supplies.size()==1 and sim.s.coast.settled==3,"grafted harvest earns union and sends a crate")
	var snap = Archive.snapshot(sim)
	var roundtrip = Archive.restore(snap,book)
	check(roundtrip and roundtrip.land.heights==sim.land.heights and roundtrip.s.coast==sim.s.coast,"coast roundtrip")
	var corrupt = Archive.snapshot(sim)
	corrupt.state.coast.settled = 4
	check(not Archive.valid(corrupt,book),"corrupt coast refused")
	for seed_value in [1,27,73,83,9103,279980,9999999]:
		test_seed(seed_value)
	print("RESULT ",failures)
	quit(failures)

func test_seed(number:int):
	var sim = Sim.new()
	sim.new_world(book,number)
	var s = sim.s
	s.built = 3
	s.wood = 100
	s.post.index = 1
	s.watch.won = 2
	s.shards = 3
	for i in 3:
		var site = sim.coast.SITES[i]
		var code = sim.act("host","coast.claim",Vector2.ZERO,i)
		check(code=="" and sim.foundation(site),"buildable "+str(number)+" / "+str(i)+" "+code)
		if code!="":
			return
		sim.coast.complete(sim,site,sim.coast.PLANS[i])
	var pts = PackedVector2Array([Vector2(22,22),Vector2(25,22)])
	check(sim.act("host","core:trail",pts[0],-1,{points=pts})=="" and sim.roads.covers(pts[1]),"coastal road "+str(number))
	for i in 36:
		var p = Vector2.RIGHT.rotated(i*TAU/36)*10.
		if sim.foundation(p) and sim.watch.build_error(sim,p)=="":
			s.serial += 1
			s.houses.append({id=s.serial,plan=sim.watch.TOWER,p=p,progress=1.,actor="host",clock=0.})
			break
	check(sim.act("host","watch.start",Vector2.ZERO)=="" and s.watch.rafts.size()==3 and Archive.valid(Archive.snapshot(sim),book),"sail round new coast "+str(number))

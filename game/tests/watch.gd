extends SceneTree
const Sim = preload("res://sim.gd")
const Archive = preload("res://archive.gd")
const Watch = preload("res://watch.gd")
var failures := 0
var sim = Sim.new()
var book = preload("res://catalog.gd").new()

func check(ok,label:String):
	if not ok:
		failures += 1
		printerr("FAIL ",label)
	else:
		print("PASS ",label)

func act(id:String,p:=Vector2.ZERO,actor:="host"):
	return sim.act(actor,id,p)

func advance(n:int):
	for i in n:
		sim.tick(.1)

func _initialize():
	var lib = preload("res://assets/kiln.glb").instantiate()
	var assets = {}
	for m in lib.get_children():
		assets[str(m.name)] = m.mesh
	lib.free()
	check(book.start(assets),"watch catalog")
	sim.new_world(book,73)
	var legacy = Archive.snapshot(sim)
	legacy.state.erase("watch")
	legacy.state.erase("council")
	legacy.state.schema = 1
	legacy.state.erase("orchard")
	legacy.state.packages.erase("watch")
	legacy.state.built = 1
	var old = Archive.restore(legacy,book)
	check(old and old.s.schema==13 and old.s.watch.mode=="idle" and Watch.TOWER in old.s.players.host.known and legacy.state.schema==1,"v1 migration")
	var real = "res://../.run/prewatch.world"
	if FileAccess.file_exists(real):
		old = Archive.read(real,book)
		check(old and old.s.built==1 and old.s.steps>0 and Watch.TOWER in old.s.players.host.known,"previous Godot save")
	sim.admin("host","wood",100)
	var site := Vector2(0,10)
	check(act(Watch.TOWER,site)=="locked" and act("watch.start")=="watch.need","gate")
	check(act("core:hut",Vector2(-4,-3))=="","hut")
	advance(350)
	check(act(Watch.TOWER,Vector2(4,4))=="watch.coast","inland refused")
	var err = act(Watch.TOWER,site)
	check(err=="","coastal build "+err)
	if err!="":
		quit(1)
		return
	check(act("watch.start")=="watch.need","unfinished tower")
	check(Watch.GUIDE not in sim.s.players.host.known,"blueprint alone does not teach sailing")
	advance(420)
	check(act(Watch.TOWER,site)=="watch.unique","one beacon")
	sim.belief.join("guest")
	check(Watch.GUIDE in sim.s.players.host.known and "watch:track" in sim.s.players.guest.known,"completed beacon teaches host and new arrivals")
	check(act("watch.start",Vector2.ZERO,"guest")=="denied","guest locked")
	check(act("watch.start")=="","depart")
	var w = sim.s.watch
	check(act("watch.logs")=="watch.full" and sim.recycle("host",site)=="watch.busy","fuel cap and active tower")
	if w.mode!="active":
		quit(1)
		return
	check(act(Watch.GUIDE)=="watch.shallow" and act(Watch.GUIDE,Vector2(36,0))=="invalid","depth and bounds")
	var target = w.rafts[0]
	check(act(Watch.GUIDE,target,"guest")=="denied","helm locked")
	sim.grant("sail",true)
	check(act(Watch.GUIDE,target,"guest")=="" and w.captain=="guest","shared helm")
	sim.grant("sail",false)
	check(act(Watch.GUIDE,target,"guest")=="denied","helm revoked")
	var height = sim.land.heights.duplicate()
	var cell = sim.land.cell(w.port)
	sim.land.heights[cell.y*(sim.land.N+1)+cell.x] = 1.
	sim.land.refresh()
	sim.adapt("host",false)
	check(not w.blocked and w.ship==w.port and sim.land.cell(w.port)!=cell and act(Watch.GUIDE,target)=="","departure follows expanded coast")
	sim.land.heights = height
	sim.land.refresh()
	sim.adapt("host",false)
	check(act(Watch.GUIDE,target)=="","refloat")
	advance(24)
	var file := "user://qa_voyage.world"
	check(Archive.write(sim,file),"save under sail")
	var clone = Archive.read(file,book)
	check(clone and clone.s==sim.s,"restore voyage")
	advance(19)
	for i in 19:
		clone.tick(.1)
	check(clone.s.watch==sim.s.watch,"same course after restart")
	for key in ["fuel","ship","rafts","captain","rescued"]:
		var corrupt = Archive.snapshot(sim)
		corrupt.state.watch[key] = {"fuel":NAN,"ship":Vector2.INF,"rafts":[],"captain":"alien","rescued":22}[key]
		check(not Archive.valid(corrupt,book),"bad "+key)
	var saved_fuel = w.fuel
	w.fuel = .15
	advance(4)
	var stopped = w.ship
	advance(12)
	check(w.ship==stopped and w.fuel<=0 and saved_fuel>.15,"out of fuel")
	var villager = sim.s.folk[0]
	for j in 400:
		if villager.state=="watch.keeper" and sim.s.time-villager.links.host.last>=4:
			break
		sim.tick(.1)
	check(villager.state=="watch.keeper" and villager.p.distance_to(site)<=2.6,"keeper walks to tower")
	var essence = sim.s.players.host.e
	check(act("watch.spark")=="" and sim.s.players.host.e==essence-7 and villager.links.host.memory=="watch.shock","spark cost and witness")
	for i in 3:
		if i>0:
			check(act("watch.start")=="locked","next chapter gate")
			sim.s.shards = i*2-1
			sim.s.built = i+2
			sim.s.post.index = i-1
			check(act("watch.start")=="" and w.rafts.size()==i+1,"next fleet")
		var passes := 0
		while w.mode=="active" and passes<8:
			passes += 1
			var goal = sim.watch.next_target(w)
			check(act(Watch.GUIDE,goal)=="","chart to "+str(goal))
			for j in 800:
				if w.course.is_empty() or w.mode!="active":
					break
				if w.fuel<=0:
					var wood = sim.s.wood
					check(act("watch.logs")=="" and sim.s.wood==wood-3,"refuel cost")
				sim.tick(.1)
		check(w.mode=="home" and w.won==i+1 and w.rescued==i+1,"return "+str(i+1))
		check(Archive.valid(Archive.snapshot(sim),book),"save in port")
	check(w.record>0 and Watch.HAVEN in sim.s.players.host.known,"haven and record")
	villager.p = Vector2.ZERO
	villager.energy = 20.
	villager.links.host.f = 40.
	sim.react(villager,"flee",1)
	sim.s.players.host.e = 30.
	check(act(Watch.HAVEN)=="" and villager.energy>50. and villager.links.host.f<40 and villager.state!="flee","safe haven")
	check(act("watch.start")=="" and act("watch.abort")=="" and w.won==3 and w.mode=="idle","replay and abort")
	var m = sim.s.folk[1]
	m.carry = true
	m.p = Vector2.ZERO
	sim.react(m,"idle",0)
	var timber = sim.s.wood
	sim.mind.step(m,.1)
	check(sim.s.wood==timber+2,"timber bonus")
	for seed_value in [1,27,73,83,9103,279980,9999999]:
		sim.new_world(book,seed_value)
		sim.s.built = 3
		sim.s.shards = 3
		sim.s.post.index = 1
		sim.s.watch.won = 2
		for i in 36:
			var p = Vector2.RIGHT.rotated(i*TAU/36)*10.
			if sim.foundation(p) and sim.watch.build_error(sim,p)=="":
				sim.s.houses.append({id=100,plan=Watch.TOWER,p=p,progress=1.,actor="host",clock=0.})
				break
		check(act("watch.start")=="" and sim.s.watch.rafts.size()==3,"third chart seed "+str(seed_value))
	print("RESULT ",failures)
	quit(failures)

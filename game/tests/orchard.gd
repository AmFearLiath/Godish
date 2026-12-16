extends SceneTree

const Sim = preload("res://sim.gd")
const Archive = preload("res://archive.gd")
var book = preload("res://catalog.gd").new()
var failures := 0

func check(ok,label:String):
	if ok:
		print("PASS ",label)
	else:
		failures += 1
		printerr("FAIL ",label)

func advance(sim,n:int):
	for i in n:
		sim.tick(.1)

func _initialize():
	var lib = preload("res://assets/kiln.glb").instantiate()
	var assets = {}
	for m in lib.get_children():
		assets[str(m.name)] = m.mesh
	lib.free()
	check(book.start(assets),"orchard catalog")
	var real = "res://../.run/pre-oath.world"
	if FileAccess.file_exists(real):
		var old = Archive.read(real,book)
		check(old and old.s.schema==11 and old.s.built>=1 and old.s.orchard.is_empty() and "core:inspect" in old.s.players.host.known,"real v3 save")
	var sim = Sim.new()
	sim.new_world(book,73)
	var legacy = Archive.snapshot(sim)
	legacy.state.schema = 3
	legacy.state.erase("orchard")
	legacy.state.players.host.erase("patron")
	legacy.state.players.host.known.erase("core:inspect")
	check(Archive.restore(legacy,book).s.players.host.patron==-1 and legacy.state.schema==3,"migrate format three without mutation")
	for seed_value in [1,73,9103,9999999]:
		trial(seed_value)
	print("RESULT ",failures)
	quit(failures)

func trial(seed_value:int):
	var sim = Sim.new()
	sim.new_world(book,seed_value,6)
	var m = sim.s.folk[0]
	var user = sim.s.players.host
	var plot := Vector2(-3,1)
	check(sim.act("host","core:patron",m.p,0)=="locked" and sim.act("host","core:plant",plot)=="locked","no patron at start")
	sim.act("host","core:hand",sim.item(1).p,1)
	sim.act("host","core:hand",m.p,1)
	advance(sim,12)
	check(sim.act("host","core:patron",m.p,1)=="orch.unknown" and sim.act("host","core:patron",m.p,99)=="bar.target","requires a real personal bond")
	check(sim.act("host","core:patron",m.p,0)=="" and "core:plant" in user.known,"sponsor unlock")
	var cost = book.actions["core:plant"].cost
	var before = user.e
	check(sim.act("host","core:plant",Vector2.ZERO)=="orch.ground" and user.e==before,"no charge on failure")
	check(sim.act("host","core:plant",plot)=="" and user.e==before-cost and not sim.foundation(plot),"spend and reserve site")
	var tree = sim.s.orchard[0]
	check(tree.planted<0,"no remote growth")
	for step in 300:
		sim.tick(.1)
		if tree.count>0:
			break
	check(tree.planted>0 and tree.kind=="fruit" and tree.count==1 and sim.s.items.any(func(x):return x.kind=="fruit" and x.p.distance_to(plot)<1.),"physical first crop")
	print("HARVEST ",seed_value," ",snappedf(sim.s.time,.1))
	var saved = Archive.snapshot(sim)
	var copy = Archive.restore(saved,book)
	check(copy and copy.s.orchard==sim.s.orchard and copy.s.players.host.patron==0,"orchard roundtrip")
	saved.state.orchard[0].p.x = NAN
	check(not Archive.restore(saved,book),"corrupt site refused")
	sim.belief.join("guest")
	check(sim.act("guest","core:patron",m.p,0)=="denied","guest needs permission")
	sim.grant("grove",true)
	sim.grant("hand",true)
	sim.act("guest","core:hand",m.p)
	check(sim.act("guest","core:patron",m.p,0)=="orch.taken","no theft")
	var second = sim.s.folk[1]
	sim.belief.notice(second,"guest","f","poke")
	check(sim.act("guest","core:patron",second.p,1)=="" and sim.act("guest","core:plant",Vector2(3,2))=="","guest plants from fear")
	sim.grant("grove",false)
	check(sim.act("guest","core:plant",Vector2(3,-2))=="denied","revoked")
	sim.belief.notice(m,"host","f","poke")
	advance(sim,490)
	check(tree.kind=="plum" and tree.first=="fruit" and sim.s.orchard[1].kind=="wood","mixed and feared crops")
	sim.belief.notice(m,"host","f","panic")
	for i in 5:
		sim.act("host","core:down",plot)
		advance(sim,2)
	check(tree.blocked,"flood shuts down harvest")
	var count = tree.count
	advance(sim,510)
	check(tree.count==count,"submerged pause")
	for i in 5:
		sim.act("host","core:up",plot)
		advance(sim,2)
	check(not tree.blocked and tree.count==count+1 and tree.kind=="wood","restored and changed crop")
	var cooldown = tree.next
	check(sim.act("host","core:plant",Vector2(-3,-2))=="","relocate")
	advance(sim,160)
	check(tree.next==cooldown and tree.first=="fruit" and tree.count==count+1,"move preserves history and cooldown")

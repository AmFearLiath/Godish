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
	check(book.start(assets),"routes catalog")
	var real = "res://../.run/pre-trails.world"
	if FileAccess.file_exists(real):
		var old = Archive.read(real,book)
		check(old and old.s.schema==11 and old.s.roads.is_empty() and old.s.supplies.is_empty(),"real v4 migration")
	for seed_value in [1,73,9103]:
		roads(seed_value)
	supply()
	print("RESULT ",failures)
	quit(failures)

func roads(seed_value:int):
	var sim = Sim.new()
	sim.new_world(book,seed_value)
	var start := Vector2(-4,2)
	var end := Vector2(4,2)
	var pts := PackedVector2Array([start,end])
	var args := {points=pts}
	check(sim.act("host","core:paved",start,-1,args)=="locked" and sim.act("host","core:grade",start)=="locked" and sim.brush_limit()==4.,"research gates")
	check(sim.act("host","core:trail",start,-1,{points=PackedVector2Array([end,Vector2.INF])})=="road.blocked","reject invalid anchors")
	check(sim.act("host","core:trail",start,-1,args)=="","new footpath")
	var r = sim.s.roads.front()
	check(sim.roads.snap(sim,end+Vector2(.6,0),false)==end and sim.roads.snap(sim,end+Vector2(.6,0),true)!=end,"optional snap")
	check(sim.roads.speed(sim.land,start)>1 and sim.roads.covers(start),"mask and speed")
	check(sim.land.grid.get_point_weight_scale(sim.land.cell(end))<sim.land.grid.get_point_weight_scale(sim.land.cell(Vector2.ZERO)),"walking cost")
	sim.belief.join("guest")
	check(sim.act("guest","core:trail",start,-1,args)=="denied","permission required")
	sim.grant("road",true)
	check(sim.act("guest","core:trail",start,r.id,{erase=true})=="denied","host road protected")
	var restored = Archive.restore(Archive.snapshot(sim),book)
	check(restored and restored.roads.paths==sim.roads.paths and restored.roads.weights==sim.roads.weights,"load rebuilds path")
	var invalid = Archive.snapshot(sim)
	invalid.state.roads[0].points[0] = Vector2.INF
	check(not Archive.restore(invalid,book),"bad route refused")
	var before = sim.land.heights.duplicate()
	sim.land.dirty.clear()
	check(sim.act("host","core:up",start,-1,{radius=7.})=="invalid","wide brush gated")
	check(sim.act("host","core:up",start,-1,{radius=.8,strength=.3})=="" and sim.land.dirty.size()<6,"local brush")
	var raised = sim.land.heights.duplicate()
	check(not sim.restore_ground("guest",false) and sim.restore_ground("host",false) and sim.land.heights==before,"host undo")
	check(sim.restore_ground("host",true) and sim.land.heights==raised,"redo")
	sim.s.council.owned = ["guild","prayer","oil"]
	sim.s.built = 2
	sim.belief.review("host")
	check(sim.brush_limit()==7. and "core:terrace" in sim.s.players.host.known,"three traditions")
	sim.s.time += 1
	check(sim.act("host","core:grade",start,-1,{radius=2.,height=-1.})=="" and sim.roads.paths[r.id].is_empty(),"flood closes trail")
	check(sim.restore_ground("host",false) and not sim.roads.paths[r.id].is_empty(),"drain reopens")
	pts.insert(1,Vector2(0,4))
	check(sim.act("host","core:paved",start,r.id,{points=pts})=="" and sim.s.roads.size()==1 and sim.roads.speed(sim.land,start)==1.5,"upgrade and reshape")
	check(sim.act("host","core:paved",start,r.id,{erase=true})=="" and sim.roads.speed(sim.land,start)==1. and not sim.roads.covers(start),"erase")
	var person = sim.s.folk[1]
	var faith = person.links.host.b
	person.links.host.memory = "gift"
	sim.act("host","presence",person.p)
	check(person.state=="joy" and person.links.host.b==faith,"recognise without farming")
	check(sim.act("guest","presence",person.p)=="denied","visitor needs hand")
	sim.s.time += 35
	person.state = "idle"
	person.links.host.f = 50.
	sim.act("host","presence",person.p)
	check(person.state=="flee","fear changes encounter")

func supply():
	var sim = Sim.new()
	sim.new_world(book,73,6)
	sim.admin("host","wood",100)
	for pair in [["core:hut",Vector2(-4,-3)],[sim.watch.TOWER,Vector2(0,10)]]:
		check(sim.act("host",pair[0],pair[1])=="","supply route construction")
		for i in 400:
			sim.tick(.1)
	var m = sim.s.folk[0]
	var plot := Vector2(-3,1)
	sim.belief.notice(m,"host","r","gift")
	check(sim.act("host","core:patron",m.p,0)=="" and sim.act("host","core:plant",plot)=="","orchard before voyage")
	var tree = sim.s.orchard[0]
	m.p = plot
	sim.orchard.tend(sim,m)
	check(sim.act("host","core:graft",plot,0)=="locked","mail gates grafting")
	sim.s.post.index = 1
	sim.belief.review("host")
	check(sim.act("host","core:graft",plot,0)=="","graft")
	sim.s.time = tree.next
	sim.orchard.tick(sim)
	check(sim.s.supplies==PackedInt32Array([0]) and tree.count==1,"sponsor packed")
	var w = sim.s.watch
	check(sim.act("host","watch.provision",Vector2.ZERO)=="" and w.cargo==1 and sim.s.supplies.is_empty(),"load supplies")
	check(sim.act("host","watch.abort",Vector2.ZERO)=="" and sim.s.supplies.size()==1,"abort refunds sealed crate")
	check(sim.act("host","watch.provision",Vector2.ZERO)=="" and Archive.restore(Archive.snapshot(sim),book)!=null,"loaded save")
	var reward = sim.watch.chapter(w).wood
	var timber = sim.s.wood
	for k in 2:
		check(sim.act("host",sim.watch.GUIDE,sim.watch.next_target(w))=="","supply course")
		for j in 800:
			if w.course.is_empty() or w.mode!="active":
				break
			if w.fuel<=0:
				sim.act("host","watch.logs",Vector2.ZERO)
				timber -= sim.watch.rules.logs
			sim.watch.tick(sim,.1)
		if k==0:
			check(w.cargo==2 and w.rescued==1,"feed first raft")
	check(w.mode=="home" and sim.s.wood==timber+reward+4 and tree.get("served")==1 and Archive.valid(Archive.snapshot(sim),book),"return remembers donor and bonus")

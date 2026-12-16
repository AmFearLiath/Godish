extends SceneTree
const Sim=preload("res://sim.gd")
const Archive=preload("res://archive.gd")
var failures := 0
func check(ok,label:String):
	if not ok:
		failures += 1
		printerr("FAIL ",label)
	else:
		print("PASS ",label)

func _initialize():
	var catalog = preload("res://catalog.gd").new()
	var lib = preload("res://assets/kiln.glb").instantiate()
	var assets = {}
	for m in lib.get_children():
		assets[str(m.name)] = m.mesh
	lib.free()
	check(catalog.start(assets),"packages")
	var sim = Sim.new()
	sim.new_world(catalog,73)
	var path = "user://qa.world"
	if "restart" in OS.get_cmdline_user_args():
		var restored = Archive.read(path,catalog)
		check(restored and restored.s.built>=1 and restored.s.steps>0,"restart")
		quit(failures)
		return
	var before = sim.land.heights.duplicate()
	var actor = "host"
	var p = Vector2(6,4)
	check(sim.act(actor,"core:up",p)=="" and before!=sim.land.heights,"raise")
	check(sim.s.players.host.b==0,"unseen")
	check(sim.act(actor,"core:hand",Vector2(-2,1.3),1)=="","grab")
	check(sim.act(actor,"core:hand",Vector2.ZERO,1)=="","gift")
	for i in 12:
		sim.tick(.1)
	check(sim.s.players.host.r>0,"gratitude")
	check(sim.act(actor,"core:hut",Vector2(-4,-3))=="","place")
	for i in 300:
		sim.tick(.1)
	check(sim.s.built==1,"built")
	check(Archive.write(sim,path),"save")
	check(Archive.write(sim,path),"replace")
	var reloaded = Archive.read(path,catalog)
	check(reloaded and reloaded.s==sim.s and reloaded.land.heights==sim.land.heights,"restore")
	var house = sim.s.houses.front().p
	check(sim.recycle("guest",house)=="denied" and not sim.land.walk(house),"recycle denied")
	check(sim.recycle("host",house)=="" and sim.land.walk(house),"recycle restores navigation")
	negative_cases(catalog,sim)
	progression(catalog)
	courier(catalog)
	print("RESULT ",failures)
	quit(failures)

func negative_cases(catalog,sim):
	var base = preload("res://catalog.gd").new()
	check(base.start(catalog.assets,["core"]) and not base.actions.has("vesper:vespers"),"base alone")
	var pack = catalog.packages[1].duplicate(true)
	var a = pack.actions["vesper:vespers"]
	pack.groups = {"vesper:bad":{"glyph":"pin","parent":"vesper:bad"}}
	base.words["vesper:bad"] = base.words["core:up"]
	check(not base.register(pack) and not base.groups.has("vesper:bad"),"reject cyclic branch atomically")
	pack.groups["vesper:bad"].parent = "core:magic"
	a.group = "absent"
	check(not base.register(pack) and not base.groups.has("vesper:bad"),"reject missing branch")
	a.group = "vesper:bad"
	a.asset = "absent"
	check(not base.register(pack),"missing mesh")
	a.asset = "plum"
	a.effects.append("typo")
	check(not base.register(pack),"unknown effect")
	a.effects.pop_back()
	pack.requires.append("vesper")
	check(not base.register(pack),"cyclic dependency")
	pack.requires.pop_back()
	base.words.erase("vesper:vespers")
	check(not base.register(pack) and base.t("missing")=="[missing]","missing translation")
	check(not catalog.register(pack),"duplicate package")
	var snap = Archive.snapshot(sim)
	check(not Archive.valid(snap,base),"missing package")
	snap.state.schema = 11
	check(not Archive.valid(snap,catalog),"future version")
	snap.state.schema = 10
	snap.heights[0] = NAN
	check(not Archive.valid(snap,catalog),"corrupt terrain")
	var file := FileAccess.open("user://broken.world",FileAccess.WRITE)
	file.store_string("incomplete")
	file.close()
	check(not Archive.read("user://broken.world",catalog),"truncated save")
	var clone = Sim.new()
	clone.new_world(catalog,73)
	var same = Sim.new()
	same.new_world(catalog,73)
	check(clone.land.heights==same.land.heights and clone.land.flora==same.land.flora,"seed repeatable")
	clone.belief.join("guest")
	clone.grant("hand",true)
	var first = clone.item(1)
	check(clone.act("guest","core:hand",first.p,1)=="" and clone.act("host","core:hand",first.p,1)=="busy","one grab owner")
	clone.grant("hand",false)
	check(clone.locks.is_empty() and clone.act("guest","core:hand",first.p,1)=="denied","revocation cancels")
	check(not clone.admin("guest","wood",100) and not clone.admin("host","r",NAN),"admin validation")
	check(clone.act("host","core:hut",Vector2.ZERO)=="uneven" and clone.act("host","core:shrine",Vector2.ZERO)=="locked","placement and unlock guard")
	clone.land.dirty.clear()
	var before = clone.land.heights.duplicate()
	clone.act("host","core:down",Vector2(6,-1))
	check(clone.land.dirty.size()>0 and clone.land.dirty.size()<36 and clone.land.heights!=before,"lower")
	clone.tick(.4)
	var lowered = clone.land.heights.duplicate()
	clone.act("host","core:flat",Vector2(5,-1))
	check(lowered!=clone.land.heights,"level")
	clone.admin("host","undo",0)
	check(clone.land.heights==lowered,"undo restores independent data")
	for i in 100:
		clone.spawn("fruit",Vector2.ZERO)
	check(clone.s.items.size()==catalog.tuning.max_objects,"object cap")

func progression(book):
	var sim = Sim.new()
	sim.new_world(book,73)
	sim.belief.join("guest")
	for m in sim.s.folk:
		sim.act("host","core:hand",m.p)
	var user = sim.s.players.host
	var fear = user.f
	sim.act("host","core:hand",sim.s.folk[0].p)
	check(user.f==fear and sim.s.players.guest.f==0,"no spam or shared reputation")
	check(user.title=="dread" and "core:boo" in user.known,"fear branch")
	var energy = user.e
	check(sim.act("host","core:boo",Vector2.ZERO)=="" and user.e==energy-6,"thunder cost")
	for i in 65:
		sim.tick(.1)
	for m in sim.s.folk:
		m.hunger = 74
		sim.spawn("fruit",m.p)
		var x = sim.s.items.back()
		sim.act("host","core:hand",x.p,x.id)
		sim.act("host","core:hand",m.p,x.id)
	for i in 30:
		sim.tick(.1)
	check(user.title=="both" and user.f<fear and "core:feast" in user.known,"food, recovery and hybrid")
	var count = sim.s.items.size()
	check(sim.act("host","core:feast",Vector2.ZERO)=="" and sim.s.items.size()==count+3,"fruit effect")
	var known = user.known.size()
	sim.belief.review("host")
	check(user.known.size()==known,"idempotent unlock")
	sim.s.built = 3
	sim.admin("host","b",30)
	sim.tick(.4)
	check(sim.act("host","vesper:vespers",Vector2.ZERO)=="" and sim.s.items.any(func(x):return x.kind=="plum") and sim.s.folk.any(func(m):return m.state=="flee"),"package combines plums and panic")

func courier(book):
	var sim = Sim.new()
	sim.new_world(book,9103)
	sim.s.built = 3
	for x in sim.s.items.duplicate():
		if x.kind=="relic":
			sim.act("host","core:hand",x.p,x.id)
			sim.act("host","core:hand",Vector2.ZERO,x.id)
	check(sim.s.shards==3,"all relics")
	for i in 3:
		sim.tick(.1)
		var post = sim.s.post
		var point:Vector2 = post.p
		sim.spawn("fruit",point)
		var id = sim.s.items.back().id
		sim.act("host","core:hand",point,id)
		sim.act("host","core:hand",point,id)
		check(post.mode=="bridge","courier needs a bridge "+str(i))
		var direction = -point.normalized()
		for j in range(1,11):
			var q:Vector2 = point+direction*j
			for k in 6:
				if sim.land.height(q)<.54:
					sim.act("host","core:up",q)
				elif sim.land.height(q)>1.24:
					sim.act("host","core:down",q)
				else:
					break
				sim.tick(.21)
		# Steep cliffs need a second levelling pass from the island.
		for sweep in 4:
			if post.mode=="travel":
				break
			for j in range(10,0,-1):
				var q = point+direction*j
				if sim.land.height(q)<.54:
					sim.act("host","core:up",q)
				else:
					sim.act("host","core:flat",q)
				sim.tick(.21)
		check(post.mode=="travel","courier finds route "+str(i))
		if i==0:
			var dam = post.p+direction*2
			for j in 6:
				sim.act("host","core:down",dam)
				sim.tick(.21)
			check(post.mode=="bridge","path interrupted")
			for j in 6:
				sim.admin("host","undo",0)
			check(post.mode=="travel","path restored")
		var restored = Archive.restore(Archive.snapshot(sim),book)
		check(restored and restored.s.post==post,"mail save")
		for j in 410:
			sim.tick(.1)
		check(post.index==i+1,"letter delivered "+str(i))
	var start = Time.get_ticks_usec()
	for i in 36000:
		sim.tick(.1)
	print("SOAK 36000 ticks wall ms=",(Time.get_ticks_usec()-start)*.001," state bytes=",var_to_bytes(sim.s).size())
	check(Archive.valid(Archive.snapshot(sim),book) and sim.s.folk.all(func(m):return sim.land.walk(m.p)),"hour simulation")

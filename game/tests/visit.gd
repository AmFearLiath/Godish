extends SceneTree
var link = preload("res://visit.gd").new()
var sim = preload("res://sim.gd").new()
var phase := 0
var start := 0
var host := false
var old := 0.
var point := Vector2(6,5)

func _initialize():
	call_deferred("begin")

func begin():
	start = Time.get_ticks_msec()
	host = "host" in OS.get_cmdline_user_args()
	var book = preload("res://catalog.gd").new()
	var lib = preload("res://assets/kiln.glb").instantiate()
	var assets = {}
	for m in lib.get_children():
		assets[str(m.name)] = m.mesh
	lib.free()
	book.start(assets)
	sim.new_world(book,73)
	if host:
		sim.admin("host","wood",100)
		for pair in [["core:hut",Vector2(-4,-3)],[sim.watch.TOWER,Vector2(0,10)]]:
			sim.act("host",pair[0],pair[1])
			for j in 400:
				sim.tick(.1)
	old = sim.land.height(point)
	link.name = "Visit"
	root.add_child(link)
	link.arrived.connect(func(world):
		sim = world
		if phase==0:
			phase = 1
			link.request("core:up",point,-1)
		elif phase==4 and sim.ground.sample(point)==3 and sim.s.roads.size()==1 and sim.s.orchard.has(0) and sim.rights.is_empty() and sim.land.height(point)>old+.4 and not sim.s.watch.course.is_empty():
			print("PASS rejoin")
			phase = 5
			link.request("watch:guide",sim.s.watch.port,-1))
	link.result.connect(func(code):
		print("reply ",code)
		if phase==1 and code=="denied":
			phase = 8
			link.request("council.guild",Vector2.ZERO,-1)
		elif phase==8 and code=="denied" and sim.s.council.marks==1:
			print("PASS shared council and host-only spending")
			phase = 13
			link.request("life.open",Vector2.ZERO,sim.s.houses.front().id)
		elif phase==13 and code=="denied":
			print("PASS guest cannot set kitchen rules")
			phase = 2
		elif phase==5 and code=="denied":
			print("PASS guest read-only after rejoin")
			quit())
	if not link.open(sim,not host):
		quit(1)

func _process(_dt):
	if Time.get_ticks_msec()-start>16000:
		printerr("timeout ",phase)
		quit(1)
	if host:
		if link.received>=1 and phase==0:
			sim.grant("land",true)
			sim.grant("road",true)
			sim.grant("sail",true)
			sim.grant("hand",true)
			sim.grant("grove",true)
			phase = 1
		if phase==1 and sim.land.height(point)>old+.4:
			print("PASS host confirmed terrain")
			sim.ground.paint(sim,point,3,1.,true)
			for m in sim.s.folk:
				m.links.host.b = 9.
			sim.belief.review("host")
			sim.act("host","life.open",Vector2.ZERO,sim.s.houses.front().id)
			sim.act("host","coast.claim",Vector2.ZERO,0)
			phase = 2
		if phase==2 and not link.remote:
			phase = 3
		if phase==3 and link.remote and link.received==1:
			phase = 4
		if phase==4 and not link.remote:
			print("PASS host disconnect")
			quit()
	elif phase==2 and sim.rights.get("land",false) and sim.rights.get("sail",false):
		print("PASS guest sees permissions")
		phase = 3
		link.request("core:up",point,-1)
	elif phase==3 and sim.land.height(point)>old+.4:
		print("PASS terrain replicated")
		phase = 12
		link.request("core:trail",point,-1,{points=PackedVector2Array([Vector2(-2,3),Vector2(4,3)])})
	elif phase==12 and sim.ground.sample(point)==3 and sim.s.coast.opened==1 and "core:bank" in sim.s.players.guest.known and sim.land.walk(sim.coast.SITES[0]) and sim.s.houses[0].has("kitchen") and not sim.land.walk(Vector2(-3,-1.5)) and sim.s.roads.size()==1 and sim.roads.speed(sim.land,Vector2(4,3))>1.:
		print("PASS guest builds shared road")
		print("PASS kitchen counter replicated")
		print("PASS guest sees raised land and unlocked causeway")
		phase = 9
		link.request("core:hand",sim.s.folk[0].p,-1)
	elif phase==9 and "core:patron" in sim.s.players.guest.known:
		phase = 10
		link.request("core:patron",sim.s.folk[0].p,0)
	elif phase==10 and sim.s.players.guest.patron==0:
		phase = 11
		link.request("core:plant",Vector2(3,2),-1)
	elif phase==11 and sim.s.orchard.has(0):
		print("PASS guest sponsorship and planting")
		phase = 6
		link.request("watch.start",Vector2.ZERO,-1)
	elif phase==6 and sim.s.watch.mode=="active":
		phase = 7
		link.request("watch:guide",sim.s.watch.rafts[0],-1)
	elif phase==7 and not sim.s.watch.course.is_empty():
		print("PASS guest plotted course")
		phase = 4
		link.close()
		reconnect()
	return false

func reconnect():
	await create_timer(.55).timeout
	link.open(sim,true)

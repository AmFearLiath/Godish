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
	sim.new_world(book,83)
	old = sim.land.height(point)
	link.name = "Visit"
	root.add_child(link)
	link.arrived.connect(func(world):
		sim = world
		if phase==0:
			phase = 1
			link.request("core:up",point,-1)
		elif phase==4 and sim.land.height(point)>old+.4:
			print("PASS rejoin")
			phase = 5
			link.request("core:up",point,-1))
	link.result.connect(func(code):
		print("reply ",code)
		if phase==1 and code=="denied":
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
		if link.received==1 and phase==0:
			sim.grant("land",true)
			phase = 1
		if phase==1 and sim.land.height(point)>old+.4:
			print("PASS host confirmed terrain")
			phase = 2
		if phase==2 and not link.remote:
			phase = 3
		if phase==3 and link.remote and link.received==1:
			phase = 4
		if phase==4 and not link.remote:
			print("PASS host disconnect")
			quit()
	elif phase==2:
		phase = 3
		link.request("core:up",point,-1)
	elif phase==3 and sim.land.height(point)>old+.4:
		print("PASS terrain replicated")
		phase = 4
		link.close()
		reconnect()
	return false

func reconnect():
	await create_timer(.55).timeout
	link.open(sim,true)

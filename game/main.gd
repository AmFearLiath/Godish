extends Node3D
const Sim = preload("res://sim.gd")
const Archive = preload("res://archive.gd")
var stage = preload("res://stage.gd").new()
var book = preload("res://catalog.gd").new()
var ui = preload("res://ui.gd").new()
var net = preload("res://visit.gd").new()
var sim
var actor := "host"
var tool := "core:hand"
var held := -1
var cook := -1
var alt_pending := false
var switch_key := KEY_ALT
var turn_distance := 0.
var turning := false
var dismiss_click := false
var painting := false
var tracking := false
var playing := false
var lab := false
var original
var definitions := {}
var rate := 1.
var accumulator := 0.
var since_save := 0.
var testing := false
var last_said := -20.
var closing := false
var leave_application := false
var music := AudioStreamPlayer.new()
var effects := []
var channel := 0
var frame_ms := 0.
var ui_interval := 0.

func _ready():
	testing = "capture" in OS.get_cmdline_user_args() or "smoke" in OS.get_cmdline_user_args()
	add_child(stage)
	if not book.start(stage.meshes):
		push_error("catalog")
		get_tree().quit(2)
		return
	net.name = "Visit"
	add_child(net)
	net.arrived.connect(func(world):activate(world,"guest"))
	net.problem.connect(func(key):
		net.close()
		menu()
		ui.flash(book.t(key)))
	net.result.connect(func(code):
		if code!="":
			held = -1
			ui.flash(book.t(code)))
	net.updated.connect(outcome)
	add_child(music)
	music.stream = preload("res://assets/tide.wav")
	music.volume_db = -8
	music.finished.connect(music.play)
	music.play()
	for i in 8:
		var player := AudioStreamPlayer.new()
		add_child(player)
		effects.append(player)
	add_child(ui)
	ui.configure(self)
	get_tree().auto_accept_quit = false
	menu()
	if testing:
		var runner = preload("res://tests/play.gd").new()
		add_child(runner)
		runner.call_deferred("run",self)

func sound(key:String):
	if closing:
		return
	var player = effects[channel]
	channel = (channel+1)%effects.size()
	player.stream = load("res://assets/"+key+".wav")
	player.volume_db = (-10 if key=="earth" else -6)+linear_to_db(ui.prefs.fx/85.)
	player.pitch_scale = randf_range(.94,1.05)
	player.play()

func menu():
	playing = false
	actor = "host"
	sim = Sim.new()
	sim.new_world(book,73)
	sim.s.houses.append({id=200,plan="core:hut",actor=actor,p=Vector2(-2,-3),progress=1.,clock=0.})
	sim.s.houses.append({id=201,plan="core:shrine",actor=actor,p=Vector2(4,-3),progress=1.,clock=0.})
	sim.s.time = 1.
	stage.aim = Vector2(-2.,.4)
	stage.distance = 16
	stage.pitch = .52
	stage.yaw = -.18
	stage.start(sim.land)
	ui.show_page("menu")

func activate(world,who:="host"):
	sim = world
	actor = who
	ui.discoveries.clear()
	ui.notices.clear()
	sim.happened.connect(outcome)
	stage.aim = Vector2(0,1.12)
	stage.distance = 16.8
	stage.yaw = 0.
	stage.pitch = .68
	stage.focus_id = -1
	stage.start(sim.land)
	tracking = false
	stage.sailing = false
	tool = "core:hand"
	last_said = -20.
	since_save = 0.
	playing = true
	ui.quick = false
	ui.show_page("game")

func path()->String:
	return ("user://qa_slot" if testing else "user://isle")+str(ui.slot)+".world"

func create_world():
	var world = Sim.new()
	world.new_world(book,ui.seed_value)
	activate(world)
	save_slot(false)

func load_slot(backup:bool):
	var source := path()+".bak" if backup else Archive.resume_path(path(),book)
	var world = Archive.read(source,book)
	if not world or world.s.test:
		ui.flash(book.t("failure"))
		return
	activate(world)
	if not backup and source!=path():
		ui.flash(book.t("save.rescued"))

func save_slot(announce:=true)->bool:
	if not playing or lab or net.guest or sim.s.test:
		return false
	var ok = Archive.write(sim,path())
	if announce or not ok:
		ui.flash(book.t("saved" if ok else "save.error"))
	since_save = 0.
	return ok

func home():
	leave(false)

func exit_game():
	leave(true)

func retry_leave():
	leave(leave_application)

func leave(application:bool,discard:=false):
	if closing:
		return
	leave_application = application
	if not discard and playing and not net.guest and not lab and not save_slot(false):
		ui.show_page("save.failed")
		return
	net.close()
	if not application:
		menu()
		return
	await drain_audio()
	get_tree().quit()

func drain_audio():
	closing = true
	set_process(false)
	set_process_input(false)
	set_process_unhandled_input(false)
	# Stop loop callbacks first. The mixer retires queued playback objects
	# asynchronously, even when the headless driver produces no audible sound.
	for a in [stage.weather.gale,music]+effects:
		if a.finished.is_connected(a.play):
			a.finished.disconnect(a.play)
		a.stop()
		a.stream = null
	var end = Time.get_ticks_msec()+ (500 if DisplayServer.get_name()=="headless" else 140)
	while Time.get_ticks_msec()<end:
		await get_tree().process_frame

func _notification(what):
	if what==NOTIFICATION_WM_CLOSE_REQUEST:
		exit_game()
	if what==NOTIFICATION_APPLICATION_FOCUS_OUT and sim:
		cancel()

func host_local():
	if net.open(sim,false):
		ui.show_page("rights")
	else:
		ui.flash(book.t("netfail"))

func join_local():
	if net.open(sim,true):
		ui.show_page("connecting")
	else:
		ui.flash(book.t("netfail"))

func start_lab():
	if net.peer or not OS.is_debug_build() or lab:
		return
	original = sim
	definitions = book.actions.duplicate(true)
	lab = true
	var copy = Archive.restore(Archive.snapshot(sim),book)
	copy.s.test = true
	activate(copy)
	ui.show_page("admin")

func end_lab():
	book.actions = definitions
	rate = 1.
	lab = false
	if original.happened.is_connected(outcome):
		original.happened.disconnect(outcome)
	activate(original)
	original = null

func adjust(value:float,key:String):
	if not lab:
		return
	if key=="rate":
		rate = clampf(value,1.,10.)
		sim.event("admin",Vector2.ZERO,actor,[key,rate])
	elif not sim.admin(actor,key,value):
		ui.flash(book.t("invalid"))

func edit(id:String,draft:Dictionary):
	if lab and book.valid(id,draft):
		book.actions[id] = draft
		if draft.type=="road":
			sim.roads.rebuild(sim)
		sim.belief.review(actor)
		sim.event("admin",Vector2.ZERO,actor,id)
		ui.show_page("game")
	else:
		ui.flash(book.t("invalid"))

func draft_path()->String:
	return "user://qa_draft.json" if testing else "user://draft.json"

func import_draft():
	if not lab:
		return
	var draft = JSON.parse_string(FileAccess.get_file_as_string(draft_path()))
	if not draft is Dictionary or draft.get("schema")!=1 or draft.get("packages")!=book.versions or not draft.get("actions") is Dictionary:
		ui.flash(book.t("failure"))
		return
	var safe = book.actions.duplicate(true)
	for id in safe:
		var action_data = draft.actions.get(id)
		# Drafts from before the command tree contain no presentation fields.
		if action_data==null and (safe[id].type in ["grove","view","road"] or id in ["core:grade","core:terrace"]):
			continue
		if action_data is Dictionary and not action_data.has("group"):
			action_data.group = safe[id].group
		if not book.valid(id,action_data) or action_data.type!=safe[id].type or action_data.effects!=safe[id].effects:
			ui.flash(book.t("failure"))
			return
		for k in ["cost","radius","power","need"]:
			safe[id][k] = action_data[k]
	book.actions = safe
	sim.roads.rebuild(sim)
	sim.belief.review(actor)
	sim.event("admin",Vector2.ZERO,actor,"import")
	ui.show_page("admin")

func export_draft():
	if not lab:
		return
	var f := FileAccess.open(draft_path(),FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify({schema=1,packages=book.versions,actions=book.actions},"  "))
		f.close()
	ui.flash(book.t("draft" if f else "failure"))

func orchard_lab():
	if not lab:
		return
	var world = Sim.new()
	world.new_world(book,73)
	world.s.test = true
	var m = world.s.folk[0]
	world.act("host","core:hand",world.item(1).p,1)
	world.act("host","core:hand",m.p,1)
	for i in 12:
		world.tick(.1)
	activate(world)
	appoint(m.id)

func appoint(id:int):
	var m = sim.s.folk[id]
	if net.guest:
		net.request("core:patron",m.p,id)
		return
	var err = sim.act(actor,"core:patron",m.p,m.id)
	if err!="":
		ui.flash(book.t(err))

func coast_lab():
	if not lab:
		return
	var world = Sim.new()
	world.new_world(book,73)
	world.s.test = true
	world.s.wood = 100
	world.act("host","core:hut",Vector2(-4,-3))
	for i in 400:
		world.tick(.1)
	world.s.post.index = 1
	world.s.watch.won = 1
	world.admin("host","b",12)
	world.s.hour = .15
	activate(world)
	ui.show_page("atlas")

func village_lab():
	if not lab:
		return
	var world = Sim.new()
	world.new_world(book,73)
	world.s.test = true
	world.s.wood = 40
	world.act("host","core:hut",Vector2(-4,-3))
	for i in 400:
		world.tick(.1)
	for m in world.s.folk:
		m.links.host.b = maxf(9.,m.links.host.b)
	world.belief.review("host")
	var hut = world.s.houses.front()
	world.act("host","life.open",hut.p,hut.id)
	for i in 6000:
		world.tick(.1)
		if world.village.guests(world.s)==world.s.folk.size() and world.s.life.renown>0:
			break
	world.s.hour = .18
	activate(world)
	ui.house_id = hut.id
	ui.show_page("life")

func watch_lab(supply:=false):
	if not lab:
		return
	var world = Sim.new()
	world.new_world(book,73)
	world.admin("host","wood",100)
	for pair in [["core:hut",Vector2(-4,-3)],[world.watch.TOWER,Vector2(0,10)]]:
		if world.act("host",pair[0],pair[1])!="":
			ui.flash(book.t("invalid"))
			return
		for i in 450:
			world.tick(.1)
			if world.s.houses.back().progress>=1:
				break
	world.s.test = true
	world.s.hour = .15
	if supply:
		world.s.council.owned = ["guild","prayer","oil"]
		world.s.post.index = 1
		var m = world.s.folk[0]
		m.links.host.last = -100.
		world.belief.notice(m,"host","r","gift")
		world.act("host","core:patron",m.p,0)
		m.p = Vector2(-3,1)
		world.act("host","core:plant",m.p)
		world.orchard.tend(world,m)
		world.act("host","core:graft",m.p,0)
		world.s.time += world.cfg.ripen
		world.orchard.tick(world)
		world.act("host","core:paved",Vector2.ZERO,-1,{points=PackedVector2Array([Vector2(-4,-1),Vector2(-2,3),Vector2(0,8)])})
		activate(world)
		ui.show_page("watch")
		return
	activate(world)
	order("watch.start")

func equip(id:String):
	ui.show_page("game")
	choose(id)

func flight():
	cancel()
	ui.hud.bar.close()
	tracking = false
	if stage.spirit.active:
		stage.spirit.stop(stage)
	else:
		stage.spirit.enter(stage)
		ui.flash(book.t("flight.help"))

func follow_ship():
	if sim.s.watch.mode=="idle":
		return
	if not net.guest or sim.rights.get("sail",false):
		equip(sim.watch.GUIDE)
	observe_ship()

func observe_ship():
	if sim.s.watch.mode=="idle":
		return
	stage.spirit.stop(stage)
	tracking = true
	stage.focus_id = -1
	stage.distance = 13.5
	stage.pitch = .43
	stage.aim = sim.s.watch.ship
	stage.yaw = sim.s.watch.angle+.86

func order(id:String):
	if net.guest:
		net.request(id,Vector2.ZERO,-1)
		ui.show_page("game")
		return
	var err = sim.act(actor,id,Vector2.ZERO)
	if err!="":
		ui.flash(book.t(err))
	elif id in ["watch.start","watch.provision"]:
		follow_ship()
		ui.flash(book.t("watch.depart"))
	elif id=="watch.abort":
		equip("core:hand")
	else:
		ui.show_page("game")
		ui.flash(book.t(id))

func plot(p:Vector2):
	if net.guest:
		net.request(sim.watch.GUIDE,p,-1)
	else:
		var err = sim.act(actor,sim.watch.GUIDE,p)
		if err!="":
			ui.flash(book.t(err))
			return
	follow_ship()

func choose(id:String):
	if not id in sim.s.players[actor].known:
		ui.flash(book.t("locked"))
		return
	cancel()
	tool = id
	stage.sailing = tool==sim.watch.GUIDE
	if not stage.sailing:
		tracking = false
	ui.update()

func item_help(kind:String)->String:
	return "bar."+kind if kind in ["wood","relic"] else "bar.food"

func tree_at(mouse:Vector2)->int:
	for id in sim.s.orchard:
		var tree = sim.s.orchard[id]
		var y := 1.36 if tree.planted>=0 else .22
		if stage.near_screen(sim.land.world(tree.p)+Vector3.UP*y,mouse,1.42)<INF:
			return id
	return -1

func look(effect:String,mouse:Vector2):
	var person = stage.resident
	if person>=0:
		ui.person = person
		if effect=="follow":
			tracking = false
			stage.spirit.stop(stage)
			stage.focus_id = person
			stage.distance = 6.5
			stage.pitch = .38
		else:
			ui.show_page("island")
		return
	if effect=="follow":
		ui.flash(book.t("bar.target"))
		return
	var ship = sim.s.watch.ship
	if sim.s.watch.mode!="idle" and stage.near_screen(Vector3(ship.x,1.,ship.y),mouse,1.8)<INF:
		ui.show_page("watch")
		return
	var item = sim.item(stage.hover)
	if item:
		ui.flash(book.t(item.kind)+"   ·   "+book.t(item_help(item.kind)))
		return
	var tree_id := tree_at(mouse)
	if tree_id>=0:
		ui.person = tree_id
		ui.show_page("island")
		return
	for b in sim.s.houses:
		if stage.near_screen(sim.land.world(b.p)+Vector3.UP*1.35,mouse,1.65)<INF:
			if b.plan=="core:hut" and b.progress>=1.:
				ui.house_id = b.id
				ui.show_page("life")
				return
			ui.power = b.plan
			ui.show_page("powers")
			return
	ui.flash(book.t("bar.object"))

func cancel():
	cook = -1
	if ui.page=="game" and is_instance_valid(ui.hud) and ui.hud.works:
		ui.hud.works.reset()
	alt_pending = false
	painting = false
	turning = false
	if held>=0:
		if net.guest:
			net.request("cancel",Vector2.ZERO,-1)
		else:
			sim.release(actor)
	held = -1

func action(p:Vector2,target:=-1,options:Dictionary={})->bool:
	if book.actions[tool].type=="land":
		options = ui.hud.works.options()
	if net.guest:
		net.request(tool,p,target,options)
		return true
	var code = sim.act(actor,tool,p,target,options)
	if code!="" and code!="wait":
		ui.flash(book.t(code))
		if not painting:
			sound("no")
	return code==""

func outcome(e:Dictionary):
	if e.kind.begins_with("coast."):
		stage.burst(e.p,Color("79f6dc"),5.)
		if e.kind=="coast.opened":
			sound("quake")
			ui.flash(book.t(e.kind,{name=book.t("coast.name"+str(e.detail)),tool=book.t(sim.coast.TOOLS[e.detail])}))
		else:
			sound("horn")
			ui.flash(book.t(e.kind,{name=book.t("coast.name"+str(e.detail))}))
		last_said = e.time
		return
	if e.kind.begins_with("life."):
		if e.kind=="life.invited":
			ui.flash(book.t("life.invited",{a=book.names[e.detail.a],b=book.names[e.detail.b]}))
			sound("bell")
		elif e.kind=="life.served":
			stage.burst(e.p,Color("ffc272"),1.)
			if e.time-last_said>10. and ui.page=="game":
				ui.flash(sim.village.tell(book,{kind=e.detail.mode,a=e.detail.chef,b=e.detail.guest}))
				last_said = e.time
		else:
			ui.flash(book.t(e.kind))
			sound("build" if e.kind=="life.open" else "bell")
		return
	if e.kind=="road.changed":
		sound("earth")
		return
	if e.kind=="presence":
		if e.actor==actor and e.time-last_said>5:
			ui.flash(book.t("flight."+e.detail.state,{name=book.names[e.detail.id]}))
			last_said = e.time
		return
	if e.kind.begins_with("cargo."):
		ui.flash(book.t(e.kind,{name=book.names[e.detail] if e.detail is int else ""}))
		sound("bell")
		return
	if e.kind.begins_with("orch."):
		if e.kind=="orch.pick" and e.actor==actor and ui.page=="game" and ui.unavailable("core:plant")=="":
			choose("core:plant")
		elif e.kind=="orch.plan" and e.actor==actor:
			choose("core:hand")
		stage.burst(e.p,Color("d9e991") if e.kind!="orch.wood" else Color("ee9551"),1.4)
		sound("grow" if e.kind!="orch.pick" else "bell")
		ui.flash(book.t(e.kind,{name=book.names[e.detail]}))
		last_said = e.time
		return
	if e.kind.begins_with("c."):
		if e.kind=="c.next":
			return
		if e.kind=="c.festival":
			for m in sim.s.folk:
				stage.burst(m.p,Color("ffd58e"),2.4)
		if e.kind=="c.adopt":
			ui.flash(book.t(e.kind,{name=book.t("c."+e.detail)}))
		else:
			ui.flash(book.t("c."+e.detail if e.kind=="c.festival" else e.kind))
		sound("bell")
		return
	if e.kind.begins_with("watch."):
		if e.kind in ["watch.shock","watch.return","watch.calm"]:
			return
		if e.kind=="watch.depart" and net.guest and e.actor==actor:
			follow_ship()
		if e.kind=="watch.saved" and sim.s.watch.cargo==2 and sim.s.watch.rescued==1:
			return
		if e.kind=="watch.course":
			sound("pick")
			return
		if e.kind in ["watch.arrive","watch.aborted"]:
			choose("core:hand")
		if e.kind=="watch.spark":
			stage.weather.flash = 1.
		if e.kind in ["watch.depart","watch.arrive"]:
			sound("horn")
		else:
			sound("quake" if e.kind=="watch.spark" else ("no" if e.kind in ["watch.dark","watch.blocked"] else "bell"))
		ui.flash(book.t("watch.turn" if e.kind=="watch.saved" and sim.s.watch.rafts.is_empty() else e.kind))
		last_said = e.time
	elif e.kind=="action":
		var a = sim.effective(book.actions[e.detail])
		if a.type=="spell" and ui.prefs.shake:
			stage.kick = .08
		sound(a.sfx)
		stage.burst(e.p,Color("d79fff") if "scare" in a.effects else Color("ffdb68"),a.radius)
	elif e.kind in ["pick","drop"]:
		sound("pick")
	elif e.kind in ["unlock","done"]:
		if e.kind=="unlock" and e.actor!=actor:
			return
		if e.kind=="unlock":
			ui.discoveries[e.detail] = Time.get_ticks_msec()+60000
		ui.flash(book.t(e.kind,{name=book.t(e.detail)}))
		sound("bell")
		stage.burst(e.p,Color("87ffd1"),3.)
		last_said = e.time
	elif e.kind=="recycle":
		sound("build")
		stage.burst(e.p,Color("eb9942"),2.)
		ui.flash(book.t("recycle"))
	elif e.kind in ["postwake","postmeal","postride","letter","postdone"]:
		sound("bell")
		ui.flash(book.t(e.kind))
		stage.burst(e.p,Color("ffcc63"),3.)
	elif e.kind in ["stock","found","gift","poke","lost","panic","home","blocked"]:
		stage.burst(e.p,Color("95ffe0") if e.kind in ["gift","home","stock","found"] else Color("ffa5da"),1.)
		if e.time-last_said>6 or e.kind=="found":
			ui.flash(book.t("orch.gift",{name=book.names[e.detail]}) if e.kind=="gift" else book.t(e.kind))
			sound("laugh" if e.kind!="found" else "bell")
			last_said = e.time

func _input(event):
	if not sim or not ui.overlay:
		return
	if event is InputEventKey and not event.echo:
		if event.keycode==switch_key:
			if not event.pressed and alt_pending and ui.page=="game":
				ui.hud.bar.switch_bar()
			alt_pending = event.pressed and ui.page=="game" and not event.ctrl_pressed and not event.shift_pressed
			return
		alt_pending = false
	if event is InputEventMouseButton and event.pressed:
		alt_pending = false
	if event is InputEventKey and event.pressed and not event.echo:
		if event.alt_pressed:
			return
		if event.keycode==KEY_ESCAPE:
			ui.back()
			get_viewport().set_input_as_handled()
			return
		if event.keycode==KEY_F3 and playing and not net.peer and OS.is_debug_build():
			if lab:
				ui.show_page("game" if ui.page=="admin" else "admin")
			else:
				start_lab()
			return
		if event.keycode in [KEY_J,KEY_I,KEY_TAB,KEY_R,KEY_L,KEY_M] and (ui.page=="game" or ui.page in ui.SECTIONS):
			var section = {KEY_M:"atlas",KEY_L:"life",KEY_J:"watch",KEY_I:"island",KEY_TAB:"powers",KEY_R:"council"}[event.keycode]
			if section=="powers" and ui.page=="game":
				ui.power = tool
			if section=="island" and stage.resident>=0:
				ui.person = stage.resident
			ui.show_page("game" if ui.page==section else section)
			get_viewport().set_input_as_handled()
			return
		if event.keycode>=KEY_0 and event.keycode<=KEY_9 and ui.page in ["powers","game"]:
			var n := (int(event.keycode)-KEY_0+9)%10
			if ui.page=="powers":
				ui.assign(n)
			else:
				ui.activate_slot(n)
			get_viewport().set_input_as_handled()
			return
		if ui.page!="game":
			return
		var works = ui.hud.works
		if works.mode=="road" and event.keycode in [KEY_ENTER,KEY_KP_ENTER,KEY_DELETE]:
			works.commit(event.keycode==KEY_DELETE)
			return
		if works.mode=="land" and event.ctrl_pressed and event.keycode in [KEY_Z,KEY_Y] and not net.guest:
			works.undo(event.keycode==KEY_Y)
			return
		if event.keycode==KEY_V:
			flight()
			return
		if event.keycode==KEY_H:
			follow_ship()
		if event.keycode in [KEY_G,KEY_F,KEY_HOME]:
			stage.spirit.stop(stage)
			tracking = false
		if event.keycode==KEY_F2:
			ui.hud.bar.close()
			ui.overlay.visible = not ui.overlay.visible
			ui.toast.visible = ui.overlay.visible and not ui.toast.text.is_empty()
		if event.keycode==KEY_F5:
			save_slot()
		if event.keycode==KEY_F:
			stage.focus_id = stage.resident
			if stage.focus_id>=0:
				stage.distance = 6.
		if event.keycode==KEY_G:
			stage.focus_id = -1
			var goal:Vector2 = sim.s.post.p
			if sim.s.shards<3:
				for x in sim.s.items:
					if x.kind=="relic":
						goal = x.p
						break
			stage.aim = goal
			stage.yaw = atan2(-goal.x,-goal.y)
			stage.pitch = .77
			stage.distance = 16
		if event.keycode==KEY_HOME:
			stage.focus_id = -1
			stage.aim = Vector2.ZERO
			stage.distance = 22.

	if ui.page!="game":
		return
	if event is InputEventMouseButton and event.pressed:
		# Let a different HUD control receive the click, but never pass this
		# dismissal to the world, even if the last hover target was stale.
		dismiss_click = ui.hud.bar.current!="" and not ui.hud.bar.blocks(event.position) and event.button_index in [MOUSE_BUTTON_LEFT,MOUSE_BUTTON_RIGHT]
		if dismiss_click:
			ui.hud.bar.close()
	if event is InputEventMouseMotion and turning:
		turn_distance += event.relative.length()
		if turn_distance<4.:
			return
		if stage.spirit.active:
			stage.spirit.heading -= event.relative.x*.004*ui.prefs.speed
			stage.spirit.tilt += event.relative.y*.004*ui.prefs.speed
			return
		stage.yaw -= event.relative.x*.006*ui.prefs.speed
		stage.pitch += event.relative.y*.005*ui.prefs.speed
	if event is InputEventMouseButton and not event.pressed:
		if event.button_index==(MOUSE_BUTTON_LEFT if ui.prefs.swap else MOUSE_BUTTON_RIGHT):
			if turning and turn_distance<4. and not get_viewport().gui_get_hovered_control() and not ui.hud.bar.blocks(event.position):
				choose("core:hand")
			turning = false
		if event.button_index==(MOUSE_BUTTON_RIGHT if ui.prefs.swap else MOUSE_BUTTON_LEFT):
			painting = false
			ui.hud.works.drag = -1
			if held>=0:
				stage.pick(event.position)
				if stage.valid and not ui.hud.bar.blocks(event.position) and not get_viewport().gui_get_hovered_control():
					var drop = stage.point
					if sim.s.post.mode=="hungry" and stage.near_screen(sim.land.world(sim.s.post.p)+Vector3.UP, event.position,1.3)<INF:
						drop = sim.s.post.p
					action(drop,held)
					held = -1
				else:
					cancel()

func _unhandled_input(event):
	if not sim or ui.page!="game" or not event is InputEventMouseButton or not event.pressed:
		return
	if dismiss_click or ui.hud.bar.blocks(event.position):
		return
	if stage.spirit.active and event.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
		stage.spirit.speed = clampf(stage.spirit.speed*(1.25 if event.button_index==MOUSE_BUTTON_WHEEL_UP else .8),1.,20.)
	elif event.button_index==MOUSE_BUTTON_WHEEL_UP:
		stage.distance *= .86
	elif event.button_index==MOUSE_BUTTON_WHEEL_DOWN:
		stage.distance *= 1.16
	elif event.button_index==(MOUSE_BUTTON_LEFT if ui.prefs.swap else MOUSE_BUTTON_RIGHT):
		turn_distance = 0.
		turning = true
	elif event.button_index==(MOUSE_BUTTON_RIGHT if ui.prefs.swap else MOUSE_BUTTON_LEFT):
		stage.pick(event.position)
		stage.update_hover(sim,event.position)
		if stage.valid and ui.hud.works.click(event):
			return
		var selected = book.actions[tool]
		if "invite" in selected.effects:
			if stage.resident<0:
				ui.flash(book.t("bar.target"))
			elif cook<0:
				cook = stage.resident
				ui.update()
			elif action(sim.s.folk[stage.resident].p,stage.resident,{chef=cook}):
				choose("core:hand")
			return
		if "graft" in selected.effects:
			var id := tree_at(event.position)
			if id>=0:
				action(sim.s.orchard[id].p,id)
			else:
				ui.flash(book.t("cargo.no"))
			return
		if selected.type=="grove" and "appoint" in selected.effects:
			if stage.resident<0:
				ui.flash(book.t("bar.target"))
			else:
				appoint(stage.resident)
			return
		if selected.type=="view":
			look(selected.effects[0],event.position)
			return
		if stage.sailing:
			for p in sim.s.watch.rafts:
				if stage.near_screen(Vector3(p.x,1.,p.y),event.position,1.3)<INF:
					action(p)
					return
		if tool=="core:hand" and event.shift_pressed and not net.guest and stage.valid:
			var code = sim.recycle(actor,stage.point)
			if not code.is_empty():
				ui.flash(book.t(code))
		elif tool=="core:hand" and stage.hover>=0:
			if action(sim.item(stage.hover).p,stage.hover):
				held = stage.hover
		elif tool=="core:hand" and stage.resident>=0:
			action(sim.s.folk[stage.resident].p)
		elif stage.valid:
			action(stage.point)
			painting = book.actions[tool].type=="land"

func _process(dt:float):
	if not sim:
		return
	frame_ms = lerpf(frame_ms,dt*1000,.1)
	stage.weather.motion.sample(sim.s.watch,dt,rate)
	var active:bool = ui.page=="game"
	if active:
		var keys = [[KEY_W,KEY_A,KEY_S,KEY_D],[KEY_Z,KEY_Q,KEY_S,KEY_D],[KEY_UP,KEY_LEFT,KEY_DOWN,KEY_RIGHT]][ui.prefs.layout]
		var motion = Vector2(int(Input.is_key_pressed(keys[3]))-int(Input.is_key_pressed(keys[1])),int(Input.is_key_pressed(keys[2]))-int(Input.is_key_pressed(keys[0])))
		if tracking:
			stage.aim = stage.weather.motion.point
		if not stage.spirit.active and motion!=Vector2.ZERO:
			tracking = false
			stage.focus_id = -1
			stage.aim += motion.normalized().rotated(-stage.yaw)*stage.distance*.62*dt*ui.prefs.speed
		if stage.focus_id>=0:
			stage.aim = stage.aim.lerp(sim.s.folk[stage.focus_id].p,1.-exp(-dt*6))
		if stage.spirit.active:
			var lift := 0. if ui.hud.works.mode=="road" else float(Input.is_key_pressed(KEY_SPACE))-float(Input.is_key_pressed(KEY_CTRL))
			stage.spirit.move(self,motion,lift,dt)
		else:
			stage.orbit(dt)
		var mouse := get_viewport().get_mouse_position()
		stage.pick(mouse)
		stage.update_hover(sim,mouse)
		net.mouse = stage.aim if stage.spirit.active and held<0 else stage.point
		var over:bool = get_viewport().gui_get_hovered_control()!=null or ui.hud.bar.blocks(mouse) or ui.hud.bar.current!=""
		Input.mouse_mode = Input.MOUSE_MODE_HIDDEN if not over and stage.valid and not stage.spirit.active else Input.MOUSE_MODE_VISIBLE
		stage.valid = stage.valid and not over
		if over:
			painting = false
		ui_interval += dt
		if ui_interval>.1:
			ui_interval = 0
			ui.update()
	elif not playing:
		stage.yaw = -.17+.13*sin(stage.time*.18)
		stage.orbit(dt)
	if playing and not net.guest and (active or net.peer):
		accumulator += minf(.25,dt)*rate
		while accumulator>=.1:
			accumulator -= .1
			sim.tick(.1)
		since_save += dt
		if since_save>60 and not lab:
			save_slot(false)
	if active and painting and stage.valid and Time.get_ticks_msec()-stage.last_brush>155:
		action(stage.point)
	if active:
		stage.brush_size = ui.hud.works.radius
	stage.show_world(sim,dt,actor,tool,held,active and ui.overlay.visible,net)

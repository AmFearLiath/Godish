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
var wood_guide := false
var moving := -1
var captured := false
var capture_origin := Vector2.ZERO
var plane_height := 0.
var terrain_mode := false
var last_sound := {}
var samples := {}
var menu_variant := 0
const CUES = ["menu","open","close","pick","drop","earth","build","no","grow","laugh","bell","quake","horn"]
var last_stroke := 0
var cook := -1
var alt_pending := false
var switch_key := KEY_ALT
var turn_distance := 0.
var turning := false
var dismiss_click := false
var assign_role := ""
var candidate := -1
var grip := Vector2.ZERO
var motion_samples := []
var painting := false
var tracking := false
var playing := false
var lab := false
var workshop = preload("res://workshop.gd").new()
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
	if closing or effects.is_empty() or key not in CUES:
		return
	var menu_bus := key in ["menu","open","close"]
	var gain:float = ui.prefs.menu_fx if menu_bus else ui.prefs.fx
	var now := Time.get_ticks_msec()
	var cooldown:int = {"earth":175,"bell":490,"build":230,"horn":1200}.get(key,55)
	if gain<=0 or not ui.prefs.sound or now-last_sound.get(key,-2000)<cooldown:
		return
	last_sound[key] = now
	if key=="menu":
		menu_variant = (menu_variant+1)%3
		key += str(menu_variant)
	if not samples.has(key):
		samples[key] = load("res://assets/"+key+".wav")
	var player = effects[channel]
	channel = (channel+1)%effects.size()
	player.stream = samples[key]
	player.volume_db = (-10 if key=="earth" else -6)+linear_to_db(gain/85.)
	player.pitch_scale = randf_range(.97,1.03)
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
	ui.design = sim.Monument.blueprint()
	ui.person = 0
	stage.resident = -1
	accumulator = 0.
	actor = who
	ui.discoveries.clear()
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
	terrain_mode = false
	stage.turn = 0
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
	if lab:
		end_lab()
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
	if not lab and net.open(sim,false):
		ui.show_page("rights")
	else:
		ui.flash(book.t("netfail"))

func join_local():
	if net.open(sim,true):
		ui.show_page("connecting")
	else:
		ui.flash(book.t("netfail"))

func start_lab():
	if not playing or net.peer or not OS.is_debug_build() or lab or sim.s.test:
		return
	cancel()
	var copy = Archive.restore(Archive.snapshot(sim),book)
	if not copy:
		ui.flash(book.t("failure"))
		return
	copy.last = sim.last.duplicate()
	workshop.checkpoint.clear()
	workshop.history.clear()
	for e in sim.s.events:
		workshop.log_entry(e)
	workshop.person = 0
	workshop.seed = sim.s.seed
	ui.admin_tab = 0
	ui.filter = ""
	original = sim
	definitions = book.actions.duplicate(true)
	lab = true
	copy.s.test = true
	activate(copy)
	workshop.record(sim,"start")
	ui.show_page("admin")

func end_lab():
	if not lab:
		return
	workshop.checkpoint.clear()
	workshop.history.clear()
	book.actions = definitions
	rate = 1.
	lab = false
	if original.happened.is_connected(outcome):
		original.happened.disconnect(outcome)
	activate(original)
	original = null

func adjust(value:float,key:String):
	if not workshop.allowed(self) or not is_finite(value):
		return
	if key=="rate":
		rate = clampf(value,0.,20.)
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
		if action_data==null and (safe[id].type in ["grove","view","road","build","wild"] or id in ["core:grade","core:terrace"]):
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
	workshop.command(self,"scenario","orchard")

func appoint(id:int):
	var m = sim.s.folk[id]
	if net.guest:
		net.request("core:patron",m.p,id)
		return
	var err = sim.act(actor,"core:patron",m.p,m.id)
	if err!="":
		ui.flash(book.t(err))

func coast_lab():
	workshop.command(self,"scenario","coast")

func village_lab():
	workshop.command(self,"scenario","kitchen")

func watch_lab(supply:=false):
	workshop.command(self,"scenario","cargo" if supply else "voyage/0")

func equip(id:String):
	ui.show_page("game")
	choose(id)

func cursor_position()->Vector2:
	return get_viewport().get_visible_rect().size*.5 if captured else get_viewport().get_mouse_position()

func free_pointer():
	if captured:
		captured = false
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		if not testing:
			get_viewport().warp_mouse(capture_origin)

func terrain_action(ctrl:bool,shift:bool,alt:bool)->String:
	if not terrain_mode:
		return tool
	if alt and "core:grade" in sim.s.players[actor].known:
		return "core:grade"
	if shift:
		return "core:flat"
	if ctrl:
		return "core:down"
	return "core:up"

func terrain_brush():
	if not terrain_mode:
		return tool
	return terrain_action(Input.is_key_pressed(KEY_CTRL),Input.is_key_pressed(KEY_SHIFT),Input.is_key_pressed(KEY_ALT))

func rotate_site(step:int):
	stage.turn = wrapi(stage.turn+step,0,16)
	sound("menu")
	ui.update()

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

func show_timber():
	if net.guest and not sim.rights.get("hand",false):
		ui.flash(book.t("denied"))
		return
	equip("core:hand")
	stage.spirit.stop(stage)
	stage.focus_id = -1
	tracking = false
	wood_guide = true
	frame_timber()

func frame_timber():
	var x = sim.bundle()
	var p:Vector2 = x.get("p",Vector2.ZERO)
	stage.aim = p*.5
	stage.yaw = 0.
	stage.pitch = 1.06
	stage.distance = maxf(17.,p.length()*2.2)
	if not x:
		ui.flash(book.t("wood.wait"))

func choose(id:String):
	if not id in sim.s.players[actor].known:
		ui.flash(book.t("locked"))
		return
	cancel()
	tool = id
	terrain_mode = id=="core:up"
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
	if not inspect_house(mouse):
		ui.flash(book.t("bar.object"))

func inspect_house(mouse:Vector2)->bool:
	var id := house_at(mouse)
	if id<0:
		return false
	ui.house_id = id
	ui.show_page("inspect")
	return true

func house_at(mouse:Vector2)->int:
	var nearest := INF
	var id := -1
	for b in sim.s.houses:
		var distance = stage.near_screen(sim.land.world(b.p)+Vector3.UP*(.35+1.05*b.progress),mouse,1.45)
		if distance<nearest:
			id = b.id
			nearest = distance
	return id

func assign_site(mouse:Vector2):
	var id := house_at(mouse)
	var b = sim.craft.house(sim.s,id)
	if not b or not sim.settlers.opening(sim.s,b,assign_role,ui.person):
		ui.flash(book.t("town.wrong"))
		return
	var code = sim.act(actor,"town."+assign_role,Vector2.ZERO,ui.person,{house=id})
	if code=="":
		assign_role = ""
		ui.update()
	else:
		ui.flash(book.t(code))

func cancel():
	if stage:
		stage.draft = {}
	assign_role = ""
	candidate = -1
	if sim:
		sim.settlers.held = -1
	free_pointer()
	if stage and stage.wilderness and stage.wilderness.held>=0:
		stage.wilderness.release()
	if stage:
		stage.improved_preview = false
	moving = -1
	wood_guide = false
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

func action(p:Vector2,target:=-1,options:Dictionary={},override_id:="")->bool:
	var id:String = tool if override_id=="" else override_id
	if book.actions[id].type=="land":
		var works = ui.hud.works
		if works.paint>=0 and not net.guest:
			var err = sim.ground.paint(sim,p,works.paint,works.radius,not painting)
			if not painting:
				sound("earth" if err=="" else "no")
			return err==""
		options = works.options()
		if terrain_mode and id=="core:grade":
			options.height = plane_height
	elif book.actions[id].type=="build":
		options = {turn=stage.turn}
	elif id in sim.wild.BRUSH:
		options = {radius=ui.hud.works.radius}
	if net.guest:
		net.request(id,p,target,options)
		return true
	var code = sim.act(actor,id,p,target,options)
	if code!="" and code!="wait":
		ui.flash(book.t(code))
		if not painting:
			sound("no")
	return code==""

func outcome(e:Dictionary):
	if lab:
		workshop.log_entry(e)
		if workshop.quiet:
			return
	if e.kind.begins_with("mon."):
		if e.kind=="mon.complete":
			ui.celebrate(book.t("mon.complete",{name=book.t("mon."+e.detail+".title")}))
		elif e.kind=="mon.remove":
			ui.flash(book.t("mon.reset"))
		elif e.kind=="mon.piece":
			var b = sim.s.monument
			if b and b.done>0:
				ui.flash(book.t(e.kind,{name=book.names[e.detail],part=book.t("mon."+b.parts[b.done-1]),n=b.done,v=b.parts.size()}))
		else:
			ui.flash(book.t(e.kind))
		stage.burst(e.p,Color("ff8751") if sim.s.monument.get("vow")=="rule" else Color("94eaca"),1.8)
		sound("bell" if e.kind=="mon.complete" else "build")
		return
	if e.kind.begins_with("brack."):
		var name_tag = book.names[e.detail] if e.detail is int else ""
		if e.kind!="brack.seek":
			ui.flash(book.t(e.kind,{name=name_tag}))
			var cold = e.kind in ["brack.drive","brack.tithe"]
			stage.burst(e.p,Color("ff6435") if cold else Color("81edca"),1.4)
			sound("horn" if cold else "bell")
		return
	if e.kind.begins_with("toll."):
		if e.kind=="toll.witness":
			ui.flash(book.t("toll."+sim.s.toll.deed,{name=book.names[e.detail]}))
			stage.burst(e.p,Color("bdd9be"),1.1)
		elif e.kind=="toll.store":
			ui.flash(book.t("toll.store"))
		elif e.kind=="toll.rung":
			stage.burst(e.p,Color("ff8250") if e.detail=="levy" else Color("ffd889"),2.4)
		if e.kind!="toll.end":
			sound("horn" if e.kind=="toll.nest" else ("earth" if e.kind=="toll.rock" else "bell"))
		return
	if e.kind.begins_with("town."):
		if e.kind=="town.drop":
			stage.toss(e.detail,e.p)
			return
		var text = book.t("town.feed.done" if e.kind=="town.feed" else e.kind,{name=book.names[e.detail] if e.detail is int else ""})
		if e.kind in ["town.job","town.home"]:
			var building = sim.craft.house(sim.s,sim.s.folk[e.detail].get(e.kind.get_slice(".",1),-1))
			text = book.t("town.chosen",{name=book.names[e.detail],site=book.t(building.plan) if building else book.t("town.free")})
		if e.kind in ["town.holm","town.egg","town.arrive"]:
			ui.celebrate(text)
			sound("horn" if e.kind=="town.holm" else "bell")
			stage.burst(e.p,Color("ffd477"),2.)
		else:
			ui.flash(text)
			sound("earth" if e.kind=="town.splash" else "pick")
		return
	if e.kind.begins_with("wild."):
		if e.detail is Array:
			stage.wilderness.fall(stage,e.detail,e.kind!="wild.erase")
		elif e.kind=="wild.moved":
			stage.wilderness.settle(stage,e.detail)
		stage.burst(e.p,Color("d4db8b"),1.4)
		sound("grow" if e.kind=="wild.grow" else ("build" if e.kind=="wild.wood" else "earth"))
		if e.kind!="wild.grow" or not painting:
			ui.flash(book.t(e.kind))
		return
	if e.kind.begins_with("craft."):
		var transport = e.kind in ["craft.load","craft.stored"]
		var key = e.kind if transport else e.kind+".done"
		var person = transport or e.kind in sim.craft.PEOPLE
		ui.flash(book.t(key,{name=book.names[e.detail] if person else ""}))
		sound("grow" if person and not transport else "build")
		stage.burst(e.p,Color("ffe1ad"),1.)
		return
	elif e.kind.begins_with("seat."):
		if e.kind in ["seat.arrive","seat.learn"]:
			ui.celebrate(book.t(e.kind))
		else:
			ui.flash(book.t(e.kind))
		sound("horn" if e.kind=="seat.arrive" else "bell")
		stage.burst(e.p,Color("ffc272"),2.)
		last_said = e.time
		return
	if e.kind.begins_with("coast."):
		stage.burst(e.p,Color("79f6dc"),5.)
		if e.kind=="coast.opened":
			sound("quake")
			ui.celebrate(book.t(e.kind,{name=book.t("coast.name"+str(e.detail)),tool=book.t(sim.coast.TOOLS[e.detail])+"  +  "+book.t(sim.coast.PLANS_EXTRA[e.detail])}))
		else:
			sound("horn")
			ui.celebrate(book.t(e.kind,{name=book.t("coast.name"+str(e.detail))}))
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
		if e.kind in ["watch.arrive","watch.aborted"] and tool==sim.watch.GUIDE:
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
		sound(e.kind)
	elif e.kind in ["unlock","done"]:
		if e.kind=="unlock" and e.actor!=actor:
			return
		if e.kind=="unlock":
			ui.discoveries[e.detail] = Time.get_ticks_msec()+60000
		var label = book.t(e.detail)
		var first:bool = ui.hero_frame!=Engine.get_process_frames()
		ui.celebrate(book.t(e.kind,{name=label}),"ui.acquired" if e.kind=="unlock" else "ui.achievement",label if e.kind=="unlock" else "")
		if first:
			sound("bell")
		if e.kind=="done" or first:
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
	elif e.kind=="stock" and e.actor==actor:
		var tasks = book.council.requests(sim.s.council)
		var count = book.council.count(sim.s.council,"stock")
		if tasks.has("stock") and count<tasks.stock:
			if not net.guest:
				count += 1
			wood_guide = count<tasks.stock
			ui.flash(book.t("wood.delivered",{n=count,max=int(tasks.stock)}))
		else:
			wood_guide = false
			ui.flash(book.t("stock"))
		stage.burst(e.p,Color("ffc672"),1.8)
		sound("build")
	elif e.kind in ["found","gift","poke","lost","panic","home","blocked"]:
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
			if candidate>=0 or assign_role!="" or stage.draft:
				cancel()
				return
			ui.back()
			get_viewport().set_input_as_handled()
			return
		if event.keycode==KEY_F3 and playing and not net.peer and OS.is_debug_build():
			if lab:
				ui.show_page("game" if ui.page=="admin" else "admin")
			else:
				start_lab()
			return
		if event.keycode==KEY_O and ui.page in ["game","build","monument","inspect"]:
			ui.show_page("game" if ui.page=="monument" else "monument")
			get_viewport().set_input_as_handled()
			return
		if ui.page=="monument" and event.keycode in [KEY_Q,KEY_E]:
			ui.architect.rotate_view(-1 if event.keycode==KEY_Q else 1)
			get_viewport().set_input_as_handled()
			return
		if event.keycode in [KEY_C,KEY_X,KEY_N] and ui.page in ["game","inspect","story","mine","brack"]:
			var dest:String = {KEY_C:"story",KEY_X:"mine",KEY_N:"brack"}[event.keycode]
			ui.show_page("game" if ui.page in ["story","mine","brack"] and ui.ballad.tab==dest else dest)
			get_viewport().set_input_as_handled()
			return
		if event.keycode in [KEY_J,KEY_I,KEY_TAB,KEY_R,KEY_L,KEY_M] and (ui.page in ["game","inspect","story","mine","brack"] or ui.page in ui.SECTIONS):
			var section = {KEY_M:"atlas",KEY_L:"life",KEY_J:"watch",KEY_I:"island",KEY_TAB:"powers",KEY_R:"council"}[event.keycode]
			if section=="powers" and ui.page=="game":
				ui.power = tool
			if section=="island" and ui.page=="game" and stage.resident>=0:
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
		if event.keycode==KEY_T and not net.guest:
			works.toggle_paint()
			return
		if event.keycode==KEY_B:
			ui.build_catalogue()
			return
		if event.keycode==KEY_P:
			ui.use("core:trail")
			return
		if (works.mode=="build" or stage.draft) and event.keycode in [KEY_Q,KEY_E]:
			rotate_site(-1 if event.keycode==KEY_Q else 1)
			return
		if works.mode=="road" and event.keycode in [KEY_ENTER,KEY_KP_ENTER,KEY_DELETE]:
			works.commit(event.keycode==KEY_DELETE)
			return
		if works.mode=="land" and event.ctrl_pressed and event.keycode in [KEY_Z,KEY_Y] and not net.guest:
			works.undo(event.keycode==KEY_Y)
			return
		if event.keycode==KEY_K:
			show_timber()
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
			ui.hero.hide()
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
	if event is InputEventMouseMotion and not turning:
		if candidate>=0 and not net.guest:
			drag_person(event.position)
		else:
			ui.hud.bar.point_motion(event.position)
	if event is InputEventMouseMotion and turning:
		turn_distance += event.relative.length()
		if turn_distance<4.:
			return
		if stage.spirit.active:
			if not captured:
				captured = true
				Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
			stage.spirit.heading -= event.relative.x*.004*ui.prefs.speed
			stage.spirit.tilt += event.relative.y*.004*ui.prefs.speed
			return
		stage.yaw -= event.relative.x*.006*ui.prefs.speed
		stage.pitch += event.relative.y*.005*ui.prefs.speed
	if event is InputEventMouseButton and not event.pressed:
		if event.button_index==(MOUSE_BUTTON_LEFT if ui.prefs.swap else MOUSE_BUTTON_RIGHT):
			free_pointer()
			if turning and turn_distance<4. and not get_viewport().gui_get_hovered_control() and not ui.hud.bar.blocks(event.position):
				choose("core:hand")
			turning = false
		if event.button_index==(MOUSE_BUTTON_RIGHT if ui.prefs.swap else MOUSE_BUTTON_LEFT):
			painting = false
			ui.hud.works.drag = -1
			if candidate>=0:
				release_person(event.position,event.ctrl_pressed)
				return
			if stage.wilderness.held>=0:
				stage.pick(event.position)
				if stage.valid and not ui.hud.bar.blocks(event.position) and not get_viewport().gui_get_hovered_control():
					action(stage.point,stage.wilderness.held,{},"core:liftwild")
				stage.wilderness.release()
				return
			if held>=0:
				stage.pick(event.position)
				if stage.valid and not ui.hud.bar.blocks(event.position) and not get_viewport().gui_get_hovered_control():
					var drop = stage.point
					if sim.item(held).get("kind")=="wood":
						var yard = sim.craft.house(sim.s,house_at(event.position))
						if yard and yard.plan=="core:yard" and yard.progress>=1.:
							drop = yard.p
					if sim.item(held).get("kind") in ["wood","relic"] and stage.near_screen(sim.land.world(Vector2.ZERO),event.position,.85)<INF:
						drop = Vector2.ZERO
					if sim.s.post.mode=="hungry" and stage.near_screen(sim.land.world(sim.s.post.p)+Vector3.UP, event.position,1.3)<INF:
						drop = sim.s.post.p
					action(drop,held)
					held = -1
					if wood_guide and not net.guest:
						frame_timber()
				else:
					cancel()

func _unhandled_input(event):
	if ui.page=="inspect" and event is InputEventMouseButton and event.pressed and event.button_index in [MOUSE_BUTTON_LEFT,MOUSE_BUTTON_RIGHT]:
		ui.back()
		get_viewport().set_input_as_handled()
		return
	if not sim or ui.page!="game" or not event is InputEventMouseButton or not event.pressed:
		return
	if dismiss_click or ui.hud.bar.blocks(event.position):
		return
	if captured:
		return
	if tool in sim.wild.BRUSH and event.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
		ui.hud.works.controls.radius.value += .3 if event.button_index==MOUSE_BUTTON_WHEEL_UP else -.3
	elif stage.spirit.active and event.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
		stage.spirit.speed = clampf(stage.spirit.speed*(1.25 if event.button_index==MOUSE_BUTTON_WHEEL_UP else .8),1.,20.)
	elif event.button_index==MOUSE_BUTTON_WHEEL_UP:
		stage.distance *= .86
	elif event.button_index==MOUSE_BUTTON_WHEEL_DOWN:
		stage.distance *= 1.16
	elif event.button_index==(MOUSE_BUTTON_LEFT if ui.prefs.swap else MOUSE_BUTTON_RIGHT):
		capture_origin = event.position
		turn_distance = 0.
		turning = true
	elif event.button_index==(MOUSE_BUTTON_RIGHT if ui.prefs.swap else MOUSE_BUTTON_LEFT):
		stage.pick(event.position)
		stage.update_hover(sim,event.position)
		if stage.draft:
			var code = sim.act(actor,"mon.plan",stage.point,-1,{plan=stage.draft,turn=stage.turn}) if stage.valid else "uneven"
			if code=="":
				cancel()
			else:
				ui.flash(book.t(code))
			return
		if assign_role!="":
			assign_site(event.position)
			return
		if wood_guide:
			var x = sim.bundle()
			if x and stage.near_screen(sim.land.world(x.p)+Vector3.UP*.4,event.position,.74)<INF:
				stage.hover = x.id
				stage.resident = -1
		if moving>=0:
			if stage.valid:
				var result = sim.act(actor,"craft.move",stage.point,moving,{turn=stage.turn})
				if result=="":
					choose("core:hand")
				else:
					ui.flash(book.t(result))
			return
		if stage.valid and ui.hud.works.click(event):
			return
		var selected = book.actions[tool]
		if tool in sim.wild.TOOLS:
			handle_wild(event.position,true)
			return
		if "invite" in selected.effects:
			if stage.resident<0:
				ui.flash(book.t("bar.target"))
			elif cook<0:
				cook = stage.resident
				ui.update()
			elif action(sim.s.folk[stage.resident].p,stage.resident,{chef=cook}):
				cook = -1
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
		if tool=="core:hand" and event.ctrl_pressed and not net.guest and handle_wild(event.position,false,true):
			return
		if tool=="core:hand" and event.shift_pressed and not net.guest and stage.valid:
			var code = sim.recycle(actor,stage.point)
			if not code.is_empty():
				ui.flash(book.t(code))
		elif tool=="core:hand" and stage.hover>=0:
			if action(sim.item(stage.hover).p,stage.hover):
				held = stage.hover
		elif tool=="core:hand" and stage.on_stag(sim,event.position) and stage.resident<0:
			ui.show_page("brack")
		elif tool=="core:hand" and stage.belfry.visible and stage.near_screen(stage.belfry.to_global(Vector3.UP*1.35),event.position,.54)<INF:
			ui.show_page("story")
		elif tool=="core:hand" and stage.resident>=0:
			candidate = stage.resident
			grip = event.position
			motion_samples = [[Time.get_ticks_msec(),stage.point]]
		elif tool=="core:hand" and stage.on_monument(sim,event.position):
			ui.show_page("monument")
		elif tool=="core:hand" and inspect_house(event.position):
			return
		elif tool=="core:hand" and not net.guest and handle_wild(event.position,false):
			return
		elif stage.valid:
			plane_height = clampf(sim.land.height(stage.point),-2.,7.)
			action(stage.point,-1,{},terrain_action(event.ctrl_pressed,event.shift_pressed,event.alt_pressed))
			painting = selected.type=="land" or tool in sim.wild.BRUSH
			last_stroke = Time.get_ticks_msec()

func drag_person(mouse:Vector2):
	if sim.settlers.held<0:
		if mouse.distance_to(grip)<8.:
			return
		if not sim.settlers.available(sim,sim.s.folk[candidate]):
			ui.flash(book.t("town.busy"))
			candidate = -1
			return
		sim.settlers.held = candidate
		sound("pick")
	stage.pick(mouse)
	if stage.valid:
		var now = Time.get_ticks_msec()
		motion_samples.append([now,stage.point])
		while motion_samples.size()>1 and now-motion_samples[0][0]>120:
			motion_samples.pop_front()

func throw_target()->Vector2:
	var end:Vector2 = stage.point
	var now = Time.get_ticks_msec()
	if motion_samples and now-motion_samples.back()[0]<70:
		var v:Vector2 = (end-motion_samples[0][1])*1000./maxf(35.,now-motion_samples[0][0])
		end += v.normalized()*clampf((v.length()-16.)*.16,0.,8.)
	return end.clamp(Vector2.ONE*-31.,Vector2.ONE*31.)

func release_person(mouse:Vector2,help:=false):
	var who := candidate
	candidate = -1
	if sim.settlers.held<0:
		if mouse.distance_to(grip)<8.:
			ui.person = who
			ui.house_id = -1
			ui.show_page("inspect")
		return
	sim.settlers.held = -1
	stage.pick(mouse)
	if not stage.valid or ui.hud.bar.blocks(mouse) or get_viewport().gui_get_hovered_control():
		return
	var code = sim.act(actor,"town.help",stage.point,who,{house=house_at(mouse)}) if help else sim.act(actor,"town.drop",throw_target(),who)
	if code!="":
		ui.flash(book.t(code))

func handle_wild(mouse:Vector2,explicit:bool,harvest:=false)->bool:
	var wild = stage.wilderness
	var id = wild.nearest(stage,mouse)
	if id<0:
		if explicit:
			ui.flash(book.t("wild.target"))
		return false
	if harvest:
		if "core:harvest" in sim.s.players.host.known:
			action(wild.shown[id][1],id,{},"core:harvest")
		else:
			ui.flash(book.t("craft.first"))
	elif tool in ["core:hand","core:liftwild"]:
		wild.lift(stage,id)
		sound("pick")
	else:
		action(wild.shown[id][1],id)
	return true

func _process(dt:float):
	if not sim:
		return
	frame_ms = lerpf(frame_ms,dt*1000,.1)
	stage.weather.motion.sample(sim.s.watch,dt,rate)
	var active:bool = ui.page=="game"
	if active:
		var keys = [[KEY_W,KEY_A,KEY_S,KEY_D],[KEY_Z,KEY_Q,KEY_S,KEY_D],[KEY_UP,KEY_LEFT,KEY_DOWN,KEY_RIGHT]][ui.prefs.layout]
		var motion = Vector2(int(Input.is_key_pressed(keys[3]))-int(Input.is_key_pressed(keys[1])),int(Input.is_key_pressed(keys[2]))-int(Input.is_key_pressed(keys[0])))
		if (ui.hud.works.mode=="build" or stage.draft) and ui.prefs.layout==1 and Input.is_key_pressed(KEY_Q):
			motion.x = 0
		if tracking:
			stage.aim = stage.weather.motion.point
		if not stage.spirit.active and motion!=Vector2.ZERO:
			tracking = false
			stage.focus_id = -1
			stage.aim += motion.normalized().rotated(-stage.yaw)*stage.distance*.62*dt*ui.prefs.speed
		if stage.focus_id>=0:
			stage.aim = stage.aim.lerp(sim.s.folk[stage.focus_id].p,1.-exp(-dt*6))
		if stage.spirit.active:
			var lift := 0. if ui.hud.works.mode in ["road","land"] else float(Input.is_key_pressed(KEY_SPACE))-float(Input.is_key_pressed(KEY_CTRL))
			stage.spirit.move(self,motion,lift,dt)
		else:
			stage.orbit(dt)
		var mouse := cursor_position()
		stage.pick(mouse)
		stage.update_hover(sim,mouse)
		net.mouse = stage.aim if stage.spirit.active and held<0 else stage.point
		var over:bool = get_viewport().gui_get_hovered_control()!=null or ui.hud.bar.blocks(mouse) or ui.hud.bar.current!=""
		if not captured:
			Input.mouse_mode = Input.MOUSE_MODE_HIDDEN if not over and (stage.valid or stage.spirit.active) else Input.MOUSE_MODE_VISIBLE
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
	if active and painting and stage.valid and Time.get_ticks_msec()-last_stroke>=(260 if tool in sim.wild.BRUSH else 85):
		last_stroke = Time.get_ticks_msec()
		action(stage.point,-1,{},terrain_brush())
	if active:
		stage.brush_size = ui.hud.works.radius
	stage.moving = moving>=0
	stage.show_world(sim,dt,actor,terrain_brush(),held,active and ui.overlay.visible,net)

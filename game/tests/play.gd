extends Node

var shots := false
var failures := 0

func check(ok,label:String):
	if not ok:
		failures += 1
		printerr("FAIL ",label)
	else:
		print("PASS ",label)

func snap(key:String):
	if shots and key!="council" and not ("ui" in OS.get_cmdline_user_args() and key.begins_with("ui-")) and not ("watch" in OS.get_cmdline_user_args() and key.begins_with("watch")) and not "full" in OS.get_cmdline_user_args():
		await get_tree().create_timer(.08).timeout
		return
	await get_tree().create_timer(.34 if shots else .06).timeout
	if shots:
		await RenderingServer.frame_post_draw
		var pic = get_viewport().get_texture().get_image()
		check(pic.save_png("res://../docs/screens/"+key+".png")==OK,key)

func click(p:Vector2,down:bool):
	var event := InputEventMouseButton.new()
	event.button_index = MOUSE_BUTTON_LEFT
	event.pressed = down
	event.position = p
	get_viewport().push_input(event,true)

func press_key(key:int):
	var e := InputEventKey.new()
	e.keycode = key
	e.pressed = true
	get_viewport().push_input(e,true)

func layout_checks(app):
	var ui = app.ui
	var screen := get_viewport().get_visible_rect().grow(.5)
	var edge_ok := true
	var controls_ok := true
	var history = app.sim.s.council
	for lang in ["de","en"]:
		ui.prefs.language = lang
		ui.options()
		for scale_index in 3:
			ui.prefs.size = scale_index
			for limited in [true,false]:
				ui.prefs.compact = limited
				ui.show_page("game")
				await get_tree().process_frame
				await get_tree().process_frame
				var bar = ui.hud.get_node("Supplies")
				var bounds = bar.get_global_rect()
				var badge = ui.hud.active.get_global_rect()
				if absf(badge.get_center().x-screen.get_center().x)>2.:
					controls_ok = false
					printerr("BADGE ",badge)
				if not screen.encloses(bounds) or bounds.end.x>screen.end.x-8:
					edge_ok = false
					printerr("OFFSCREEN ",lang,scale_index,limited,bounds)
				for button in ui.overlay.find_children("*","Button",true,false):
					if button.is_visible_in_tree() and not screen.encloses(button.get_global_rect()):
						controls_ok = false
						printerr("CONTROL ",lang,button.name,button.get_global_rect())
		for key in ["menu","new","overwrite","settings","pause","rights","island","powers","council","watch","admin"]:
			ui.show_page(key)
			await get_tree().process_frame
			await get_tree().process_frame
			for button in ui.overlay.find_children("*","Button",true,false):
				if button.is_visible_in_tree() and not screen.encloses(button.get_global_rect()):
					controls_ok = false
					printerr("PAGE ",lang,key,button.text,button.get_global_rect())
		app.sim.s.council = app.book.council.initial()
		for path in app.book.council.data.paths:
			for level in path.levels:
				app.sim.s.council.owned.append(level.id)
		app.sim.s.council.round = 13
		ui.show_page("council")
		await get_tree().process_frame
		await get_tree().process_frame
		check(screen.encloses(ui.overlay.get_child(1).get_child(0).get_global_rect()),"festival layout "+lang)
		app.sim.s.council = history
		ui.show_page("settings")
		for tab in ui.SETTINGS:
			ui.change_section(tab)
			await get_tree().process_frame
			await get_tree().process_frame
			for button in ui.overlay.find_children("*","Button",true,false):
				if button.is_visible_in_tree() and not screen.encloses(button.get_global_rect()):
					controls_ok = false
	check(edge_ok,"supplies inside right margin in 12 configurations")
	check(controls_ok,"DE and EN page controls within viewport")
	ui.prefs = ui.defaults.duplicate(true)
	ui.section = "ui.hud"
	ui.options()
	ui.show_page("game")
	await get_tree().process_frame
	await get_tree().process_frame
	var button = ui.hud.logbook.get_parent().get_parent()
	var centre = button.get_global_rect().get_center()
	click(centre,true)
	click(centre,false)
	check(ui.page=="watch","right edge logbook mouse input")
	ui.show_page("game")

func check_window_sizes(app):
	for extent in [Vector2i(1280,720),Vector2i(1600,720),Vector2i(1280,960),Vector2i(1920,1080)]:
		get_window().size = extent
		for i in 6:
			await get_tree().process_frame
		var bar = app.ui.hud.get_node("Supplies")
		# Compare the coordinates of the canvas and the framebuffer in pixel units.
		await RenderingServer.frame_post_draw
		var pic = get_viewport().get_texture().get_image()
		var actual = pic.get_size()
		var ratio:Vector2 = Vector2(actual)/get_viewport().get_visible_rect().size
		var local_edge:Vector2 = bar.get_global_rect().end*ratio
		if DirAccess.dir_exists_absolute("res://../.run"):
			pic.save_png("res://../.run/layout-"+str(extent.x)+"-"+str(extent.y)+".png")
		check(actual==extent and local_edge.x<extent.x-7 and local_edge.x>extent.x-65,"right HUD "+str(extent)+" edge="+str(local_edge))

func inspect_ui(app):
	var ui = app.ui
	press_key(KEY_TAB)
	check(ui.page=="powers","powers shortcut")
	ui.ledger.choose("core:hut")
	await snap("ui-powers")
	press_key(KEY_2)
	check(ui.prefs.slots[1]=="core:hut" and ui.prefs.slots[4]=="core:up","quick slot swap")
	press_key(KEY_TAB)
	press_key(KEY_2)
	check(app.tool=="core:hut","custom shortcut")
	press_key(KEY_R)
	check(ui.page=="council","council shortcut")
	press_key(KEY_I)
	check(ui.page=="island","island shortcut")
	await snap("ui-island")
	ui.ledger.follow(2)
	check(app.stage.focus_id==2,"resident focus")
	press_key(KEY_HOME)
	press_key(KEY_ESCAPE)
	ui.show_page("settings")
	await snap("ui-settings")
	ui.toggle("compact")
	ui.toggle("size")
	ui.back()
	ui.back()
	await get_tree().process_frame
	check(ui.hud.dock.size()==5 and ui.overlay.scale.x>1,"compact and large scale")
	await snap("ui-compact")
	ui.show_page("settings")
	ui.reset_section()
	ui.show_page("powers")
	ui.ledger.reset_slots()
	ui.show_page("game")
	app.choose("core:hand")
	app.stage.aim = Vector2(0,1.12)
	app.stage.distance = 16.8
	await get_tree().create_timer(.47).timeout

func run(app):
	shots = DisplayServer.get_name()!="headless"
	if shots:
		Engine.max_fps = 60
		DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_BORDERLESS,true)
		DisplayServer.window_set_size(Vector2i(1920,1080))
		DisplayServer.window_set_position(Vector2i.ZERO)
		await get_tree().process_frame
	var stage = app.stage
	var ui = app.ui
	await snap("menu")
	await snap("ui-menu")
	ui.show_page("new")
	app.create_world()
	await snap("first")
	await snap("ui-hud")
	if not shots:
		await layout_checks(app)
	else:
		await check_window_sizes(app)
	await inspect_ui(app)
	var sim = app.sim
	var apple = stage.camera.unproject_position(sim.land.world(sim.item(1).p)+Vector3.UP*.4)
	click(apple,true)
	check(app.held==1,"mouse grab")
	click(stage.camera.unproject_position(sim.land.world(Vector2(.42,.24))),false)
	await get_tree().create_timer(.68).timeout
	check(app.held==-1 and sim.s.players.host.r>0,"mouse drop and eat")
	stage.distance = 5.2
	stage.yaw = -.345
	stage.aim = sim.s.folk[0].p
	stage.pitch = .34
	ui.overlay.hide()
	ui.toast.hide()
	await get_tree().create_timer(.34).timeout
	await snap("pip")
	ui.overlay.show()
	ui.toast.show()
	stage.yaw = 0
	stage.distance = 23
	stage.pitch = .74
	app.choose("core:up")
	await get_tree().create_timer(.4).timeout
	var dest = Vector2(4,2)
	var screen = stage.camera.unproject_position(sim.land.world(dest))
	click(screen,true)
	click(screen,false)
	check(sim.s.steps==1 and stage.point.distance_to(dest)<.2,"camera ray and brush")
	await snap("lift")
	ui.language()
	check(app.book.language=="en" and ui.hud.title.text==app.book.t(sim.s.players.host.title),"language")
	ui.language()
	app.start_lab()
	app.adjust(79,"r")
	app.adjust(79,"b")
	app.adjust(85,"wood")
	ui.tab(0)
	await snap("lab")
	ui.tab(1)
	await snap("studio")
	ui.back()
	sim = app.sim
	for key in ["core:up","core:hut","core:feast"]:
		var draft = app.book.actions[key].duplicate(true)
		draft.cost += 1 if draft.type!="land" else 0
		draft.power += .1 if draft.type=="land" else 0.
		app.edit(key,draft)
		check(app.book.actions[key]==draft,"studio "+key)
	for pair in [["core:hut",Vector2(-4,-3)],["core:mill",Vector2(4,-3)],["core:shrine",Vector2(0,-4)]]:
		var err = sim.act("host",pair[0],pair[1])
		check(err=="",pair[0]+" "+err)
		for j in 290:
			sim.tick(.1)
		check(sim.s.houses.back().progress>=1,"construction")
	app.choose("core:feast")
	app.adjust(0,"hour")
	stage.yaw = .25
	stage.pitch = .51
	stage.distance = 17
	await get_tree().create_timer(.6).timeout
	app.action(Vector2(-2,1))
	await snap("sun")
	ui.overlay.hide()
	ui.toast.hide()
	stage.distance = 13.
	stage.yaw = -.61
	stage.pitch = .398
	stage.aim = Vector2(0,-1.)
	await get_tree().create_timer(.68).timeout
	await snap("village")
	ui.overlay.show()
	ui.toast.show()
	stage.aim = Vector2.ZERO
	stage.distance = 17
	stage.yaw = .25
	stage.pitch = .51
	app.adjust(0,"r")
	app.adjust(90,"f")
	app.adjust(50,"hour")
	app.choose("core:boo")
	app.action(sim.s.folk[0].p)
	await snap("moon")
	app.adjust(85,"r")
	app.adjust(14,"hour")
	stage.distance = 60
	stage.pitch = 1.03
	await get_tree().create_timer(.6).timeout
	await snap("island")
	ui.toast.hide()
	ui.overlay.hide()
	stage.yaw = -.59
	stage.pitch = .72
	stage.distance = 56
	await get_tree().create_timer(.54).timeout
	await snap("coast")
	ui.toast.show()
	ui.overlay.show()
	for x in sim.s.items.duplicate():
		if x.kind=="relic":
			sim.act("host","core:hand",x.p,x.id)
			sim.act("host","core:hand",Vector2.ZERO,x.id)
	await get_tree().create_timer(.25).timeout
	ui.overlay.hide()
	ui.toast.hide()
	stage.distance = 8.6
	stage.aim = sim.s.post.p
	stage.pitch = .45
	stage.yaw = -1.14
	app.choose("core:hand")
	await get_tree().create_timer(.75).timeout
	await snap("post")
	ui.toast.show()
	app.export_draft()
	app.import_draft()
	check(app.book.actions["core:hut"].cost==5,"draft roundtrip")
	app.end_lab()
	check(app.sim.s.players.host.f==0 and app.sim.s.built==0,"test isolation")
	ui.seed_value = 9103
	app.create_world()
	stage.distance = 50
	stage.pitch = .98
	await get_tree().create_timer(.6).timeout
	await snap("arch")
	app.start_lab()
	app.watch_lab()
	ui.show_page("council")
	await snap("council")
	ui.back()
	sim = app.sim
	var w = sim.s.watch
	check(w.mode=="active" and app.tracking,"storm watch lab")
	if w.mode!="active":
		get_tree().quit(1)
		return
	for j in 35:
		sim.tick(.1)
	app.adjust(23,"hour")
	stage.yaw = .72
	stage.pitch = .36
	stage.distance = 11.6
	ui.overlay.hide()
	ui.toast.hide()
	await get_tree().create_timer(.68).timeout
	await snap("watch-ship")
	app.tracking = false
	stage.aim = Vector2(0,10)
	app.adjust(31,"hour")
	stage.yaw = -.78
	stage.pitch = .35
	stage.distance = 13.4
	await get_tree().create_timer(.64).timeout
	await snap("watch-beacon")
	ui.overlay.show()
	ui.toast.show()
	ui.show_page("watch")
	await snap("watch-chart")
	await snap("ui-chart")
	var chart = ui.overlay.find_children("*","Control",true,false).filter(func(x):return x.get_script()==preload("res://chart.gd"))[0]
	var point = chart.get_global_transform()*chart.to_map(w.rafts[0])
	click(point,true)
	click(point,false)
	await get_tree().process_frame
	check(not w.course.is_empty() and ui.page=="game","chart click")
	app.tracking = false
	var goal = w.rafts[0]
	app.adjust(17,"hour")
	stage.distance = 10.
	stage.pitch = .36
	stage.yaw = .25
	ui.overlay.hide()
	ui.toast.hide()
	while w.ship.distance_to(goal)>6.4 and not w.course.is_empty():
		sim.tick(.1)
	stage.aim = goal.lerp(w.ship,.34)
	await get_tree().create_timer(.64).timeout
	await snap("watch-rescue")
	ui.overlay.show()
	ui.toast.show()
	for j in 50:
		sim.tick(.1)
	app.follow_ship()
	app.plot(w.port)
	await get_tree().create_timer(.64).timeout
	await snap("watch-return")
	check(w.rescued==1 and not w.course.is_empty(),"return course")
	if not shots:
		for i in 200:
			sim.tick(.1)
		check(w.mode=="home","arrived in game")
		ui.show_page("watch")
		ui.language()
		await get_tree().process_frame
		check(ui.overlay.get_child(1).get_child(0).size.y<790,"English report fits")
		ui.back()
		app.end_lab()
		check(app.sim.s.seed==9103 and app.sim.s.watch.won==0,"voyage isolated")
	check(app.book.missing.is_empty(),"translated keys")
	if shots:
		stage.distance = 24
		stage.pitch = .72
		await get_tree().create_timer(.64).timeout
		Engine.max_fps = 0
		await get_tree().create_timer(.25).timeout
		var values := PackedFloat64Array()
		var initial = get_viewport().get_texture().get_image().get_size()
		var t = Time.get_ticks_usec()
		var start = t
		for i in 300:
			stage.yaw += .003
			await get_tree().process_frame
			var now = Time.get_ticks_usec()
			values.append((now-t)*.001)
			t = now
		values.sort()
		var final = get_viewport().get_texture().get_image().get_size()
		check(initial==final and initial==Vector2i(1920,1080),"pixel size")
		print("BENCH ",initial, " to ",final," fps=",300e6/(t-start)," mean=",(t-start)/300000.," p95=",values[284]," max=",values[-1]," static MiB=",OS.get_static_memory_usage()/1048576.," calls=",Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)," VRAM MiB=",Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED)/1048576.)
	stage.weather.gale.stop()
	app.music.stop()
	for a in app.effects:
		a.stop()
	await get_tree().create_timer(.2).timeout
	print("RESULT ",failures)
	get_tree().quit(failures)

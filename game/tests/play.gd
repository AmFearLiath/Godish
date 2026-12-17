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
	if shots and "coasts" in OS.get_cmdline_user_args() and not key.begins_with("coast-"):
		await get_tree().create_timer(.09).timeout
		return
	if shots and "kitchen" in OS.get_cmdline_user_args() and not key.begins_with("life-") and key not in ["ui-island","ui-powers","bar-supply"]:
		await get_tree().create_timer(.09).timeout
		return
	if shots and not key.begins_with("coast-") and not key.begins_with("life-") and not key.begins_with("bar-") and key not in ["oath","ui-powers","ui-compact","ui-hud","ui-island"] and not ("council" in OS.get_cmdline_user_args() and key=="council") and not ("ui" in OS.get_cmdline_user_args() and key.begins_with("ui-")) and not ("watch" in OS.get_cmdline_user_args() and key.begins_with("watch")) and not "full" in OS.get_cmdline_user_args():
		await get_tree().create_timer(.08).timeout
		return
	await get_tree().create_timer(.34 if shots else .06).timeout
	if shots:
		await RenderingServer.frame_post_draw
		var pic = get_viewport().get_texture().get_image()
		check(pic.save_png("res://../docs/screens/"+key+".png")==OK,key)

func click(p:Vector2,down:bool,ctrl:=false):
	var event := InputEventMouseButton.new()
	event.ctrl_pressed = ctrl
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
				ui.hud.bar.open("core:terrain")
				await get_tree().process_frame
				if not screen.encloses(ui.hud.bar.base.get_global_rect()) or not screen.encloses(ui.hud.bar.tray.get_global_rect()):
					controls_ok = false
				for button in ui.overlay.find_children("*","Button",true,false):
					if button.is_visible_in_tree() and not screen.encloses(button.get_global_rect()):
						controls_ok = false
						printerr("CONTROL ",lang,button.name,button.get_global_rect())
		for key in ["menu","new","overwrite","settings","pause","rights","island","powers","life","council","watch","atlas","admin","save.failed"]:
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
		app.ui.hud.bar.open("core:terrain")
		await get_tree().create_timer(.2).timeout
		var bar = app.ui.hud.get_node("Supplies")
		# Compare the coordinates of the canvas and the framebuffer in pixel units.
		await RenderingServer.frame_post_draw
		var pic = get_viewport().get_texture().get_image()
		var actual = pic.get_size()
		var ratio:Vector2 = Vector2(actual)/get_viewport().get_visible_rect().size
		var local_edge:Vector2 = bar.get_global_rect().end*ratio
		if DirAccess.dir_exists_absolute("res://../.run"):
			pic.save_png("res://../.run/layout-"+str(extent.x)+"-"+str(extent.y)+".png")
		var dock = app.ui.hud.bar
		var screen = get_viewport().get_visible_rect()
		check(screen.encloses(dock.base.get_global_rect()) and screen.encloses(dock.tray.get_global_rect()),"popup inside "+str(extent))
		dock.close()
		check(actual==extent and local_edge.x<extent.x-7 and local_edge.x>extent.x-65,"right HUD "+str(extent)+" edge="+str(local_edge))

func tap(b):
	await get_tree().process_frame
	await get_tree().process_frame
	var p = b.get_global_rect().get_center()
	click(p,true)
	click(p,false)

func inspect_bar(app):
	var ui = app.ui
	var bar = ui.hud.bar
	check(ui.prefs.slots[9]=="vesper:vespers","preserved default slots")
	check(bar.roots.keys()==["core:build","core:terrain","core:acts","core:magic","core:folk","core:wild"],"six permanent categories")
	if not shots:
		# Populate more than two pages, then remove the synthetic entries.
		var known = app.sim.s.players.host.known
		for i in 20:
			var id = "qa:"+str(i)
			app.book.actions[id] = app.book.actions["core:up"].duplicate()
			app.book.words[id] = app.book.words["core:up"]
			known.append(id)
		bar.open("core:terrain")
		bar.flip(-1)
		await get_tree().process_frame
		check(bar.entries.has("qa:19") and bar.page==2 and get_viewport().get_visible_rect().encloses(bar.tray.get_global_rect()),"overflow pages and wrap")
		bar.close()
		for i in 20:
			var id = "qa:"+str(i)
			app.book.actions.erase(id)
			app.book.words.erase(id)
			known.erase(id)
	await tap(bar.roots["core:acts"])
	check(bar.current=="core:acts" and not "watch:sea" in bar.entries,"hidden branch")
	await tap(bar.roots["core:magic"])
	check(bar.entries.has("core:boo") and bar.entries["core:boo"].glyph.locked and not "watch:haven" in bar.entries,"curated previews")
	bar.close()
	check(bar.current=="","close popup")
	if not shots:
		ui.prefs.motion = false
		bar.open("core:magic")
		ui.hud.enter("core:boo")
		ui.hud.hover_at -= 200
		ui.update()
		check(ui.hud.hint.visible and ui.requirements("core:boo") in ui.hud.hint_text.text and ui.price("core:boo") in ui.hud.hint_title.text,"preview explains price and requirements")
		await tap(bar.entries["core:boo"])
		check(ui.page=="powers" and ui.power=="core:boo","locked preview opens details")
		ui.show_page("game")
		bar = ui.hud.bar
		bar.open("core:folk")
		var known = app.sim.s.players.host.known
		known.append("core:patron")
		ui.discoveries["core:patron"] = Time.get_ticks_msec()+10000
		ui.update()
		check(bar.entries.has("core:patron") and bar.entries["core:patron"].fresh and bar.tray.modulate.a==1.,"live update without movement")
		ui.discoveries["core:patron"] = 0
		ui.update()
		check(not bar.entries["core:patron"].fresh,"discovery expires")
		known.erase("core:patron")
		bar.close()
		ui.prefs.motion = true
	await tap(bar.roots["core:terrain"])
	await snap("bar-terrain")
	check(bar.current=="" and app.tool=="core:up" and bar.roots["core:terrain"].highlighted,"one click terrain mode")
	await tap(bar.roots["core:build"])
	check(ui.page=="build","construction button opens full catalogue")
	await get_tree().process_frame
	ui.back()
	await get_tree().process_frame
	await get_tree().process_frame
	bar = ui.hud.bar
	bar.open("core:acts")
	var p = app.stage.camera.unproject_position(app.sim.land.world(Vector2(4,2)))
	click(p,true)
	click(p,false)
	check(bar.current=="" and app.sim.s.steps==0 and not app.painting,"outside click consumed")
	await tap(bar.roots["core:folk"])
	await tap(bar.entries["core:inspect"])
	check(app.tool=="core:inspect","inspect wins over brush controls")
	var m = app.sim.s.folk[0]
	p = app.stage.camera.unproject_position(app.sim.land.world(m.p)+Vector3.UP*1.04)
	click(p,true)
	click(p,false)
	check(ui.page=="island" and ui.person==0 and app.sim.s.players.host.f==0,"inspect without a poke")
	ui.show_page("game")
	app.choose("core:hand")

func inspect_ui(app):
	var ui = app.ui
	press_key(KEY_TAB)
	check(ui.page=="powers","powers shortcut")
	ui.ledger.choose("core:hut")
	await snap("ui-powers")
	check(ui.ledger.rows.size()==app.book.actions.size() and ui.ledger.catalogue.get_v_scroll_bar().visible,"scrollable book includes all tools")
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
	press_key(KEY_ALT)
	var release := InputEventKey.new()
	release.keycode = KEY_ALT
	get_viewport().push_input(release,true)
	check(ui.hud.bar.roots.is_empty() and ui.hud.bar.pins.size()==5 and ui.overlay.scale.x>1,"compact and large scale")
	await snap("ui-compact")
	ui.hud.bar.switch_bar()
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
		Engine.max_fps = 48
		DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_BORDERLESS,true)
		DisplayServer.window_set_size(Vector2i(1920,1080))
		DisplayServer.window_set_position(Vector2i.ZERO)
		await get_tree().process_frame
	var stage = app.stage
	var ui = app.ui
	if "haven" in OS.get_cmdline_user_args():
		app.create_world()
		await check_haven(app)
		await app.drain_audio()
		print("RESULT ",failures)
		get_tree().quit(failures)
		return
	if "wild" in OS.get_cmdline_user_args():
		app.create_world()
		await check_wild(app)
		await app.drain_audio()
		print("RESULT ",failures)
		get_tree().quit(failures)
		return
	if "craft" in OS.get_cmdline_user_args():
		app.create_world()
		await check_craft(app)
		await app.drain_audio()
		print("RESULT ",failures)
		get_tree().quit(failures)
		return
	if "workshop" in OS.get_cmdline_user_args():
		app.create_world()
		await check_workshop(app)
		await app.drain_audio()
		print("RESULT ",failures)
		get_tree().quit(failures)
		return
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
	var tasks = app.book.council.requests(app.sim.s.council).keys()
	ui.prefs.goals = false
	ui.pin(tasks[0])
	ui.pin(tasks[1])
	check(ui.hud.cards[tasks[0]].showing and ui.hud.cards[tasks[1]].showing and not ui.hud.cards.guide.showing,"track two objectives even without hints")
	ui.show_page("council")
	ui.show_page("game")
	check(ui.hud.cards[tasks[0]].showing,"pins survive reopening")
	ui.pin(tasks[1])
	ui.pin(tasks[0])
	ui.prefs.goals = true
	await inspect_bar(app)
	await inspect_ui(app)
	# Screen capture time must not give a hungry islander a head start.
	app.create_world()
	await get_tree().create_timer(.25).timeout
	var sim = app.sim
	var apple = stage.camera.unproject_position(sim.land.world(sim.item(1).p)+Vector3.UP*.4)
	click(apple,true)
	click(ui.hud.bar.base.get_global_rect().get_center(),false)
	check(app.held==-1 and sim.locks.is_empty() and sim.item(1).p==Vector2(-2,1.3),"release over wood cancels grab")
	click(apple,true)
	check(app.held==1,"mouse grab")
	click(stage.camera.unproject_position(sim.land.world(Vector2(.42,.24))),false)
	await get_tree().create_timer(.68).timeout
	check(app.held==-1 and sim.s.players.host.r>0,"mouse drop and eat")
	await tap(ui.hud.bar.roots["core:folk"])
	check(ui.hud.bar.entries.has("core:patron") and ui.hud.bar.entries["core:patron"].fresh,"personal unlock from first gift")
	await tap(ui.hud.bar.entries["core:patron"])
	var person = stage.camera.unproject_position(sim.land.world(sim.s.folk[0].p)+Vector3.UP*1.04)
	click(person,true)
	click(person,false)
	check(app.tool=="core:plant" and sim.s.players.host.patron==0,"select sponsor by click")
	var plot = stage.camera.unproject_position(sim.land.world(Vector2(-3,1)))
	click(plot,true)
	click(plot,false)
	check(sim.s.orchard.has(0) and app.tool=="core:plant","plant through mouse and retain tool")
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
	if shots:
		# Hold the camera and pick at the same world location regardless of the desktop pointer.
		app.set_process(false)
		stage.pick(screen)
		stage.show_world(sim,0.,app.actor,app.tool,-1,true,app.net)
		await snap("bar-brush")
		app.set_process(true)
	var cancel := InputEventMouseButton.new()
	cancel.button_index = MOUSE_BUTTON_RIGHT
	cancel.position = screen
	cancel.pressed = true
	get_viewport().push_input(cancel,true)
	cancel.pressed = false
	get_viewport().push_input(cancel,true)
	check(app.tool=="core:hand" and not ui.hud.works.panel,"right click clears tool")
	press_key(KEY_V)
	check(stage.spirit.active,"flight starts")
	stage.spirit.position_goal = sim.land.world(Vector2(0,4))+Vector3.UP*1.72
	stage.spirit.heading = 0.
	stage.spirit.tilt = .13
	await get_tree().create_timer(.72).timeout
	app.choose("core:hand")
	var aim = stage.camera.unproject_position(sim.land.world(sim.s.folk[0].p)+Vector3.UP)
	stage.update_hover(sim,aim)
	check(stage.resident==0,"low angle resident target")
	press_key(KEY_V)
	check(not stage.spirit.active,"return to island")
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
	check("watch:guide" not in sim.s.players.host.known and "watch:track" not in sim.s.players.host.known,"no sailing controls before beacon")
	check(app.workshop.build(sim,sim.watch.TOWER,Vector2(0,10)),"build beacon for action bar")
	var bar = ui.hud.bar
	await tap(bar.roots["core:acts"])
	check(bar.entries.has("watch:sea") and bar.entries["watch:sea"].fresh,"branch from unlocked tool")
	await tap(bar.entries["watch:sea"])
	check(bar.entries.has("watch:guide") and not bar.entries.has("watch:track"),"ship contextual")
	press_key(KEY_ESCAPE)
	check(bar.current=="core:acts","back one level")
	press_key(KEY_ESCAPE)
	check(ui.page=="game" and bar.current=="","escape before pause")
	app.choose("core:feast")
	app.adjust(0,"hour")
	stage.yaw = .25
	stage.pitch = .51
	stage.distance = 17
	await get_tree().create_timer(.6).timeout
	app.action(Vector2(-2,1))
	await snap("sun")
	ui.hud.bar.open("core:build")
	ui.toast.hide()
	await snap("bar-build")
	ui.hud.bar.close()
	app.choose("core:trail")
	for at in [Vector2(-4,-1.2),Vector2(-3,2)]:
		var pixel = stage.camera.unproject_position(sim.land.world(at))
		click(pixel,true)
		click(pixel,false)
	var works = ui.hud.works
	check(works.complete and not works.line.is_empty(),"road preview via mouse")
	press_key(KEY_ENTER)
	check(sim.s.roads.size()==1,"commit preview via Enter")
	for at in [Vector2(-3,2),Vector2(4,-1.3),Vector2(0,2.4)]:
		var pixel = stage.camera.unproject_position(sim.land.world(at))
		click(pixel,true)
		click(pixel,false)
	check(works.points.size()==3,"manual control point")
	if not shots and works.points.size()==3:
		var handle = stage.camera.unproject_position(sim.land.world(works.points[1])+Vector3.UP*.08)
		click(handle,true)
		var from = works.points[1]
		stage.valid = true
		stage.point = Vector2(1,3)
		works.preview()
		click(handle,false)
		check(works.points[1]!=from and works.drag==-1,"drag and release control point")
	await snap("bar-path")
	press_key(KEY_ENTER)
	if not shots:
		var old_yaw = stage.yaw
		var precise := true
		for i in 200:
			stage.yaw = .25+(i-100)*.0001
			stage.orbit(1.)
			for edge in [Vector2(-4,-1),Vector2(-4,-1.2),Vector2(1,3),Vector2.ZERO,Vector2(4,2),Vector2(-3,2)]:
				stage.pick(stage.camera.unproject_position(sim.land.world(edge)))
				if not stage.valid or stage.point.distance_to(edge)>.03:
					precise = false
		stage.yaw = old_yaw
		stage.orbit(1.)
		check(precise,"1200 terrain picks at shared triangle edges")
		var modify := InputEventMouseButton.new()
		modify.position = stage.camera.unproject_position(sim.land.world(Vector2(-4,-1)))
		modify.button_index = MOUSE_BUTTON_LEFT
		modify.ctrl_pressed = true
		modify.pressed = true
		get_viewport().push_input(modify,true)
		modify.pressed = false
		get_viewport().push_input(modify,true)
		check(works.complete and works.editing==sim.s.roads[0].id,"ctrl reopens a built road")
		press_key(KEY_DELETE)
		check(sim.s.roads.size()==1,"delete edited road")
	app.choose("core:hand")
	press_key(KEY_V)
	stage.spirit.position_goal = sim.land.world(Vector2(2.8,5.6))+Vector3.UP*1.71
	stage.spirit.heading = .43
	stage.spirit.tilt = .045
	await get_tree().create_timer(.85).timeout
	ui.toast.hide()
	await snap("bar-flight")
	ui.overlay.hide()
	stage.spirit.position_goal = Vector3(10,2.25,18)
	stage.spirit.heading = 2.45
	stage.spirit.tilt = -.12
	app.adjust(20,"hour")
	await get_tree().create_timer(.74).timeout
	await snap("bar-sea")
	app.adjust(50,"hour")
	stage.spirit.heading = 1.7
	stage.spirit.tilt = -.39
	await get_tree().create_timer(.47).timeout
	await snap("bar-night")
	press_key(KEY_V)
	app.adjust(0,"hour")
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
	for i in 190:
		app.sim.tick(.1)
	check(app.sim.s.orchard.has(0) and app.sim.s.orchard[0].count==1,"first physical harvest")
	stage.aim = Vector2(-2.8,1.)
	stage.distance = 9.3
	stage.pitch = .36
	stage.yaw = .72
	ui.hud.bar.open("core:folk")
	ui.toast.hide()
	await get_tree().create_timer(.59).timeout
	await snap("oath")
	ui.show_page("island")
	await get_tree().process_frame
	await get_tree().process_frame
	check(ui.ledger.history.visible and ui.ledger.appoint.visible and get_viewport().get_visible_rect().encloses(ui.ledger.appoint.get_global_rect()),"sponsor history and direct command")
	await tap(ui.ledger.appoint)
	check(ui.page=="game" and app.tool=="core:plant","choose sponsor via ledger")
	ui.hud.bar.close()
	app.start_lab()
	app.orchard_lab()
	check(app.tool=="core:plant" and app.sim.s.test and not app.save_slot(false),"orchard lab isolated")
	app.end_lab()
	ui.seed_value = 9103
	app.create_world()
	stage.distance = 50
	stage.pitch = .98
	await get_tree().create_timer(.6).timeout
	await snap("arch")
	app.start_lab()
	app.village_lab()
	await get_tree().process_frame
	await get_tree().process_frame
	var panel = ui.village_page
	check(ui.page=="life" and panel.modes.size()==4 and "core:invite" in app.sim.s.players.host.known,"village lab progresses to dinner bell")
	await tap(panel.modes.levy)
	check(app.sim.s.houses.front().kitchen.mode=="levy","player chooses tithe")
	await snap("life-chronicle")
	for lang in 2:
		ui.language()
		await get_tree().process_frame
		await get_tree().process_frame
		var frame = ui.overlay.get_child(1).get_child(0)
		check(get_viewport().get_visible_rect().encloses(frame.get_global_rect()),"village page fits "+app.book.language)
	ui.village_page.locate(app.sim.s.houses[0].p)
	await get_tree().create_timer(.62).timeout
	var show_tips = ui.prefs.tips
	ui.prefs.tips = false
	ui.hud.hint.hide()
	await snap("life-kitchen")
	ui.prefs.tips = show_tips
	press_key(KEY_L)
	check(ui.page=="life","village shortcut")
	ui.village_page.person(0)
	await snap("life-person")
	ui.back()
	app.equip("core:invite")
	stage.aim = Vector2.ZERO
	stage.distance = 22.
	stage.pitch = .86
	await get_tree().create_timer(.42).timeout
	for id in [0,1]:
		var diner = app.sim.s.folk[id]
		var at = stage.camera.unproject_position(app.sim.land.world(diner.p)+Vector3.UP*1.04)
		click(at,true)
		click(at,false)
		if id==0:
			check(app.cook==0 and app.sim.s.life.invite.is_empty(),"first click chooses cook")
	check(app.sim.s.life.invite.get("guest")==1 and app.tool=="core:invite" and app.cook==-1,"second click invites guest and retains tool")
	app.coast_lab()
	await get_tree().process_frame
	await get_tree().process_frame
	check(not app.sim.land.walk(app.sim.s.houses.front().p),"activated island keeps building collision")
	check(ui.page=="atlas" and app.sim.s.test and not ui.atlas.claim_button.disabled,"coast test island")
	var atlas_map = ui.atlas.map
	var chosen_point = atlas_map.get_global_transform()*atlas_map.to_map(app.sim.coast.SITES[2])
	click(chosen_point,true)
	click(chosen_point,false)
	check(ui.atlas.selection==2 and ui.atlas.claim_button.disabled,"map markers preview locked coast")
	ui.atlas.select(0)
	for lang in 2:
		ui.language()
		await get_tree().process_frame
		await get_tree().process_frame
		var frame = ui.overlay.get_child(1).get_child(0)
		check(get_viewport().get_visible_rect().encloses(frame.get_global_rect()),"atlas fits "+app.book.language)
	await tap(ui.atlas.claim_button)
	check(ui.page=="game" and app.sim.s.coast.opened==1 and "core:bank" in app.sim.s.players.host.known,"raise cape by click")
	await get_tree().create_timer(.72).timeout
	ui.toast.hide()
	await snap("coast-cape")
	press_key(KEY_M)
	check(ui.page=="atlas" and ui.atlas.selection==0 and ui.atlas.build_button!=null,"atlas shortcut opens settlement")
	await tap(ui.atlas.build_button)
	await get_tree().create_timer(.68).timeout
	var cape = app.sim.coast.SITES[0]
	var plot_at = stage.camera.unproject_position(app.sim.land.world(cape))
	click(plot_at,true)
	click(plot_at,false)
	check(app.tool=="core:hut" and app.sim.s.houses.size()==2,"atlas build link and mouse placement")
	for i in 3:
		if i>0:
			check(app.sim.act("host","coast.claim",Vector2.ZERO,i)=="" and app.sim.act("host",app.sim.coast.PLANS[i],app.sim.coast.SITES[i])=="","advance coast "+str(i))
		for j in 1600:
			app.sim.tick(.1)
			if app.sim.s.coast.settled>i:
				break
		check(app.sim.s.coast.settled==i+1,"coast settled "+str(i))
		if i==1:
			await tap(ui.hud.atlas_button)
			await snap("coast-atlas")
			ui.back()
	app.choose("core:hand")
	app.adjust(10,"hour")
	stage.yaw = .1
	stage.pitch = 1.14
	stage.distance = 110.
	stage.aim = Vector2(0,5.)
	ui.toast.hide()
	await get_tree().create_timer(.88).timeout
	await snap("coast-union")
	app.watch_lab(true)
	await get_tree().process_frame
	check(app.sim.s.test and app.sim.s.roads.size()==1 and app.sim.s.supplies.size()==1 and ui.page=="watch","supply lab isolated")
	await snap("bar-supply")
	app.order("watch.provision")
	check(app.sim.s.watch.cargo==1 and app.tracking,"provisions via logbook")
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
	ui.hud.bar.open("watch:sea")
	check(ui.hud.bar.entries.has("watch:track") and ui.unavailable("watch:beacon")=="watch.unique","ship and tower context")
	ui.hud.bar.close()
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
	if not shots:
		await check_workshop(app)
		await check_craft(app)
		await check_wild(app)
		await check_haven(app)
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
	await app.drain_audio()
	print("RESULT ",failures)
	get_tree().quit(failures)

func workshot(key:String):
	if shots:
		await get_tree().create_timer(.35).timeout
		await RenderingServer.frame_post_draw
		var pic = get_viewport().get_texture().get_image()
		check(pic.save_png("res://../.run/"+key+".png")==OK,key)

func check_brack(app):
	var ui = app.ui
	if not app.workshop.command(app,"scenario","brack"):
		check(false,"Brack lesson setup")
		return
	app.rate = 0.
	await get_tree().process_frame
	await get_tree().process_frame
	check(ui.page=="brack" and ui.ballad.controls.has("mercy"),"Brack panel available")
	if not ui.ballad.controls.has("mercy"):
		return
	check(get_viewport().get_visible_rect().encloses(ui.ballad.get_global_rect()),"Brack panel fits")
	await workshot("brack-school")
	await tap(ui.ballad.controls.mercy)
	var sim = app.sim
	check(ui.page=="game" and sim.s.brack.order=="mercy","mercy click sends the stag")
	for i in 45:
		sim.tick(.1)
		if sim.s.brack.order=="":
			break
	check(sim.s.brack.mercy==1 and app.stage.stag.visible,"stag reaches a villager")
	press_key(KEY_N)
	check(ui.page=="brack" and ui.ballad.controls.tithe.disabled,"N shows the shared rest period")
	press_key(KEY_ESCAPE)
	for key in ["guard","drive"]:
		if not app.workshop.command(app,"scenario",key):
			check(false,"Brack mine setup "+key)
			return
		await get_tree().process_frame
		check(ui.ballad.controls.has("stag"),"mine shows trained response "+key)
		if ui.ballad.controls.has("stag"):
			await workshot("brack-"+key)
			await tap(ui.ballad.controls.stag)
			check(app.sim.s.toll.alarm<0 and not ui.ballad.controls.has("stag"),"mine response click "+key)
			press_key(KEY_N)
			await get_tree().process_frame
			check(ui.page=="brack" and ui.ballad.controls.has("trust"),"mastered path "+key)
			await workshot("brack-"+key+"-learned")
			await tap(ui.ballad.controls.trust)
			check(app.sim.s.brack.trusted,"enable independent work "+key)
			await tap(ui.ballad.controls.stop)
			check(not app.sim.s.brack.trusted,"recall independent stag "+key)
			ui.back()

func check_toll(app):
	var ui = app.ui
	check(app.workshop.command(app,"scenario","gift"),"first witness scenario")
	await get_tree().process_frame
	press_key(KEY_C)
	check(ui.page=="story" and app.sim.toll.chapter(app.sim.s)==0,"C opens the first mission")
	await workshot("bell-story")
	press_key(KEY_ESCAPE)
	check(ui.page=="game","chronicle returns to island")
	press_key(KEY_X)
	check(ui.page=="mine" and ui.ballad.controls.has("map"),"locked mine explains the route")
	press_key(KEY_ESCAPE)
	if not app.workshop.command(app,"scenario","shaft"):
		check(false,"shaft setup")
		return
	await get_tree().process_frame
	check(ui.page=="mine" and ui.ballad.controls.has(13),"mine opens with real targets")
	await workshot("bell-shaft")
	for i in [13,14,8,9]:
		await tap(ui.ballad.controls[i])
	check(app.sim.s.toll.alarm==9 and ui.ballad.controls.has("offer"),"click connected cells to uncover nest")
	if ui.ballad.controls.has("offer"):
		await workshot("bell-alarm")
		await tap(ui.ballad.controls.offer)
		check(app.sim.s.toll.alarm<0,"click to save the cargo")
	if not app.workshop.command(app,"scenario","ring"):
		check(false,"verdict setup")
		return
	await get_tree().process_frame
	if not ui.ballad.controls.has("share"):
		check(false,"verdict offered")
		return
	await tap(ui.ballad.controls.share)
	check(app.sim.s.toll.ending=="" and ui.ballad.controls.has("accept"),"verdict needs an explicit confirmation")
	await workshot("bell-verdict")
	await tap(ui.ballad.controls.accept)
	check(app.sim.s.toll.ending=="share" and ui.page=="game","verdict leads to free play")
	app.stage.aim = Vector2.ZERO
	app.stage.distance = 16.
	await get_tree().process_frame
	await get_tree().process_frame
	check(app.stage.belfry.visible,"village displays the recovered bell")
	if shots:
		await get_tree().create_timer(3.35).timeout
	await workshot("bell-home")
	var bell = app.stage.camera.unproject_position(app.stage.belfry.to_global(Vector3.UP*1.35))
	click(bell,true)
	click(bell,false)
	check(ui.page=="story" and ui.ballad.controls.has("ring"),"click recovered bell to recall the witness")
	if ui.page=="story":
		ui.back()

func check_haven(app):
	app.start_lab()
	var ui = app.ui
	var stage = app.stage
	ui.prefs.language = "de"
	ui.prefs.swap = false
	ui.options()
	await check_monument(app)
	await check_brack(app)
	await check_toll(app)
	check(app.workshop.command(app,"scenario","firstlight"),"first light scenario")
	app.rate = 0.
	await get_tree().process_frame
	await get_tree().process_frame
	check(not app.stage.belfry.visible,"unrecovered bell stays hidden on a fresh island")
	check(ui.objective_text()==ui.t("guide.meal",{n=int(app.sim.cfg.kitchen)}),"kitchen guidance in village HUD")
	await workshot("firstlight")
	press_key(KEY_J)
	check(ui.page=="watch","logbook reachable before pilot unlock")
	ui.back()
	check(app.workshop.build(app.sim,app.sim.watch.TOWER,Vector2(0,10)),"build coastal beacon in live scenario")
	await get_tree().process_frame
	check(ui.objective_text()==ui.t("watch.ready"),"departure replaces kitchen hint")
	await workshot("firstlight-ready")
	check(app.workshop.command(app,"scenario","haven"),"village scenario")
	var sim = app.sim
	app.rate = 0.
	sim.s.hour = .23
	stage.aim = Vector2.ZERO
	stage.distance = 20.
	stage.pitch = 1.02
	app.choose("core:hand")
	var m = sim.s.folk[0]
	m.p = Vector2.ZERO
	sim.react(m,"idle",.1)
	m.carry = false
	await get_tree().create_timer(.4).timeout
	var here = stage.camera.unproject_position(sim.land.world(m.p)+Vector3.UP*1.04)
	click(here,true)
	click(here,false)
	check(ui.page=="inspect","click opens profile")
	if ui.page=="inspect":
		await workshot("haven-person")
		await tap(ui.inspection.controls.orders)
		await workshot("haven-orders")
		await tap(ui.inspection.controls.job)
		var mill = sim.s.houses.back()
		await tap(ui.inspection.controls[mill.id])
		check(m.get("job")==mill.id,"assign workplace in card")
		check(get_viewport().get_visible_rect().encloses(ui.inspection.get_global_rect()),"workplace card fits")
		await workshot("haven-job")
		await tap(ui.inspection.controls.home)
		var hut = sim.s.houses[0]
		await tap(ui.inspection.controls[hut.id])
		check(m.get("home")==hut.id,"assign home in card")
		ui.inspection.assign(-1)
		await tap(ui.inspection.controls.map)
		await get_tree().process_frame
		check(app.assign_role=="home","map picker marks cottages")
		await workshot("haven-map")
		var place = stage.camera.unproject_position(sim.land.world(hut.p)+Vector3.UP*1.4)
		click(place,true)
		click(place,false)
		check(app.assign_role=="" and m.get("home")==hut.id,"assign marked cottage by clicking the roof")
	await get_tree().create_timer(.15).timeout
	click(here,true)
	var motion := InputEventMouseMotion.new()
	var dest := Vector2(3,2)
	motion.position = stage.camera.unproject_position(sim.land.world(dest))
	get_viewport().push_input(motion,true)
	check(sim.settlers.held==0,"drag lifts resident")
	await get_tree().create_timer(.16).timeout
	click(motion.position,false)
	check(m.p.distance_to(dest)<.2 and sim.settlers.held==-1,"slow release places resident")
	for i in 7:
		sim.tick(.1)
	var site = sim.s.houses.back()
	m.carry = false
	m.energy = 80.
	m.shift_at = 0.
	sim.react(m,"idle",0.)
	var clock = site.clock
	var contract = m.get("job",-1)
	var hand = stage.camera.unproject_position(sim.land.world(m.p)+Vector3.UP*1.04)
	click(hand,true)
	motion.position = stage.camera.unproject_position(sim.land.world(site.p)+Vector3.UP*1.4)
	get_viewport().push_input(motion,true)
	click(motion.position,false,true)
	check(site.clock==clock+5. and m.get("job",-1)==contract and sim.settlers.held==-1,"Ctrl drop works a single shift without changing job")
	check(sim.act("host","town.help",site.p,0,{house=site.id})=="town.break","shift cannot pay twice")
	m.p = sim.land.safe(Vector2(11,2))
	m.links.host.last = -100.
	m.carry = false
	sim.react(m,"idle",0.)
	stage.aim = Vector2(14,2)
	stage.distance = 25.
	await get_tree().create_timer(.3).timeout
	here = stage.camera.unproject_position(sim.land.world(m.p)+Vector3.UP*1.04)
	click(here,true)
	motion.position = stage.camera.unproject_position(sim.land.world(Vector2(16,2)))
	get_viewport().push_input(motion,true)
	click(motion.position,false)
	check(sim.settlers.held==-1 and m.links.host.memory=="town.splash" and sim.land.walk(m.p),"flick past shoreline and return to land")
	await workshot("haven-throw")
	press_key(KEY_I)
	await workshot("haven-island")
	ui.back()
	check(app.workshop.command(app,"scenario","palette"),"surface scenario")
	sim = app.sim
	app.rate = 0.
	sim.s.hour = .18
	stage.aim = Vector2.ZERO
	stage.distance = 16.
	stage.pitch = 1.13
	await get_tree().create_timer(.35).timeout
	var works = ui.hud.works
	check(works.paint==1 and works.swatches.size()==12,"palette opens in workshop")
	if works.paint>=0:
		works.controls.radius.value = 1.08
		for i in [3,9,1,7,8,2,4,6]:
			var p = Vector2((i%4-1.5)*2.1+.72,-1.45 if i in [3,9,4,2] else 1.45)
			await tap(works.swatches[i])
			var loc = stage.camera.unproject_position(sim.land.world(p))
			click(loc,true)
			click(loc,false)
			check(sim.ground.sample(p)==i,"surface via mouse "+str(i))
		await workshot("haven-palette")
		press_key(KEY_T)
		check(works.paint<0 and works.controls.has("strength"),"return to height mode")
	check(app.workshop.command(app,"scenario","farm"),"poultry scenario")
	app.rate = 0.
	sim = app.sim
	var trough = sim.s.houses.back()
	ui.house_id = trough.id
	ui.show_page("inspect")
	await tap(ui.inspection.controls.feed)
	check(sim.s.town.friend>=0 and get_viewport().get_visible_rect().encloses(ui.inspection.get_global_rect()),"feed from trough card")
	await workshot("haven-feed")
	ui.back()
	check(sim.act("host","watch.start",Vector2.ZERO)=="","farm voyage")
	for i in 2000:
		var w = sim.s.watch
		if w.mode!="active":
			break
		if w.course.is_empty():
			sim.watch.pilot(sim,"host",sim.watch.next_target(w))
		if w.fuel<=0:
			sim.act("host","watch.logs",Vector2.ZERO)
		sim.tick(.1)
	check(sim.s.town.holm and sim.land.walk(sim.settlers.HOLM),"discover the shoal")
	sim.s.hour = .18
	stage.aim = Vector2(15,-15)
	stage.distance = 33.
	await workshot("haven-coast")
	check(app.workshop.build(sim,"core:coop",Vector2(4,2)),"construct the henhouse")
	sim.s.hour = .17
	stage.aim = Vector2(4,1.1)
	stage.distance = 13.
	stage.pitch = .84
	ui.show_page("game")
	await get_tree().create_timer(.3).timeout
	await workshot("haven-farm")
	check(app.workshop.command(app,"scenario","roster"),"load late village in F3")
	await get_tree().process_frame
	await get_tree().process_frame
	if ui.page=="island":
		check(ui.ledger.rows.size()==17 and ui.person==16,"late roster scrolls to the selected villager")
		await workshot("haven-roster")
		ui.back()
		for i in 65:
			app.sim.tick(.1)
		check(app.sim.s.folk.size()==18,"final arrival in workshop")
		ui.person = 17
		ui.show_page("island")
		await get_tree().process_frame
		await get_tree().process_frame
		var last = ui.ledger.rows[17]
		check(get_viewport().get_visible_rect().encloses(last.get_global_rect()) and last.get_global_rect().intersects(last.get_parent().get_parent().get_global_rect()),"last resident reachable in ledger")
		await workshot("haven-full")
		ui.back()
		app.choose("core:hand")
		await check_quick_harvest(app)
	check(app.book.missing.is_empty(),"settlement translations "+str(app.book.missing))
	app.end_lab()

func check_quick_harvest(app):
	check(app.workshop.command(app,"scenario","wild"),"quick harvest scenario")
	app.choose("core:hand")
	app.rate = 0.
	var sim = app.sim
	var stage = app.stage
	var p := Vector2(4,1)
	var id = sim.s.wild.next
	sim.act("host","core:rocks",p,-1,{radius=.4})
	for i in 25:
		sim.tick(.1)
	stage.aim = p
	stage.distance = 12.
	stage.pitch = 1.
	await get_tree().create_timer(.25).timeout
	var event := InputEventMouseButton.new()
	event.button_index = MOUSE_BUTTON_LEFT
	event.ctrl_pressed = true
	event.pressed = true
	event.position = stage.camera.unproject_position(sim.land.world(p)+Vector3.UP*.25)
	get_viewport().push_input(event,true)
	click(event.position,false)
	check(sim.s.wild.stone==1 and sim.wild.get_object(sim,id).is_empty() and stage.wilderness.held<0,"Ctrl-click crushes instead of picking up")

func check_wild(app):
	app.start_lab()
	var ui = app.ui
	var stage = app.stage
	ui.prefs.language = "de"
	ui.prefs.swap = false
	ui.options()
	check(app.workshop.command(app,"scenario","wild"),"launch wilderness")
	var sim = app.sim
	app.rate = 0.
	sim.s.hour = .23
	stage.aim = Vector2.ZERO
	stage.distance = 23.
	stage.pitch = 1.03
	var view = stage.wilderness
	await get_tree().create_timer(.45).timeout
	check(view.shown.size()>10 and view.fauna.animals.size()==11,"seeded wild stands and pasture")
	var bar = ui.hud.bar
	await get_tree().process_frame
	var motion := InputEventMouseMotion.new()
	motion.position = bar.roots["core:wild"].get_global_rect().get_center()
	get_viewport().push_input(motion,true)
	check(bar.current=="core:wild" and bar.entries.size()==5,"nature opens on hover")
	await workshot("wild-tray")
	bar.close()
	ui.use("core:forest")
	ui.hud.works.controls.radius.value = .4
	var id = sim.s.wild.next
	var here := Vector2(-4,1)
	var loc = stage.camera.unproject_position(sim.land.world(here))
	click(loc,true)
	click(loc,false)
	check(id+1==sim.s.wild.next and app.tool=="core:forest","place one tree, stay equipped")
	for i in 25:
		sim.tick(.1)
	await get_tree().process_frame
	await get_tree().process_frame
	ui.use("core:liftwild")
	loc = stage.camera.unproject_position(sim.land.world(here)+Vector3.UP)
	click(loc,true)

	check(view.held==id,"lift by trunk")
	var to := Vector2(4,2)
	click(stage.camera.unproject_position(sim.land.world(to)),false)
	check(view.held==-1 and sim.wild.get_object(sim,id)[1].distance_to(to)<.2,"drop on new ground")
	await get_tree().process_frame
	await get_tree().process_frame
	ui.use("core:harvest")
	loc = stage.camera.unproject_position(sim.land.world(to)+Vector3.UP)
	click(loc,true)
	click(loc,false)
	check(sim.wild.get_object(sim,id).is_empty() and sim.s.items.back().kind=="wood","saw produces loose bundle")
	press_key(KEY_B)
	check(ui.page=="build" and ui.ledger.rows.size()>=10,"building catalogue shortcut")
	ui.ledger.choose("core:school")
	ui.ledger.preview_tier()
	await get_tree().process_frame
	await get_tree().process_frame
	check(get_viewport().get_visible_rect().encloses(ui.overlay.get_child(1).get_child(0).get_global_rect()),"tier catalogue fits")
	await workshot("wild-plans")
	ui.use("core:hut")
	await get_tree().process_frame
	press_key(KEY_Q)
	check(stage.turn==15,"turn counterclockwise")
	press_key(KEY_E)
	press_key(KEY_E)
	loc = stage.camera.unproject_position(sim.land.world(Vector2(-4,-3)))
	click(loc,true)
	click(loc,false)
	check(sim.s.houses.size()==1 and sim.s.houses[0].turn==1 and app.tool=="core:hut","place rotated and keep selection")
	press_key(KEY_P)
	check(app.tool=="core:trail","road editor shortcut")
	await workshot("wild-road")
	ui.use("core:up")
	check(app.terrain_action(true,false,false)=="core:down" and app.terrain_action(false,true,false)=="core:flat" and app.terrain_action(false,false,true)=="core:grade","three held terrain modes")
	await workshot("wild-earth")
	ui.use("core:hand")
	app.rate = 1.
	if shots:
		for i in [0,2,4,10]:
			var animal = view.fauna.animals[i]
			stage.aim = animal.p
			animal.next = view.fauna.clock+4.
			animal.route.clear()
			stage.distance = 5.3
			stage.yaw = animal.root.rotation.y+.71
			ui.overlay.hide()
			stage.pitch = .45
			await get_tree().create_timer(.64).timeout
			await workshot("wild-"+animal.kind)
			ui.overlay.show()
	app.flight()
	await get_tree().create_timer(.48).timeout
	var px = stage.camera.unproject_position(stage.spirit.position)
	check(px.distance_to(app.cursor_position())<1.,"spirit centred on cursor")
	var right := InputEventMouseButton.new()
	right.button_index = MOUSE_BUTTON_RIGHT
	right.position = get_viewport().get_visible_rect().get_center()
	right.pressed = true
	get_viewport().push_input(right,true)
	motion.position = right.position
	motion.relative = Vector2(18,-7)
	get_viewport().push_input(motion,true)
	check(app.captured and app.cursor_position()==right.position,"capture on flight drag")
	right.pressed = false
	get_viewport().push_input(right,true)
	check(not app.captured and not app.turning,"release pointer on mouse up")
	app.flight()
	ui.show_page("admin")
	ui.tab(6)
	await tap(ui.workbench.actions["hare"])
	check(ui.page=="game" and stage.aim==view.fauna.animals[0].p,"observe through F3")
	check(app.book.missing.is_empty(),"nature translations "+str(app.book.missing))
	app.end_lab()

func check_craft(app):
	var ui = app.ui
	var stage = app.stage
	var lab = app.workshop
	ui.prefs.language = "de"
	ui.prefs.swap = false
	ui.options()
	app.start_lab()
	ui.tab(5)
	for key in app.CUES:
		var b = ui.workbench.actions[key]
		b.pressed.emit()
	check(app.CUES.all(func(key):return app.last_sound.has(key)),"audio preview plays every cue")
	await workshot("craft-audio")
	check(lab.command(app,"scenario","logs"),"start timber guide")
	app.choose("core:up")
	press_key(KEY_K)
	await get_tree().create_timer(.38).timeout
	check(app.wood_guide and app.tool=="core:hand","K frames loose timber")
	await workshot("craft-wood")
	ui.celebrate("A")
	ui.celebrate("B")
	check(ui.hero.text.contains("A\nB"),"combine simultaneous milestones")
	for reward in ["A","B","C","D"]:
		ui.celebrate(reward,"ui.acquired",reward)
	check(ui.hero.text.count("\n")==3 and ui.hero.text.contains("A, B, C") and ui.hero.text.contains("1"),"group rewards and keep milestones visible")
	var sim = app.sim
	var before = sim.s.wood
	for i in 2:
		var x = sim.bundle()
		var p = stage.camera.unproject_position(sim.land.world(x.p)+Vector3.UP*.4)
		click(p,true)
		check(app.held==x.id,"grab marked wood "+str(i))
		click(stage.camera.unproject_position(sim.land.world(Vector2.ZERO)),false)
		await get_tree().process_frame
	check(not sim.timber_needed() and sim.s.wood>=before+4,"two hand deliveries credited")
	var terrain = Vector2(4,4)
	var h = sim.land.height(terrain)
	for i in 3:
		sim.tick(.1)
		check(sim.act("host","core:up",terrain,-1,{strength=2.})=="","fast brush stroke "+str(i))
	check(sim.land.height(terrain)>h and sim.restore_ground("host",false),"accelerated terrain and undo")
	check(lab.command(app,"scenario","hamlet"),"hamlet ready")
	app.rate = 0.
	sim = app.sim
	sim.s.hour = .22
	await get_tree().create_timer(.35).timeout
	await workshot("craft-village")
	var m = sim.s.folk[0]
	var loc = stage.camera.unproject_position(sim.land.world(m.p)+Vector3.UP*1.04)
	click(loc,true)
	click(loc,false)
	check(ui.page=="inspect" and ui.house_id==-1 and ui.person==0,"hand opens resident")
	if ui.page=="inspect":
		await workshot("craft-person")
		await tap(ui.inspection.controls["craft.teach"])
		check(m.get("builder",false),"teach from portrait")
		ui.back()
	var house = sim.s.houses.back()
	await get_tree().process_frame
	loc = stage.camera.unproject_position(sim.land.world(house.p)+Vector3.UP*1.4)
	click(loc,true)
	click(loc,false)
	check(ui.page=="inspect" and ui.house_id==house.id,"hand opens school")
	if ui.page=="inspect" and ui.house_id==house.id:
		await tap(ui.inspection.controls["craft.improve"])
		check(house.get("improved",false),"upgrade by button")
		await workshot("craft-house")
		await tap(ui.inspection.controls["craft.move"])
		check(app.moving==house.id,"relocate preview")
		await get_tree().process_frame
		var goal := Vector2(0,4)
		loc = stage.camera.unproject_position(sim.land.world(goal))
		click(loc,true)
		click(loc,false)
		check(app.moving<0 and house.p.distance_to(goal)<.5 and house.improved,"relocate on map")
	check(lab.command(app,"scenario","full"),"full reserve")
	await get_tree().process_frame
	await get_tree().process_frame
	await workshot("craft-mill")
	check(ui.page=="inspect" and get_viewport().get_visible_rect().encloses(ui.inspection.get_global_rect()),"mill card fits")
	await tap(ui.inspection.controls["craft.reserve"])
	check(app.sim.s.freight.phase=="off","release reserve by button")
	ui.back()
	ui.celebrate(app.book.t("unlock",{name=app.book.t("core:baths")}),"ui.acquired")
	await workshot("craft-success")
	app.rate = 0.
	sim = app.sim
	sim.s.wood = 100.
	lab.quiet = true
	for i in 3:
		var plan = sim.coast.PLANS_EXTRA[i]
		var point = [Vector2(4,-3),Vector2(-4,3),Vector2(0,-5)][i]
		check(lab.build(sim,plan,point),"construct "+plan)
	lab.quiet = false
	sim.s.hour = .23
	stage.aim = Vector2.ZERO
	stage.distance = 28.
	stage.pitch = .79
	await get_tree().process_frame
	await workshot("craft-district")
	check(app.book.missing.is_empty(),"craft translations "+str(app.book.missing))
	app.end_lab()

func check_workshop(app):
	var ui = app.ui
	var original = app.sim
	var lab = app.workshop
	var people = original.s.folk.size()
	check(not lab.command(app,"stock"),"reject commands on live island")
	app.start_lab()
	var fits := true
	var screen = get_viewport().get_visible_rect().grow(.5)
	for lang in ["en","de"]:
		ui.prefs.language = lang
		ui.options()
		for i in 7:
			ui.tab(i)
			await get_tree().process_frame
			await get_tree().process_frame
			if i==1:
				check(ui.workbench.action_list.item_count==app.book.actions.size(),"all tools visible "+lang)
				for j in ui.workbench.tool_keys.size():
					ui.workbench.select_tool(j)
					await get_tree().process_frame
					await get_tree().process_frame
					if not screen.encloses(ui.overlay.get_child(1).get_child(0).get_global_rect()):
						print("TOOL ",lang,ui.selection)
						fits = false
				ui.workbench.filter_tools("")
				ui.workbench.action_list.select(1)
				ui.workbench.select_tool(1)
			if i==3:
				check(ui.workbench.scenario_list.item_count==lab.cases(app.book).size(),"all scenarios visible "+lang)
			if i==5:
				check(app.CUES.all(func(key):return ui.workbench.actions.has(key)),"audio preview "+lang)
			if i==6:
				check(app.stage.wilderness.fauna.SPECIES.keys().all(func(key):return ui.workbench.actions.has(key)),"animal preview "+lang)
			if i==4:
				check(ui.workbench.events.item_count>0,"log visible "+lang)
			var rect = ui.overlay.get_child(1).get_child(0).get_global_rect()
			if not screen.encloses(rect):
				fits = false
				print("WORKBENCH ",lang,i,rect)
			if lang=="de":
				await workshot("admin-"+str(i))
	check(fits,"workshop fits both languages")
	ui.tab(0)
	await tap(ui.workbench.actions.unlock)
	check(app.sim.s.players.host.known.size()==app.book.actions.size(),"unlock all via button")
	await tap(ui.workbench.actions.stock)
	check(app.sim.s.wood==9999 and app.sim.s.players.host.e==100,"fill stores via button")
	app.adjust(0,"rate")
	var stamp:float = app.sim.s.time
	await tap(ui.workbench.actions[100])
	check(absf(app.sim.s.time-stamp-10.)<.001,"step paused island")
	check(lab.command(app,"mark"),"place checkpoint")
	ui.tab(1)
	ui.workbench.filter_tools("core:boo")
	await tap(ui.workbench.actions.equip)
	check(app.tool=="core:boo","search and equip in studio")
	press_key(KEY_F3)
	ui.tab(3)
	ui.workbench.filter_cases("seat.send")
	await tap(ui.workbench.run_button)
	check(ui.page=="atlas" and app.sim.s.coast.settled==3,"scenario by event")
	await workshot("admin-seat")
	await tap(ui.atlas.seat_button)
	check(app.sim.s.seat.phase=="sent","reserve seventh seat from atlas")
	lab.command(app,"scenario","dinner")
	ui.person = 6
	ui.show_page("island")
	await get_tree().process_frame
	await get_tree().process_frame
	check(ui.ledger.rows.size()==7 and screen.encloses(ui.ledger.rows[6].get_global_rect()),"seventh portrait in frame")
	await workshot("admin-yrsa")
	ui.show_page("admin")
	lab.person = 6
	ui.tab(2)
	ui.workbench.trigger("poke")
	check(app.sim.s.folk[6].links.host.memory=="poke","individual memory from inspector")
	ui.tab(4)
	ui.workbench.fill_log("poke")
	check(ui.workbench.events.item_count>0,"filtered log includes intervention")
	ui.tab(1)
	ui.workbench.filter_tools("core:plant")
	await tap(ui.workbench.actions.trial)
	check(app.tool=="core:plant" and app.sim.s.players.host.patron==0,"trial generates missing context")
	check(lab.command(app,"back") and app.sim.s.wood==9999 and app.rate==0 and app.sim.s.folk.size()==people,"restore checkpoint after scenario")
	app.end_lab()
	check(app.sim==original and not app.lab and app.rate==1. and app.sim.s.folk.size()==people,"discard workshop and resume original")

func check_monument(app):
	var ui = app.ui
	if not app.workshop.command(app,"scenario","monument"):
		check(false,"monument setup")
		return
	app.rate = 0.
	await get_tree().process_frame
	await get_tree().process_frame
	check(ui.page=="monument" and ui.architect.controls.has("more"),"editor opens from workshop")
	press_key(KEY_ESCAPE)
	press_key(KEY_B)
	await tap(ui.ledger.monument_link)
	var editor = ui.architect
	await tap(editor.controls.more)
	await tap(editor.controls.next0)
	await tap(editor.controls.next4)
	await tap(editor.controls.rule)
	press_key(KEY_E)
	check(editor.plan.parts==["roots","pillars","lantern","drum","crescent"] and editor.plan.vow=="rule","catalogue, editable layers and dedication")
	check(get_viewport().get_visible_rect().encloses(editor.get_global_rect()),"monument editor fits")
	await workshot("idol-editor")
	await tap(editor.controls.start)
	var stage = app.stage
	check(ui.page=="game" and not stage.draft.is_empty(),"enter monument placement")
	press_key(KEY_ESCAPE)
	check(stage.draft.is_empty() and ui.page=="game","cancel monument before spending")
	press_key(KEY_O)
	await tap(ui.architect.controls.start)
	press_key(KEY_Q)
	var site := Vector2(0,5)
	stage.aim = site
	stage.distance = 19.
	stage.yaw = .72
	stage.pitch = .78
	await get_tree().create_timer(.25).timeout
	var here = stage.camera.unproject_position(app.sim.land.world(site))
	click(here,true)
	click(here,false)
	var s = app.sim.s
	check(not s.monument.is_empty() and s.monument.p.distance_to(site)<.3 and stage.draft.is_empty(),"place monument with island click")
	if not s.monument:
		return
	var partial := false
	for i in 1200:
		app.sim.tick(.1)
		if s.monument.done==2 and not partial:
			partial = true
			await get_tree().process_frame
			await get_tree().process_frame
			check(stage.idol.layers[1].visible and not stage.idol.layers[2].visible,"show only the first two courses during construction")
			await workshot("idol-work")
		if s.monument.done>=5:
			break
	await get_tree().process_frame
	await get_tree().process_frame
	check(s.monument.done==5 and stage.idol.visible and stage.idol.layers.size()==5,"village builds the displayed monument")
	if shots:
		await get_tree().create_timer(3.35).timeout
	await workshot("idol-finished")
	press_key(KEY_O)
	await tap(ui.architect.controls.remove)
	check(not s.monument.is_empty(),"dismantling requires confirmation")
	await tap(ui.architect.controls.remove)
	check(s.monument.is_empty() and ui.architect.plan.parts.size()==5,"return to a reusable design")
	ui.back()

extends VBoxContainer

var app
var ui
var book
var lab
var sim
var content
var events
var scenario_list
var query
var run_button
var tabs := []
var actions := {}
var scenario_keys := []
var selected := ""
var event_text
var details
var action_list
var tool_keys := []
var step_keys := [1,10,100,600]
var stats:Label
var next_sample := 0

func _process(_dt):
	if not is_visible_in_tree() or not stats or Time.get_ticks_msec()<next_sample:
		return
	next_sample = Time.get_ticks_msec()+500
	var fps = Engine.get_frames_per_second()
	stats.text = t("info",{seed=sim.s.seed,n=sim.s.folk.size(),time=int(sim.s.time),fps=fps,ms=snappedf(1000./maxf(1,fps),.1),mb=int(OS.get_static_memory_usage()/1048576.),chunks=app.stage.chunks.size()})

func t(key:String,params:={})->String:
	return ui.t(key,params)

func setup(hud):
	ui = hud
	app = ui.app
	book = app.book
	lab = app.workshop
	sim = app.sim
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	add_theme_constant_override("separation",10)
	var top = ui.stack(self,true,12)
	ui.icon(top,"seal",44)
	ui.heading(top,t("admin"),29,ui.HONEY)
	ui.spacer(top)
	stats = ui.label(top,"",15,ui.MINT)
	_process(0.)
	var nav = ui.stack(self,true,8)
	for id in ["lab.world","studio","inspector","lab.cases","log","ui.audio","core:wild"]:
		var idx = tabs.size()
		tabs.append(ui.button(nav,t(id),ui.tab.bind(idx),ui.admin_tab==idx,134,15))
	ui.rule(self)
	content = ui.stack(self,true,16)
	content.size_flags_vertical = Control.SIZE_EXPAND_FILL
	match ui.admin_tab:
		0: world()
		1: studio()
		2: inspector()
		3: scenarios()
		4: journal()
		5: listen()
		6: nature()
	ui.rule(self)
	var footer = ui.stack(self,true,10)
	ui.button(footer,t("language"),ui.language,false,120,16)
	ui.button(footer,t("lab.mark"),execute.bind("mark"),false,178,16)
	var back = ui.button(footer,t("lab.back"),execute.bind("back"),false,178,16)
	back.disabled = lab.checkpoint.is_empty()
	ui.spacer(footer)
	ui.button(footer,t("leave"),app.end_lab,false,170,16)
	ui.button(footer,t("lab.test"),ui.back,true,172,16)

func nature():
	var col = card("core:wild","forest")
	var fauna = app.stage.wilderness.fauna
	ui.paragraph(col,t("lab.fauna"),432,16)
	var row
	var i := 0
	for kind in fauna.SPECIES:
		if i%2==0:
			row = ui.stack(col,true,6)
		actions[kind] = ui.button(row,t("wild."+kind),observe.bind(kind),false,218,16)
		i += 1
	var right = card("lab.wild","rocks")
	var w = sim.s.wild
	ui.label(right,t("wild.stock")+"    "+str(w.stone),17,ui.HONEY)
	ui.button(right,t("lab.masonry"),execute.bind("masonry"),false,210,16)
	ui.paragraph(right,t("lab.desc.wild"),427,16)
	ui.button(right,t("lab.wild"),execute.bind("scenario","wild"),true,235,16)

func observe(kind:String):
	if not lab.allowed(app):
		return
	var fauna = app.stage.wilderness.fauna
	for animal in fauna.animals:
		if animal.kind==kind:
			app.equip("core:hand")
			app.stage.spirit.stop(app.stage)
			app.stage.focus_id = -1
			app.tracking = false
			animal.route.clear()
			animal.next = fauna.clock+5.
			app.stage.aim = animal.p
			app.stage.distance = 5.6
			app.stage.yaw = animal.root.rotation.y+.71
			app.stage.pitch = .43
			return

func listen():
	var menus = card("ui.menuvolume","seal")
	var effects = card("ui.fx","core:hand")
	ui.paragraph(menus,t("cue.mix"),436,16)
	var row
	var count := 0
	for key in app.CUES:
		var parent = menus
		if key not in ["menu","open","close"]:
			if count%2==0:
				row = ui.stack(effects,true,8)
			count += 1
			parent = row
		var b = ui.button(parent,t("cue."+key),app.sound.bind(key),false,215,16)
		b.set_meta("preview",true)
		actions[key] = b

func card(title:String,glyph:String,width:=490):
	var frame = ui.panel(content,16,"inset")
	frame.custom_minimum_size.x = width
	var col = ui.stack(frame,false,10)
	col.alignment = ALIGNMENT_BEGIN
	var row = ui.stack(col,true,12)
	row.alignment = ALIGNMENT_BEGIN
	ui.icon(row,glyph,32)
	ui.heading(row,t(title),23,ui.HONEY)
	return col

func execute(cmd:String,arg=null):
	var success = lab.command(app,cmd,arg)
	if success and cmd in ["scenario","trial"]:
		return
	ui.show_page("admin")
	ui.flash(t("lab.ready" if success else "invalid"))

func command_button(row,key:String,width:=217):
	var b = ui.button(row,t("lab."+key) if key!="undo" else t(key),execute.bind(key),false,width,16)
	actions[key] = b
	return b

func world():
	var s = sim.s
	var left = card("lab.world","atlas")
	ui.paragraph(left,t("lab.rate"),443,15)
	for pair in [["hour","rate"],["wood","e"],["r","f"],["b","hunger"]]:
		var line = ui.stack(left,true,10)
		for k in pair:
			var current = s.players.host.get(k,{"wood":s.wood,"hour":s.hour*100,"hunger":s.folk[0].hunger,"rate":app.rate}.get(k))
			var half = ui.stack(line,true,8)
			half.custom_minimum_size.x = 216
			half.alignment = ALIGNMENT_END
			var spin = ui.spin(half,k,current,0,20 if k=="rate" else (99999 if k=="wood" else 100),.5 if k=="rate" else 1)
			spin.value_changed.connect(app.adjust.bind(k))
	var steps = ui.stack(left,true,6)
	for n in step_keys:
		actions[n] = ui.button(steps,t("lab.fast",{n=n*.1}),execute.bind("step",n),false,106,16)
	if s.watch.mode=="active":
		var fuel = ui.spin(ui.stack(left,true),"lab.fuel",s.watch.fuel/sim.watch.rules.burn*100,0,150,1)
		fuel.value_changed.connect(func(v):lab.command(app,"fuel",v))
	else:
		ui.paragraph(left,t("lab.worldhint"),446,15,ui.HONEY)
	var side = card("lab.cases","book")
	ui.label(side,t("lab.known",{n=s.players.host.known.size(),m=book.actions.size(),r=s.council.round+1,k=s.coast.settled}),16)
	var row = ui.stack(side,true)
	command_button(row,"stock")
	command_button(row,"seals")
	actions.unlock = ui.button(side,t("lab.unlock"),execute.bind("unlock","*"),true,0,17)
	row = ui.stack(side,true)
	command_button(row,"undo").disabled = sim.history.is_empty()
	command_button(row,"redo").disabled = sim.future.is_empty()
	ui.rule(side)
	row = ui.stack(side,true)
	for key in ["seat","dinner"]:
		actions[key] = ui.button(row,t("lab."+key),execute.bind("scenario",key),false,217,16)
	row = ui.stack(side,true)
	ui.button(row,t("lab.cases")+"   ›",ui.tab.bind(3),true,217,16)
	command_button(row,"reset")
	ui.paragraph(side,t("lab.warn"),441,14,ui.MINT)

func search_box(col,key:String):
	var field = LineEdit.new()
	col.add_child(field)
	field.placeholder_text = t(key)
	field.clear_button_enabled = true
	field.custom_minimum_size.y = 36
	field.add_theme_font_size_override("font_size",16)
	return field

func listing(parent):
	var v = ItemList.new()
	parent.add_child(v)
	v.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.auto_height = false
	v.add_theme_font_size_override("font_size",17)
	v.add_theme_constant_override("v_separation",9)
	v.add_theme_color_override("font_selected_color",ui.HONEY)
	v.add_theme_stylebox_override("panel",StyleBoxEmpty.new())
	v.add_theme_stylebox_override("selected",ui.wood("selected",3))
	v.add_theme_stylebox_override("selected_focus",ui.wood("selected",3))
	return v

func scenarios():
	var left = card("lab.cases","atlas",417)
	query = search_box(left,"lab.filter")
	scenario_list = listing(left)
	scenario_list.item_selected.connect(select_case)
	details = card("lab.events","book",562)
	query.text_changed.connect(filter_cases)
	filter_cases("")

func clear_details():
	for node in details.get_children().slice(1):
		details.remove_child(node)
		node.queue_free()

func filter_cases(value:String):
	var list = lab.cases(book)
	scenario_keys.clear()
	scenario_list.clear()
	for key in list:
		var stamps = lab.ROUTES[key.get_slice("/",0)]
		if value.is_empty() or value.to_lower() in (key+" "+list[key]+" "+" ".join(stamps)).to_lower():
			scenario_keys.append(key)
			scenario_list.add_item(list[key])
	if scenario_keys.is_empty():
		clear_details()
		ui.label(details,t("lab.none"))
	else:
		scenario_list.select(0)
		select_case(0)

func select_case(i:int):
	selected = scenario_keys[i]
	clear_details()
	var key = selected.get_slice("/",0)
	ui.left(ui.heading(details,lab.cases(book)[selected],23))
	ui.paragraph(details,t("lab.desc."+key),514,17,ui.CREAM)
	ui.paragraph(details,"   ·   ".join(lab.ROUTES[key]),514,15)
	if key=="blank":
		var seed = ui.spin(ui.stack(details,true),"seed",lab.seed,1,9999999,1)
		seed.value_changed.connect(func(n):lab.seed=int(n))
	ui.spacer(details)
	ui.paragraph(details,t("lab.stub" if key=="visit" else "lab.warn"),510,15,ui.HONEY)
	run_button = ui.button(details,t("lab.run"),execute.bind("scenario",selected),true)

func studio():
	var left = card("studio","book",390)
	query = search_box(left,"lab.filter")
	action_list = listing(left)
	action_list.item_selected.connect(select_tool)
	details = card("lab.choose","pin",590)
	query.text_changed.connect(filter_tools)
	filter_tools("")

func filter_tools(value:String):
	action_list.clear()
	tool_keys.clear()
	for id in book.actions:
		if value.is_empty() or value.to_lower() in (id+" "+t(id)+" "+ui.branch_title(id)).to_lower():
			tool_keys.append(id)
			action_list.add_item(("✓   " if id in sim.s.players.host.known else "·    ")+t(id))
	if tool_keys.is_empty():
		clear_details()
		ui.label(details,t("lab.none"))
	else:
		var i = maxi(0,tool_keys.find(ui.selection))
		action_list.select(i)
		action_list.ensure_current_is_visible()
		select_tool(i)

func select_tool(i:int):
	clear_details()
	var id = tool_keys[i]
	ui.selection = id
	var a = book.actions[id]
	var row = ui.stack(details,true)
	ui.icon(row,id,40)
	ui.heading(row,t(id),25,ui.HONEY)
	ui.paragraph(details,ui.branch_title(id)+"    /    "+id,538,14)
	ui.paragraph(details,t(id+".tip"),535,16,ui.CREAM)
	var fields := {}
	var keys = lab.TOOLS[a.type].duplicate()
	if "sow" in a.effects:
		keys = ["cost"]
	if "invite" in a.effects:
		keys = []
	keys.append_array(a.need.keys())
	for j in keys.size():
		if j%3==0:
			row = ui.stack(details,true,8)
		var k = keys[j]
		var step_size := .01 if k=="power" and a.type=="land" else (.1 if k in ["power","radius"] else 1.)
		var lo := .4 if k=="radius" else (.1 if k=="power" else 0.)
		var hi := 50. if k=="cost" else (6. if k=="radius" else (8. if k=="power" else 100.))
		if k in ["beacon","holm"]:
			hi = 1.
		if a.type=="road" and k in ["radius","power"]:
			hi = 1.5 if k=="radius" else 1.65
			lo = .4 if k=="radius" else 1.
			step_size = .01
		var field = ui.stack(row,false,3)
		fields[k] = ui.spin(field,k,a.get(k,a.need.get(k)),lo,hi,step_size)
	ui.spacer(details)
	row = ui.stack(details,true)
	actions.equip = ui.button(row,t("lab.equip"),equip.bind(id),true,272,16)
	ui.button(row,t("apply"),commit.bind(id,fields),false,230,16).disabled = fields.is_empty()
	row = ui.stack(details,true)
	actions.trial = ui.button(row,t("lab.preview"),execute.bind("trial",id),false,161,15)
	actions.trial.tooltip_text = t("lab.warn")
	var load_button = ui.button(row,t("import"),app.import_draft,false,158,15)
	load_button.disabled = not FileAccess.file_exists(app.draft_path())
	ui.button(row,t("export"),func():
		app.export_draft()
		load_button.disabled = not FileAccess.file_exists(app.draft_path()),false,174,15)

func commit(id:String,fields:Dictionary):
	var draft = book.actions[id].duplicate(true)
	for k in fields:
		if k in draft:
			draft[k] = fields[k].value
		else:
			draft.need[k] = fields[k].value
	app.edit(id,draft)

func equip(id:String):
	if not lab.command(app,"unlock",id):
		return
	ui.use(id)

func inspector():
	var left = card("inspector","b")
	var list = listing(left)
	for m in sim.s.folk:
		list.add_item(t("person",{name=book.names[m.id],state=t(m.state),h=int(m.hunger),en=int(m.energy)}))
	lab.person = mini(lab.person,sim.s.folk.size()-1)
	list.select(lab.person)
	list.item_selected.connect(func(i):lab.person=i;ui.show_page("admin"))
	var m = sim.s.folk[lab.person]
	var l = m.links.host
	ui.paragraph(left,t(l.memory,{name=app.book.names[m.id]}),443,16,ui.HONEY)
	var genes = ui.stack(left,true,6)
	for i in sim.toll.TRAITS.size():
		var key = sim.toll.TRAITS[i]
		var field = ui.stack(genes,false,2)
		var value = ui.spin(field,"toll."+key,m.nature.genes[i],0,100,1)
		value.value_changed.connect(change.bind(key))
	ui.button(left,t("lab.observe"),follow,false,0,16)
	var side = card("lab.choose","pin")
	var row = ui.stack(side,true,6)
	for k in lab.FIELDS:
		var field = ui.stack(row,false,2)
		var spin = ui.spin(field,lab.FIELDS[k],m.get(k,l.get(k)),0,100,1)
		spin.custom_minimum_size.x = 82
		spin.value_changed.connect(change.bind(k))
	row = ui.stack(side,true,8)
	var others = sim.s.folk.filter(func(o):return o.id!=m.id)
	var who := OptionButton.new()
	row.add_child(who)
	for other in others:
		who.add_item(book.names[other.id])
	var tie = ui.spin(row,"lab.tie",sim.village.tie(sim.s,m.id,others[0].id),-9,9,1)
	who.item_selected.connect(func(i):tie.set_value_no_signal(sim.village.tie(sim.s,m.id,others[i].id)))
	tie.value_changed.connect(func(v):
		if lab.allowed(app):
			var other = others[who.selected].id
			sim.village.shift(sim.s,m.id,other,int(v)-sim.village.tie(sim.s,m.id,other))
			lab.record(sim,"tie",[m.id,other,v]))
	ui.caps(side,t("lab.spawn"),13)
	row = ui.stack(side,true,5)
	for key in ["fruit","plum","wood","relic"]:
		ui.button(row,t("ui.shard" if key=="relic" else key),trigger.bind(key),false,105,15)
	ui.caps(side,t("lab.react"),13)
	var pick := OptionButton.new()
	side.add_child(pick)
	pick.fit_to_longest_item = false
	pick.clip_text = true
	for key in lab.REACTIONS:
		pick.add_item(key+"    ·    "+t(key))
	ui.button(side,t("lab.go"),func():trigger(lab.REACTIONS.keys()[pick.selected]),true,0,16)

func change(value:float,key:String):
	if not lab.allowed(app) or not lab.change(sim,lab.person,key,value):
		ui.flash(t("invalid"))

func trigger(key:String):
	if lab.allowed(app) and lab.change(sim,lab.person,key,0):
		ui.show_page("admin")
		ui.flash(t("lab.ready"))
	else:
		ui.flash(t("invalid"))

func follow():
	app.equip("core:hand")
	app.stage.spirit.stop(app.stage)
	app.stage.focus_id = lab.person
	app.stage.aim = sim.s.folk[lab.person].p
	app.stage.distance = 6.

func journal():
	var col = card("log","book",987)
	query = search_box(col,"lab.id")
	query.text = ui.filter
	events = listing(col)
	events.add_theme_font_size_override("font_size",15)
	event_text = ui.paragraph(col,"",925,15,ui.HONEY)
	event_text.max_lines_visible = 3
	events.item_selected.connect(show_entry)
	query.text_changed.connect(fill_log)
	fill_log(ui.filter)

func fill_log(value:String):
	ui.filter = value
	events.clear()
	for entry in lab.history:
		var line = "%6.1f s    ·    %s    ·    %s    ·    %s" % [entry.time,entry.actor,entry.kind,str(entry.detail) if entry.detail!=null else ""]
		if value.is_empty() or value.to_lower() in line.to_lower():
			var idx = events.add_item(line)
			events.set_item_metadata(idx,entry)
	if events.item_count:
		events.select(0)
		show_entry(0)
	else:
		event_text.text = t("lab.none")

func show_entry(i:int):
	var e = events.get_item_metadata(i)
	event_text.text = "#%d    %s    ·    %s    ·    %s"%[e.id,e.kind,str(e.p.snapped(Vector2.ONE*.1)),str(e.detail)]

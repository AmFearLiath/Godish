extends Control
var ui
var app
var title:Label
var status:Label
var flight:Button
var council_button:Button
var atlas_button
var stats := {}
var bar
var works
var active:Label
var logbook:Label
var day:Label
var hint:PanelContainer
var hint_title:Label
var hint_text:Label
var hover := ""
var hover_at := 0.
var previous := ""
var tasks:VBoxContainer
var cards := {}

func glass()->StyleBoxFlat:
	return ui.box(Color("10191bd9" if ui.prefs.contrast else "10191ba8"),Color("caae782d"),9)

func track(key:String,caption:String,description:String,progress:String,done:bool):
	var data = cards.get(key)
	var now := Time.get_ticks_msec()
	if data==null:
		var frame = ui.panel(tasks,0)
		frame.add_theme_stylebox_override("panel",glass())
		var row = ui.stack(frame,true,8)
		var pin = ui.tile(row,"pin","",ui.pin.bind(key),34,34,19)
		pin.focus_mode = FOCUS_NONE
		pin.size_flags_vertical = SIZE_SHRINK_CENTER
		var text_box = ui.stack(row,false,2)
		data = {node=frame,button=pin,head=ui.left(ui.caps(text_box,caption,12,ui.HONEY,1)),body=ui.paragraph(text_box,"",302,15,ui.CREAM),stamp="",until=0,tween=null,showing=false}
		cards[key] = data
		frame.hide()
	var stamp := description+progress+str(done)
	var patron = app.sim.s.players[app.actor].patron
	var tree = app.sim.s.orchard.get(patron)
	if key=="guide" and tree and tree.count==0 and tree.planted>=0 and not tree.blocked and app.sim.s.watch.mode!="active":
		stamp = str([patron,tree.planted,tree.next<=app.sim.s.time,ui.prefs.language])
		data.body.text = description
	var notice_key = ui.pin_key(key)
	var fixed:bool = ui.pinned(key) and not done
	if data.stamp!=stamp:
		var first:bool = not ui.notices.has(notice_key)
		data.stamp = stamp
		data.head.text = ("✓  " if done else "")+caption.to_upper()+"    "+progress
		data.body.text = description
		data.until = now+(3200 if done else (9000 if key=="guide" else 5500))
		if ui.notices.get(notice_key,{}).get("stamp")==stamp:
			data.until = ui.notices[notice_key].until
		elif first and (done or (key!="guide" and app.sim.s.council.round==0)):
			data.until = 0
		ui.notices[notice_key] = {stamp=stamp,until=data.until}
		if ui.prefs.motion:
			data.body.modulate = Color("ffe296")
			data.body.create_tween().tween_property(data.body,"modulate",Color.WHITE,.85)
	data.button.visible = not done
	data.button.set_active(fixed)
	data.button.tooltip_text = t("bar.unpin" if fixed else "bar.pin")
	var alert:bool = key=="guide" and app.sim.s.watch.mode=="active" and (app.sim.s.watch.blocked or app.sim.s.watch.fuel<=0)
	var display:bool = fixed or alert or (ui.prefs.goals and now<data.until)
	if display==data.showing:
		return
	data.showing = display
	if data.tween:
		data.tween.kill()
	if not ui.prefs.motion:
		data.node.visible = display
	elif display:
		data.node.show()
		data.node.modulate.a = 0.
		data.tween = data.node.create_tween()
		data.tween.tween_property(data.node,"modulate:a",1.,.2)
	else:
		data.tween = data.node.create_tween()
		data.tween.tween_property(data.node,"modulate:a",0.,.26)
		data.tween.tween_callback(data.node.hide)

func objectives(s):
	var c = s.council
	var rules = app.book.council
	var list = rules.requests(c)
	for key in cards.keys():
		if key!="guide" and not list.has(key):
			cards[key].node.hide()
			cards[key].node.queue_free()
			cards.erase(key)
	track("guide",t("ui.aim"),ui.objective_text(),"",false)
	for key in list:
		var n = rules.count(c,key)
		track(key,t("c.title"),t("c.firstgift" if key=="gift" and list[key]==1 else "task."+key),"%d / %d"%[n,list[key]],n>=list[key])

func t(key:String,params:={})->String:
	return ui.t(key,params)

func shortcut(parent,key:String,caption:String,call:Callable,width:int,description:String):
	var b = ui.tile(parent,key,caption,call,width,42)
	b.focus_mode = Control.FOCUS_NONE
	b.mouse_entered.connect(enter.bind(description))
	b.mouse_exited.connect(enter.bind(""))
	return b.caption

func enter(id:String):
	hover = id
	hover_at = Time.get_ticks_msec()

func setup(hud):
	ui = hud
	app = ui.app
	mouse_filter = MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	ui.veil(self,2)
	var w:float = size.x
	var h:float = size.y
	var crest = ui.button(self,"",ui.show_page.bind("island"))
	ui.bare(crest)
	crest.focus_mode = Control.FOCUS_NONE
	crest.position = Vector2(w-419,18)
	crest.size = Vector2(400,82)
	crest.mouse_entered.connect(enter.bind("ui.isle"))
	crest.mouse_exited.connect(enter.bind(""))
	crest.add_theme_stylebox_override("normal",glass())
	crest.add_theme_stylebox_override("hover",ui.box(Color("192426de"),ui.EDGE,8))
	var row = ui.stack(crest,true,13)
	row.position = Vector2(14,8)
	row.mouse_filter = MOUSE_FILTER_IGNORE
	ui.icon(row,"seal",56)
	var group = ui.stack(row,false,3)
	group.mouse_filter = MOUSE_FILTER_IGNORE
	title = ui.left(ui.heading(group,"",22))
	var values = ui.stack(group,true,6)
	values.alignment = BoxContainer.ALIGNMENT_BEGIN
	values.mouse_filter = MOUSE_FILTER_IGNORE
	for axis in ["b","r","f"]:
		ui.icon(values,axis,19,{"b":ui.HONEY,"r":Color("9bd3bc"),"f":Color("e89b79")}[axis])
		stats[axis] = ui.left(ui.label(values,"",16))
		stats[axis].custom_minimum_size.x = 32
	status = stats.b
	tasks = ui.stack(self,false,4)
	tasks.position = Vector2(w-391,164)
	tasks.alignment = BoxContainer.ALIGNMENT_BEGIN
	tasks.mouse_filter = MOUSE_FILTER_IGNORE
	council_button = ui.button(self,"",ui.show_page.bind("council"),false,157,15)
	council_button.focus_mode = Control.FOCUS_NONE
	var info = ui.panel(self,6)
	info.add_theme_stylebox_override("panel",glass())
	var top = ui.stack(info,true,8)
	ui.spacer(top,4)
	for axis in ["wood","e"]:
		ui.icon(top,axis,22,ui.HONEY if axis=="wood" else Color("94d7cb"))
		stats[axis] = ui.label(top,"",18)
		stats[axis].custom_minimum_size.x = 32
	ui.icon(top,"rule",15)
	logbook = shortcut(top,"watch:guide",t("ui.watch")+"   J",ui.show_page.bind("watch"),161,"watch")
	shortcut(top,"pause","",ui.show_page.bind("pause"),41,"pause")
	info.name = "Supplies"
	info.set_anchors_preset(PRESET_TOP_RIGHT)
	info.offset_top = 91
	info.offset_right = -19
	info.offset_left = -419
	info.offset_bottom = 145
	info.grow_horizontal = GROW_DIRECTION_BEGIN
	info.mouse_entered.connect(func():if hover=="": enter("wood"))
	info.mouse_exited.connect(enter.bind(""))
	flight = ui.tile(self,"seal","V",app.flight,64,42,23)
	flight.focus_mode = FOCUS_NONE
	flight.position = Vector2(w-419,149)
	flight.mouse_entered.connect(enter.bind("flight"))
	flight.mouse_exited.connect(enter.bind(""))
	day = ui.plaque(self,-187,150,1.,14)
	day.add_theme_stylebox_override("normal",glass())
	tasks.position.y = 201
	day.mouse_filter = MOUSE_FILTER_STOP
	if app.lab:
		var admin = ui.button(self,t("admin")+"   F3",ui.show_page.bind("admin"),false,204,16)
		admin.position = Vector2(18,18)
		admin.focus_mode = Control.FOCUS_NONE
		var lab = ui.caps(self,t("lab.active",{rate=app.rate}),13,ui.DANGER)
		lab.position = Vector2(18,66)
		lab.size = Vector2(400,24)
		lab.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		lab.add_theme_constant_override("outline_size",6)
		lab.add_theme_color_override("font_outline_color",ui.INK)
	atlas_button = ui.tile(self,"atlas","M",ui.show_page.bind("atlas"),261,47,30,16)
	atlas_button.position = Vector2(18,96 if app.lab else 18)
	atlas_button.focus_mode = FOCUS_NONE
	atlas_button.mouse_entered.connect(enter.bind("coast.title"))
	atlas_button.mouse_exited.connect(enter.bind(""))
	active = ui.plaque(self,0,h-140,.5,16)
	active.mouse_filter = MOUSE_FILTER_STOP
	active.add_theme_font_override("font",ui.serif)
	bar = preload("res://interface/action_bar.gd").new()
	add_child(bar)
	bar.setup(self)
	works = preload("res://interface/works.gd").new()
	add_child(works)
	works.setup(self)
	hint = ui.panel(self,17)
	hint.mouse_filter = MOUSE_FILTER_IGNORE
	var lines = ui.stack(hint,false,5)
	lines.mouse_filter = MOUSE_FILTER_IGNORE
	hint_title = ui.left(ui.heading(lines,"",21,ui.HONEY))
	hint_text = ui.paragraph(lines,"",288,16,ui.CREAM)
	hint.hide()
	refresh()

func refresh():
	var sim = app.sim
	var s = sim.s
	var player = s.players[app.actor]
	var coast_state:String = sim.coast.caption(sim)
	var caption := t(coast_state)+"   "+str(s.coast.settled)+"/3"
	if s.coast.opened>s.coast.settled:
		for house in s.houses:
			if house.progress<1. and sim.coast.qualifies(s.coast.settled,house.plan) and sim.coast.region(house.p)==s.coast.settled:
				caption = t("coast.name"+str(s.coast.settled))+"   "+str(int(house.progress*100))+" %"
				break
	if s.coast.settled==3:
		caption = t("seat.duty" if s.seat.phase=="ready" else "seat.note")
	atlas_button.caption.text = caption+"   M"
	atlas_button.mark(coast_state=="coast.ready" or (s.coast.settled==3 and sim.hearth.goal(sim)=="seat.ask"),false)
	flight.set_active(app.stage.spirit.active)
	title.text = t(player.title)
	for axis in ["b","r","f","wood","e"]:
		stats[axis].text = str(int(s.wood if axis=="wood" else player[axis]))
	day.text = "   "+t("ui.people",{seed=s.seed,n=1+int(s.time/sim.cfg.day)})+"   "
	var w = s.watch
	objectives(s)
	council_button.text = t("c.prompt",{n=s.council.marks})
	council_button.position = Vector2(size.x-176,149)
	logbook.text = t("ui.watch")+"   J" if w.mode!="active" else "%d/%d    ·    %d s    J"%[w.rescued,w.rescued+w.rafts.size(),ceili(w.fuel)]
	logbook.add_theme_color_override("font_color",ui.DANGER if w.mode=="active" and w.fuel<8 else ui.CREAM)
	bar.refresh()
	works.select()
	works.refresh()
	if not works.panel:
		active.position.y = size.y-140
	var text := "   "+t(app.tool)+str(ui.price(app.tool))+"   "
	if app.tool=="core:invite":
		text = t("life.choose") if app.cook<0 else t("life.pick",{name=app.book.names[app.cook]})
	if active.text!=text:
		active.text = text
		active.reset_size()
	update_hint(sim,player)

func update_hint(sim,player):
	var id := hover
	var line := ""
	var name_tag := ""
	var at := get_local_mouse_position()
	var tree_id := -1
	if id!="" and Time.get_ticks_msec()-hover_at<130:
		hint.hide()
		return
	if app.book.actions.has(id):
		name_tag = t(id)+ui.price(id)
		line = ui.instructions(id)
		if id in ui.discoveries:
			name_tag = t("bar.new")+"   ·   "+name_tag
	elif app.book.groups.has(id):
		name_tag = ui.branch_title(id)
		line = t("bar.open" if not app.book.groups[id].has("parent") else "bar.more")
	elif id.begins_with("bar."):
		name_tag = t(id)
		line = t("bar.how",{key=OS.get_keycode_string(app.switch_key)}) if id=="bar.switch" else (ui.branch_title(bar.current) if bar.current!="" else t("bar.more"))
	elif id!="":
		name_tag = t(id)
		match id:
			"ui.powers": line = t("ui.bind")
			"ui.isle":
				name_tag += "   [I]"
				line = t("b")+" "+status.text+"    "+t("r")+" "+stats.r.text+"    "+t("f")+" "+stats.f.text
			"coast.title":
				var c = sim.s.coast
				var error:String = sim.coast.gate(sim,c.opened)
				line = t("coast.goal"+str(c.settled)) if c.settled<c.opened else (t("coast.complete") if c.settled==3 else (t("coast.free") if error=="" else t(error)))
				if c.settled==3:
					line = t(sim.hearth.goal(sim))
			"flight": line = t("flight.help")
			"pause": line = t("ui.save")
			"watch": line = t("watch.fuel",{a=sim.s.watch.rescued,b=sim.s.watch.rescued+sim.s.watch.rafts.size(),s=ceili(sim.s.watch.fuel)}) if sim.s.watch.mode=="active" else t("watch."+sim.watch.chapter(sim.s.watch).key)
			"wood": line = stats.wood.text+" "+t("wood")+"    "+stats.e.text+" "+t("e")
	elif ui.prefs.tips and app.stage.valid and not app.painting and not app.turning and app.held<0 and (app.tool=="core:hand" or app.book.actions[app.tool].has("context") or app.tool=="core:graft"):
		tree_id = app.tree_at(get_viewport().get_mouse_position())
		if app.stage.resident>=0:
			var m = sim.s.folk[app.stage.resident]
			name_tag = app.book.names[m.id]+"   ·   "+t(m.state)
			line = t("hunger")+" "+str(int(m.hunger))+"    "+t("ui.energy")+" "+str(int(m.energy))+"     [F]"
			if app.tool=="core:invite":
				line = t("life.trait"+str(m.id))
			elif app.book.actions[app.tool].type=="grove" and app.tool!="core:graft":
				line = ui.sponsor(m.id) if app.book.actions[app.tool].get("context")=="resident" else ui.sponsor(player.patron)
			elif sim.s.orchard.has(m.id):
				line += "\n"+ui.tree_line(m.id)
		elif app.stage.hover>=0:
			var item = sim.item(app.stage.hover)
			if item:
				name_tag = t(item.kind)
				line = t(app.item_help(item.kind))
		elif tree_id>=0:
			name_tag = t("orch.tree",{name=app.book.names[tree_id]})
			line = ui.tree_line(tree_id)
		elif not sim.s.houses.is_empty():
			for house in sim.s.houses:
				if house.p.distance_to(app.stage.point)<1.55:
					name_tag = t(house.plan)
					line = t(house.plan+".tip") if house.progress>=1. else t("ui.construction",{n=int(house.progress*100)})
					if house.plan=="core:hut" and house.progress>=1.:
						name_tag = t("life.title") if house.has("kitchen") else name_tag
						line += "\n"+t("life.book")
					break
	if line=="":
		hint.hide()
		return
	if line!=previous or name_tag!=hint_title.text:
		previous = line
		hint_title.text = name_tag
		hint_text.text = line
		hint.reset_size()
	hint.show()
	var pos := at+Vector2(33,22)
	if hover=="":
		pos.y = at.y-hint.size.y-38
	if hover!="" and at.y>=bar.base.position.y-105:
		pos.y = (bar.tray.position.y if bar.tray else bar.base.position.y)-hint.size.y-6
		pos.x = at.x-hint.size.x*.5
	if pos.x+hint.size.x>size.x-15:
		pos.x = at.x-hint.size.x-20
	if pos.y+hint.size.y>size.y-100:
		pos.y = minf(at.y-24,size.y-142)-hint.size.y
	hint.position = pos.clamp(Vector2.ONE*10,size-hint.size-Vector2.ONE*10)

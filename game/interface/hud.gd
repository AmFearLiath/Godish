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
var accelerators := {}
var hover_at := 0.
var previous := ""
var tasks:VBoxContainer
var cards := {}

func glass()->StyleBoxFlat:
	return ui.box(Color("10191bd9" if ui.prefs.contrast else "10191ba8"),Color("caae782d"),9)

func track(key:String,caption:String,description:String,progress:String,done:bool):
	var data = cards.get(key)
	if data==null:
		var frame = ui.panel(tasks,0)
		frame.add_theme_stylebox_override("panel",glass())
		var row = ui.stack(frame,true,8)
		var pin = ui.tile(row,"pin","",ui.pin.bind(key),29,29,16)
		pin.focus_mode = FOCUS_NONE
		pin.size_flags_vertical = SIZE_SHRINK_CENTER
		var text_box = ui.stack(row,false,2)
		data = {node=frame,button=pin,head=ui.left(ui.caps(text_box,caption,12,ui.HONEY,1)),body=ui.paragraph(text_box,"",255,14,ui.CREAM),stamp="",until=0,tween=null,showing=false}
		if key in ["stock","guide"]:
			data.body.mouse_filter = MOUSE_FILTER_STOP
			data.body.mouse_default_cursor_shape = CURSOR_POINTING_HAND
			data.body.gui_input.connect(func(e):
				if e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_LEFT:
					if key=="stock":
						app.show_timber()
					else:
						ui.show_page("story"))
		cards[key] = data
		frame.hide()
	var stamp := caption+description+progress+str(done)
	var patron = app.sim.s.players[app.actor].patron
	var tree = app.sim.s.orchard.get(patron)
	if key=="guide" and app.sim.s.post.mode not in ["hungry","bridge","travel"] and tree and tree.count==0 and tree.planted>=0 and not tree.blocked and app.sim.s.watch.mode!="active":
		stamp = str([patron,tree.planted,tree.next<=app.sim.s.time,ui.prefs.language])
		data.body.text = description
	var fixed:bool = ui.pinned(key) and not done
	if data.stamp!=stamp:
		data.stamp = stamp
		data.head.text = ("✓  " if done else "")+caption.to_upper()+"    "+progress
		data.body.text = description
		if ui.prefs.motion:
			data.body.modulate = Color("ffe296")
			data.body.create_tween().tween_property(data.body,"modulate",Color.WHITE,.85)
	data.button.visible = not done
	data.button.set_active(fixed)
	data.button.tooltip_text = t("bar.unpin" if fixed else "bar.pin")
	var alert:bool = key=="guide" and app.sim.s.watch.mode=="active" and (app.sim.s.watch.blocked or app.sim.s.watch.fuel<=0)
	var display:bool = fixed or alert or (ui.prefs.goals and (key=="guide" or (key=="stock" and app.wood_guide and not done)))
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

func saw_wood()->bool:
	return app.sim.s.time>12. or app.sim.s.built>0 or app.sim.s.council.round>0

func objectives(s):
	var c = s.council
	var rules = app.book.council
	var list = rules.requests(c)
	for key in cards.keys():
		if key not in ["guide","town"] and not list.has(key):
			cards[key].node.hide()
			cards[key].node.queue_free()
			cards.erase(key)
	var guide = ui.objective_text()
	var chapter = app.sim.toll.chapter(s)
	var title_key = "toll.ch"+str(chapter)
	if s.watch.mode=="active":
		title_key = "watch"
	elif ui.mail_focus(s) and s.toll.alarm<0 and chapter not in [0,6]:
		title_key = "ui.aim"
	track("guide",t(title_key),guide,"C",false)
	var village = app.sim.settlers
	var info = village.report(app.sim)
	var lines := PackedStringArray()
	if info!=guide:
		lines.append(info)
	if s.watch.won and not s.town.eggs:
		var farm = t(village.farm_goal(app.sim))
		if farm!=guide and farm!=info:
			lines.append(farm)
	if lines.is_empty():
		lines.append(t("guide.village",{n=s.life.meals,v=s.watch.won}))
	track("town",village.census(app.sim),"\n".join(lines),"I",false)
	for key in list:
		var n = rules.count(c,key)
		track(key,t("c.title"),t("c.firstgift" if key=="gift" and list[key]==1 else "task."+key),"%d / %d"%[n,list[key]],n>=list[key])

func t(key:String,params:={})->String:
	return ui.t(key,params)

func shortcut(parent,key:String,caption:String,call:Callable,width:int,description:String):
	var b = ui.tile(parent,key,"",call,width,33,21,14)
	accelerators[description] = caption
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
	var info = ui.panel(self,9,"oak")
	info.name = "Supplies"
	info.set_anchors_preset(PRESET_TOP_RIGHT)
	info.offset_top = 14
	info.offset_right = -16
	info.offset_left = -340
	info.grow_horizontal = GROW_DIRECTION_BEGIN
	var group = ui.stack(info,false,3)
	var crest = ui.stack(group,true,7)
	var crest_link = ui.tile(crest,"seal","I",ui.show_page.bind("island"),44,30,20,13)
	crest_link.mouse_entered.connect(enter.bind("ui.isle"))
	crest_link.mouse_exited.connect(enter.bind(""))
	title = ui.left(ui.heading(crest,"",18,ui.HONEY))
	ui.spacer(crest)
	day = ui.label(crest,"",13,ui.MINT)
	var values = ui.stack(group,true,4)
	for axis in ["b","r","f","e","wood"]:
		if axis=="wood":
			var timber = ui.tile(values,"wood","K",app.show_timber,45,29,20,13)
			timber.tooltip_text = t("wood.find")
			timber.name = "Timber"
		else:
			ui.icon(values,axis,17,{"b":ui.HONEY,"r":Color("9bd3bc"),"f":Color("e89b79"),"e":Color("94d7cb")}[axis])
		stats[axis] = ui.left(ui.label(values,"",15))
		stats[axis].custom_minimum_size.x = 28
	status = stats.b
	info.mouse_entered.connect(enter.bind("wood"))
	info.mouse_exited.connect(enter.bind(""))
	tasks = ui.stack(self,false,5)
	tasks.position = Vector2(w-340,105)
	tasks.alignment = BoxContainer.ALIGNMENT_BEGIN
	tasks.mouse_filter = MOUSE_FILTER_IGNORE
	var ribbon = ui.panel(self,5,"oak")
	ribbon.position = Vector2(16,14)
	var top = ui.stack(ribbon,true,2)
	shortcut(top,"pin","C",ui.show_page.bind("story"),37,"toll.title")
	atlas_button = ui.tile(top,"atlas","",ui.show_page.bind("atlas"),37,33,22,14)
	council_button = ui.tile(top,"seal","",ui.show_page.bind("council"),37,33,21,14)
	logbook = shortcut(top,"watch:guide","J",ui.show_page.bind("watch"),37,"watch")
	shortcut(top,"kitchen","L",ui.show_page.bind("life"),37,"life")
	ui.icon(top,"rule",12)
	shortcut(top,"book","Tab",ui.show_page.bind("powers"),37,"ui.powers")
	shortcut(top,"core:hut","B",ui.build_catalogue,37,"site.catalog")
	shortcut(top,"trailway","P",ui.use.bind("core:trail"),37,"core:trail")
	flight = ui.tile(top,"flight","",app.flight,37,33,22,14)
	ui.icon(top,"rule",12)
	shortcut(top,"pause","Esc",ui.show_page.bind("pause"),37,"pause")
	accelerators.flight = "V"
	for b in top.get_children():
		b.focus_mode = FOCUS_NONE
	for b in [atlas_button,council_button,flight]:
		b.mouse_entered.connect(enter.bind("flight" if b==flight else ("coast.title" if b==atlas_button else "c.title")))
		b.mouse_exited.connect(enter.bind(""))
	if app.lab:
		var admin = ui.button(self,t("admin")+"   F3",ui.show_page.bind("admin"),false,169,15)
		admin.position = Vector2(16,69)
		admin.focus_mode = FOCUS_NONE
		var lab = ui.left(ui.caps(self,t("lab.active",{rate=app.rate}),12,ui.DANGER,1))
		lab.position = Vector2(195,80)
		lab.add_theme_constant_override("outline_size",5)
		lab.add_theme_color_override("font_outline_color",ui.INK)
	var guide = preload("res://interface/delivery.gd").new()
	add_child(guide)
	guide.setup(ui)
	active = ui.plaque(self,0,h-108,.5,16)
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
	accelerators["coast.title"] = caption+"   M"
	atlas_button.mark(coast_state=="coast.ready" or (s.coast.settled==3 and sim.hearth.goal(sim)=="seat.ask"),false)
	flight.set_active(app.stage.spirit.active)
	title.text = t(player.title)
	for axis in ["b","r","f","wood","e"]:
		stats[axis].text = str(int(s.wood if axis=="wood" else player[axis]))
	day.text = t("life.day",{d=1+int(s.time/sim.cfg.day)})
	var w = s.watch
	objectives(s)
	accelerators["c.title"] = t("c.prompt",{n=s.council.marks})
	accelerators.watch = "J" if w.mode!="active" else "%d/%d    ·    %d s    J"%[w.rescued,w.rescued+w.rafts.size(),ceili(w.fuel)]
	logbook.get_parent().get_parent().mark(w.mode=="active" and w.fuel<8,false)
	bar.refresh()
	works.select()
	works.refresh()
	if not works.panel:
		active.position.y = size.y-108
	var text := "   "+t(app.terrain_brush())+str(ui.price(app.tool))+"   "
	if app.book.actions[app.tool].type=="wild":
		text += "   ·   "+t("wild.stock")+" "+str(s.wild.stone)
	if works.paint>=0:
		text = t("ground")+"    ·    "+t("ground."+str(works.paint))
	if app.wood_guide:
		text = t("wood.guide")
	elif app.moving>=0:
		text = t("craft.position")
	elif app.tool=="core:invite":
		text = t("life.choose") if app.cook<0 else t("life.pick",{name=app.book.names[app.cook]})
	if active.text!=text:
		active.text = text
		active.reset_size()
	update_hint(sim,player)

func update_hint(sim,player):
	if app.wood_guide or app.held>=0:
		hint.hide()
		return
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
		if id=="core:terrain":
			line = t("site.terrain")+"\n"+t("site.smooth")
		elif id=="core:build":
			line = t("site.quick")
		else:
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
			"toll.title": line = t("toll.opening")
			"flight": line = t("flight.help")
			"pause": line = t("ui.save")
			"watch": line = t("watch.fuel",{a=sim.s.watch.rescued,b=sim.s.watch.rescued+sim.s.watch.rafts.size(),s=ceili(sim.s.watch.fuel)}) if sim.s.watch.mode=="active" else t("watch."+sim.watch.chapter(sim.s.watch).key)
			"wood": line = stats.wood.text+" "+t("wood")+"    "+stats.e.text+" "+t("e")
	elif ui.prefs.tips and app.stage.valid and not app.painting and not app.turning and app.held<0 and (app.tool=="core:hand" or app.book.actions[app.tool].has("context") or app.tool=="core:graft"):
		tree_id = app.tree_at(get_viewport().get_mouse_position())
		if app.stage.draft:
			pass
		elif app.stage.resident>=0:
			var m = sim.s.folk[app.stage.resident]
			name_tag = app.book.names[m.id]+"   ·   "+t(m.state)
			line = t("hunger")+" "+str(int(m.hunger))+"    "+t("ui.energy")+" "+str(int(m.energy))+"     [F]"
			if app.tool=="core:invite":
				line = t("life.trait"+str(m.id))
			elif app.book.actions[app.tool].type=="grove" and app.tool!="core:graft":
				line = ui.sponsor(m.id) if app.book.actions[app.tool].get("context")=="resident" else ui.sponsor(player.patron)
			elif sim.s.orchard.has(m.id):
				line += "\n"+ui.tree_line(m.id)
			if app.tool=="core:hand":
				line += "\n"+t("toll."+sim.toll.disposition(m))+"  ·  "+t("craft.click")
		elif app.stage.on_stag(sim,get_viewport().get_mouse_position()) and app.stage.hover<0:
			name_tag = t("brack.title")+"    N"
			line = t("brack.tip")
		elif app.stage.hover>=0:
			var item = sim.item(app.stage.hover)
			if item:
				name_tag = t(item.kind)
				line = t(app.item_help(item.kind))
		elif app.stage.on_monument(sim,get_viewport().get_mouse_position()):
			var b = sim.s.monument
			name_tag = t("mon."+b.vow+".title")+"   ·   O"
			line = t("mon.progress",{n=b.done,v=b.parts.size()}) if b.done<b.parts.size() else t("mon."+b.vow+".tip")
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
					if app.tool=="core:hand":
						line += "\n"+t("craft.click")
					break
	if id in accelerators:
		name_tag += "     "+accelerators[id]
		if line=="":
			line = t("site.open")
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

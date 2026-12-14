extends Control
var ui
var app
var title:Label
var status:Label
var council_button:Button
var goal:Label
var stats := {}
var bar
var active:Label
var logbook:Label
var day:Label
var hint:PanelContainer
var hint_title:Label
var hint_text:Label
var hover := ""
var hover_at := 0.
var previous := ""
var objective:Control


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
	crest.position = Vector2(17,15)
	crest.size = Vector2(299,84)
	crest.mouse_entered.connect(enter.bind("ui.isle"))
	crest.mouse_exited.connect(enter.bind(""))
	crest.add_theme_stylebox_override("normal",ui.wood("oak"))
	crest.add_theme_stylebox_override("hover",ui.wood("plaque"))
	var row = ui.stack(crest,true,13)
	row.position = Vector2(11,10)
	row.mouse_filter = MOUSE_FILTER_IGNORE
	ui.icon(row,"seal",61)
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
	objective = Control.new()
	add_child(objective)
	objective.mouse_filter = MOUSE_FILTER_STOP
	objective.position = Vector2(17,103)
	objective.size = Vector2(299,95)
	var wash = ui.panel(objective,0,"inset")
	wash.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	wash.mouse_filter = MOUSE_FILTER_IGNORE
	var task = ui.stack(objective,false,4)
	task.position = Vector2(17,13)
	task.mouse_filter = MOUSE_FILTER_IGNORE
	var sub = ui.stack(task,true,7)
	sub.mouse_filter = MOUSE_FILTER_IGNORE
	sub.alignment = BoxContainer.ALIGNMENT_BEGIN
	ui.icon(sub,"pin",15)
	ui.caps(sub,t("ui.aim"),12)
	goal = ui.paragraph(task,"",267,16,ui.CREAM)
	council_button = ui.button(self,"",ui.show_page.bind("council"),false,157,15)
	council_button.focus_mode = Control.FOCUS_NONE
	var info = ui.panel(self,10)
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
	info.offset_top = 18
	info.offset_right = -19
	info.offset_left = -419
	info.offset_bottom = 81
	info.grow_horizontal = GROW_DIRECTION_BEGIN
	info.mouse_entered.connect(func():if hover=="": enter("wood"))
	info.mouse_exited.connect(enter.bind(""))
	day = ui.plaque(self,-26,83,1.,15)
	day.mouse_filter = MOUSE_FILTER_STOP
	if app.lab:
		var admin = ui.button(self,t("admin")+"   F3",ui.show_page.bind("admin"),false,204,16)
		admin.position = Vector2(w-228,117)
		admin.focus_mode = Control.FOCUS_NONE
		var lab = ui.caps(self,t("test"),13,ui.DANGER)
		lab.position = Vector2(w-425,166)
		lab.size = Vector2(400,24)
		lab.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		lab.add_theme_constant_override("outline_size",6)
		lab.add_theme_color_override("font_outline_color",ui.INK)
	active = ui.plaque(self,0,h-140,.5,16)
	active.mouse_filter = MOUSE_FILTER_STOP
	active.add_theme_font_override("font",ui.serif)
	bar = preload("res://interface/action_bar.gd").new()
	add_child(bar)
	bar.setup(self)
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
	title.text = t(player.title)
	for axis in ["b","r","f","wood","e"]:
		stats[axis].text = str(int(s.wood if axis=="wood" else player[axis]))
	day.text = "   "+t("ui.people",{seed=s.seed,n=1+int(s.time/sim.cfg.day)})+"   "
	var w = s.watch
	goal.text = ui.objective_text()
	objective.visible = ui.prefs.goals or (w.mode=="active" and (w.blocked or w.fuel<=0))
	objective.size.y = maxf(76,goal.get_combined_minimum_size().y+54)
	council_button.visible = s.council.marks>0 or app.book.council.completed(s.council)>=2
	council_button.text = t("c.prompt",{n=s.council.marks})
	council_button.position = Vector2(17,objective.position.y+(objective.size.y+3 if objective.visible else 0.))
	logbook.text = t("ui.watch")+"   J" if w.mode!="active" else "%d/%d    ·    %d s    J"%[w.rescued,w.rescued+w.rafts.size(),ceili(w.fuel)]
	logbook.add_theme_color_override("font_color",ui.DANGER if w.mode=="active" and w.fuel<8 else ui.CREAM)
	bar.refresh()
	var text := "   "+t(app.tool)+str(ui.price(app.tool))+"   "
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
		line = ui.branch_title(bar.current) if bar.current!="" else t("bar.more")
	elif id!="":
		name_tag = t(id)
		match id:
			"ui.powers": line = t("ui.bind")
			"ui.isle":
				name_tag += "   [I]"
				line = t("b")+" "+status.text+"    "+t("r")+" "+stats.r.text+"    "+t("f")+" "+stats.f.text
			"pause": line = t("ui.save")
			"watch": line = t("watch.fuel",{a=sim.s.watch.rescued,b=sim.s.watch.rescued+sim.s.watch.rafts.size(),s=ceili(sim.s.watch.fuel)}) if sim.s.watch.mode=="active" else t("watch."+sim.watch.chapter(sim.s.watch).key)
			"wood": line = stats.wood.text+" "+t("wood")+"    "+stats.e.text+" "+t("e")
	elif ui.prefs.tips and app.stage.valid and not app.painting and not app.turning and app.held<0 and (app.tool=="core:hand" or app.book.actions[app.tool].has("context")):
		tree_id = app.tree_at(get_viewport().get_mouse_position())
		if app.stage.resident>=0:
			var m = sim.s.folk[app.stage.resident]
			name_tag = app.book.names[m.id]+"   ·   "+t(m.state)
			line = t("hunger")+" "+str(int(m.hunger))+"    "+t("ui.energy")+" "+str(int(m.energy))+"     [F]"
			if app.book.actions[app.tool].type=="grove":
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

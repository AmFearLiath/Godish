extends CanvasLayer

const INK = Color("101718e6")
const CREAM = Color("e2d9c6")
const HONEY = Color("c69b5d")
const MINT = Color("c4c6ae")
var app
var book
var bar:HBoxContainer
var title:Label
var status:Label
var logbook:Button
var goal:Label
var tip:Label
var hint:Label
var toast:Label
var notice:Tween
var buttons := {}
var over_tool := ""
var overlay:Control
var page := "menu"
var slot := 1
var seed_value := 73
var admin_tab := 0
var selection := "core:up"
var report:Label
var filter := ""
var profile := ConfigFile.new()
var prefs := {"sound":true,"quality":true,"speed":1.0,"swap":false,"layout":0,"language":"de"}

func t(key:String,params:Dictionary={})->String:
	return book.t(key,params)

func configure(game):
	app = game
	book = app.book
	if not app.testing and profile.load("user://settings.cfg")==OK:
		for key in prefs:
			prefs[key] = profile.get_value("prefs",key,prefs[key])
	options()
	toast = label(self,"",24,HONEY)
	toast.z_index = 10
	toast.position = Vector2(70,132)
	toast.size = Vector2(1300,52)
	toast.add_theme_color_override("font_outline_color",INK)
	toast.add_theme_constant_override("outline_size",11)

func options():
	book.language = prefs.language
	AudioServer.set_bus_mute(0,not prefs.sound)
	app.stage.env.ssao_enabled = prefs.quality
	app.stage.sun.shadow_enabled = prefs.quality
	app.get_viewport().msaa_3d = Viewport.MSAA_2X if prefs.quality else Viewport.MSAA_DISABLED
	if not app.testing:
		for key in prefs:
			profile.set_value("prefs",key,prefs[key])
		profile.save("user://settings.cfg")

func box(color:Color,radius:=18,edge:=Color.TRANSPARENT,margin:=12)->StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = color
	s.set_corner_radius_all(mini(4,radius))
	s.set_border_width_all(1)
	s.border_color = edge
	s.set_content_margin_all(margin)
	return s

func panel(parent,pos:Vector2,size:Vector2)->PanelContainer:
	var node := PanelContainer.new()
	parent.add_child(node)
	node.position = pos
	node.custom_minimum_size = size
	var style := box(INK,22,Color("b4965e77"),15)
	style.shadow_size = 12
	style.shadow_offset = Vector2(0,5)
	style.shadow_color = Color("09070545")
	node.add_theme_stylebox_override("panel",style)
	return node

func stack(parent,row:=false,gap:=8):
	var node = HBoxContainer.new() if row else VBoxContainer.new()
	parent.add_child(node)
	node.add_theme_constant_override("separation",gap)
	node.alignment = BoxContainer.ALIGNMENT_CENTER
	return node

func label(parent,line:String,px:=19,color:=CREAM)->Label:
	var node := Label.new()
	parent.add_child(node)
	node.text = line
	node.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	node.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	node.add_theme_font_size_override("font_size",px)
	node.add_theme_color_override("font_color",color)
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return node

func button(parent,line:String,call:Callable,active:=false,width:=0,px:=19)->Button:
	var node := Button.new()
	parent.add_child(node)
	node.text = line
	node.add_theme_font_size_override("font_size",px)
	node.custom_minimum_size = Vector2(width,42)
	node.focus_mode = Control.FOCUS_NONE
	node.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	node.add_theme_stylebox_override("hover",box(Color("59472f"),14,MINT,8))
	node.add_theme_stylebox_override("pressed",box(Color("383128"),14,HONEY,8))
	node.add_theme_color_override("font_hover_color",CREAM)
	highlight(node,active)
	node.pressed.connect(func():
		app.sound("pick")
		call.call())
	return node

func highlight(b:Button,on:bool):
	b.add_theme_stylebox_override("normal",box(HONEY if on else Color("252a28"),14,Color.TRANSPARENT,8))
	b.add_theme_color_override("font_color",INK if on else CREAM)

func flash(line:String):
	if notice:
		notice.kill()
	toast.text = line
	toast.modulate.a = 0
	toast.position.y = 148 if page=="game" else 24
	notice = create_tween()
	notice.tween_property(toast,"modulate:a",1.,.15)
	notice.parallel().tween_property(toast,"position:y",116. if page=="game" else 10.,.32).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	notice.tween_interval(3.)
	notice.tween_property(toast,"modulate:a",0.,.42)

func show_page(key:String):
	app.cancel()
	if notice:
		notice.kill()
	toast.text = ""
	if overlay:
		overlay.hide()
		overlay.queue_free()
	overlay = Control.new()
	add_child(overlay)
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	page = key
	buttons.clear()
	over_tool = ""
	if key=="game":
		hud()
		return
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	var shade := ColorRect.new()
	overlay.add_child(shade)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.color = Color("0d183533") if key=="menu" else Color("0d183587")
	var main := key=="menu"
	var lab := key in ["admin","watch"]
	var card := panel(overlay,Vector2(80,100) if main else (Vector2(180,72) if lab else Vector2(476,80)),Vector2(452,610) if main else (Vector2(1080,655) if lab else Vector2(488,620)))
	var col = stack(card,false,12)
	if main:
		label(col,"✦   ◉   ✦",31,HONEY)
		var logo := label(col,t("title"),81,CREAM)
		logo.add_theme_color_override("font_outline_color",CREAM)
		logo.add_theme_constant_override("outline_size",1)
		label(col,t("subtitle"),16,MINT)
		label(col,t("motto"),21,HONEY)
		var row = stack(col,true)
		button(row,"‹",change_slot.bind(-1),false,62)
		label(row,t("slot",{n=slot}),20).custom_minimum_size.x = 202
		button(row,"›",change_slot.bind(1),false,62)
		if FileAccess.file_exists(app.path()):
			button(col,t("load"),app.load_slot.bind(false),true)
		button(col,t("new"),show_page.bind("new"),not FileAccess.file_exists(app.path()))
		var line = stack(col,true)
		button(line,t("join"),app.join_local,false,196,16)
		button(line,t("settings"),show_page.bind("settings"),false,196,16)
		var bottom = stack(col,true)
		button(bottom,t("language"),language,false,196,16)
		button(bottom,t("quit"),app.exit_game,false,196,16)
		if FileAccess.file_exists(app.path()+".bak"):
			button(col,t("backup"),app.load_slot.bind(true))
	else:
		label(col,t("watch.abort" if key=="watch.confirm" else key),33,HONEY)
		match key:
			"watch":
				var journal = preload("res://logbook.gd").new()
				col.add_child(journal)
				journal.setup(self)
				button(col,t("watch.exit"),back)
			"watch.confirm":
				var warning = label(col,t(key))
				warning.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
				button(col,t("watch.abort"),app.order.bind("watch.abort"))
			"new":
				label(col,t("seed"),20,MINT)
				var number := SpinBox.new()
				col.add_child(number)
				number.max_value = 9999999
				number.value = seed_value
				number.value_changed.connect(func(v):seed_value=int(v))
				button(col,t("random"),func():number.value=randi_range(1,9999999))
				if FileAccess.file_exists(app.path()):
					label(col,t("confirm"),18,HONEY)
				button(col,t("start"),app.create_world,true)
			"pause":
				button(col,t("resume"),show_page.bind("game"),true)
				if app.lab:
					button(col,t("leave"),app.end_lab)
				elif not app.net.guest:
					button(col,t("save"),app.save_slot)
					if not app.net.peer:
						button(col,t("host"),app.host_local)
						if OS.is_debug_build():
							button(col,t("lab"),app.start_lab)
					else:
						button(col,t("rights"),show_page.bind("rights"))
				button(col,t("settings"),show_page.bind("settings"))
				if not app.lab:
					button(col,t("menu" if app.net.guest else "saveexit"),app.home)
			"rights":
				for cap in ["land","build","hand","spell","sail"]:
					button(col,t(cap)+"   ·   "+t("on" if app.sim.rights.get(cap,false) else "off"),toggle_right.bind(cap))
			"settings":
				button(col,t("language"),language)
				for k in ["sound","quality","swap"]:
					button(col,t(k)+"   ·   "+t("on" if prefs[k] else "off"),toggle.bind(k))
				button(col,t("speed")+"   × "+str(prefs.speed),toggle.bind("speed"))
				button(col,t("bind")+"   ·   "+["WASD","ZQSD","↑ ← ↓ →"][prefs.layout],toggle.bind("layout"))
			"admin":
				admin(col)
		if key not in ["pause","watch"]:
			button(col,t("cancel"),back)
	card.modulate.a = 0.
	create_tween().tween_property(card,"modulate:a",1.,.18)

func toggle_right(cap):
	app.sim.grant(cap,not app.sim.rights.get(cap,false))
	show_page(page)

func toggle(k):
	if k=="speed":
		prefs.speed = .5 if prefs.speed>=2 else prefs.speed+.5
	elif k=="layout":
		prefs.layout = (prefs.layout+1)%3
	else:
		prefs[k] = not prefs[k]
	options()
	show_page(page)

func language():
	book.language = "en" if book.language=="de" else "de"
	prefs.language = book.language
	options()
	show_page(page)

func change_slot(n):
	slot = wrapi(slot+n,1,4)
	show_page(page)

func back():
	if page=="game":
		show_page("pause")
	elif page=="watch.confirm":
		show_page("watch")
	elif page in ["pause","admin","watch"]:
		show_page("game")
	elif page=="connecting":
		app.net.close()
		show_page("menu")
	elif page!="menu":
		show_page("pause" if app.playing else "menu")

func hud():
	var top = stack(panel(overlay,Vector2(24,18),Vector2(1392,67)),true,22)
	title = label(top,"",20,HONEY)
	status = label(top,"",18)
	status.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	if app.lab:
		button(top,t("admin"),show_page.bind("admin"),true,120,16)
	logbook = button(top,t("watch.button"),show_page.bind("watch"),false,163,16)
	button(top,"Ⅱ",show_page.bind("pause"),false,60)
	goal = label(panel(overlay,Vector2(286,585),Vector2(868,58)),"",18,MINT)
	tip = label(overlay,"",18)
	tip.position = Vector2(20,647)
	tip.size = Vector2(1400,32)
	hint = label(overlay,t("nav"),15)
	hint.position = Vector2(20,774)
	hint.size = Vector2(1400,28)
	for l in [tip,hint]:
		l.add_theme_color_override("font_outline_color",INK)
		l.add_theme_constant_override("outline_size",7)
	bar = stack(panel(overlay,Vector2(24,686),Vector2(1392,84)),true,6)
	for id in book.actions:
		if id.begins_with("watch:"):
			continue
		var a = book.actions[id]
		var btn = button(bar,a.icon+"  "+t(id),app.choose.bind(id),app.tool==id,127,15)
		btn.mouse_entered.connect(func():over_tool=id)
		btn.mouse_exited.connect(func():over_tool="")
		buttons[id] = btn
	update()

func update():
	if page!="game":
		return
	var sim = app.sim
	var s = sim.s
	var player = s.players[app.actor]
	title.text = t("test") if app.lab else t(player.title)
	status.text = t("stats",{r=int(player.r),f=int(player.f),b=int(player.b),e=int(player.e),wood=int(s.wood)})
	var key := "intro"
	if player.b>0 or s.time>15:
		key = "help" if player.b<5 else "goal1"
	if s.built>0:
		key = "goal2" if s.built==1 else "goal3"
	if s.built>=3:
		key = "goal4" if s.shards<3 else ("goal5" if player.known.size()<book.actions.size() else "goal6")
	if s.built>=3 and s.shards==3 and s.post.mode in ["hungry","bridge","travel"]:
		key = "mail."+s.post.mode
	goal.text = t(key,{n=s.shards,trip=s.post.index+1})
	var w = s.watch
	if w.mode=="active":
		logbook.text = t("watch.fuel",{a=w.rescued,b=w.rescued+w.rafts.size(),s=ceili(w.fuel)})+"   [J]"
		goal.text = t("watch.turn" if w.rafts.is_empty() else "watch.hint")
		if w.blocked or w.fuel<=0:
			goal.text = t("watch.blocked" if w.blocked else "watch.dark")
	else:
		logbook.text = t("watch.button")
		if w.won==0 and s.built>0 and s.post.mode=="asleep":
			var tower = sim.watch.tower(sim)
			if not tower and s.built==1:
				goal.text = t("watch.signal")
			elif tower and tower.progress>=1:
				goal.text = t("watch.ready")
	highlight(logbook,w.mode=="active" and w.fuel<=8)
	var id:String = app.tool if over_tool=="" else over_tool
	var a = book.actions[id]
	var line:String = t(id+".tip")
	if a.cost>0:
		line += "   ·   "+str(int(a.cost))+" "+t("wood" if a.type=="build" else "e")
	if not id in player.known:
		for k in a.need:
			line += "   ·   "+t(k)+" "+str(int(a.need[k]))
	elif over_tool=="" and app.stage.resident>=0:
		var m = s.folk[app.stage.resident]
		line = t("person",{name=book.names[m.id],state=t(m.state),h=int(m.hunger),en=int(m.energy)})
	elif over_tool=="" and app.stage.hover>=0:
		var item = sim.item(app.stage.hover)
		if item:
			line = t(item.kind)+"    ·    "+line
	tip.text = line
	for k in buttons:
		buttons[k].modulate = Color.WHITE if k in player.known else Color("a6acbf")
		buttons[k].text = book.actions[k].icon+"  "+t(k) if k in player.known else "◇  "+t(k)

func admin(col):
	var row = stack(col,true)
	for j in 3:
		button(row,t(["inspector","studio","log"][j]),tab.bind(j),admin_tab==j,192)
	var sim = app.sim
	label(col,t("info",{seed=sim.s.seed,n=sim.s.folk.size(),time=int(sim.s.time),fps=Engine.get_frames_per_second(),ms=snappedf(1000./maxf(1,Engine.get_frames_per_second()),.1),mb=int(OS.get_static_memory_usage()/1048576.),chunks=app.stage.chunks.size()}),17,MINT)
	if admin_tab==0:
		for m in sim.s.folk:
			var l = m.links.host
			label(col,t("person",{name=book.names[m.id],state=t(m.state),h=int(m.hunger),en=int(m.energy)})+"    ·    "+t("r")+" "+str(int(l.r))+"    "+t("f")+" "+str(int(l.f))+"    "+t("b")+" "+str(int(l.b))+"    ·    "+t(l.memory),15)
		for group in [["r","f","b","e"],["hour","hunger","wood","rate"]]:
			var line = stack(col,true,12)
			for k in group:
				var user = sim.s.players.host
				var current = user.get(k,{"hour":sim.s.hour*100,"hunger":sim.s.folk[0].hunger,"wood":sim.s.wood,"rate":app.rate}.get(k,0))
				var input = spin(line,k,current,0 if k!="rate" else 1,100 if k!="rate" else 10,1)
				input.value_changed.connect(app.adjust.bind(k))
		var extra = stack(col,true)
		for k in ["fruit","plum","undo"]:
			button(extra,t(k),app.adjust.bind(0,k),false,190)
		button(extra,t("watch.launch"),app.watch_lab,false,215)
	elif admin_tab==1:
		var select := OptionButton.new()
		col.add_child(select)
		var keys = book.actions.keys()
		for k in keys:
			select.add_item(t(k))
		select.select(keys.find(selection))
		select.item_selected.connect(func(i):selection=keys[i];show_page("admin"))
		var a = book.actions[selection]
		label(col,t(selection+".tip"))
		var fields := {}
		var line = stack(col,true)
		var editable = {"land":["radius","power"],"spell":["cost","radius","power"],"hand":["radius"],"build":["cost"],"sail":[]}
		for k in editable[a.type]:
			var step_size := .01 if k=="power" and a.type=="land" else (.1 if k in ["power","radius"] else 1.)
			var minimum := 0. if k=="cost" else (.4 if k=="radius" else (.1 if a.type=="land" else 1.))
			fields[k] = spin(line,k,a[k],minimum,50 if k=="cost" else (6 if k=="radius" else 8),step_size)
		var req = stack(col,true)
		for k in a.need:
			fields[k] = spin(req,k,a.need[k],0,100,1)
		button(col,t("apply"),func():
			var draft = a.duplicate(true)
			for k in fields:
				if k in draft:
					draft[k] = fields[k].value
				else:
					draft.need[k] = fields[k].value
			app.edit(selection,draft))
		button(col,t("export"),app.export_draft)
		if FileAccess.file_exists(app.draft_path()):
			button(col,t("import"),app.import_draft)
	else:
		var query := LineEdit.new()
		col.add_child(query)
		query.placeholder_text = t("filters")
		query.text = filter
		report = label(col,"",15)
		query.text_changed.connect(show_log)
		show_log(filter)
	var bottom = stack(col,true)
	button(bottom,t("language"),language,false,180)
	button(bottom,t("leave"),app.end_lab,false,180)

func show_log(value:String):
	filter = value
	var lines := PackedStringArray()
	var events = app.sim.s.events.duplicate()
	events.reverse()
	for e in events:
		if value in e.kind and lines.size()<10:
			lines.append("%d s   ·   %s   ·   %s   ·   %s   ·   %s" % [int(e.time),e.actor,t(e.kind),str(e.detail),str(e.p.snapped(Vector2.ONE*.1))])
	report.text = "\n".join(lines)

func tab(index:int):
	admin_tab = index
	show_page(page)

func spin(line,k,value,lo,hi,step_size):
	label(line,t(k),16)
	var input := SpinBox.new()
	line.add_child(input)
	input.min_value = lo
	input.max_value = hi
	input.step = step_size
	input.value = value
	input.custom_minimum_size.x = 95
	return input

extends "res://interface/skin.gd"

const SECTIONS = ["powers","island","life","council","watch","atlas"]
var atlas
var house_id := -1
var village_page
const SETTINGS = {
	"ui.hud":["language","size","compact","goals","tips","contrast","motion"],
	"ui.input":["layout","swap","speed"],
	"ui.display":["quality","shake"],
	"ui.audio":["sound","music","fx","wind"]
}
var quick := false
var notices := {}
var lab_pins := {}
var slot := 1

func pin_key(key:String)->String:
	var s = app.sim.s
	return ("lab/" if app.lab else "")+s.uid+"/"+("guide" if key=="guide" else str(s.council.round)+"/"+key)

func pinned(key:String)->bool:
	if app.lab:
		return lab_pins.get(pin_key(key),false)
	return profile.get_value("tracking",pin_key(key),false)==true

func pin(key:String):
	if app.lab:
		lab_pins[pin_key(key)] = not pinned(key)
	else:
		profile.set_value("tracking",pin_key(key),not pinned(key))
		save_preferences()
	if page=="game":
		hud.refresh()
var seed_value := 73
var admin_tab := 0
var selection := "core:up"
var report:Label
var filter := ""
var profile := ConfigFile.new()
var page := "menu"
var power := "core:hand"
var person := 0
var section := "ui.hud"
var overlay:Control
var toast:Label
var notice:Tween
var hud
var ledger
var defaults:Dictionary

func configure(game):
	app = game
	book = app.book
	setup_theme()
	prefs.slots = default_slots()
	defaults = prefs.duplicate(true)
	if not app.testing and profile.load("user://settings.cfg")==OK:
		for key in prefs:
			var value = profile.get_value("prefs",key,prefs[key])
			if typeof(value)==typeof(prefs[key]):
				prefs[key] = value
		if prefs.slots.size()!=10 or prefs.slots.any(func(id):return not id in book.actions or prefs.slots.count(id)>1):
			prefs.slots = default_slots()
		if not prefs.language in book.LANGS:
			prefs.language = "de"
		prefs.size = clampi(prefs.size,0,2)
		prefs.layout = clampi(prefs.layout,0,2)
	options()
	var notifications = Control.new()
	add_child(notifications)
	notifications.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	notifications.mouse_filter = Control.MOUSE_FILTER_IGNORE
	notifications.z_index = 10
	get_viewport().size_changed.connect(resize_interface)
	toast = plaque(notifications,0,85,.5,18)
	toast.hide()

func default_slots()->Array:
	var ids = book.actions.keys().filter(func(id):return book.actions[id].get("quick",false))
	for id in book.actions:
		if ids.size()>=10:
			break
		if not id in ids:
			ids.append(id)
	return ids.slice(0,10)

func options():
	book.language = prefs.language
	AudioServer.set_bus_mute(0,not prefs.sound)
	app.music.volume_db = -8+linear_to_db(prefs.music/80.)
	app.stage.weather.volume = prefs.wind/80.
	app.stage.env.ssao_enabled = prefs.quality
	app.stage.sun.shadow_enabled = prefs.quality
	app.get_viewport().msaa_3d = Viewport.MSAA_2X if prefs.quality else Viewport.MSAA_DISABLED
	save_preferences()

func save_preferences():
	if not app.testing:
		for key in prefs:
			profile.set_value("prefs",key,prefs[key])
		profile.save("user://settings.cfg")

func flash(line:String):
	if notice:
		notice.kill()
	toast.visible = overlay.visible
	toast.text = "    "+line+"    "
	toast.reset_size()
	toast.position.y = 140 if page=="game" and toast.size.x>600 else (24 if page=="game" else 10)
	toast.modulate.a = 0 if prefs.motion else 1
	notice = create_tween()
	if prefs.motion:
		notice.tween_property(toast,"modulate:a",1.,.15)
	notice.tween_interval(3.)
	notice.tween_property(toast,"modulate:a",0.,.32 if prefs.motion else .01)

func resize_interface():
	if not is_instance_valid(overlay):
		return
	overlay.size = get_viewport().get_visible_rect().size/overlay.scale
	if page=="game":
		hud.hide()
		hud.queue_free()
		create_hud()
	elif overlay.has_node("Front"):
		overlay.get_node("Front").size.y = overlay.size.y

func create_hud():
	hud = preload("res://interface/hud.gd").new()
	overlay.add_child(hud)
	hud.setup(self)

func show_page(key:String):
	app.cancel()
	if notice:
		notice.kill()
	toast.text = ""
	toast.hide()
	if overlay:
		overlay.hide()
		overlay.queue_free()
	overlay = Control.new()
	add_child(overlay)
	overlay.theme = theme
	overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var factor:float = [.85,1.,1.18][prefs.size] if key=="game" else 1.
	overlay.size = get_viewport().get_visible_rect().size/factor
	overlay.scale = Vector2.ONE*factor
	page = key
	if key=="game":
		create_hud()
		return
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	var narrow:bool = key in ["menu","new","pause","rights","connecting","watch.confirm","overwrite","save.failed"]
	veil(overlay,1 if narrow else 0)
	if narrow:
		front(key)
		return
	var holder := CenterContainer.new()
	overlay.add_child(holder)
	holder.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var frame = panel(holder,0,"hall")
	frame.custom_minimum_size = Vector2(1100,672)
	var margin := MarginContainer.new()
	frame.add_child(margin)
	for edge in ["top","bottom","left","right"]:
		margin.add_theme_constant_override("margin_"+edge,31 if edge in ["top","bottom"] else 38)
	var col = stack(margin,false,12)
	if key in SECTIONS:
		var nav = stack(col,true,12)
		for entry in [["powers","book","ui.powers","Tab"],["island","seal","ui.isle","I"],["life","kitchen","life","L"],["council","seal","c.title","R"],["watch","watch:guide","watch","J"],["atlas","atlas","coast.short","M"]]:
			tile(nav,entry[1],t(entry[2])+"    "+entry[3],show_page.bind(entry[0]),139,49,20,15).set_active(key==entry[0])
		spacer(nav)
		button(nav,t("skip")+"   Esc",back,false,134,16)
		rule(col)
		var content = stack(col,true)
		content.size_flags_vertical = Control.SIZE_EXPAND_FILL
		if key=="atlas":
			atlas = preload("res://interface/atlas.gd").new()
			content.add_child(atlas)
			atlas.setup(self)
		elif key=="life":
			village_page = preload("res://interface/village_page.gd").new()
			content.add_child(village_page)
			village_page.setup(self)
		elif key=="council":
			var council = preload("res://interface/council_page.gd").new()
			content.add_child(council)
			council.setup(self)
		elif key=="watch":
			var journal = preload("res://logbook.gd").new()
			content.add_child(journal)
			journal.setup(self)
		else:
			ledger = preload("res://interface/ledger.gd").new()
			content.add_child(ledger)
			ledger.setup(self)
	elif key=="admin":
		heading(col,t(key),30)
		admin(col)
		button(col,t("cancel"),back)
	elif key=="settings":
		settings(col)
	appear(holder,0)

func front(key:String):
	var centre := CenterContainer.new()
	overlay.add_child(centre)
	centre.position = Vector2(54,0)
	centre.name = "Front"
	centre.size = Vector2(420,overlay.size.y)
	var board = panel(centre,30,"hall")
	var col = stack(board,false,7)
	col.custom_minimum_size.x = 365
	if key=="menu":
		icon(col,"seal",89)
		var brand = heading(col,t("title"),68)
		var lettering = FontVariation.new()
		lettering.base_font = serif
		lettering.spacing_glyph = 5
		brand.add_theme_font_override("font",lettering)
		caps(col,t("subtitle"),14,HONEY,1)
		rule(col,320)
		var row = stack(col,true,12)
		bare(button(row,"‹",change_slot.bind(-1),false,49,26))
		label(row,t("slot",{n=slot}),18).custom_minimum_size.x = 195
		bare(button(row,"›",change_slot.bind(1),false,49,26))
		var source = app.Archive.resume_path(app.path(),book)
		var exists := FileAccess.file_exists(source)
		label(col,slot_info(source) if exists else t("ui.empty"),16,MINT)
		spacer(col,0,5)
		if exists:
			button(col,t("save.recover" if source!=app.path() else "load"),app.load_slot.bind(false),true)
		if exists:
			row_button(col,"core:up",t("new"),show_page.bind("new"))
		else:
			button(col,t("new"),show_page.bind("new"),true)
		row_button(col,"watch:guide",t("join"),app.join_local)
		row_button(col,"pin",t("settings"),show_page.bind("settings"))
		if FileAccess.file_exists(app.path()+".bak"):
			row_button(col,"back",t("backup"),app.load_slot.bind(true))
		var line = stack(col,true,18)
		bare(button(line,t("language"),language,false,146,17))
		bare(button(line,t("quit"),app.exit_game,false,146,17))
	else:
		icon(col,"seal",70)
		heading(col,t("watch.abort" if key=="watch.confirm" else key) if key!="overwrite" else t("ui.overwrite",{n=slot}),34)
		rule(col,330)
		match key:
			"new":
				caps(col,t("slot",{n=slot})+"    /    "+t("seed"))
				var number := SpinBox.new()
				col.add_child(number)
				number.max_value = 9999999
				number.value = seed_value
				number.value_changed.connect(func(v):seed_value=int(v))
				button(col,t("random"),func():number.value=randi_range(1,9999999))
				button(col,t("start"),begin_world,true)
			"overwrite":
				paragraph(col,t("ui.confirm"),350,18,CREAM)
				button(col,t("start"),app.create_world,true)
			"watch.confirm":
				paragraph(col,t(key),350,18,CREAM)
				button(col,t("watch.abort"),app.order.bind("watch.abort"))
			"save.failed":
				paragraph(col,t("save.warning"),350,17,CREAM)
				button(col,t("save.retry"),app.retry_leave,true)
				button(col,t("save.discard" if app.leave_application else "save.menu"),app.leave.bind(app.leave_application,true))
			"pause":
				label(col,t("ui.guest" if app.net.guest else ("ui.coop" if app.net.peer else "ui.single")),16,MINT)
				button(col,t("resume"),show_page.bind("game"),true)
				if app.lab:
					row_button(col,"back",t("leave"),app.end_lab)
				elif not app.net.guest:
					row_button(col,"book",t("save"),app.save_slot)
					if not app.net.peer:
						row_button(col,"watch:guide",t("host"),app.host_local)
						if OS.is_debug_build():
							row_button(col,"core:mill",t("lab"),app.start_lab)
					else:
						row_button(col,"r",t("rights"),show_page.bind("rights"))
				row_button(col,"pin",t("settings"),show_page.bind("settings"))
				if not app.lab:
					row_button(col,"back",t("menu" if app.net.guest else "saveexit"),app.home)
					bare(button(col,t("quit"),app.exit_game))
			"rights":
				paragraph(col,t("ui.right"),355)
				for cap in ["land","build","hand","spell","sail","grove","road"]:
					var on:bool = app.sim.rights.get(cap,false)
					row_button(col,"check" if on else "lock",t("ui.build" if cap=="build" else cap)+"   ·   "+t("on" if on else "off"),toggle_right.bind(cap),on)
		if key!="pause":
			bare(button(col,t("cancel")+"    Esc",back))
	appear(centre)

func begin_world():
	if FileAccess.file_exists(app.Archive.resume_path(app.path(),book)):
		show_page("overwrite")
	else:
		app.create_world()

func slot_info(source:String)->String:
	var file = FileAccess.open(source,FileAccess.READ)
	if not file or file.get_length()>app.Archive.LIMIT:
		return t("failure")
	var data = bytes_to_var(file.get_buffer(file.get_length()))
	if not data is Dictionary or not data.get("state") is Dictionary:
		return t("failure")
	var s = data.state
	if not book.number(s.get("time"),0,1e10) or not s.get("seed") is int or not s.get("built") is int:
		return t("failure")
	return t("ui.detailslot",{seed=s.seed,day=1+int(s.time/book.tuning.day),built=s.built})

func settings(col):
	var header = stack(col,true)
	icon(header,"seal",52)
	heading(header,t("settings"),34)
	spacer(header)
	button(header,t("cancel")+"    Esc",back,false,142)
	rule(col)
	var row = stack(col,true,38)
	row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var tabs = stack(row,false,7)
	tabs.alignment = BoxContainer.ALIGNMENT_BEGIN
	var glyphs := ["book","core:hand","b","watch:guide"]
	for i in SETTINGS.size():
		var id = SETTINGS.keys()[i]
		row_button(tabs,glyphs[i],t(id),change_section.bind(id),id==section,282)
	var area = stack(row,false,9)
	area.custom_minimum_size.x = 660
	area.alignment = BoxContainer.ALIGNMENT_BEGIN
	left(caps(area,t(section),15))
	for key in SETTINGS[section]:
		var line = stack(area,true,14)
		var translated = {"language":"ui.language","size":"ui.size","motion":"ui.motion","tips":"ui.tips","layout":"bind","speed":"ui.speed","goals":"ui.goals","contrast":"ui.contrast","compact":"ui.compact","music":"ui.music","wind":"ui.wind","fx":"ui.fx","shake":"ui.shake"}
		left(label(line,t(translated.get(key,key)),19)).size_flags_horizontal = Control.SIZE_EXPAND_FILL
		if key in ["music","fx","wind","speed"]:
			var v := HSlider.new()
			line.add_child(v)
			v.custom_minimum_size = Vector2(231,42)
			v.min_value = 50 if key=="speed" else 0
			v.max_value = 200 if key=="speed" else 100
			v.step = 5
			v.value = prefs[key]*100 if key=="speed" else prefs[key]
			var percent = label(line,str(int(v.value))+" %",17,HONEY)
			percent.custom_minimum_size.x = 62
			v.value_changed.connect(adjust_level.bind(key,percent))
		elif key in ["language","layout","size"]:
			var value = {"language":t("language"),"layout":["WASD","ZQSD","↑ ← ↓ →"][prefs.layout],"size":["85 %","100 %","118 %"][prefs.size]}[key]
			var select = stack(line,true,3)
			button(select,"‹",toggle.bind(key,-1),false,41,21)
			button(select,value,toggle.bind(key),false,146,17)
			button(select,"›",toggle.bind(key,1),false,41,21)
		else:
			var enabled:bool = prefs[key]
			var switch = tile(line,"check" if enabled else "close",t("on" if enabled else "off"),toggle.bind(key,1),126,42,18,17)
			switch.set_active(enabled)
	if section=="ui.input":
		rule(area)
		for desc in ["ui.controls","ui.keys","ui.more","ui.drag","ui.save"]:
			left(label(area,t(desc),17,MINT))
	if section=="ui.hud":
		left(label(area,t("ui.short"),16,MINT))
	var bottom = stack(col,true)
	left(label(bottom,t("ui.text"),16,MINT))
	spacer(bottom)
	button(bottom,t("ui.reset"),reset_section,false,256,17)

func adjust_level(value:float,key:String,readout:Label):
	readout.text = str(int(value))+" %"
	if key=="speed":
		prefs.speed = value/100.
	else:
		prefs[key] = int(value)
	options()

func change_section(id:String):
	section = id
	show_page(page)

func reset_section():
	for k in SETTINGS[section]:
		prefs[k] = defaults[k]
	options()
	show_page(page)

func toggle_right(cap):
	app.sim.grant(cap,not app.sim.rights.get(cap,false))
	show_page(page)

func toggle(k,direction:=1):
	if k=="language":
		language()
		return
	if k in ["size","layout"]:
		prefs[k] = wrapi(prefs[k]+direction,0,3)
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
		if hud.bar.back():
			return
		show_page("pause")
	elif page=="watch.confirm":
		show_page("watch")
	elif page=="overwrite":
		show_page("new")
	elif page in SECTIONS or page in ["pause","admin"]:
		show_page("game")
	elif page=="connecting":
		app.net.close()
		show_page("menu")
	elif page!="menu":
		show_page("pause" if app.playing else "menu")

var discoveries := {}

func branch_title(id:String)->String:
	var names := PackedStringArray()
	for group in book.ancestors(id):
		names.append(t(group))
	return "   ›   ".join(names)

func unavailable(id:String)->String:
	var sim = app.sim
	var a = book.actions[id]
	var player = sim.s.players[app.actor]
	if not id in player.known:
		return "locked"
	if a.type!="view" and app.net.guest and not sim.rights.get(a.type,false):
		return "denied"
	match a.get("context"):
		"unique":
			if sim.watch.tower(sim):
				return "watch.unique"
		"ship":
			if sim.s.watch.mode=="idle":
				return "watch.inactive"
	if a.type=="build" and sim.s.wood<sim.effective(a).cost:
		return "poor"
	if a.get("context")=="plot":
		var reason = sim.orchard.candidate(sim,app.actor,player.patron)
		if reason!="":
			return reason
	if a.type in ["spell","grove"] and player.e<a.cost:
		return "tired"
	return ""

func instructions(id:String)->String:
	var a = book.actions[id]
	var lines := PackedStringArray([t(id+".tip")])
	var reason := unavailable(id)
	if reason!="":
		lines.append(t(reason))
	if reason=="locked":
		lines.append(t("bar.need")+"\n"+requirements(id))
	elif a.get("context")=="course" and app.sim.s.watch.mode!="active":
		lines.append(t("bar.chart"))
	elif a.get("context")=="ship":
		lines.append(t("bar.instant"))
	elif a.type!="view":
		lines.append(t("bar.drag" if a.type in ["land","hand"] else "bar.choose"))
	if a.get("context")=="plot":
		var id_number = app.sim.s.players[app.actor].patron
		if id_number>=0:
			lines.append(sponsor(id_number))
	if reason=="" and a.need.size()>0:
		lines.append(t("bar.need")+"   ·   "+requirements(id))
	if a.cost==0:
		lines.append(t("bar.free"))
	return "\n".join(lines)

func activate_slot(i:int):
	use(prefs.slots[i])

func use(id:String):
	var reason := unavailable(id)
	if reason=="locked":
		power = id
		show_page("powers")
		return
	if reason!="":
		flash(t(reason))
		return
	discoveries.erase(id)
	var a = book.actions[id]
	if a.get("context")=="course" and app.sim.s.watch.mode!="active":
		show_page("watch")
		return
	if page!="game":
		show_page("game")
	hud.bar.close()
	if "track" in a.effects:
		app.observe_ship()
	else:
		app.choose(id)

func assign(i:int):
	var prev = prefs.slots.find(power)
	if prev!=-1:
		prefs.slots[prev] = prefs.slots[i]
	prefs.slots[i] = power
	save_preferences()
	ledger.fill()
	flash(t("ui.slotdone",{n=(i+1)%10,name=t(power)}))

func price(id:String)->String:
	var a = app.sim.effective(book.actions[id])
	return "    ·    "+str(int(a.cost))+" "+t("wood" if a.type=="build" else "e") if a.cost>0 else ""

func requirements(id:String)->String:
	var req = book.actions[id].need
	var values := PackedStringArray()
	for k in req:
		var current = app.sim.belief.value(app.actor,k)
		values.append(t(k)+" "+str(int(current))+"/"+str(int(req[k])))
	return "    ·    ".join(values)

func sponsor(id:int)->String:
	var m = app.sim.s.folk[id]
	var reason = app.sim.orchard.candidate(app.sim,app.actor,id)
	if reason!="":
		return t(reason)
	return t("orch.ready",{name=book.names[id],crop=t(app.sim.orchard.crop(app.sim,m,app.actor))})

func tree_line(id:int,history:=false)->String:
	var sim = app.sim
	var tree = sim.s.orchard[id]
	var crop = t(sim.orchard.crop(sim,sim.s.folk[id],tree.actor))
	if history and tree.count>0:
		var note := t("cargo.history",{n=tree.served}) if tree.get("served",0)>0 else ""
		return note+(" · " if note!="" else "")+(t("cargo.flag")+" · " if tree.get("grafted",false) else "")+t("orch.record",{day=1+int(tree.since/sim.cfg.day),first=t(tree.first),now=t(tree.kind),n=tree.count})
	if tree.blocked:
		return t("orch.sleep")
	if tree.planted<0:
		return t("orch.wait",{name=book.names[id]})
	return (t("cargo.flag")+" · " if tree.get("grafted",false) else "")+t("orch.clear" if tree.next<=sim.s.time else "orch.next",{n=ceili(tree.next-sim.s.time),crop=crop})

func objective_text()->String:
	var sim = app.sim
	var s = sim.s
	var player = s.players[app.actor]
	var key := "intro"
	if player.b>0 or s.time>15:
		key = "help" if player.b<5 else "goal1"
	if s.built>0:
		key = "goal2" if s.built==1 else "goal3"
	if s.built>=3:
		key = "goal4" if s.shards<3 else ("goal5" if player.known.size()<book.actions.size() else "goal6")
	if s.built>=3 and s.shards==3 and s.post.mode in ["hungry","bridge","travel"]:
		key = "mail."+s.post.mode
	var line = t(key,{n=s.shards,trip=s.post.index+1})
	var w = s.watch
	if w.mode=="active":
		line = t("watch.turn" if w.rafts.is_empty() else "watch.hint")
		if w.blocked or w.fuel<=0:
			line = t("watch.blocked" if w.blocked else "watch.dark")
	else:
		if w.won==0 and s.built>0 and s.post.mode=="asleep":
			var tower = sim.watch.tower(sim)
			if not tower and s.built==1:
				line = t("watch.signal")
			elif tower and tower.progress>=1:
				line = t("watch.ready")
	if w.mode!="active":
		if player.patron>=0 and not s.orchard.has(player.patron):
			line = t("orch.hint",{name=book.names[player.patron]})
		elif "core:patron" in discoveries and player.patron<0 and s.built==0:
			line = t("orch.help")
	if player.patron>=0 and w.mode!="active" and s.orchard.has(player.patron) and s.orchard[player.patron].count==0:
		line = tree_line(player.patron)
	if w.mode!="active" and s.coast.settled<s.coast.opened:
		line = t("coast.goal"+str(s.coast.settled))
	return line

func update():
	if page=="game":
		hud.refresh()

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
		button(extra,t("watch.launch"),app.watch_lab,false,190)
		button(extra,t("orch.launch"),app.orchard_lab,false,181)
		var trials = stack(col,true)
		button(trials,t("cargo.lab"),app.watch_lab.bind(true),false,340,16)
		button(trials,t("life.lab"),app.village_lab,false,262,16)
		button(trials,t("coast.lab"),app.coast_lab,false,246,16)
	elif admin_tab==1:
		var select := OptionButton.new()
		col.add_child(select)
		var keys = book.actions.keys()
		for k in keys:
			select.add_item(t(k))
		select.select(keys.find(selection))
		select.item_selected.connect(func(i):selection=keys[i];show_page("admin"))
		var a = book.actions[selection]
		label(col,branch_title(selection),16,HONEY)
		paragraph(col,t(selection+".tip"),880,17)
		var fields := {}
		var line = stack(col,true)
		var editable = {"land":["radius","power"],"spell":["cost","radius","power"],"hand":["radius"],"build":["cost"],"sail":[],"view":[],"road":["radius","power"],"grove":["cost"] if "sow" in a.effects else ["radius"]}
		for k in editable[a.type]:
			var step_size := .01 if k=="power" and a.type=="land" else (.1 if k in ["power","radius"] else 1.)
			var minimum := 0. if k=="cost" else (.4 if k=="radius" else (.1 if a.type=="land" else 1.))
			var maximum := 50. if k=="cost" else (6. if k=="radius" else 8.)
			if a.type=="road":
				maximum = 1.5 if k=="radius" else 1.65
				step_size = .01
			fields[k] = spin(line,k,a[k],minimum,maximum,step_size)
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
			var desc = t(e.kind)
			if (e.kind.begins_with("orch.") or e.kind.begins_with("cargo.")) and e.detail is int and e.detail>=0 and e.detail<book.names.size():
				desc = t(e.kind,{name=book.names[e.detail]})
			lines.append("%d s   ·   %s   ·   %s   ·   %s   ·   %s" % [int(e.time),e.actor,desc,str(e.detail),str(e.p.snapped(Vector2.ONE*.1))])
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

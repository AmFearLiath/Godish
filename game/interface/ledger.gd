extends HBoxContainer
const Portrait = preload("res://interface/portrait.gd")
var ui
var app
var list
var side
var details
var rows := {}
var vitals := {}
var ratings := {}
var memory:Label
var age := 0.

func t(key:String,params:={})->String:
	return ui.t(key,params)

func setup(hud):
	ui = hud
	app = ui.app
	add_theme_constant_override("separation",30)
	alignment = ALIGNMENT_CENTER
	var left = ui.stack(self,false,12)
	left.custom_minimum_size.x = 532
	list = ui.stack(left,false,10)
	side = ui.panel(self,16,"inset")
	side.custom_minimum_size = Vector2(428,492)
	if ui.page=="powers":
		powers()
	else:
		island()
	fill()

func powers():
	var user = app.sim.s.players[app.actor]
	var scroll := ScrollContainer.new()
	list.add_child(scroll)
	scroll.custom_minimum_size = Vector2(535,458)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.follow_focus = true
	var col = ui.stack(scroll,false,7)
	for pair in [["ui.tools",["hand","land"]],["ui.build",["build"]],["spell",["spell"]],["ui.tide",["sail"]]]:
		ui.left(ui.caps(col,t(pair[0]),14))
		var grid := GridContainer.new()
		grid.columns = 4
		grid.add_theme_constant_override("h_separation",6)
		grid.add_theme_constant_override("v_separation",6)
		col.add_child(grid)
		for id in app.book.actions:
			if not app.book.actions[id].type in pair[1]:
				continue
			var b = ui.tile(grid,id,t(id),choose.bind(id),125,78,40,16,true)
			b.set_locked(not id in user.known)
			rows[id] = b
	var reset = ui.button(list,t("ui.revert"),reset_slots,false,160,16)
	reset.size_flags_horizontal = SIZE_SHRINK_BEGIN

func reset_slots():
	ui.prefs.slots = ui.default_slots()
	ui.save_preferences()
	fill()

func island():
	var s = app.sim.s
	var bar = ui.stack(list,true,12)
	bar.alignment = ALIGNMENT_BEGIN
	ui.icon(bar,"seal",66)
	var words = ui.stack(bar,false,4)
	ui.left(ui.caps(words,t("ui.people",{seed=s.seed,n=1+int(s.time/app.sim.cfg.day)})))
	ui.left(ui.heading(words,t(s.players[app.actor].title),28))
	var row = ui.stack(list,true,25)
	row.alignment = ALIGNMENT_BEGIN
	for stat in [["built",s.built],["ui.shard",str(s.shards)+"/3"],["ui.letter",str(s.post.index)+"/3"]]:
		ui.label(row,t(stat[0])+"   "+str(stat[1]),18,ui.HONEY)
	ui.rule(list)
	for m in s.folk:
		var b = ui.row_button(list,"f" if m.state=="flee" else "b",app.book.names[m.id]+"    ·    "+t(m.state),choose.bind(m.id))
		rows[m.id] = b

func choose(key):
	if ui.page=="powers":
		ui.power = key
	else:
		ui.person = key
	fill()

func fill():
	if details:
		details.hide()
		details.queue_free()
	details = ui.stack(side,false,8)
	var id = ui.power if ui.page=="powers" else ui.person
	for key in rows:
		rows[key].set_active(id==key)
		if ui.page=="powers":
			rows[key].set_locked(not key in app.sim.s.players[app.actor].known)
	if ui.page=="powers":
		power_details()
	else:
		person_details()
	ui.appear(details,0)

func power_details():
	var id = ui.power
	var action = app.sim.effective(app.book.actions[id])
	var user = app.sim.s.players[app.actor]
	var unlocked:bool = id in user.known
	var pos = ui.prefs.slots.find(id)
	if action.type in ["build","sail"]:
		var art := Portrait.new()
		details.add_child(art)
		art.setup(ui,action.asset)
	else:
		ui.icon(details,id,78,ui.HONEY)
		ui.rule(details,344)
	ui.heading(details,t(id),29)
	var info = ui.paragraph(details,t(id+".tip"),378,17,ui.CREAM)
	info.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	if action.type in ["spell","land"]:
		ui.label(details,t("ui.radius")+"   "+str(action.radius)+" m",16,ui.MINT)
	if unlocked:
		var sailing:bool = action.type=="sail" and app.sim.s.watch.mode!="active"
		if sailing:
			ui.button(details,t("watch"),ui.show_page.bind("watch"),true)
		else:
			ui.button(details,t("ui.choose")+ui.price(id),app.equip.bind(id),true)
	else:
		ui.label(details,t("locked")+ui.price(id),18,ui.HONEY)
		ui.label(details,ui.requirements(id),16,ui.MINT)
	ui.spacer(details,0,4)
	ui.caps(details,t("ui.pin"))
	var strip = ui.stack(details,true,3)
	for i in 10:
		var b = ui.button(strip,str((i+1)%10),ui.assign.bind(i),pos==i,35,16)
		b.custom_minimum_size.y = 34
		b.tooltip_text = t(ui.prefs.slots[i])
	ui.label(details,t("ui.set"),15,ui.MINT)

func person_details():
	var m = app.sim.s.folk[ui.person]
	var link = m.links[app.actor]
	var portrait := Portrait.new()
	details.add_child(portrait)
	portrait.setup(ui,"",m.id)
	ui.heading(details,app.book.names[m.id],30)
	var row = ui.stack(details,true,28)
	for pair in [["hunger",ui.HONEY],["energy",Color("8fc59e")]]:
		vitals[pair[0]] = ui.meter(row,"hunger" if pair[0]=="hunger" else "ui.energy",m[pair[0]],pair[1])
	var bonds = ui.stack(details,true,8)
	for axis in ["b","r","f"]:
		ui.icon(bonds,axis,19)
		ratings[axis] = ui.label(bonds,t(axis)+" "+str(int(link[axis])),16)
	ui.rule(details)
	ui.caps(details,t("ui.memory"))
	var note = ui.paragraph(details,t(link.memory),378,16,ui.CREAM)
	memory = note
	note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ui.button(details,t("ui.follow"),follow.bind(m.id),true)

func follow(id:int):
	ui.show_page("game")
	app.tracking = false
	app.stage.focus_id = id
	app.stage.distance = 6.5
	app.stage.pitch = .38

func _process(dt):
	if not is_visible_in_tree() or not app.net.peer:
		return
	age += dt
	if age<.5:
		return
	age = 0.
	if ui.page=="island":
		for m in app.sim.s.folk:
			rows[m.id].caption.text = app.book.names[m.id]+"    ·    "+t(m.state)
		var m = app.sim.s.folk[ui.person]
		var link = m.links[app.actor]
		for k in vitals:
			vitals[k][0].text = str(int(m[k]))
			vitals[k][1].value = m[k]
		for axis in ratings:
			ratings[axis].text = t(axis)+" "+str(int(link[axis]))
		memory.text = t(link.memory)
	else:
		for id in rows:
			var glyph = rows[id].glyph
			var locked:bool = not id in app.sim.s.players[app.actor].known
			if locked!=glyph.locked:
				rows[id].set_locked(locked)
				if id==ui.power:
					fill()

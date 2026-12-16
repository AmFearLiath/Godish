extends HBoxContainer

var app
var ui
var coast
var selection := 0
var map
var side
var seat_button
var claim_button
var build_button
var signature := ""
var elapsed := 0.

func setup(hud):
	ui = hud
	app = ui.app
	coast = app.sim.coast
	selection = mini(app.sim.s.coast.settled,coast.SITES.size()-1)
	alignment = ALIGNMENT_CENTER
	add_theme_constant_override("separation",24)
	var frame = ui.panel(self,9,"inset")
	frame.size_flags_vertical = SIZE_SHRINK_CENTER
	map = preload("res://chart.gd").new()
	frame.add_child(map)
	map.setup(app)
	map.selected.connect(select)
	side = ui.stack(self,false,10)
	side.custom_minimum_size.x = 462
	select(selection)

func _process(dt):
	if not is_visible_in_tree() or not app.net.peer:
		return
	elapsed += dt
	if elapsed>.45:
		elapsed = 0.
		if fingerprint()!=signature:
			select(selection)

func fingerprint()->String:
	var s = app.sim.s
	return str([s.coast,s.wood,s.watch.mode,coast.gate(app.sim,selection),app.sim.hearth.goal(app.sim)])

func t(key:String)->String:
	return ui.t("coast."+key)

func select(i:int):
	selection = i
	map.atlas_index = i
	map.queue_redraw()
	signature = fingerprint()
	seat_button = null
	claim_button = null
	build_button = null
	for node in side.get_children():
		side.remove_child(node)
		node.queue_free()
	var s = app.sim.s
	var c = s.coast
	var raised:bool = i<c.opened
	var settled:bool = i<c.settled
	var row = ui.stack(side,true,12)
	ui.icon(row,"atlas",47)
	ui.heading(row,t("title"),28)
	ui.label(row,"%d / %d"%[c.settled,coast.SITES.size()],21,ui.HONEY)
	var tabs = ui.stack(side,true,6)
	for n in coast.SITES.size():
		var tab = ui.tile(tabs,"check" if n<c.settled else ("pin" if n<=c.opened else "lock"),["I","II","III"][n]+"   "+t("name"+str(n)),select.bind(n),150,43,17,14)
		tab.set_active(i==n)
	ui.rule(side,456)
	var col = ui.stack(ui.panel(side,16,"inset"),false,7)
	if i==2 and settled:
		seat(col)
		return
	var header = ui.stack(col,true,12)
	ui.heading(header,t("name"+str(i)),26,ui.HONEY)
	if raised:
		ui.caps(header,t("home" if settled else "raised"),13,ui.MINT)
	ui.paragraph(col,t("lore"+str(i)),420,16,ui.CREAM)
	ui.rule(col,415)
	var tool:String = coast.TOOLS[i]
	var bonus = ui.stack(col,true,10)
	ui.icon(bonus,app.book.actions[tool].glyph,45)
	var prize = ui.stack(bonus,false,3)
	ui.left(ui.caps(prize,t("prize")+"   ·   "+ui.t(tool),14,ui.HONEY,1))
	ui.paragraph(prize,ui.t(tool+".tip"),359,15)
	var state := ""
	if raised:
		state = t("goal"+str(i)) if not settled else t("complete" if c.settled==3 else "bonus")
	else:
		var reason:String = coast.gate(app.sim,i)
		if i>c.opened:
			reason = "coast.settle"
		state = t("free") if reason=="" else (t("need") if reason=="poor" else ui.t(reason))
		if app.net.guest:
			state = t("authority")
	ui.paragraph(side,state,454,16,ui.HONEY)
	var buttons = ui.stack(side,true,9)
	if not raised:
		ui.label(buttons,t("stock")+"  "+str(int(s.wood)),16)
		claim_button = ui.button(buttons,ui.t("coast.claim",{n=coast.COST[i]}),claim,true,235,17)
		claim_button.disabled = app.net.guest or coast.gate(app.sim,i)!=""
	else:
		ui.button(buttons,t("here"),locate.bind("core:hand"),false,137,16)
		var plan:String = coast.PLANS[i]
		build_button = ui.button(buttons,ui.t(plan),build.bind(plan),not settled,137,16)
		build_button.disabled = app.net.guest and not app.sim.rights.get("build",false)
		var activate = ui.button(buttons,t("use"),locate.bind(tool),settled,137,16)
		activate.disabled = app.net.guest and not app.sim.rights.get(app.book.actions[tool].type,false)

func seat(col):
	var sim = app.sim
	var v = sim.s.seat
	var goal = sim.hearth.goal(sim)
	ui.heading(col,ui.t("seat.title"),25,ui.HONEY)
	ui.paragraph(col,ui.t("seat.story."+v.phase,{n=int(sim.watch.rules.logs)}),418,16,ui.CREAM)
	ui.rule(col,415)
	ui.paragraph(col,ui.t(goal),418,16,ui.HONEY)
	if v.phase=="free":
		ui.left(ui.label(col,ui.t("seat.count",{n=mini(4,sim.village.guests(sim.s)),m=mini(1,sim.s.post.index)}),16,ui.MINT))
	if v.phase in ["free","ready"]:
		var id := "seat.send" if v.phase=="free" else "seat.toggle"
		seat_button = ui.button(col,ui.t("seat.invite" if v.phase=="free" else ("seat.stop" if v.enabled else "seat.start")),order.bind(id),true)
		seat_button.disabled = app.net.guest or (v.phase=="free" and goal!="seat.ask")
	elif v.phase=="sent":
		ui.button(col,ui.t("watch")+"    J",ui.show_page.bind("watch"),true)
	else:
		ui.button(col,ui.t("life")+"    L",ui.show_page.bind("life"),true)
	var links = ui.stack(side,true,8)
	ui.button(links,t("here"),locate.bind("core:hand"),false,136,16)
	ui.button(links,ui.t("core:ripen"),locate.bind("core:ripen"),false,136,16).disabled = app.net.guest and not sim.rights.get("spell",false)
	if v.phase in ["guest","ready"]:
		ui.button(links,app.book.names[app.book.founders],find_guest,false,136,16)
	else:
		ui.button(links,ui.t("life")+"   L",ui.show_page.bind("life"),false,136,16)

func find_guest():
	app.equip("core:hand")
	app.stage.spirit.stop(app.stage)
	app.stage.focus_id = app.book.founders
	app.stage.aim = app.sim.s.folk[app.book.founders].p
	app.stage.distance = 7.

func order(id:String):
	var error = app.sim.act(app.actor,id,Vector2.ZERO)
	if error!="":
		ui.flash(ui.t(error))
	select(selection)

func build(plan:String):
	if plan not in app.sim.s.players[app.actor].known:
		ui.power = plan
		ui.show_page("powers")
		return
	locate(plan)

func claim():
	var code = app.sim.act(app.actor,"coast.claim",Vector2.ZERO,selection)
	if code!="":
		ui.flash(ui.t(code))
		return
	locate("core:hand",true)

func locate(tool:String,reveal:=false):
	var centre:Vector2 = coast.SITES[selection]
	app.stage.spirit.stop(app.stage)
	app.tracking = false
	app.stage.focus_id = -1
	app.stage.aim = centre*(.78 if reveal else 1.)
	app.stage.distance = 47. if reveal else 27.
	app.stage.yaw = -centre.angle() if reveal else .14
	app.stage.pitch = .95
	app.equip(tool)
	if reveal:
		ui.celebrate(ui.t("coast.opened",{name=t("name"+str(selection)),tool=ui.t(coast.TOOLS[selection])+"  +  "+ui.t(coast.PLANS_EXTRA[selection])}))

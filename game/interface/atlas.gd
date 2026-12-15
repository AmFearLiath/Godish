extends HBoxContainer

var app
var ui
var coast
var selection := 0
var map
var side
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
	return str([s.coast,s.wood,s.watch.mode,coast.gate(app.sim,selection)])

func t(key:String)->String:
	return ui.t("coast."+key)

func select(i:int):
	selection = i
	map.atlas_index = i
	map.queue_redraw()
	signature = fingerprint()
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
		ui.flash(ui.t("coast.opened",{name=t("name"+str(selection)),tool=ui.t(coast.TOOLS[selection])}))

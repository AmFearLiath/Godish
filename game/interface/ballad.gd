extends PanelContainer

var ui
var app
var sim
var col
var controls := {}
var crew := -1
var tab := "story"
var confirm := ""
var stamp := ""

func setup(owner_ui,mine:bool):
	ui = owner_ui
	app = ui.app
	sim = app.sim
	add_theme_stylebox_override("panel",ui.wood("hall",17))
	tab = "mine" if mine else "story"
	position = Vector2(18,26)
	refresh()

func t(id:String,args:={})->String:
	return ui.t(id,args)

func _process(_dt):
	if app.net.peer and stamp!=str([sim.s.sequence,sim.s.toll.opened.size(),sim.s.toll.ending]):
		refresh()

func change(which:String):
	confirm = ""
	tab = which
	refresh()

func refresh():
	stamp = str([sim.s.sequence,sim.s.toll.opened.size(),sim.s.toll.ending])
	if col:
		remove_child(col)
		col.queue_free()
	controls.clear()
	col = ui.stack(self,false,7)
	col.custom_minimum_size.x = 391
	var row = ui.stack(col,true,6)
	ui.icon(row,"seal",25)
	ui.left(ui.heading(row,t("toll.title"),22,ui.HONEY))
	ui.spacer(row)
	ui.button(row,"×",ui.back,false,35,18).custom_minimum_size.y = 31
	row = ui.stack(col,true,6)
	for key in ["story","mine"]:
		controls[key] = ui.button(row,t("toll."+key)+("  C" if key=="story" else "  X"),change.bind(key),tab==key,192,15)
		controls[key].custom_minimum_size.y = 34
	if tab=="mine":
		mine()
	else:
		story()
	if app.net.guest:
		ui.label(col,t("craft.keeper"),14,ui.MINT)
	reset_size()
	var factor:float = minf(1.,(ui.overlay.size.y-50.)/maxf(1.,size.y))
	scale = Vector2.ONE*factor

func note(line:String,color:=Color("ded8c4")):
	return ui.paragraph(col,line,388,15,color)

func story():
	var s = sim.s
	var rules = sim.toll
	var step:int = rules.chapter(s)
	ui.rule(col)
	var done = [s.toll.witness>=0,s.built>0,s.life.meals>0,s.watch.won>0,rules.bell(s),s.seat.phase=="ready",s.toll.ending!=""]
	for i in done.size():
		var row = ui.stack(col,true,9)
		var ink = ui.MINT if done[i] else (ui.HONEY if i==step else Color("aba598"))
		ui.icon(row,"seal" if done[i] else "pin",17,ink)
		ui.left(ui.label(row,t("toll.ch"+str(i)),15,ink))
		ui.spacer(row)
		ui.label(row,"✓" if done[i] else ("◆" if i==step else "·"),15,ink)
	ui.rule(col)
	if s.toll.witness>=0:
		note(t("toll."+s.toll.deed,{name=app.book.names[s.toll.witness]}),ui.MINT)
	note(t("toll.part"+str(step)),ui.HONEY)
	if step<6:
		note(ui.objective_text())
		if step==4:
			note(t("toll.routes",{h=mini(s.built,3),a=mini(s.shards,3),b=s.post.index}),ui.MINT)
			controls.map = ui.button(col,t("toll.map"),ui.show_page.bind("atlas"),false,0,15)
	elif step==6:
		if s.toll.alarm>=0 or s.watch.mode=="active":
			note(t("toll.wait"))
		else:
			for id in rules.ENDINGS:
				controls[id] = ui.button(col,t("toll."+id),select.bind(id),confirm==id,0,15)
				controls[id].disabled = app.net.guest
			if confirm!="":
				controls.accept = ui.button(col,t("toll.confirm"),act.bind("toll."+confirm),true,0,15)
	else:
		note(t("toll."+s.toll.deed+"."+s.toll.ending,{name=app.book.names[s.toll.witness]}),ui.MINT)
		note(t("toll.after."+s.toll.ending))
		var wait := maxi(0,ceili(s.toll.next-s.time))
		controls.ring = ui.button(col,t("toll.ring")+("   ·   "+str(wait)+" s" if wait else ""),act.bind("toll.ring"),true,0,15)
		controls.ring.disabled = wait>0 or app.net.guest or s.watch.mode=="active" or s.toll.alarm>=0

func select(id:String):
	confirm = id
	refresh()

func act(id:String,index:=-1):
	var code = sim.act(app.actor,id,Vector2.ZERO,index,{crew=crew})
	if code!="":
		ui.flash(t(code))
		return
	if id in ["toll.share","toll.levy","toll.ring"]:
		ui.back()
		ui.celebrate(t("toll.after."+sim.s.toll.ending))
	else:
		refresh()

func cycle(dir:int):
	crew = wrapi(crew+dir,0,sim.s.folk.size())
	refresh()

func mine():
	var s = sim.s
	var rules = sim.toll
	var q = s.toll
	if not rules.unlocked(s):
		note(t("toll.access"))
		note(t("toll.require",{n=s.coast.settled,v="✓" if q.stocked else "–"}),ui.HONEY)
		controls.map = ui.button(col,t("toll.map"),ui.show_page.bind("atlas"),false,0,15)
		return
	if q.alarm>=0:
		crew = q.crew
	elif crew<0:
		crew = maxi(0,rules.suggest(sim))
	var m = s.folk[crew]
	var ready:bool = rules.available(sim,m)
	var row = ui.stack(col,true,5)
	controls.prev = ui.button(row,"‹",cycle.bind(-1),false,36,19)
	var label = ui.label(row,app.book.names[crew]+"   ·   "+t("toll."+rules.disposition(m)),15,ui.HONEY)
	label.size_flags_horizontal = SIZE_EXPAND_FILL
	controls.next = ui.button(row,"›",cycle.bind(1),false,36,19)
	for btn in [controls.prev,controls.next]:
		btn.disabled = q.alarm>=0
		btn.custom_minimum_size.y = 30
	ui.label(col,t("toll.energy",{n=int(m.energy),cost=rules.effort(m),level=m.nature.practice,stone=s.wild.stone}),14,ui.MINT)
	var grid := GridContainer.new()
	grid.columns = rules.WIDTH
	grid.add_theme_constant_override("h_separation",4)
	grid.add_theme_constant_override("v_separation",4)
	col.add_child(grid)
	for i in rules.COUNT:
		var b = preload("res://interface/seam.gd").new()
		grid.add_child(b)
		controls[i] = b
		b.custom_minimum_size = Vector2(62,43)
		b.index = i
		b.dug = i in q.opened
		b.exposed = rules.frontier(s,i)
		b.kind = rules.find_kind(s,i)
		b.alarm = i==q.alarm
		b.disabled = not ready or not b.exposed or q.alarm>=0 or app.net.guest
		b.mouse_default_cursor_shape = CURSOR_ARROW if b.disabled else CURSOR_POINTING_HAND
		b.tooltip_text = t("toll."+("open" if b.dug else ("hint."+b.kind if b.exposed else "dark")))
		b.pressed.connect(act.bind("toll.dig",i))
	if q.last!="":
		note(t(q.last,{name=app.book.names[q.crew]}),ui.DANGER if q.alarm>=0 else ui.HONEY)
	if q.alarm>=0:
		if m.nature.genes[3]>=75:
			note(t("toll.calm"),ui.MINT)
		var actions = ui.stack(col,true,6)
		controls.offer = ui.button(actions,t("toll.light"),act.bind("toll.offer"),true,192,14)
		controls.offer.disabled = app.net.guest or s.players.host.e<4
		controls.retreat = ui.button(actions,t("toll.flee"),act.bind("toll.retreat"),false,192,14)
		controls.retreat.disabled = app.net.guest
	else:
		note(t("toll.directions" if ready else "toll.rest"))
		controls.auto = ui.button(col,t("toll.pick"),recommend,false,0,15)
		controls.auto.disabled = rules.suggest(sim)<0

func recommend():
	crew = sim.toll.suggest(sim)
	refresh()

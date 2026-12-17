extends PanelContainer

var app
var ui
var sim
var col
var controls := {}
var tab := "care"
var signature := ""
var next_refresh := 0

func t(key:String,params:={})->String:
	return ui.t(key,params)

func setup(hud):
	ui = hud
	app = ui.app
	sim = app.sim
	add_theme_stylebox_override("panel",ui.wood("hall",15))
	position = Vector2(18,30)
	refresh()

func _process(_dt):
	if not is_visible_in_tree() or not app.net.peer or Time.get_ticks_msec()<next_refresh:
		return
	next_refresh = Time.get_ticks_msec()+500
	var state := str([sim.s.freight,int(sim.s.time),sim.s.houses.size()])
	if signature!=state:
		signature = state
		refresh()

func refresh():
	if col:
		remove_child(col)
		col.queue_free()
	controls.clear()
	col = ui.stack(self,false,5)
	var row = ui.stack(col,true,6)
	var id = ui.house_id
	var b = sim.craft.house(sim.s,id)
	if id>=0 and not b:
		ui.back()
		return
	ui.icon(row,b.plan if b else "pip",29)
	ui.heading(row,t(b.plan) if b else app.book.names[ui.person],23,ui.HONEY)
	ui.spacer(row)
	ui.button(row,"×",ui.back,false,40,19)
	var view = preload("res://interface/portrait.gd").new()
	col.add_child(view)
	view.setup(ui,app.book.actions[b.plan].asset+("_ii" if b.get("improved",false) else "") if b else "",-1 if b else ui.person)
	if b:
		view.custom_minimum_size.y = 107
		building(b)
	else:
		view.custom_minimum_size.y = 98
		resident(sim.s.folk[ui.person])
	if app.net.guest:
		ui.label(col,t("craft.keeper"),14,ui.MINT)
	reset_size()
	scale = Vector2.ONE*minf(1.,(ui.overlay.size.y-50.)/maxf(size.y,1.))

func teach_brack(who:int):
	ui.show_page("brack")
	ui.ballad.subject = who
	ui.ballad.refresh()

func resident(m):
	var row = ui.stack(col,true,15)
	ui.meter(row,"hunger",m.hunger,ui.HONEY)
	ui.meter(row,"ui.energy",m.energy,ui.MINT)
	ui.paragraph(col,t("toll."+sim.toll.disposition(m))+"   ·   "+t("life.trait"+str(m.id)),350,14)
	if sim.s.toll.witness==m.id:
		ui.paragraph(col,t("toll."+sim.s.toll.deed,{name=app.book.names[m.id]}),350,14,ui.HONEY)
	if sim.s.brack.awake:
		controls.brack = ui.button(col,t("brack.send",{name=app.book.names[m.id]}),teach_brack.bind(m.id),false,0,14)
		controls.brack.custom_minimum_size.y = 31
	if m.nature.practice>0:
		ui.label(col,t("toll.skill",{n=m.nature.practice,cost=sim.toll.effort(m)}),14,ui.MINT)
	var cooldown := ceili(m.get("care",0.)-sim.s.time)
	ui.label(col,t("craft.energy",{n=int(sim.s.players.host.e)})+("   ·   "+t("craft.rest",{n=cooldown}) if cooldown>0 else ""),15,ui.HONEY)
	if m.get("builder",false):
		ui.caps(col,t("craft.builder"),13)
	ui.rule(col)
	var tabs = ui.stack(col,true,3)
	for name in ["care","orders","home","job"]:
		var button = ui.button(tabs,t("town."+name),change_tab.bind(name),name==tab,77,14)
		button.custom_minimum_size.y = 33
		controls[name] = button
	if tab in ["home","job"]:
		assignments(m)
		return
	if tab=="orders":
		if not sim.settlers.available(sim,m):
			ui.paragraph(col,t("town.holding"),350,14,ui.MINT)
		for key in sim.settlers.SHIFTS:
			var code = sim.settlers.reason(sim,m,key)
			var button = ui.button(col,t(key),act.bind(key,m.id),false,0,16)
			button.disabled = app.net.guest or code!=""
			button.tooltip_text = t(key+".tip")+("\n"+t(code) if code!="" else "")
			controls[key] = button
		var left := ceili(m.get("orders",0.)-sim.s.time)
		if left>0:
			ui.label(col,t("craft.rest",{n=left}),15,ui.HONEY)
		return
	for key in sim.craft.PEOPLE:
		var reason = sim.craft.reason(sim,key,m)
		var text = t(key)
		var note = ""
		if key!="craft.poke":
			text += "    ·    "+str(sim.craft.COST[key])+" "+t("e")
			note = t(key+".tip")
		var button = ui.button(col,text,act.bind(key,m.id),false,0,16)
		controls[key] = button
		button.disabled = app.net.guest or reason!=""
		button.tooltip_text = t(reason) if reason!="" else note
		if reason in ["craft.first","craft.clinic","craft.class"]:
			button.text = t(key)+"   ·   "+t(reason)
			button.add_theme_font_size_override("font_size",14)

	ui.paragraph(col,t("town.drag"),350,14,ui.MINT)
	ui.button(col,t("ui.isle")+"   I",ui.show_page.bind("island"),false,0,16)

func change_tab(key:String):
	tab = key
	refresh()

func assignments(m):
	var current = sim.craft.house(sim.s,m.get(tab,-1))
	ui.label(col,t(current.plan)+"  #"+str(current.id) if current else t("town.free"),16,ui.MINT)
	if tab=="job":
		var preferred = t(sim.settlers.FAVORITES[m.id])
		ui.label(col,t("town.favorite",{site=preferred}),15,ui.HONEY).tooltip_text = t("town.faster")
	var scroll := ScrollContainer.new()
	col.add_child(scroll)
	scroll.custom_minimum_size = Vector2(347,147 if current else 183)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	var list = ui.stack(scroll,false,4)
	list.size_flags_horizontal = SIZE_EXPAND_FILL
	for b in sim.s.houses:
		if b.progress<1 or (b.plan=="core:hut")!=(tab=="home"):
			continue
		var crew = sim.s.folk.filter(func(other):return other.get(tab,-1)==b.id)
		var count = str(crew.size())+" / "+str(sim.settlers.beds(b)) if tab=="home" else (app.book.names[crew[0].id] if crew else "–")
		var line = t(b.plan)+"  #"+str(b.id)+"     ·     "+count
		var favorite:bool = b.plan==sim.settlers.FAVORITES[m.id]
		var pick = ui.button(list,("✦  " if favorite else "")+line,assign.bind(b.id),b==current,0,15)
		pick.disabled = app.net.guest or not sim.settlers.opening(sim.s,b,tab,m.id)
		pick.tooltip_text = t(sim.settlers.benefit(b))+"\n"+", ".join(crew.map(func(other):return app.book.names[other.id]))
		if tab=="job":
			pick.tooltip_text += "\n"+(t("town.faster") if favorite else t("town.working",{n=sim.settlers.interval(m,b)}))
		controls[b.id] = pick
	if not list.get_child_count():
		ui.label(list,t("town.emptyHome" if tab=="home" else "town.emptyJob"),14,ui.HONEY)
	if current:
		var extra = t("town.working",{n=sim.settlers.interval(m,current)})+"   ·   " if tab=="job" else ""
		ui.paragraph(col,extra+t(sim.settlers.benefit(current)),350,14,ui.MINT)
	var actions = ui.stack(col,true,6)
	controls.map = ui.button(actions,t("town.map"),pick_map,true,161,15)
	controls.map.disabled = app.net.guest or not sim.s.houses.any(func(b):return sim.settlers.opening(sim.s,b,tab,m.id))
	if current:
		ui.button(actions,t("town.release"),assign.bind(-1),false,161,15).disabled = app.net.guest

func pick_map():
	app.equip("core:hand")
	app.assign_role = tab
	app.ui.update()

func assign(id:int):
	var code = sim.act(app.actor,"town."+tab,Vector2.ZERO,ui.person,{house=id})
	if code!="":
		ui.flash(t(code))
	refresh()

func building(b):
	var s = sim.s
	ui.paragraph(col,t(b.plan+".tip"),352,15,ui.CREAM)
	var crew = s.folk.filter(func(m):return b.id in [m.get("job",-1),m.get("home",-1)])
	ui.label(col,"#"+str(b.id)+"    "+", ".join(crew.map(func(m):return app.book.names[m.id])),15,ui.MINT)
	if b.progress<1:
		ui.label(col,t("ui.construction",{n=int(b.progress*100)}),17,ui.HONEY)
		return
	var upgraded = b.get("improved",false)
	ui.label(col,t("craft.local",{n=int(s.wood)}),16,ui.HONEY)
	if upgraded or b.plan in ["core:mill","core:shrine","core:baths","core:yard","core:garden"]:
		ui.label(col,t("craft.cycle",{n=maxi(0,ceili((16 if upgraded else 22)-b.clock))}),15)
	if b.plan in ["core:coop","core:trough"]:
		var remaining := ceili(s.town.due-s.time)
		ui.paragraph(col,t("town.wait",{n=remaining}) if remaining>0 else t(sim.settlers.farm_goal(sim)),350,14,ui.HONEY)
		if s.town.friend>=0:
			ui.label(col,t("town.hen",{name=app.book.names[s.town.friend],n=s.town.eggs}),16,ui.MINT)
		if b.plan=="core:trough":
			controls.feed = ui.button(col,t("town.feed"),act.bind("town.feed",b.id),true,0,16)
			controls.feed.disabled = app.net.guest or s.town.due>0
	elif b.plan=="core:hut":
		ui.button(col,t("life")+"   L",ui.show_page.bind("life"),true,0,16)
	elif b.plan==sim.watch.TOWER:
		ui.button(col,t("watch")+"   J",ui.show_page.bind("watch"),true,0,16)
	elif b.plan in ["core:herbs","core:school"]:
		ui.button(col,t("ui.isle")+"   I",ui.show_page.bind("island"),true,0,16)
	if b.plan=="core:yard":
		ui.paragraph(col,t("toll.deliver"),350,14)
		ui.button(col,t("toll.mine")+"   X",ui.show_page.bind("mine"),false,0,15)
	if b.plan=="core:mill":
		ui.paragraph(col,t("craft.explain"),352,15)
		if upgraded and s.seat.phase=="ready":
			var enabled:bool = s.freight.mill==b.id
			var toggle = ui.button(col,t("craft.release" if enabled else "craft.reserve"),act.bind("craft.reserve",b.id),enabled,0,16)
			toggle.disabled = app.net.guest
			controls["craft.reserve"] = toggle
	if b.id in [s.freight.mill,s.freight.yard]:
		ui.label(col,t("craft."+s.freight.phase),15,ui.HONEY)
		if s.freight.carrier>=0:
			ui.button(col,t("craft.route"),follow.bind(s.freight.carrier),false,0,15)
	ui.rule(col)
	if s.built<3:
		ui.label(col,t("craft.level"),14,ui.MINT)
	if upgraded:
		ui.caps(col,t("craft.up"),14)
	else:
		var upgrade = ui.button(col,t("craft.improve"),act.bind("craft.improve",b.id),false,0,16)
		upgrade.disabled = app.net.guest or s.built<2 or s.wood<6
		controls["craft.improve"] = upgrade
		if s.wild.stone>0:
			var stone = ui.button(col,t("wild.upgrade",{n=s.wild.stone}),act.bind("craft.improve",b.id,true),false,0,15)
			stone.disabled = app.net.guest or s.built<2 or s.wild.stone<3
			controls["stone"] = stone
	if b.plan not in ["core:coop","core:trough"]:
		ui.paragraph(col,t("craft.effect"),350,14)
	if b.plan!=sim.watch.TOWER:
		var move = ui.button(col,t("craft.move"),relocate.bind(b),false,0,16)
		move.disabled = app.net.guest or s.built<3 or s.wood<3
		controls["craft.move"] = move
	else:
		ui.label(col,t("craft.tower"),14)

func follow(id:int):
	app.equip("core:hand")
	app.stage.spirit.stop(app.stage)
	app.stage.focus_id = id
	app.stage.aim = sim.s.folk[id].p
	app.stage.distance = 8.

func relocate(b):
	app.equip(b.plan)
	app.moving = b.id
	app.stage.turn = b.get("turn",0)
	app.stage.improved_preview = b.get("improved",false)
	ui.update()

func act(key:String,id:int,stone:=false):
	var code = sim.act(app.actor,key,Vector2.ZERO,id,{stone=stone})
	if code!="":
		ui.flash(t(code))
	else:
		refresh()

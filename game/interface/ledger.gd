extends HBoxContainer
const Portrait = preload("res://interface/portrait.gd")
var ui
var app
var list
var catalogue:ScrollContainer
var tier_two := false
var monument_link
var side
var details
var rows := {}
var vitals := {}
var ratings := {}
var history:Label
var appoint:Button
var last_status := ""
var memory:Label
var ties:Label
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
	if ui.page in ["powers","build"]:
		powers()
	else:
		island()
	fill()

func powers():
	var user = app.sim.s.players[app.actor]
	var scroll := ScrollContainer.new()
	catalogue = scroll
	list.add_child(scroll)
	scroll.custom_minimum_size = Vector2(535,458)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.follow_focus = true
	var col = ui.stack(scroll,false,5)
	for root in app.book.children(""):
		if ui.page=="build" and root!="core:build":
			continue
		ui.left(ui.caps(col,t("site.catalog" if ui.page=="build" else root),14))
		var grid := GridContainer.new()
		grid.columns = 4
		grid.add_theme_constant_override("h_separation",6)
		grid.add_theme_constant_override("v_separation",6)
		col.add_child(grid)
		for id in app.book.actions:
			if ui.page=="build" and app.book.actions[id].type!="build":
				continue
			if app.book.ancestors(id)[0]!=root:
				continue
			var build = ui.page=="build"
			var b = ui.tile(grid,id,t(id),choose.bind(id),125,106 if build else 60,49 if build else 32,15,true)
			if build:
				b.caption.text += "\n"+str(int(app.sim.effective(app.book.actions[id]).cost))+" "+t("wood")
				b.tooltip_text = ui.instructions(id)
			b.set_locked(not id in user.known)
			rows[id] = b
	if rows.has(ui.power):
		reveal.call_deferred(ui.power)
	if ui.page=="build":
		var row = ui.stack(list,true,8)
		for id in ["core:trail","core:paved"]:
			ui.tile(row,id,t(id),ui.use.bind(id),157,44,24,14).set_locked(ui.unavailable(id)!="")
		monument_link = ui.button(row,t("mon.catalog")+"   O",ui.show_page.bind("monument"),false,169,14)
		ui.label(list,t("site.turn")+"    ·    "+t("site.roadtip"),15,ui.HONEY)
		return
	var reset = ui.button(list,t("ui.revert"),reset_slots,false,160,16)
	reset.size_flags_horizontal = SIZE_SHRINK_BEGIN

func reveal(id:String):
	await get_tree().process_frame
	if is_visible_in_tree() and ui.power==id:
		catalogue.ensure_control_visible(rows[id])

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
	var town = app.sim.settlers
	ui.left(ui.caps(list,town.census(app.sim),15,ui.HONEY)).tooltip_text = t("town.founder")
	ui.paragraph(list,town.report(app.sim),513,16,ui.CREAM)
	if town.goal(app.sim)!=town.farm_goal(app.sim):
		ui.paragraph(list,t(town.farm_goal(app.sim)),513,15,ui.MINT)
	if s.town.holm:
		var actions = ui.stack(list,true,8)
		ui.button(actions,t("town.locate"),locate.bind(town.HOLM),false,180,15)
		if s.town.friend>=0:
			ui.button(actions,t("town.hen",{name=app.book.names[s.town.friend],n=s.town.eggs}),find_hen,false,200,15)
	var roster := ScrollContainer.new()
	list.add_child(roster)
	roster.custom_minimum_size = Vector2(522,304 if s.town.holm else 371)
	roster.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	roster.follow_focus = true
	var residents = ui.stack(roster,false,4)
	residents.size_flags_horizontal = SIZE_EXPAND_FILL
	for m in s.folk:
		var b = ui.row_button(residents,"f" if m.state=="flee" else "b",app.book.names[m.id]+"    ·    "+t(m.state),choose.bind(m.id))
		rows[m.id] = b
	reveal_resident.call_deferred(roster,rows[ui.person])

func reveal_resident(roster,selected):
	await get_tree().process_frame
	if is_visible_in_tree() and is_instance_valid(selected):
		roster.ensure_control_visible(selected)

func find_hen():
	locate(app.stage.wilderness.fauna.animals[8].p)
	app.stage.distance = 6.5

func locate(p:Vector2):
	app.equip("core:hand")
	app.stage.spirit.stop(app.stage)
	app.stage.focus_id = -1
	app.stage.aim = p
	app.stage.distance = 19.

func preview_tier():
	tier_two = not tier_two
	fill()

func choose(key):
	tier_two = false
	if ui.page in ["powers","build"]:
		ui.power = key
	else:
		ui.person = key
	fill()

func fill():
	if details:
		details.hide()
		details.queue_free()
	details = ui.stack(side,false,8)
	var id = ui.power if ui.page in ["powers","build"] else ui.person
	for key in rows:
		rows[key].set_active(id==key)
		if ui.page in ["powers","build"]:
			rows[key].set_locked(not key in app.sim.s.players[app.actor].known)
	if ui.page in ["powers","build"]:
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
		art.setup(ui,action.asset+("_ii" if tier_two and app.stage.meshes.has(action.asset+"_ii") else ""))
	else:
		ui.icon(details,id,78,ui.HONEY)
		ui.rule(details,344)
	ui.heading(details,t(id),29)
	var info = ui.paragraph(details,t(id+".tip"),378,17,ui.CREAM)
	info.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	if action.type in ["spell","land"]:
		ui.label(details,t("ui.radius")+"   "+str(action.radius)+" m",16,ui.MINT)
	if unlocked:
		var reason = ui.unavailable(id)
		last_status = reason
		if reason!="":
			ui.paragraph(details,t(reason)+"\n"+ui.price(id).strip_edges().trim_prefix("· "),378,16,ui.DANGER)
		elif action.get("context")=="course" and app.sim.s.watch.mode!="active":
			ui.button(details,t("watch"),ui.show_page.bind("watch"),true)
		else:
			ui.button(details,t("ui.choose")+ui.price(id),ui.use.bind(id),true)
	else:
		ui.label(details,t("locked")+ui.price(id),18,ui.HONEY)
		ui.label(details,ui.requirements(id),16,ui.MINT)
	if ui.page=="build":
		if tier_two:
			ui.label(details,t("site.expense"),15,ui.HONEY)
		if app.stage.meshes.has(action.asset+"_ii"):
			ui.button(details,t("site.base" if tier_two else "site.next"),preview_tier,false,240,16)
		ui.label(details,t("wood")+"   "+str(int(app.sim.s.wood))+"      "+t("wild.stock")+"   "+str(app.sim.s.wild.stone),16,ui.HONEY)
		return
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
	ui.heading(details,app.book.names[m.id],26)
	var trait_text = ui.paragraph(details,t("toll."+app.sim.toll.disposition(m))+" · "+t("life.trait"+str(m.id)),386,15,ui.HONEY)
	trait_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ties = ui.label(details,relations(m.id),14,ui.MINT)
	ties.tooltip_text = t("life.chef",{n=app.sim.s.life.people[m.id].cooked,g=app.sim.s.life.people[m.id].ate})
	var row = ui.stack(details,true,28)
	for pair in [["hunger",ui.HONEY],["energy",Color("8fc59e")]]:
		vitals[pair[0]] = ui.meter(row,"hunger" if pair[0]=="hunger" else "ui.energy",m[pair[0]],pair[1])
	var bonds = ui.stack(details,true,8)
	for axis in ["b","r","f"]:
		ui.icon(bonds,axis,19)
		ratings[axis] = ui.label(bonds,t(axis)+" "+str(int(link[axis])),16)
	ui.rule(details)
	ui.caps(details,t("ui.memory"))
	var note = ui.paragraph(details,memory_text(m),378,16,ui.CREAM)
	memory = note
	note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	history = ui.label(details,ui.tree_line(m.id,true) if app.sim.s.orchard.has(m.id) else "",15,ui.HONEY)
	history.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	history.custom_minimum_size.x = 378
	history.visible = history.text!=""
	var commands = ui.stack(details,true,7)
	ui.button(commands,t("core:follow"),follow.bind(m.id),true,98,15)
	appoint = ui.tile(commands,"pip",t("core:patron"),sponsor.bind(m.id),145,42,22,15)
	ui.button(commands,t("core:inspect"),visit.bind(m.id),false,114,15)
	refresh_patron(m)

func visit(id:int):
	ui.person = id
	ui.house_id = -1
	ui.show_page("inspect")

func relations(id:int)->String:
	var opinions = app.sim.s.life.people[id].ties
	var best := 0
	var worst := 0
	var friend := ""
	var rival := ""
	for other in opinions:
		if opinions[other]>best:
			best = opinions[other]
			friend = t("life.fond",{name=app.book.names[other]})
		if opinions[other]<worst:
			worst = opinions[other]
			rival = t("life.rival",{name=app.book.names[other]})
	if friend=="" and rival=="":
		return t("life.alone")
	return friend+("   ·   " if friend!="" and rival!="" else "")+rival

func memory_text(m)->String:
	var key = m.links[app.actor].memory
	return t("orch.gift" if key=="gift" else key,{name=app.book.names[m.id]})

func refresh_patron(m):
	var reason = ui.unavailable("core:patron")
	if reason=="":
		reason = app.sim.orchard.candidate(app.sim,app.actor,m.id)
	appoint.visible = reason!="locked"
	appoint.set_locked(reason!="")
	appoint.tooltip_text = ui.sponsor(m.id) if reason=="" else t(reason)

func sponsor(id:int):
	var reason = ui.unavailable("core:patron")
	if reason=="":
		reason = app.sim.orchard.candidate(app.sim,app.actor,id)
	if reason!="":
		ui.flash(t(reason))
		return
	ui.show_page("game")
	app.appoint(id)

func follow(id:int):
	ui.show_page("game")
	app.tracking = false
	app.stage.spirit.stop(app.stage)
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
		if rows.size()!=app.sim.s.folk.size():
			ui.show_page("island")
			return
		for m in app.sim.s.folk:
			rows[m.id].caption.text = app.book.names[m.id]+"    ·    "+t(m.state)
		var m = app.sim.s.folk[ui.person]
		var link = m.links[app.actor]
		for k in vitals:
			vitals[k][0].text = str(int(m[k]))
			vitals[k][1].value = m[k]
		for axis in ratings:
			ratings[axis].text = t(axis)+" "+str(int(link[axis]))
		memory.text = memory_text(m)
		ties.text = relations(m.id)
		refresh_patron(m)
		history.visible = app.sim.s.orchard.has(m.id)
		if history.visible:
			history.text = ui.tree_line(m.id,true)
	else:
		if ui.power in app.sim.s.players[app.actor].known and last_status!=ui.unavailable(ui.power):
			fill()
		for id in rows:
			var glyph = rows[id].glyph
			var locked:bool = not id in app.sim.s.players[app.actor].known
			if locked!=glyph.locked:
				rows[id].set_locked(locked)
				if id==ui.power:
					fill()

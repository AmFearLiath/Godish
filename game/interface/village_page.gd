extends HBoxContainer
var ui
var app
var village
var signature := ""
var index := 0
var age := 0.
var modes := {}
var install:Button
var status:Label
var sheet

func setup(hud):
	ui = hud
	app = ui.app
	village = app.sim.village
	alignment = ALIGNMENT_CENTER
	add_theme_constant_override("separation",24)
	var houses = village.homes(app.sim.s)
	for i in houses.size():
		if houses[i].id==ui.house_id:
			index = i
	refresh()

func t(id:String,args:={})->String:
	return ui.t("life."+id,args)

func _process(dt):
	if not is_visible_in_tree() or not app.net.peer:
		return
	age += dt
	if age>=.6:
		age = 0.
		refresh()

func refresh(force:=false):
	var s = app.sim.s
	var houses = village.homes(s)
	index = clampi(index,0,maxi(0,houses.size()-1))
	var b = houses[index] if houses else {}
	var stamp := str([s.life.news,s.life.invite,s.wood,houses.size(),b.get("id"),b.get("kitchen"),village.known(s)])
	if not force and signature==stamp:
		return
	signature = stamp
	var previous:int = sheet.scroll_vertical if sheet else 0
	for child in get_children():
		remove_child(child)
		child.queue_free()
	modes.clear()
	install = null
	var col = ui.stack(self,false,9)
	col.custom_minimum_size.x = 462
	ui.left(ui.heading(col,t("story"),27))
	ui.left(ui.caps(col,t("tag"),13))
	ui.rule(col,455)
	sheet = ScrollContainer.new()
	col.add_child(sheet)
	sheet.custom_minimum_size = Vector2(464,392)
	sheet.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	var news = ui.stack(sheet,false,10)
	news.alignment = ALIGNMENT_BEGIN
	if s.life.news.is_empty():
		ui.paragraph(news,t("none"),425,17)
	for entry in s.life.news:
		var row = ui.stack(news,true,10)
		var good:bool = entry.kind not in ["argue","levy","witness","envy","gloat","feud"]
		var tile = ui.tile(row,"r" if good else "f","",person.bind(entry.a),42,44,23)
		tile.tooltip_text = app.book.names[entry.a]
		var note = ui.stack(row,false,3)
		ui.left(ui.caps(note,t("day",{d=1+int(entry.time/app.sim.cfg.day)})+"    ·    "+app.book.names[entry.a]+"  /  "+app.book.names[entry.b],12,ui.HONEY if good else ui.DANGER,1))
		ui.paragraph(note,village.tell(app.book,entry),375,16,ui.CREAM)
	sheet.set_deferred("scroll_vertical",previous)
	var side = ui.stack(ui.panel(self,19,"inset"),false,10)
	side.custom_minimum_size.x = 438
	var title = ui.stack(side,true,12)
	ui.icon(title,"kitchen",54)
	ui.heading(title,t("title"),27,ui.HONEY)
	if not b:
		ui.heading(side,t("missing"),20)
		ui.paragraph(side,t("need"),430)
		ui.button(side,t("build"),app.equip.bind("core:hut"),true)
		return
	ui.house_id = b.id
	var row = ui.stack(side,true,7)
	ui.tile(row,"back","",cycle.bind(-1),38,40,20).disabled = houses.size()<2
	ui.label(row,t("select",{n=index+1,max=houses.size()}),17).custom_minimum_size.x = 163
	ui.tile(row,"next","",cycle.bind(1),38,40,20).disabled = houses.size()<2
	ui.button(row,t("focus"),locate.bind(b.p),false,112,15)
	ui.rule(side,426)
	if not b.has("kitchen"):
		ui.paragraph(side,t("promise"),430,17,ui.CREAM)
		ui.paragraph(side,t("need"),430,16)
		ui.label(side,t("meet")+"   "+str(mini(2,village.known(s)))+"/2     ·     "+ui.t("wood")+"   "+str(int(s.wood)),16,ui.HONEY)
		install = ui.button(side,t("cost",{n=int(app.sim.cfg.kitchen)}),order.bind("life.open",b.id),true)
		install.disabled = app.net.guest or village.known(s)<2 or s.wood<app.sim.cfg.kitchen
	else:
		var k = b.kitchen
		ui.label(side,t("total",{n=s.life.meals,g=village.guests(s)}),18,ui.HONEY)
		var state := t(k.status) if k.job.is_empty() else t("working",{a=app.book.names[k.job.chef],b=app.book.names[k.job.guest],mode=t(k.job.mode)})
		status = ui.paragraph(side,state,430,16,ui.CREAM)
		status.custom_minimum_size.y = 48
		var grid := GridContainer.new()
		side.add_child(grid)
		grid.columns = 2
		grid.add_theme_constant_override("h_separation",8)
		for mode in village.MODES:
			var symbol = {"share":"graft","offer":"core:shrine","levy":"f","peace":"r"}[mode]
			var option = ui.tile(grid,symbol,t(mode),order.bind("life."+mode,b.id),211,47,24,16)
			modes[mode] = option
			option.set_active(k.mode==mode)
			option.set_locked(not village.learned(s,mode))
			option.disabled = app.net.guest or not village.learned(s,mode)
			option.tooltip_text = t(mode+".tip")
		ui.paragraph(side,t(k.mode+".tip"),430,16,ui.CREAM).custom_minimum_size.y = 50
		ui.rule(side,426)
		ui.paragraph(side,t("first" if village.guests(s)<3 else ("second" if not village.learned(s,"peace") else ("next" if village.guests(s)<6 else "master"))),430,16,ui.HONEY)
		if "core:invite" in s.players[app.actor].known and (not app.net.guest or app.sim.rights.get("grove",false)):
			var invitation = s.life.invite
			var call_text = ui.t("core:invite") if not invitation else t("wait",{a=app.book.names[invitation.chef],b=app.book.names[invitation.guest]})
			ui.tile(side,"kitchen",call_text,app.equip.bind("core:invite"),423,41,23,16)
	if app.net.guest:
		ui.paragraph(side,t("host"),430,15,ui.DANGER)

func cycle(step:int):
	index = wrapi(index+step,0,village.homes(app.sim.s).size())
	refresh(true)

func locate(p:Vector2):
	ui.show_page("game")
	app.stage.spirit.stop(app.stage)
	app.tracking = false
	app.stage.focus_id = -1
	app.stage.aim = p+Vector2.DOWN*1.1
	app.stage.yaw = .25
	app.stage.pitch = .42
	app.stage.distance = 9.5

func person(id:int):
	ui.person = id
	ui.show_page("island")

func order(command:String,id:int):
	var code = app.sim.act(app.actor,command,Vector2.ZERO,id)
	if code!="":
		ui.flash(ui.t(code))
	refresh(true)

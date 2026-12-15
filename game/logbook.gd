extends HBoxContainer
var ui
var app
var side:VBoxContainer
var meter:Label
var duty:Label
var stores:Label
var logs:Button
var spark:Button
var stamp := []
var chart = preload("res://chart.gd").new()

func t(id:String,args:={})->String:
	return ui.t(id,args)

func setup(hud):
	ui = hud
	app = ui.app
	alignment = BoxContainer.ALIGNMENT_CENTER
	add_theme_constant_override("separation",36)
	var left = ui.stack(self)
	var mount = ui.panel(left,10,"inset")
	mount.add_child(chart)
	chart.setup(app)
	ui.label(left,t("watch.legend"),16,ui.HONEY)
	side = ui.stack(self,false,9)
	side.custom_minimum_size.x = 462
	refresh()

func line(body:String,color:=Color("ded8c4"),px:=18):
	var l = ui.heading(side,body,px,color) if px>=24 else ui.label(side,body,px,color)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size.x = 462

func _process(_dt):
	if is_visible_in_tree():
		refresh()

func refresh():
	var s = app.sim.s
	var w = s.watch
	var b = app.sim.watch.tower(app.sim)
	var signature = [s.seat.enabled,s.seat.used,s.supplies.size(),w.mode,w.won,w.rescued,s.built,s.shards,s.post.index,int(b.get("progress",-1)*100)]
	if signature!=stamp:
		stamp = signature
		for child in side.get_children():
			side.remove_child(child)
			child.queue_free()
		fill(b)
	if w.mode=="active":
		var rules = app.book.watch_rules
		var guard = app.sim.watch.keeper(app.sim)
		duty.text = t("watch.duty",{name=app.book.names[guard.id],state=t(guard.state)})
		stores.text = t("watch.resources",{n=int(s.wood),e=int(s.players[app.actor].e)})
		meter.text = t("watch.fuel",{a=w.rescued,b=w.rescued+w.rafts.size(),s=ceili(w.fuel)})
		logs.disabled = w.fuel>rules.burn*.68 or s.wood<rules.logs
		spark.disabled = w.fuel>rules.burn*.68 or s.players[app.actor].e<rules.spark

func fill(b:Dictionary):
	var sim = app.sim
	var s = sim.s
	var w = s.watch
	var c = sim.watch.chapter(w)
	var rules = sim.watch.rules
	if w.mode=="home":
		var prev = sim.watch.chapters[mini(w.won-1,2)]
		line(t("watch.result",{s=snappedf(w.elapsed,.1),n=int(prev.wood),f=w.sparks}),ui.HONEY)
		line(t("report."+prev.key),ui.CREAM,16)
		line(t("reward."+prev.key),ui.MINT,16)
		if w.cargo==2:
			line(t("cargo.return",{name=app.book.names[w.donor]})+"  "+t("cargo.reply"+str(w.donor)),ui.HONEY,15)
		if w.record>0:
			line(t("watch.record",{s=snappedf(w.record,.1)}),ui.MINT,16)
		side.add_child(HSeparator.new())
	line(t("watch."+c.key),ui.HONEY,27)
	line(t("story."+c.key))
	if w.mode=="active":
		meter = ui.label(side,"",21,ui.HONEY)
		if w.cargo>0:
			line(t("cargo.loaded" if w.cargo==1 else "cargo.served",{name=app.book.names[w.donor]}),ui.HONEY,15)
		line(t("watch.map"),ui.MINT,16)
		ui.button(side,t("watch.back" if w.rafts.is_empty() else "watch.go"),func(): app.plot(sim.watch.next_target(sim.s.watch)),true)
		stores = ui.label(side,"",16,ui.MINT)
		var row = ui.stack(side,true)
		logs = ui.button(row,t("watch.cost",{n=int(rules.logs)}),app.order.bind("watch.logs"),false,225,17)
		spark = ui.button(row,t("watch.strike",{n=int(rules.spark)}),app.order.bind("watch.spark"),false,225,17)
		duty = ui.label(side,"",16,ui.HONEY)
		line(t(("seat.spent" if s.seat.used else "seat.live") if s.seat.enabled else "watch.warn",{n=int(rules.logs)}),ui.MINT,16)
		var actions = ui.stack(side,true)
		ui.button(actions,t("watch.follow"),app.follow_ship,false,225,17)
		ui.button(actions,t("watch.abort"),ui.show_page.bind("watch.confirm"),false,225,17).disabled = app.net.guest
		return
	line(t("watch.reward",{n=int(c.wood)}),ui.HONEY)
	if w.won<3:
		line(t("reward."+c.key),ui.MINT,16)
	if not sim.watch.available(sim):
		if s.built==0:
			line(t("watch.unlock"),ui.HONEY)
		else:
			line(t("watch.required",{a=s.built,b=int(c.built),c=s.shards,d=int(c.shards),e=s.post.index,f=int(c.post)}),ui.HONEY,16)
	if not b:
		if s.built>0:
			line(t("watch:beacon.tip"),ui.MINT,16)
			ui.button(side,t("watch.build",{n=int(sim.effective(app.book.actions[sim.watch.TOWER]).cost)}),app.equip.bind(sim.watch.TOWER),true)
	elif b.progress<1.:
		line(t("watch.raise",{n=int(b.progress*100)}),ui.HONEY)
	elif sim.watch.available(sim):
		ui.button(side,t("watch.start" if w.won<3 else "watch.again"),app.order.bind("watch.start"),true)
		if not s.supplies.is_empty():
			var load_button = ui.button(side,t("cargo.run",{n=s.supplies.size(),name=app.book.names[s.supplies[0]]}),app.order.bind("watch.provision"),false,0,16)
			load_button.tooltip_text = t("cargo.tip")
	if sim.watch.HAVEN in s.players[app.actor].known:
		ui.button(side,t(sim.watch.HAVEN),app.equip.bind(sim.watch.HAVEN))

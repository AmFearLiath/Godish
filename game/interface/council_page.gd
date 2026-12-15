extends HBoxContainer

var ui
var app
var rules
var signature := ""
var feast := "festival"
var branch := 0
var rank := 0
var age := 0.

func setup(hud):
	ui = hud
	app = ui.app
	rules = app.book.council
	alignment = ALIGNMENT_CENTER
	add_theme_constant_override("separation",26)
	refresh()

func t(id:String,args:={})->String:
	return ui.t(id,args)

func _process(dt):
	if not is_visible_in_tree() or not app.net.peer:
		return
	age += dt
	if age>=.25:
		age = 0.
		refresh()

func refresh(force:=false):
	var s = app.sim.s
	var state := str([s.council,s.watch.mode,s.watch.won,s.built,s.shards,s.post.index,int(s.time) if s.council.until>s.time else 0])
	if not force and state==signature:
		return
	signature = state
	for node in get_children():
		remove_child(node)
		node.queue_free()
	requests(s)
	paths(s)

func text_line(parent,word:String,width:int,px:=16):
	var l = ui.paragraph(parent,word,width,px,ui.MINT)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

func requests(s):
	var c = s.council
	var col = ui.stack(ui.panel(self,19,"inset"),false,6 if c.owned.size()==9 else 10)
	col.custom_minimum_size.x = 371
	if c.owned.size()!=9:
		ui.icon(col,"seal",65)
	var title = ui.stack(col,true,6)
	ui.heading(title,t("c.round",{n=c.round+1,m=c.marks}),23,ui.HONEY)
	var guide = ui.tile(title,"pin",t("bar.goal"),toggle_pin.bind("guide"),91,36,17,14)
	guide.set_active(ui.pinned("guide"))
	guide.tooltip_text = t("bar.unpin" if ui.pinned("guide") else "bar.pin")
	text_line(col,t("c.two"),368,16)
	ui.rule(col)
	var tasks = rules.requests(c)
	for key in tasks:
		var n = rules.count(c,key)
		var total := int(tasks[key])
		var line = ui.stack(col,true,8)
		if n==total:
			ui.icon(line,"check",22,ui.HONEY)
		else:
			var pin = ui.tile(line,"pin","",toggle_pin.bind(key),38,38,21)
			pin.set_active(ui.pinned(key))
			pin.tooltip_text = t("bar.unpin" if ui.pinned(key) else "bar.pin")
		var caption = ui.paragraph(line,t("c.firstgift" if key=="gift" and total==1 else "task."+key),268,16,ui.PALE if n==total else ui.CREAM)
		caption.custom_minimum_size.y = 47
		if key=="stock" and n<total:
			caption.mouse_filter = MOUSE_FILTER_STOP
			caption.mouse_default_cursor_shape = CURSOR_POINTING_HAND
			caption.add_theme_color_override("font_color",ui.HONEY)
			caption.tooltip_text = t("wood.find")
			caption.gui_input.connect(func(e):
				if e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_LEFT:
					app.show_timber())
		ui.label(line,str(n)+" / "+str(total),16,ui.HONEY)
	ui.rule(col)
	var done = rules.completed(c)
	var next = ui.button(col,t("c.skip" if done==2 else "c.next"),order.bind("next"),done>=2)
	next.disabled = app.net.guest or done<2
	if c.owned.size()==9:
		var remaining := ceili(c.until-s.time)
		if remaining>0:
			ui.label(col,t("c.duration",{name=t("c."+c.festival),n=remaining}),17,ui.HONEY)
		else:
			var row = ui.stack(col,true,6)
			for k in ["harvest","festival","tide"]:
				var pick = ui.button(row,t("c."+k),choose_feast.bind(k),feast==k,116,15)
				pick.tooltip_text = t("c.festtip" if k=="festival" else "c."+k+".tip")
			var festival = ui.button(col,t("c.plan",{name=t("c."+feast)}),order.bind(feast),true)
			festival.disabled = app.net.guest or c.marks<3
		var selected = c.festival if remaining>0 else feast
		text_line(col,t("c.festtip" if selected=="festival" else "c."+selected+".tip"),367,15)
	elif app.net.guest:
		text_line(col,t("c.guest"),368)

func paths(s):
	var c = s.council
	var col = ui.stack(self,false,8)
	col.custom_minimum_size.x = 540
	var grid := GridContainer.new()
	grid.columns = 3
	grid.add_theme_constant_override("h_separation",8)
	grid.add_theme_constant_override("v_separation",6)
	col.add_child(grid)
	for p in rules.data.paths:
		ui.caps(grid,t("c."+p.key),14)
	for j in 3:
		for i in 3:
			var p = rules.data.paths[i]
			var l = p.levels[j]
			var learned:bool = l.id in c.owned
			var running:bool = c.active.get(p.key)==l.id
			var entry = ui.tile(grid,l.icon,t("c."+l.id),select.bind(i,j),175,71,34,16,true)
			entry.set_active(i==branch and j==rank)
			entry.set_locked(not learned and not rules.reason(s,i,j).is_empty())
			if running:
				var token = ui.icon(entry,"check",20,ui.HONEY)
				token.position = Vector2(143,9)
	ui.rule(col)
	var choice = rules.data.paths[branch].levels[rank]
	var reason = rules.reason(s,branch,rank)
	var name_row = ui.stack(col,true,10)
	ui.heading(name_row,t("c."+choice.id),24)
	if choice.id not in c.owned:
		ui.label(name_row,t("c.cost",{n=int(choice.cost)}),17,ui.HONEY)
		if choice.need>0:
			ui.label(name_row,t(rules.GATES[choice.gate])+" "+str(rules.value(s,choice.gate))+"/"+str(int(choice.need)),16)
	text_line(col,t("c."+choice.id+".tip"),536,17)
	var caption = t(reason) if reason!="" else (t("c.choose") if choice.id in c.owned else t("c.learn",{n=int(choice.cost)}))
	var activate = ui.button(col,caption,order.bind(choice.id),reason=="")
	activate.disabled = app.net.guest or reason!=""
	text_line(col,t("c.switch"),536,15)

func toggle_pin(key:String):
	ui.pin(key)
	refresh(true)

func choose_feast(key:String):
	feast = key
	refresh(true)

func select(i:int,j:int):
	branch = i
	rank = j
	refresh(true)

func order(key:String):
	var err = app.sim.act(app.actor,"council."+key,Vector2.ZERO)
	if err!="":
		ui.flash(t(err))
	refresh()

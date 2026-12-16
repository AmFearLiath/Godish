extends Control

# The panel is an input surface, including its seams. Only its own buttons
# participate in focus. Adjacent water and land remain available to the camera.
var hud
var ui
var book
var base:PanelContainer
var tray:PanelContainer
var roots := {}
var pins := {}
var entries := {}
var current := ""
var page := 0
var signature := []
var motion:Tween
var capacity := 7
var root_page := 0
var root_limit := 5
var hovered := false
var pointer := Vector2.ZERO
var leave_time := 0.

func setup(owner_hud):
	hud = owner_hud
	ui = hud.ui
	book = ui.book
	mouse_filter = MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	capacity = clampi(int((size.x-310)/135.),2,8)
	build_base()

func button(row,id:String,word:String,call:Callable,width:int,height:int,extent:int,px:int,vertical:=true,tip:=""):
	var b = ui.tile(row,id,word,call,width,height,extent,px,vertical)
	b.focus_mode = FOCUS_NONE
	b.mouse_entered.connect(hud.enter.bind(tip if tip!="" else id))
	b.mouse_exited.connect(hud.enter.bind(""))
	if vertical:
		b.caption.clip_text = true
		b.caption.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		b.caption.custom_minimum_size.x = width-6
		b.strip.offset_left = 3
		b.strip.offset_right = -3
	return b

func mount(frame:PanelContainer,y:float):
	frame.mouse_filter = MOUSE_FILTER_STOP
	frame.mouse_force_pass_scroll_events = false
	frame.reset_size()
	frame.position = Vector2(roundf((size.x-frame.size.x)*.5),y-frame.size.y)

func build_base():
	if base:
		base.hide()
		base.queue_free()
		roots.clear()
		pins.clear()
	base = ui.panel(self,6)
	var row = ui.stack(base,true,4)
	var groups = book.children("")
	var swap = button(row,"core:hand" if ui.quick else "book",ui.t("bar.categories" if ui.quick else "bar.keys")+"   "+OS.get_keycode_string(ui.app.switch_key),switch_bar,123,45,20,13,false,"bar.switch")
	swap.set_active(ui.quick)
	ui.icon(row,"rule",15)
	if ui.quick:
		for i in (5 if ui.prefs.compact else 10):
			var id = ui.prefs.slots[i]
			pins[id] = button(row,id,str((i+1)%10),ui.activate_slot.bind(i),48,51,28,13)
	else:
		root_limit = maxi(5,int((size.x-355)/110.))
		var overflow:bool = groups.size()>root_limit
		if overflow:
			button(row,"back","",turn_roots.bind(-1),34,54,18,14,false,"bar.prev")
		for id in groups.slice(root_page*root_limit,(root_page+1)*root_limit):
			roots[id] = button(row,id,ui.t(id),activate_root.bind(id),98,51,28,14)
			roots[id].mouse_entered.connect(hover_group.bind(id))
		if overflow:
			button(row,"next","",turn_roots.bind(1),34,54,18,14,false,"bar.next")
	mount(base,size.y-11)

func switch_bar():
	close()
	ui.quick = not ui.quick
	hud.enter("")
	build_base()
	refresh()
	ui.appear(base,4)

func turn_roots(step:int):
	close()
	root_page = wrapi(root_page+step,0,ceili(float(book.children("").size())/root_limit))
	build_base()
	refresh()

func activate_root(id:String):
	if id=="core:build":
		ui.build_catalogue()
	elif id=="core:terrain":
		ui.use("core:up")
	elif current!=id:
		open(id)

func point_motion(pos:Vector2):
	pointer = pos
	if not is_visible_in_tree() or not blocks(pos):
		return
	for set in [roots,entries]:
		for id in set:
			if book.groups.has(id) and set[id].get_global_rect().has_point(pos):
				hover_group(id)
				return

func hover_group(id:String):
	if ui.page!="game" or ui.app.painting or ui.app.turning or ui.app.held>=0 or ui.app.stage.wilderness.held>=0 or ui.app.sim.settlers.held>=0:
		return
	if id in ["core:terrain","core:build"]:
		close()
		return
	if current!=id:
		open(id)
	hovered = true
	leave_time = 0.

func _process(dt):
	if hovered and current!="" and is_visible_in_tree():
		if blocks(pointer):
			leave_time = 0.
		else:
			leave_time += dt
			if leave_time>.26:
				close()

func open(id:String):
	hovered = false
	current = id
	if hud.works:
		hud.works.refresh()
	page = 0
	signature.clear()
	refresh()

func back()->bool:
	if current=="":
		return false
	if book.groups[current].has("parent"):
		open(book.groups[current].parent)
	else:
		close()
	return true

func close():
	if current=="":
		return
	current = ""
	hovered = false
	if hud.works:
		hud.works.refresh()
	hud.enter("")
	hud.active.show()
	entries.clear()
	signature.clear()
	if motion:
		motion.kill()
	var old = tray
	tray = null
	if ui.prefs.motion:
		motion = old.create_tween().set_parallel()
		motion.tween_property(old,"modulate:a",0.,.1)
		motion.tween_property(old,"position:y",old.position.y+7,.1)
		motion.chain().tween_callback(old.queue_free)
		# A fading button must not be able to issue a second command.
		for child in old.find_children("*","Button",true,false):
			child.mouse_filter = MOUSE_FILTER_IGNORE
	else:
		old.hide()
		old.queue_free()
	motion = null
	refresh()

func flip(step:int):
	page += step
	signature.clear()
	refresh()

func included(id:String,known:Array)->bool:
	if book.groups.has(id):
		for child in book.children(id):
			if included(child,known):
				return true
		return false
	var a = book.actions[id]
	return (id in known or a.get("preview",false)) and (a.get("context")!="ship" or ui.app.sim.s.watch.mode!="idle")

func rebuild(ids:Array):
	hud.enter("")
	hud.active.hide()
	if tray:
		if motion:
			motion.kill()
		tray.hide()
		tray.queue_free()
	entries.clear()
	tray = ui.panel(self,10,"oak")
	var row = ui.stack(tray,true,5)
	if book.groups[current].has("parent"):
		button(row,"back",ui.t(current),back,141,63,20,15,false,"bar.back")
	var pages := maxi(1,ceili(float(ids.size())/capacity))
	page = wrapi(page,0,pages)
	if pages>1:
		button(row,"back","",flip.bind(-1),37,63,19,14,false,"bar.prev")
		ui.label(row,"%d/%d"%[page+1,pages],14,ui.HONEY)
	var visible_ids = ids.slice(page*capacity,(page+1)*capacity)
	for id in visible_ids:
		var branch:bool = book.groups.has(id)
		var call:Callable = open.bind(id) if branch else ui.use.bind(id)
		var b = button(row,id,ui.t(id),call,130,68,39,16)
		entries[id] = b
		if branch:
			b.mouse_entered.connect(hover_group.bind(id))
			var arrow = ui.icon(b,"next",16)
			arrow.position = Vector2(106,14)
		elif id in ui.prefs.slots:
			var key = ui.label(b,str((ui.prefs.slots.find(id)+1)%10),14,ui.HONEY)
			key.position = Vector2(111,6)
	if pages>1:
		button(row,"next","",flip.bind(1),37,63,19,14,false,"bar.next")
	if ids.is_empty():
		button(row,"book",ui.t("bar.empty"),ui.show_page.bind("powers"),335,62,28,16,false,"ui.powers")
	mount(tray,base.position.y-4)
	if ui.prefs.motion:
		var end := tray.position.y
		tray.position.y += 8
		tray.modulate.a = .1
		motion = tray.create_tween().set_parallel().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		motion.tween_property(tray,"modulate:a",1.,.14)
		motion.tween_property(tray,"position:y",end,.16)

func refresh():
	var app = ui.app
	var known = app.sim.s.players[app.actor].known
	if current!="":
		var ids = book.children(current).filter(func(id):return included(id,known))
		if signature!=[current,page,ids]:
			rebuild(ids)
			signature = [current,page,ids]
	var fresh := {}
	for id in ui.discoveries.keys():
		if Time.get_ticks_msec()>=ui.discoveries[id]:
			ui.discoveries.erase(id)
		else:
			fresh[id] = true
			for ancestor in book.ancestors(id):
				fresh[ancestor] = true
	var equipped = book.ancestors(app.tool)
	var opened = book.ancestors(current)
	for collection in [roots,pins,entries]:
		for id in collection:
			var b = collection[id]
			var group:bool = book.groups.has(id)
			var active:bool = id in (opened if current!="" else equipped) if group else id==app.tool
			if b.highlighted!=active:
				b.set_active(active)
			if not group:
				b.set_locked(ui.unavailable(id)!="")
			b.mark(fresh.has(id) and (group or entries.get(id)==b),group and id in equipped)

func blocks(at:Vector2)->bool:
	if not is_visible_in_tree():
		return false
	return base.get_global_rect().grow(3).has_point(at) or (tray and tray.get_global_rect().grow(4).has_point(at))

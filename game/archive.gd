extends RefCounted

const Sim = preload("res://sim.gd")
const Village = preload("res://village.gd")
const Watch = preload("res://watch.gd")
const Toll = preload("res://toll.gd")
const LIMIT = 4000000

static func snapshot(sim)->Dictionary:
	return {paint=sim.ground.mask.get_data(),state=sim.s.duplicate(true),heights=sim.land.heights.duplicate(),rng=sim.rng.state}

static func valid(data,book)->bool:
	if not data is Dictionary or not data.get("state") is Dictionary or not data.get("heights") is PackedFloat32Array or not data.get("rng") is int:
		return false
	if not preload("res://ground.gd").valid(data.get("paint")):
		return false
	var s = data.state
	if s.get("schema")!=13 or s.get("gen")!=1 or s.get("packages")!=book.versions or data.heights.size()!=(Sim.Land.N+1)**2:
		return false
	if not s.get("seed") is int or not s.get("uid") is String or s.get("owner")!="host" or not s.get("test") is bool:
		return false
	for key in ["hour","time","wood","serial","sequence","shards","built","steps"]:
		if not book.number(s.get(key),0,1e10):
			return false
	if not s.get("players") is Dictionary or not s.players.has("host"):
		return false
	var post = s.get("post")
	if not post is Dictionary or post.get("mode") not in ["asleep","hungry","bridge","travel","delivered"]:
		return false
	if not post.get("index") is int or post.index<0 or post.index>3 or not post.get("route") is PackedVector2Array or not post.get("p") is Vector2 or not post.p.is_finite():
		return false
	if not book.number(post.get("angle"),-7,7) or not book.number(post.get("rest"),-1,10) or (post.get("donor")!="" and not s.players.has(post.get("donor"))):
		return false
	for h in data.heights:
		if not is_finite(h) or absf(h)>20:
			return false
	for key in ["folk","items","houses","events"]:
		if not s.get(key) is Array or s[key].size()>256:
			return false
	if s.folk.size()<3 or s.folk.size()>book.names.size() or s.items.size()>book.tuning.max_objects or not s.get("players") is Dictionary or not s.players.has("host"):
		return false
	for actor in s.players:
		var u = s.players[actor]
		if actor not in ["host","guest"] or not u is Dictionary or not u.get("known") is Array or u.get("title") not in ["kind","dread","neutral","both"] or "core:hand" not in u.known:
			return false
		for k in ["r","f","b","e"]:
			# Legacy builds accumulated six individually rounded fractions.
			# review() recomputes these derived scores from the individual bonds.
			if not book.number(u.get(k),0,100. if k=="e" else 100.+1e-10):
				return false
		for id in u.known:
			if not book.actions.has(id):
				return false
	if not preload("res://wild.gd").valid(s,book):
		return false
	if not preload("res://orchard.gd").new().valid(s,book):
		return false
	for e in s.events:
		if not e is Dictionary or not e.get("kind") is String or not s.players.has(e.get("actor")) or not e.get("id") is int or not e.get("p") is Vector2 or not e.has("detail") or not book.number(e.get("time"),0,s.time):
			return false
	var ids := {}
	for x in s.folk+s.items+s.houses:
		if not x is Dictionary or not x.get("id") is int or not x.get("p") is Vector2 or not x.p.is_finite() or x.p.length()>45:
			return false
	for i in s.folk.size():
		var m = s.folk[i]
		if m.id!=i or not m.get("links") is Dictionary or not m.get("path") is PackedVector2Array or not m.get("state") is String or not m.get("carry") is bool:
			return false
		for k in ["wait","energy","hunger","prayer","target","angle","stuck"]:
			if not book.number(m.get(k),-100,1e10):
				return false
		for actor in s.players:
			var l = m.links.get(actor)
			if not l is Dictionary or not l.get("memory") is String:
				return false
			for k in ["r","f","b","last"]:
				if not book.number(l.get(k),-100,1e10):
					return false
	for x in s.items+s.houses:
		if ids.has(x.id) or x.id<1 or x.id>s.serial:
			return false
		ids[x.id] = true
	for x in s.items:
		if x.get("kind") not in ["wood","fruit","relic","plum"] or (x.get("gift")!="" and not s.players.has(x.get("gift"))) or not book.number(x.get("born"),0,1e10):
			return false
	for b in s.houses:
		if not b.get("turn",0) is int or b.get("turn",0)<0 or b.get("turn",0)>15:
			return false
		if not book.actions.has(b.get("plan")) or book.actions[b.plan].type!="build" or not s.players.has(b.get("actor")) or not book.number(b.get("progress"),0,1) or not book.number(b.get("clock"),0,100):
			return false
	return preload("res://settlers.gd").new().valid(s,book) and preload("res://coast.gd").new().valid(s) and Village.new().valid(s,book) and preload("res://seventh.gd").new().valid(s,book) and preload("res://roads.gd").new().valid(s,book) and preload("res://craft.gd").new().valid(s,book) and watch_valid(s,book) and book.council.valid(s,book) and Toll.valid(s,book) and preload("res://brack.gd").valid(s,book) and Sim.Monument.valid(s,book)

static func watch_valid(s,book)->bool:
	var w = s.get("watch")
	if not w is Dictionary or w.get("mode") not in ["idle","active","home"] or not w.get("blocked") is bool:
		return false
	if not w.get("course") is PackedVector2Array or w.course.size()>15125 or not w.get("rafts") is PackedVector2Array or w.rafts.size()>3:
		return false
	for key in ["won","logs","sparks","rescued"]:
		if not w.get(key) is int or w[key]<0 or w[key]>10000000:
			return false
	for key in ["record","elapsed","fuel","wind"]:
		if not book.number(w.get(key),0,1e10):
			return false
	if not s.get("supplies") is PackedInt32Array or not w.get("cargo") is int or w.cargo not in [0,1,2] or not w.get("donor") is int:
		return false
	if s.supplies.size()+int(w.cargo==1)>3 or (w.cargo==0 and w.donor!=-1) or (w.cargo!=0 and not s.orchard.has(w.donor)):
		return false
	for id in s.supplies:
		if not s.orchard.has(id):
			return false
	if (w.cargo==1 and (w.mode!="active" or w.rescued!=0)) or (w.cargo==2 and (w.mode=="idle" or w.rescued==0)):
		return false
	if not book.number(w.get("velocity"),0,125):
		return false
	if not book.number(w.get("angle"),-7,7) or w.wind>1 or not w.get("captain") is String:
		return false
	for p in [w.get("ship"),w.get("port")]+Array(w.course)+Array(w.rafts):
		if not p is Vector2 or not p.is_finite() or maxf(absf(p.x),absf(p.y))>35:
			return false
	var towers = s.houses.filter(func(b):return b.plan==Watch.TOWER)
	if towers.size()>1 or (w.mode!="active" and (w.course.size() or w.rafts.size())):
		return false
	if not w.get("manifest") is PackedInt32Array or w.manifest.size()>3:
		return false
	if w.mode=="idle":
		return w.won==0 or not book.voyages.is_empty()
	if book.voyages.is_empty() or not s.players.has(w.captain) or towers.size()!=1 or towers[0].progress<1 or w.fuel>book.watch_rules.burn*1.5:
		return false
	var manifest = w.manifest.duplicate()
	manifest.sort()
	if w.rescued>3 or manifest!=PackedInt32Array(range(w.rescued+w.rafts.size())):
		return false
	if w.mode=="home":
		return w.won>0 and w.ship==w.port
	return w.rescued+w.rafts.size()==book.voyages[mini(w.won,book.voyages.size()-1)].rafts

static func restore(data,book):
	var legacy:bool = data is Dictionary and data.get("state") is Dictionary and data.state.get("schema")==1
	if legacy:
		var old = book.versions.duplicate()
		old.erase("watch")
		if data.state.has("watch") or data.state.get("packages")!=old:
			return null
		data = data.duplicate(true)
		data.state.schema = 2
		data.state.watch = Watch.initial()
		data.state.packages = book.versions.duplicate()
	if data is Dictionary and data.get("state") is Dictionary and data.state.get("schema")==2:
		if data.state.has("council"):
			return null
		data = data.duplicate(true)
		data.state.schema = 3
		data.state.council = book.council.initial()
	if data is Dictionary and data.get("state") is Dictionary and data.state.get("schema")==3:
		if data.state.has("orchard") or not data.state.get("players") is Dictionary:
			return null
		data = data.duplicate(true)
		data.state.schema = 4
		data.state.orchard = {}
		for u in data.state.players.values():
			if not u is Dictionary:
				return null
			u.patron = -1
	if data is Dictionary and data.get("state") is Dictionary and data.state.get("schema")==4:
		if not data.state.get("watch") is Dictionary:
			return null
		data = data.duplicate(true)
		data.state.schema = 5
		data.state.roads = []
		data.state.supplies = PackedInt32Array()
		data.state.watch.donor = -1
		data.state.watch.cargo = 0
		data.state.watch.velocity = 0.
	if data is Dictionary and data.get("state") is Dictionary and data.state.get("schema")==5:
		data = data.duplicate(true)
		data.state.schema = 6
		data.state.life = Village.initial(data.state.folk.size() if data.state.get("folk") is Array else book.founders)
	if data is Dictionary and data.get("state") is Dictionary and data.state.get("schema")==6:
		if not data.get("heights") is PackedFloat32Array:
			return null
		data = data.duplicate(true)
		# Embed the old square at identical world coordinates. Never resample a player's terrain.
		if data.heights.size()==97*97:
			var field := PackedFloat32Array()
			field.resize((Sim.Land.N+1)**2)
			field.fill(-5.)
			var pad := (Sim.Land.N-96)/2
			for y in 97:
				for x in 97:
					field[(y+pad)*(Sim.Land.N+1)+x+pad] = data.heights[y*97+x]
			data.heights = field
		data.state.coast = preload("res://coast.gd").initial()
		data.state.schema = 7
	if data is Dictionary and data.get("state") is Dictionary and data.state.get("schema")==7:
		data = data.duplicate(true)
		data.state.schema = 8
		data.state.seat = preload("res://seventh.gd").initial()
	if data is Dictionary and data.get("state") is Dictionary and data.state.get("schema")==8:
		data = data.duplicate(true)
		data.state.schema = 9
		data.state.freight = preload("res://craft.gd").initial()
	if data is Dictionary and data.get("state") is Dictionary and data.state.get("schema")==9:
		data = data.duplicate(true)
		data.state.schema = 10
		data.state.wild = preload("res://wild.gd").initial()
	if data is Dictionary and data.get("state") is Dictionary and data.state.get("schema")==10:
		data = data.duplicate(true)
		data.state.schema = 11
		data.paint = preload("res://ground.gd").new().mask.get_data()
		data.state.town = preload("res://settlers.gd").initial()
	if data is Dictionary and data.get("state") is Dictionary and data.state.get("schema")==11:
		data = data.duplicate(true)
		var state = data.state
		if not state.get("folk") is Array or state.folk.size()>book.names.size() or not state.get("seed") is int:
			return null
		state.schema = 12
		state.toll = Toll.initial()
		for i in state.folk.size():
			if not state.folk[i] is Dictionary:
				return null
			state.folk[i].nature = Toll.profile(state.seed,i)
		if state.get("built") is int and state.built>0:
			state.toll.witness = 0
			state.toll.deed = "legacy"
		if state.get("freight") is Dictionary and state.freight.get("phase")=="full":
			state.toll.stocked = true
	if data is Dictionary and data.get("state") is Dictionary and data.state.get("schema")==12:
		data = data.duplicate(true)
		data.state.schema = 13
		data.state.monument = {}
		data.state.brack = preload("res://brack.gd").initial()
	if not valid(data,book):
		return null
	var sim = Sim.new()
	sim.new_world(book,data.state.seed)
	sim.s = data.state
	sim.ground.load_mask(data.paint)
	sim.land.heights = data.heights
	sim.land.refresh()
	sim.obstacles()
	sim.roads.rebuild(sim)
	sim.watch.redirect(sim,true)
	sim.rng.state = data.rng
	for actor in sim.s.players:
		sim.belief.review(actor,false)
	return sim

# Prefer only a verified, newer checkpoint of the same island. Never mutate
# either candidate while showing the menu or loading a previous backup.
static func resume_path(path:String,book)->String:
	var chosen := path
	var world
	for ext in [".tmp",".pending"]:
		var candidate:String = path+ext
		if not FileAccess.file_exists(candidate):
			continue
		if FileAccess.file_exists(path) and FileAccess.get_modified_time(candidate)<FileAccess.get_modified_time(path):
			continue
		var copy = read(candidate,book)
		if not copy or copy.s.test:
			continue
		if not world:
			world = read(path,book)
		if world and (copy.s.uid!=world.s.uid or copy.s.time<=world.s.time):
			continue
		chosen = candidate
		world = copy
	return chosen

static func write(sim,path:String)->bool:
	var data := snapshot(sim)
	if not valid(data,sim.book):
		push_error("GODISH: save validation failed, previous files preserved")
		return false
	var raw := var_to_bytes(data)
	if raw.size()>LIMIT:
		return false
	var f := FileAccess.open(path+".pending",FileAccess.WRITE)
	if not f:
		return false
	f.store_buffer(raw)
	f.flush()
	var complete := f.get_error()==OK and f.get_length()==raw.size()
	f.close()
	if not complete:
		return false
	if not read(path+".pending",sim.book):
		return false
	var dir := DirAccess.open(path.get_base_dir())
	if read(path,sim.book) and dir.copy(path,path+".bak")!=OK:
		return false
	return dir.rename(path+".pending",path)==OK

static func read(path:String,book):
	if not FileAccess.file_exists(path):
		return null
	var f := FileAccess.open(path,FileAccess.READ)
	if not f or f.get_length()>LIMIT or f.get_length()<40:
		return null
	return restore(bytes_to_var(f.get_buffer(f.get_length())),book)

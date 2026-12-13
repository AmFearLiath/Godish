extends RefCounted

const Sim = preload("res://sim.gd")
const LIMIT = 4000000

static func snapshot(sim)->Dictionary:
	return {state=sim.s.duplicate(true),heights=sim.land.heights.duplicate(),rng=sim.rng.state}

static func valid(data,book)->bool:
	if not data is Dictionary or not data.get("state") is Dictionary or not data.get("heights") is PackedFloat32Array or not data.get("rng") is int:
		return false
	var s = data.state
	if s.get("schema")!=1 or s.get("gen")!=1 or s.get("packages")!=book.versions or data.heights.size()!=97*97:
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
	if s.folk.size()!=book.names.size() or s.items.size()>book.tuning.max_objects or not s.get("players") is Dictionary or not s.players.has("host"):
		return false
	for actor in s.players:
		var u = s.players[actor]
		if actor not in ["host","guest"] or not u is Dictionary or not u.get("known") is Array or u.get("title") not in ["kind","dread","neutral","both"] or "core:hand" not in u.known:
			return false
		for k in ["r","f","b","e"]:
			if not book.number(u.get(k),0,100):
				return false
		for id in u.known:
			if not book.actions.has(id):
				return false
	for e in s.events:
		if not e is Dictionary or not e.get("kind") is String or not s.players.has(e.get("actor")) or not e.get("id") is int or not e.get("p") is Vector2 or not e.has("detail") or not book.number(e.get("time"),0,s.time):
			return false
	var ids := {}
	for x in s.folk+s.items+s.houses:
		if not x is Dictionary or not x.get("id") is int or not x.get("p") is Vector2 or not x.p.is_finite() or x.p.length()>33:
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
		if not book.actions.has(b.get("plan")) or book.actions[b.plan].type!="build" or not s.players.has(b.get("actor")) or not book.number(b.get("progress"),0,1) or not book.number(b.get("clock"),0,100):
			return false
	return true

static func restore(data,book):
	if not valid(data,book):
		return null
	var sim = Sim.new()
	sim.new_world(book,data.state.seed)
	sim.s = data.state
	sim.land.heights = data.heights
	sim.land.refresh()
	sim.obstacles()
	sim.rng.state = data.rng
	return sim

static func write(sim,path:String)->bool:
	var raw := var_to_bytes(snapshot(sim))
	var f := FileAccess.open(path+".tmp",FileAccess.WRITE)
	if not f:
		return false
	f.store_buffer(raw)
	f.flush()
	f.close()
	if not read(path+".tmp",sim.book):
		return false
	var dir := DirAccess.open(path.get_base_dir())
	if read(path,sim.book) and dir.copy(path,path+".bak")!=OK:
		return false
	return dir.rename(path+".tmp",path)==OK

static func read(path:String,book):
	if not FileAccess.file_exists(path):
		return null
	var f := FileAccess.open(path,FileAccess.READ)
	if not f or f.get_length()>LIMIT or f.get_length()<40:
		return null
	return restore(bytes_to_var(f.get_buffer(f.get_length())),book)

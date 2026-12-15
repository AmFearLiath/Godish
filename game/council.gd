extends RefCounted

# One island, one shared ledger. Every mark is backed by a finished request.
const TASKS = ["gift","witness","found","stock","done","construction","ritual","returning","quiet","dry"]
const LEVELS = [["guild","hearth","table"],["prayer","circle","echo"],["oil","pilot","mercy"]]
const GATES = {"built":"built","shards":"ui.shard","post":"ui.letter","voyages":"voyages"}
var data:Dictionary

func load_data(book)->bool:
	var source = JSON.parse_string(FileAccess.get_file_as_string("res://data/council.json"))
	if not source is Dictionary or source.get("schema")!=1 or not source.get("paths") is Array or source.paths.size()!=3:
		return false
	for i in 3:
		var path = source.paths[i]
		if not path is Dictionary or path.get("key")!=["village","divine","sea"][i] or not path.get("levels") is Array or path.levels.size()!=3:
			return false
		for j in 3:
			var l = path.levels[j]
			if not l is Dictionary or l.get("id")!=LEVELS[i][j] or not l.get("icon") is String or not l.get("gate") in GATES:
				return false
			if not book.number(l.get("cost"),1,9) or l.cost!=int(l.cost) or not book.number(l.get("need"),0,3):
				return false
			if not book.translated("c."+l.id) or not book.translated("c."+l.id+".tip"):
				return false
	for key in ["intro","rounds"]:
		if not source.get(key) is Array or source[key].is_empty():
			return false
		for tasks in source[key]:
			if not tasks is Dictionary or tasks.size()!=3:
				return false
			for k in tasks:
				if k not in TASKS or not book.number(tasks[k],1,6) or tasks[k]!=int(tasks[k]) or not book.translated("task."+k):
					return false
	data = source
	return true

func initial()->Dictionary:
	return {round=0,marks=0,banked=0,progress={},owned=[],active={},echo={host=0,guest=0},festivals=0,festival="",until=0.}

func requests(c)->Dictionary:
	if c.round<data.intro.size():
		return data.intro[c.round]
	return data.rounds[(c.round-data.intro.size())%data.rounds.size()]

func count(c,key:String)->int:
	return c.progress.get(key,[]).size()

func completed(c)->int:
	var n := 0
	var tasks := requests(c)
	for k in tasks:
		if count(c,k)==int(tasks[k]):
			n += 1
	return n

func record(sim,key:String,proof):
	var c = sim.s.council
	var tasks := requests(c)
	if not tasks.has(key) or count(c,key)>=tasks[key]:
		return
	var history:Array = c.progress.get(key,[])
	if proof in history:
		return
	if key=="ritual":
		for p in history:
			if p.distance_to(proof)<5.:
				return
	history.append(proof)
	c.progress[key] = history
	if history.size()==int(tasks[key]):
		c.marks += 1
		sim.event("c.seal",Vector2.ZERO,"host",key)

func observe(sim,e:Dictionary):
	match e.kind:
		"gift":
			record(sim,"gift",e.detail)
			record(sim,"witness",e.detail)
		"watch.calm","poke","panic","watch.shock":
			record(sim,"witness",e.detail)
		"stock": record(sim,"stock",e.id)
		"done":
			record(sim,"done",e.id)
			record(sim,"construction",e.detail)
		"found": record(sim,"found",e.id)
		"action":
			if sim.book.actions[e.detail].type=="spell":
				record(sim,"ritual",e.p)
		"watch.arrive":
			record(sim,"returning",e.id)
			if not sim.s.watch.sparks:
				record(sim,"quiet",e.id)
			if not sim.s.watch.logs:
				record(sim,"dry",e.id)

func value(s,gate:String)->int:
	match gate:
		"post": return s.post.index
		"voyages": return s.watch.won
		"shards": return s.shards
		_: return s.built

func reason(s,i:int,j:int)->String:
	var c = s.council
	var path = data.paths[i]
	var level = path.levels[j]
	if c.active.get(path.key)==level.id:
		return "c.active"
	if i==2 and s.watch.mode=="active":
		return "c.docked"
	if level.id in c.owned:
		return ""
	if j>0 and path.levels[j-1].id not in c.owned:
		return "c.previous"
	if value(s,level.gate)<level.need:
		return "c.need"
	return "c.insufficient" if c.marks<level.cost else ""

func order(sim,actor:String,id:String)->String:
	if actor!="host":
		return "denied"
	var s = sim.s
	var c = s.council
	if id=="council.next":
		var n := completed(c)
		if n<2:
			return "c.two"
		c.banked += n
		c.round += 1
		c.progress.clear()
		if s.shards>0:
			record(sim,"found",s.sequence)
		sim.event("c.next",Vector2.ZERO)
		return ""
	if id in ["council.festival","council.harvest","council.tide"]:
		if c.owned.size()!=9 or c.marks<3 or s.time<c.until:
			return "locked"
		c.festivals += 1
		c.festival = id.get_slice(".",1)
		c.marks -= 3
		c.until = s.time+sim.cfg.day
		for m in s.folk:
			if c.festival=="festival":
				m.energy = minf(100,m.energy+30.)
				m.hunger = maxf(0,m.hunger-25.)
			elif c.festival=="harvest":
				m.hunger = maxf(0,m.hunger-35.)
			sim.react(m,"joy",2.)
		sim.event("c.festival",Vector2.ZERO,actor,c.festival)
		return ""
	for i in 3:
		var path = data.paths[i]
		for j in 3:
			var l = path.levels[j]
			if id!="council."+l.id:
				continue
			var err := reason(s,i,j)
			if err!="":
				return err
			if l.id not in c.owned:
				c.marks -= int(l.cost)
				c.owned.append(l.id)
			c.active[path.key] = l.id
			for who in s.players:
				sim.belief.review(who)
			sim.event("c.adopt",Vector2.ZERO,actor,l.id)
			return ""
	return "invalid"

func valid(s,book)->bool:
	var c = s.get("council")
	if not c is Dictionary or not c.get("progress") is Dictionary or not c.get("owned") is Array or not c.get("active") is Dictionary or not c.get("echo") is Dictionary:
		return false
	for k in ["round","banked","marks","festivals"]:
		if not c.get(k) is int or c[k]<0 or c[k]>10000000:
			return false
	if c.owned.size()>9 or c.active.size()>3 or c.banked<c.round*2 or c.banked>c.round*3 or not book.number(c.get("until"),0,s.time+book.tuning.day):
		return false
	if (c.festivals>0 and (c.owned.size()!=9 or not c.get("festival") in ["festival","harvest","tide"])) or (c.festivals==0 and (c.until>0 or c.get("festival")!="")):
		return false
	for actor in ["host","guest"]:
		if not c.echo.get(actor) is int or c.echo[actor] not in [0,1,2]:
			return false
	var spent:int = c.festivals*3
	var seen := 0
	var paths := 0
	for i in data.paths.size():
		var path = data.paths[i]
		var depth := 0
		for j in 3:
			var l = path.levels[j]
			if l.id in c.owned:
				if j!=depth:
					return false
				spent += int(l.cost)
				seen += 1
				depth += 1
		if depth:
			paths += 1
			if not c.active.get(path.key) in LEVELS[i].slice(0,depth):
				return false
	if seen!=c.owned.size() or paths!=c.active.size():
		return false
	var tasks := requests(c)
	for k in c.progress:
		var history = c.progress[k]
		if not tasks.has(k) or not history is Array or history.size()>tasks[k]:
			return false
		for proof in history:
			if history.count(proof)!=1:
				return false
			if k=="ritual":
				if not proof is Vector2 or not proof.is_finite() or proof.length()>43:
					return false
			elif k=="construction":
				if not book.actions.has(proof) or book.actions[proof].type!="build":
					return false
			elif not proof is int or proof<0:
				return false
	return spent+c.marks==c.banked+completed(c)

extends RefCounted

# A villager owns one tree. Their relationship to the commissioning deity
# is read at harvest time, so moving a tree cannot reset its memory.
func crop(sim,m:Dictionary,actor:String)->String:
	var link = m.links[actor]
	if minf(link.r,link.f)>0 and absf(link.r-link.f)<=sim.cfg.balance_gap and "vesper:plum" in sim.book.plants:
		return "plum"
	return "wood" if link.f>link.r else "fruit"

func candidate(sim,actor:String,id:int)->String:
	if id<0 or id>=sim.s.folk.size():
		return "bar.target"
	if sim.s.orchard.has(id) and sim.s.orchard[id].actor!=actor:
		return "orch.taken"
	if sim.s.folk[id].links[actor].b<=0:
		return "orch.unknown"
	return ""

func accessible(sim,id:int,p:Vector2)->bool:
	var land = sim.land
	if not land.walk(p):
		return false
	var end = land.cell(p)
	return not land.grid.get_id_path(land.cell(sim.s.folk[id].p),end).is_empty() and not land.grid.get_id_path(land.cell(Vector2.ZERO),end).is_empty()

func clear_site(sim,id:int,p:Vector2)->bool:
	if id<0 or p.length()<2.3 or sim.land.KEYS.any(func(k):return k.distance_to(p)<2.3):
		return false
	for b in sim.s.houses:
		if b.p.distance_to(p)<2.7:
			return false
	for other in sim.s.orchard:
		if id!=other and sim.s.orchard[other].p.distance_to(p)<3.:
			return false
	return accessible(sim,id,p)

func act(sim,actor:String,a:Dictionary,p:Vector2,target:int)->String:
	var user = sim.s.players[actor]
	var appoint:bool = "appoint" in a.effects
	var id:int = target if appoint else user.patron
	var error := candidate(sim,actor,id)
	if error!="":
		return error
	var m = sim.s.folk[id]
	if appoint:
		if p.distance_to(m.p)>a.radius:
			return "bar.target"
		user.patron = id
		sim.belief.review(actor)
		sim.event("orch.pick",m.p,actor,id)
		return ""
	if user.e<a.cost:
		return "tired"
	if not clear_site(sim,id,p):
		return "orch.ground"
	var tree = sim.s.orchard.get(id,{actor=actor,since=sim.s.time,first="",kind="",count=0,next=0.})
	tree.p = p
	tree.planted = -1.
	tree.blocked = false
	sim.s.orchard[id] = tree
	sim.roads.rebuild(sim)
	user.e -= a.cost
	if m.state in ["idle","walk","wave"] and not m.carry:
		sim.react(m,"idle",0)
	sim.event("orch.plan",p,actor,id)
	return ""

func redirect(sim):
	for id in sim.s.orchard:
		var tree = sim.s.orchard[id]
		tree.blocked = not accessible(sim,id,tree.p)

func tend(sim,m:Dictionary)->bool:
	var tree = sim.s.orchard.get(m.id)
	if not tree or tree.planted>=0 or tree.blocked:
		return false
	if m.p.distance_to(tree.p)>.85:
		if sim.mind.route(m,tree.p,"walk"):
			return true
		tree.blocked = true
		return false
	tree.planted = sim.s.time
	tree.next = maxf(tree.next,sim.s.time+sim.cfg.ripen)
	sim.react(m,"pray",2.4)
	sim.event("orch.planted",tree.p,tree.actor,m.id)
	return true

func graft(sim,actor:String,p:Vector2,id:int)->String:
	var tree = sim.s.orchard.get(id)
	if not tree or tree.actor!=actor or tree.planted<0 or tree.p.distance_to(p)>1.65 or sim.s.post.index<1:
		return "cargo.no"
	tree.grafted = not tree.get("grafted",false)
	sim.event("cargo.grafted" if tree.grafted else "cargo.free",tree.p,actor,id)
	return ""

func tick(sim):
	for id in sim.s.orchard:
		var tree = sim.s.orchard[id]
		if tree.blocked or tree.planted<0 or sim.s.time<tree.next:
			continue
		var kind := crop(sim,sim.s.folk[id],tree.actor)
		if sim.s.items.any(func(x):return x.kind==kind and x.p.distance_to(tree.p)<1.85):
			continue
		var packed:bool = tree.get("grafted",false) and kind!="wood" and sim.s.supplies.size()+int(sim.s.watch.cargo==1)<3
		if packed:
			sim.s.supplies.append(id)
			sim.event("cargo.box",tree.p,tree.actor,id)
		elif not sim.spawn(kind,tree.p+Vector2.RIGHT.rotated(id+tree.count*2.4)*.79):
			continue
		var changed:bool = tree.kind!=kind
		tree.next = sim.s.time+sim.cfg.harvest
		tree.kind = kind
		tree.count += 1
		if tree.first=="":
			tree.first = kind
		if changed and not packed:
			sim.event("orch."+kind,tree.p,tree.actor,id)
		sim.coast.complete(sim,tree.p,"harvest")

func valid(s:Dictionary,book)->bool:
	if not s.get("orchard") is Dictionary or s.orchard.size()>s.folk.size():
		return false
	for u in s.players.values():
		if not u.get("patron") is int or u.patron< -1 or u.patron>=s.folk.size():
			return false
	for id in s.orchard:
		var tree = s.orchard[id]
		if not id is int or id<0 or id>=s.folk.size() or not tree is Dictionary or not s.players.has(tree.get("actor")):
			return false
		if not tree.get("grafted",false) is bool or not tree.get("served",0) is int or tree.get("served",0)<0:
			return false
		if not tree.get("p") is Vector2 or not tree.p.is_finite() or maxf(absf(tree.p.x),absf(tree.p.y))>30 or not tree.get("blocked") is bool:
			return false
		if not tree.get("count") is int or tree.count<0 or not book.number(tree.get("since"),0,s.time) or not book.number(tree.get("next"),0,s.time+1000):
			return false
		if tree.get("planted")!=-1. and not book.number(tree.get("planted"),tree.since,s.time):
			return false
		for field in ["first","kind"]:
			if tree.get(field) not in ["","fruit","wood","plum"] or (tree[field]=="")!=(tree.count==0):
				return false
	return true

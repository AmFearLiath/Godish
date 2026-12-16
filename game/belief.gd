extends RefCounted
var world
var cfg:Dictionary

func setup(sim):
	world = weakref(sim)
	cfg = sim.book.tuning

static func bond()->Dictionary:
	return {r=0.,f=0.,b=0.,last=-100.,memory="none"}

func join(actor:String):
	var sim = world.get_ref()
	if sim.s.players.has(actor):
		return
	sim.s.players[actor] = {patron=-1,e=cfg.essence,r=0.,f=0.,b=0.,known=[],title="neutral"}
	for m in sim.s.folk:
		m.links[actor] = bond()
	review(actor,false)

func notice(m:Dictionary,actor:String,axis:String,reason:String):
	var sim = world.get_ref()
	var link = m.links[actor]
	if sim.s.time-link.last<cfg.cooldown:
		return
	link.last = sim.s.time
	link.memory = reason
	var bump:float = cfg.respect if axis=="r" else cfg.fear
	if axis=="f":
		bump *= m.nature.fear
	link[axis] = minf(100,link[axis]+bump)
	link.b = minf(100,link.b+cfg.faith)
	if axis=="r" and link.f>0:
		link.f = maxf(0,link.f-2)
	sim.react(m,"joy" if axis=="r" else "flee",2.3)
	if actor=="host":
		sim.toll.remember(sim,m,reason)
	sim.event(reason,m.p,actor,m.id)
	sim.village.witness(sim,m,actor,reason)
	review(actor)

func value(actor:String,key:String):
	var sim = world.get_ref()
	match key:
		"beacon": return int(sim.craft.has(sim.s,sim.watch.TOWER))
		"holm": return int(sim.s.town.holm)
		"coasts": return sim.s.coast.opened
		"diners": return sim.village.guests(sim.s)
		"research": return sim.s.council.owned.size()
		"post": return sim.s.post.index
		"built": return sim.s.built
		"voyages": return sim.s.watch.won
		"patron": return int(sim.s.players[actor].patron>=0)
	return sim.s.players[actor][key]

func review(actor:String,announce:=true):
	var sim = world.get_ref()
	var p = sim.s.players[actor]
	for axis in ["r","f","b"]:
		p[axis] = 0.
		for m in sim.s.folk:
			p[axis] += m.links[actor][axis]
		p[axis] = clampf(p[axis]/sim.s.folk.size(),0.,100.)
	var warm:bool = p.r>=7
	var cold:bool = p.f>=7
	p.title = ("both" if cold else "kind") if warm else ("dread" if cold else "neutral")
	for id in sim.book.actions:
		if id in p.known:
			continue
		var need = sim.book.actions[id].need
		var ok := true
		for k in need:
			if value(actor,k)<need[k]:
				ok = false
		if ok:
			p.known.append(id)
			if announce:
				sim.event("unlock",Vector2.ZERO,actor,id)

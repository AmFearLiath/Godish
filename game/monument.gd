extends RefCounted

const BASE = ["steps","roots","bastion"]
const BODY = ["drum","pillars","obelisk","lantern","wings"]
const CROWN = ["sun","crescent","spire","eye"]
const VOWS = ["haven","rule"]
const MAX = 6

static func blueprint()->Dictionary:
	return {parts=["steps","pillars","lantern","sun"],vow="haven"}

static func choices(index:int,count:int)->Array:
	return BASE if index==0 else (CROWN if index==count-1 else BODY)

static func cost(plan:Dictionary)->int:
	return plan.parts.size()*2

static func design(plan)->bool:
	if not plan is Dictionary or plan.get("vow") not in VOWS or not plan.get("parts") is Array:
		return false
	var pieces = plan.parts
	if pieces.size()<3 or pieces.size()>MAX:
		return false
	for i in pieces.size():
		if pieces[i] not in choices(i,pieces.size()):
			return false
	return true

static func valid(s,book)->bool:
	var b = s.get("monument")
	if not b is Dictionary:
		return false
	if b.is_empty():
		return true
	if not design(b) or not b.get("p") is Vector2 or not b.p.is_finite() or maxf(absf(b.p.x),absf(b.p.y))>30:
		return false
	if s.life.meals<1 or b.p.length()<2.3 or s.houses.any(func(h):return h.p.distance_to(b.p)<3.35):
		return false
	if not b.get("turn") is int or not book.number(b.turn,0,15) or not b.get("done") is int or not book.number(b.done,0,b.parts.size()):
		return false
	if not book.number(b.get("work"),0,6) or not book.number(b.get("next"),0,1e10) or not book.number(b.get("last"),0,1e10):
		return false
	return b.get("builder") is int and book.number(b.builder,-1,s.folk.size()-1)

static func reason(sim,p:Vector2,plan:Dictionary)->String:
	if sim.s.monument:
		return "mon.only"
	if sim.s.life.meals<1:
		return "mon.lock"
	if sim.s.wood<cost(plan):
		return "poor"
	if maxf(absf(p.x),absf(p.y))>30 or not sim.foundation(p) or sim.roads.nearest(sim,p):
		return "uneven"
	return ""

static func order(sim,actor:String,id:String,p:Vector2,options:Dictionary)->String:
	if actor!="host":
		return "denied"
	var s = sim.s
	var b = s.monument
	match id:
		"mon.plan":
			var plan = options.get("plan")
			if not design(plan):
				return "invalid"
			var error = reason(sim,p,plan)
			if error!="":
				return error
			s.wood -= cost(plan)
			s.monument = {p=p,turn=options.get("turn",0),parts=plan.parts.duplicate(),vow=plan.vow,done=0,work=0.,next=0.,last=s.time,builder=-1}
		"mon.remove":
			if not b:
				return "invalid"
			p = b.p
			s.wood += floori(cost(b)*.5)
			s.monument = {}
			sim.land.refresh(Rect2i(sim.land.cell(p)-Vector2i(5,5),Vector2i(11,11)))
		_:
			return "invalid"
	sim.history.clear()
	sim.future.clear()
	sim.adapt(actor,false)
	sim.event(id,p,actor)
	return ""

# Builders travel to a walkable side of the foundation. The site has one
# working face and takes a minimum time per course even with a large village.
static func work(sim,m)->bool:
	var s = sim.s
	var b = s.monument
	if not b or b.done>=b.parts.size() or s.time<b.next or m.energy<20:
		return false
	if m.p.distance_to(b.p)>2.35:
		if b.builder>=0 and b.builder!=m.id and s.time-b.last<5.:
			return false
		var approach:Vector2 = (m.p-b.p).normalized()*1.75
		for i in 4:
			if sim.mind.route(m,b.p+approach.rotated(i*PI*.5),"walk"):
				return true
		return false
	var kind:bool = b.vow=="haven"
	b.next = s.time+(1.45 if kind else 1.05)
	b.builder = m.id
	b.last = s.time
	b.work += (1. if kind else 1.35)+(.4 if m.get("builder",false) else 0.)
	sim.react(m,"build",b.next-s.time)
	if b.work<4.:
		return true
	b.work = 0.
	b.done += 1
	var link = m.links.host
	if kind:
		m.energy = minf(100.,m.energy+4.)
		link.r = minf(100.,link.r+1.)
	else:
		m.energy = maxf(0.,m.energy-6.)
		link.f = minf(100.,link.f+2.)
	sim.belief.review("host")
	sim.event("mon.piece",b.p,"host",m.id)
	if b.done==b.parts.size():
		b.next = s.time+sim.cfg.day
		sim.event("mon.complete",b.p,"host",b.vow)
	return true

static func tick(sim):
	var s = sim.s
	var b = s.monument
	if not b or b.done<b.parts.size() or s.time<b.next:
		return
	b.next = s.time+sim.cfg.day
	if b.vow=="haven":
		for m in s.folk:
			m.hunger = maxf(0.,m.hunger-8.)
			m.links.host.f = maxf(0.,m.links.host.f-1.)
	else:
		s.wild.stone += 2
		for m in s.folk:
			m.links.host.f = minf(100.,m.links.host.f+1.)
	sim.belief.review("host")
	sim.event("mon.haven" if b.vow=="haven" else "mon.rule",b.p)

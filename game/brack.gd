extends RefCounted

# A lesson counts only when the stag reaches a resident. The path is disposable,
# the pending order and its payment survive save/restore and terrain changes.
const LESSONS = ["brack.mercy","brack.tithe"]
const RESPONSES = ["brack.shelter","brack.drive"]
const COST = 3
const GAP = 30.
const REST = 90.
var route := PackedVector2Array()
var replan := 0.

static func initial()->Dictionary:
	return {awake=false,p=Vector2(3,2),angle=0.,mercy=0,tithe=0,habit="",trusted=false,next=0.,until=0.,target=-1,order="",free=false,last=-1,report=""}

func wake(sim):
	var s = sim.s
	var b = s.brack
	if b.awake or s.toll.witness<0 or not sim.craft.has(s,"core:hut"):
		return
	b.awake = true
	b.p = sim.land.safe(Vector2(3,2))
	b.habit = {"gift":"mercy","fear":"tithe"}.get(s.toll.deed,"")
	sim.event("brack.arrive",b.p)

func trained(s,way:String)->bool:
	return way in ["mercy","tithe"] and s.life.meals>0 and s.brack[way]>=2

func eligible(sim,m,way:String)->bool:
	return sim.settlers.available(sim,m) and m.id!=sim.settlers.held and m.state not in ["sleep","flee"] and (m.hunger>=20 if way=="mercy" else m.energy>=32)

func pick(sim,way:String)->int:
	var best := -1
	var score := -INF
	for m in sim.s.folk:
		if not eligible(sim,m,way):
			continue
		var amount:float = m.hunger if way=="mercy" else m.energy
		if amount>score:
			score = amount
			best = m.id
	return best

func reason(sim,way:String,index:int)->String:
	var s = sim.s
	if not s.brack.awake:
		return "brack.lock"
	if s.brack.order!="" or s.brack.next>s.time:
		return "brack.busy"
	if s.players.host.e<COST:
		return "tired"
	if index<0 or index>=s.folk.size() or not eligible(sim,s.folk[index],way):
		return "brack.need."+way
	return ""

func order(sim,actor:String,id:String,index:int)->String:
	if actor!="host":
		return "denied"
	var s = sim.s
	var b = s.brack
	if not b.awake:
		return "brack.lock"
	if id in RESPONSES:
		return rescue(sim,id)
	if id=="brack.stop":
		b.trusted = false
		if b.order!="":
			cancel(sim)
		return ""
	if id=="brack.trust":
		if b.order!="" or not trained(s,b.habit):
			return "locked"
		b.trusted = true
		b.next = maxf(b.next,s.time+REST)
		sim.event(id,b.p)
		return ""
	if id not in LESSONS:
		return "invalid"
	var way := id.get_slice(".",1)
	var code := reason(sim,way,index)
	if code!="":
		return code
	s.players.host.e -= COST
	b.trusted = false
	begin(sim,way,index,false)
	return ""

func begin(sim,way:String,index:int,free:bool):
	var b = sim.s.brack
	b.order = way
	b.target = index
	b.free = free
	b.until = sim.s.time+22.
	route.clear()
	replan = 0.
	sim.event("brack.seek",b.p,"host",index)

func finish(b):
	b.order = ""
	b.target = -1
	b.free = false
	b.until = 0.
	route.clear()

func cancel(sim):
	var s = sim.s
	var b = s.brack
	if not b.free:
		s.players.host.e = minf(sim.cfg.cap,s.players.host.e+COST)
	else:
		b.next = s.time+10.
	finish(b)
	sim.event("brack.missed",b.p)

func tick(sim,dt:float):
	var s = sim.s
	var b = s.brack
	if not b.awake:
		wake(sim)
		return
	if not sim.land.walk(b.p):
		b.p = sim.land.safe(b.p)
		route.clear()
	if b.order=="":
		if not b.trusted or s.time<b.next or s.toll.alarm>=0 or s.watch.mode=="active":
			return
		var who := pick(sim,b.habit)
		if who<0:
			b.next = s.time+5.
			return
		begin(sim,b.habit,who,true)
	var m = s.folk[b.target]
	if s.time>b.until or not eligible(sim,m,b.order):
		cancel(sim)
		return
	if b.p.distance_to(m.p)<1.32 and sim.land.walk(b.p.lerp(m.p,.5)):
		deliver(sim,m)
		return
	if s.time>=replan or route.is_empty() or not sim.land.walk(route[0]):
		route.clear()
		replan = s.time+.5
		var cells = sim.land.grid.get_id_path(sim.land.cell(b.p),sim.land.cell(m.p))
		if cells.is_empty():
			cancel(sim)
			return
		for i in range(1,cells.size()):
			route.append(sim.land.point(cells[i]))
	if route.is_empty():
		return
	var diff:Vector2 = route[0]-b.p
	b.angle = atan2(diff.x,diff.y)
	b.p = b.p.move_toward(route[0],dt*4.)
	if b.p==route[0]:
		route.remove_at(0)

func deliver(sim,m):
	var s = sim.s
	var b = s.brack
	var link = m.links.host
	var way:String = b.order
	if way=="mercy":
		m.hunger = maxf(0,m.hunger-25.)
		link.r = minf(100,link.r+2.)
		link.f = maxf(0,link.f-2.)
		sim.react(m,"joy",1.6)
	else:
		s.wood += 3
		m.energy -= 14.
		link.f = minf(100,link.f+3.)
		link.r = maxf(0,link.r-1.)
		sim.react(m,"build",1.6)
	if not b.free:
		b[way] = mini(2,b[way]+1)
	b.habit = way
	b.last = m.id
	b.report = "brack."+way
	b.next = s.time+(REST if b.free else GAP)
	link.memory = b.report
	finish(b)
	sim.belief.review("host")
	sim.event(b.report,m.p,"host",m.id)

func rescue(sim,id:String)->String:
	var s = sim.s
	var b = s.brack
	var t = s.toll
	var way := "mercy" if id=="brack.shelter" else "tithe"
	if t.alarm<0 or b.order!="" or s.time<b.next or not trained(s,way) or b.habit!=way:
		return "locked"
	var m = s.folk[t.crew]
	if way=="mercy":
		m.energy = minf(100.,m.energy+12.)
		m.links.host.r = minf(100.,m.links.host.r+2.)
		m.nature.impression = mini(6,m.nature.impression+3)
	else:
		if m.energy<20:
			return "brack.weak"
		m.energy -= 10.
		m.links.host.f = minf(100.,m.links.host.f+4.)
		m.nature.impression = maxi(-6,m.nature.impression-3)
		s.wild.stone += 4
	t.alarm = -1
	t.last = id
	b.next = s.time+REST
	b.last = m.id
	b.report = id
	m.links.host.memory = id
	sim.belief.review("host")
	sim.event(id,m.p,"host",m.id)
	return ""

static func valid(s,book)->bool:
	var b = s.get("brack")
	if not b is Dictionary or not b.get("p") is Vector2 or not b.p.is_finite() or maxf(absf(b.p.x),absf(b.p.y))>31:
		return false
	for key in ["awake","trusted","free"]:
		if not b.get(key) is bool:
			return false
	for key in ["mercy","tithe"]:
		if not b.get(key) is int or not book.number(b[key],0,2):
			return false
	for key in ["next","until"]:
		if not book.number(b.get(key),0,1e10):
			return false
	for key in ["last","target"]:
		if not b.get(key) is int or not book.number(b[key],-1,s.folk.size()-1):
			return false
	for key in ["habit","order"]:
		if b.get(key) not in ["","mercy","tithe"]:
			return false
	if not book.number(b.get("angle"),-4,4) or b.get("report") not in LESSONS+RESPONSES+[""]:
		return false
	if (b.order=="")!=(b.target<0) or (b.report=="")!=(b.last<0) or (not b.awake and b!=initial()):
		return false
	if b.trusted and (b.habit=="" or b[b.habit]<2 or s.life.meals<1):
		return false
	return b.free==(b.trusted and b.order!="") and (not b.free or b.order==b.habit)
